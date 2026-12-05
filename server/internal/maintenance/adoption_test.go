package maintenance

import (
	"bytes"
	"context"
	"crypto/sha256"
	"encoding/binary"
	"encoding/hex"
	"fmt"
	"image"
	"image/color"
	"image/jpeg"
	"io"
	"log/slog"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/welpher/lumemor/server/internal/db"
	"github.com/welpher/lumemor/server/internal/db/dbtest"
	dbgen "github.com/welpher/lumemor/server/internal/db/gen"
	"github.com/welpher/lumemor/server/internal/storage"
)

// The adoption tests drive the real function against a throwaway
// database and a real tree: the rows, the files and the album
// membership are all observed where they land.
//
// The decoder seam is injected with a pure-Go image.DecodeConfig
// wrapper rather than media.ImageDimensions, so these tests run
// without libvips while still going through the same verdict the
// production wiring makes (decode, or skip as undecodable).

// adoptionEnv is the adoption's test environment: a migrated throwaway
// database and a fresh data root with its originals tree in place.
type adoptionEnv struct {
	pool    *pgxpool.Pool
	queries *dbgen.Queries
	dataDir string
}

func newAdoptionEnv(t *testing.T) *adoptionEnv {
	t.Helper()
	pool := dbtest.New(t)
	if err := db.Migrate(t.Context(), pool); err != nil {
		t.Fatalf("apply migrations: %v", err)
	}
	dataDir := t.TempDir()
	if err := os.MkdirAll(filepath.Join(dataDir, "originals"), 0o755); err != nil {
		t.Fatalf("create the originals tree: %v", err)
	}
	return &adoptionEnv{pool: pool, queries: dbgen.New(pool), dataDir: dataDir}
}

// newUser seeds one account row and returns its id.
func (e *adoptionEnv) newUser(t *testing.T, name string) uuid.UUID {
	t.Helper()
	id := uuid.Must(uuid.NewV7())
	if _, err := e.pool.Exec(context.Background(),
		"INSERT INTO users (id, name, email, password_hash) VALUES ($1, $2, $3, 'x')",
		id, name, name+"@example.com"); err != nil {
		t.Fatalf("insert user %s: %v", name, err)
	}
	return id
}

// writeOriginal writes bytes at originals/<owner>/<name>, creating the
// directories, and returns the stored relative path.
func (e *adoptionEnv) writeOriginal(t *testing.T, owner uuid.UUID, name string, data []byte) string {
	t.Helper()
	rel := "originals/" + owner.String() + "/" + name
	abs := filepath.Join(e.dataDir, filepath.FromSlash(rel))
	if err := os.MkdirAll(filepath.Dir(abs), 0o755); err != nil {
		t.Fatalf("create the directory of %s: %v", rel, err)
	}
	if err := os.WriteFile(abs, data, 0o644); err != nil {
		t.Fatalf("write %s: %v", rel, err)
	}
	return rel
}

// run is one adoption over the env's tree: the production shape, with
// the pure-Go decoder standing in for media.ImageDimensions.
func (e *adoptionEnv) run(t *testing.T) AdoptCounts {
	t.Helper()
	counts, err := AdoptOrphanOriginals(context.Background(), e.pool, e.dataDir, decodeConfigDims, nil, quietLogger())
	if err != nil {
		t.Fatalf("adopt orphan originals: %v", err)
	}
	return counts
}

// assetRow is the asset columns the adoption tests read.
type assetRow struct {
	id            uuid.UUID
	ownerID       uuid.UUID
	filePath      string
	checksum      string
	fileName      string
	fileSize      int64
	mimeType      string
	kind          dbgen.MediaKind
	width, height int32
	takenAt       time.Time
	takenAtSource dbgen.TakenAtSource
	pendingJobs   int32
	storageKind   dbgen.StorageKind
	isComponent   bool
}

// assetAt loads the single row whose file_path is rel.
func (e *adoptionEnv) assetAt(t *testing.T, rel string) assetRow {
	t.Helper()
	var row assetRow
	if err := e.pool.QueryRow(context.Background(), `
		SELECT id, owner_id, file_path, checksum, original_filename, file_size,
		       mime_type, media_kind, width, height, taken_at, taken_at_source,
		       pending_jobs, storage_kind, is_component
		FROM assets WHERE file_path = $1`, rel).Scan(
		&row.id, &row.ownerID, &row.filePath, &row.checksum, &row.fileName,
		&row.fileSize, &row.mimeType, &row.kind, &row.width, &row.height,
		&row.takenAt, &row.takenAtSource, &row.pendingJobs, &row.storageKind,
		&row.isComponent); err != nil {
		t.Fatalf("load the row of %s: %v", rel, err)
	}
	row.takenAt = row.takenAt.UTC().Truncate(time.Microsecond)
	return row
}

// assetCount counts the asset rows matching a raw where clause.
func (e *adoptionEnv) assetCount(t *testing.T, where string, args ...any) int {
	t.Helper()
	var n int
	if err := e.pool.QueryRow(context.Background(),
		"SELECT count(*) FROM assets WHERE "+where, args...).Scan(&n); err != nil {
		t.Fatalf("count assets where %s: %v", where, err)
	}
	return n
}

// syncAlbumMember reports whether the asset is a member of its owner's
// sync album -- the membership that puts a blob back on the timeline.
func (e *adoptionEnv) syncAlbumMember(t *testing.T, assetID uuid.UUID) bool {
	t.Helper()
	var member bool
	if err := e.pool.QueryRow(context.Background(), `
		SELECT EXISTS (
			SELECT 1 FROM album_items ai
			JOIN albums al ON al.id = ai.album_id
			WHERE ai.asset_id = $1 AND al.type = 'sync')`, assetID).Scan(&member); err != nil {
		t.Fatalf("read the sync membership of %s: %v", assetID, err)
	}
	return member
}

// timelineCount counts the rows the caller's timeline aggregate would
// serve: live, not hidden, not a component, and a member of one of
// their own sync albums. It is the SQL half of "the photo is back and
// visible", without the HTTP surface.
func (e *adoptionEnv) timelineCount(t *testing.T, owner uuid.UUID) int {
	t.Helper()
	var n int
	if err := e.pool.QueryRow(context.Background(), `
		SELECT count(*)
		FROM assets a
		WHERE a.owner_id = $1
		  AND a.deleted_at IS NULL
		  AND a.is_hidden = false
		  AND a.is_component = false
		  AND EXISTS (
		      SELECT 1 FROM album_items ai
		      JOIN albums al ON al.id = ai.album_id
		      WHERE ai.asset_id = a.id AND al.type = 'sync' AND al.owner_id = $1)`,
		owner).Scan(&n); err != nil {
		t.Fatalf("count the timeline rows of %s: %v", owner, err)
	}
	return n
}

// quietLogger discards the run's lines: the tests assert counts, not
// text, except the ones that read the log explicitly.
func quietLogger() *slog.Logger {
	return slog.New(slog.NewTextHandler(io.Discard, nil))
}

// captureLogger records every line a run emitted so a test can assert
// what the operator was told.
func captureLogger() (*slog.Logger, *logRecorder) {
	recorder := &logRecorder{}
	return slog.New(slog.NewTextHandler(recorder, nil)), recorder
}

// logRecorder keeps the log lines a run emitted.
type logRecorder struct {
	mu      sync.Mutex
	entries []string
}

func (r *logRecorder) Write(p []byte) (int, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.entries = append(r.entries, string(p))
	return len(p), nil
}

func (r *logRecorder) countLines(substr string) int {
	r.mu.Lock()
	defer r.mu.Unlock()
	n := 0
	for _, entry := range r.entries {
		if strings.Contains(entry, substr) {
			n++
		}
	}
	return n
}

// decodeConfigDims is the pure-Go decoder seam: the real
// image.DecodeConfig, so a truncated or mislabelled image answers the
// same error a present decoder would.
func decodeConfigDims(path string) (int, int, error) {
	file, err := os.Open(path)
	if err != nil {
		return 0, 0, err
	}
	defer func() { _ = file.Close() }()
	cfg, _, err := image.DecodeConfig(file)
	if err != nil {
		return 0, 0, err
	}
	return cfg.Width, cfg.Height, nil
}

// ---- fixtures -------------------------------------------------------------

// jpegBytes encodes a real, decodable JPEG of the given shade.
func jpegBytes(t *testing.T, shade uint8) []byte {
	t.Helper()
	img := image.NewRGBA(image.Rect(0, 0, 4, 3))
	for x := 0; x < 4; x++ {
		for y := 0; y < 3; y++ {
			img.Set(x, y, color.RGBA{R: shade, G: uint8(x * 40), B: uint8(y * 40), A: 0xff})
		}
	}
	var buf bytes.Buffer
	if err := jpeg.Encode(&buf, img, nil); err != nil {
		t.Fatalf("encode JPEG fixture: %v", err)
	}
	return buf.Bytes()
}

// mp4Bytes assembles a minimal MP4 head: the ftyp box with the isom
// major brand, the bytes the upload receiver's structural fallback
// accepts as the video family.
func mp4Bytes() []byte {
	box := make([]byte, 24)
	binary.BigEndian.PutUint32(box[0:4], uint32(len(box)))
	copy(box[4:8], "ftyp")
	copy(box[8:12], "isom")
	copy(box[12:16], "isom")
	copy(box[16:20], "iso2")
	copy(box[20:24], "avc1")
	return box
}

// exifTag is one ASCII tag of the test EXIF builder.
type exifTag struct {
	tag   uint16
	value string
}

// exifJPEG assembles a real decodable JPEG carrying the given EXIF
// IFD0 and Exif-sub-IFD entries -- the same builder the upload tests
// use, so the bytes pass the magic gate and the header parser alike.
func exifJPEG(t *testing.T, ifd0, exif []exifTag) []byte {
	t.Helper()
	img := image.NewRGBA(image.Rect(0, 0, 4, 3))
	img.Set(0, 0, color.RGBA{R: 0x7f, G: 0x33, B: 0xcc, A: 0xff})
	var encoded bytes.Buffer
	if err := jpeg.Encode(&encoded, img, nil); err != nil {
		t.Fatalf("encode JPEG body: %v", err)
	}
	tiff := buildExifTIFF(ifd0, exif)
	var buf bytes.Buffer
	buf.Write([]byte{0xFF, 0xD8}) // SOI
	buf.Write([]byte{0xFF, 0xE1}) // APP1
	buf.Write(binary.BigEndian.AppendUint16(nil, uint16(2+6+len(tiff))))
	buf.WriteString("Exif\x00\x00")
	buf.Write(tiff)
	buf.Write(encoded.Bytes()[2:])
	return buf.Bytes()
}

// buildExifTIFF writes the minimal TIFF structure the header parser
// reads: header, IFD0 with the given entries plus the Exif sub-IFD
// pointer, the sub-IFD, and the out-of-line values (little-endian).
func buildExifTIFF(ifd0, exif []exifTag) []byte {
	bo := binary.LittleEndian
	ifd0Size := 2 + 12*(len(ifd0)+1) + 4
	exifSize := 2 + 12*len(exif) + 4
	exifOffset := 8 + ifd0Size
	valueBase := exifOffset + exifSize

	valueOffsets := make(map[uint16]uint32)
	var valueArea []byte
	entry := func(tag, typ uint16, count uint32, value uint32) []byte {
		buf := make([]byte, 12)
		bo.PutUint16(buf[0:2], tag)
		bo.PutUint16(buf[2:4], typ)
		bo.PutUint32(buf[4:8], count)
		bo.PutUint32(buf[8:12], value)
		return buf
	}
	asciiEntry := func(e exifTag) []byte {
		count := uint32(len(e.value) + 1)
		if count <= 4 {
			value := make([]byte, 4)
			copy(value, e.value)
			return entry(e.tag, 2, count, bo.Uint32(value))
		}
		if len(valueArea)%2 == 1 {
			valueArea = append(valueArea, 0)
		}
		valueOffsets[e.tag] = uint32(valueBase + len(valueArea))
		valueArea = append(valueArea, e.value...)
		valueArea = append(valueArea, 0)
		return entry(e.tag, 2, count, valueOffsets[e.tag])
	}

	var buf []byte
	hdr := make([]byte, 8)
	copy(hdr[0:2], "II")
	bo.PutUint16(hdr[2:4], 42)
	bo.PutUint32(hdr[4:8], 8)
	buf = append(buf, hdr...)
	count := make([]byte, 2)
	bo.PutUint16(count, uint16(len(ifd0)+1))
	buf = append(buf, count...)
	for _, e := range ifd0 {
		buf = append(buf, asciiEntry(e)...)
	}
	buf = append(buf, entry(0x8769, 4, 1, uint32(exifOffset))...)
	buf = append(buf, 0, 0, 0, 0)
	bo.PutUint16(count, uint16(len(exif)))
	buf = append(buf, count...)
	for _, e := range exif {
		buf = append(buf, asciiEntry(e)...)
	}
	buf = append(buf, 0, 0, 0, 0)
	return append(buf, valueArea...)
}

// digestOf is the sha256 hex the adoption records.
func digestOf(data []byte) string {
	sum := sha256.Sum256(data)
	return hex.EncodeToString(sum[:])
}

// ---- A1 -------------------------------------------------------------------

// TestAdoptEmptyLibraryRestoresFiles is A1: an empty catalog over a
// tree of three files. Every file gets its row back, shaped like an
// upload's, in the owner's sync album, and visible on the timeline.
func TestAdoptEmptyLibraryRestoresFiles(t *testing.T) {
	env := newAdoptionEnv(t)
	owner := env.newUser(t, "ada")

	payloads := map[string][]byte{
		"2023/07/IMG_0001.jpg": jpegBytes(t, 0x10),
		"2023/07/IMG_0002.jpg": jpegBytes(t, 0x40),
		"2023/08/IMG_0003.jpg": jpegBytes(t, 0x90),
	}
	for name, data := range payloads {
		env.writeOriginal(t, owner, name, data)
	}

	counts := env.run(t)
	if counts.Adopted != 3 {
		t.Fatalf("adopted = %d, want the tree's 3 files", counts.Adopted)
	}
	if counts.Scanned != 3 || counts.Referenced != 0 {
		t.Errorf("scanned/referenced = %d/%d, want 3/0", counts.Scanned, counts.Referenced)
	}
	if got := env.timelineCount(t, owner); got != 3 {
		t.Errorf("timeline rows = %d, want the restored 3", got)
	}

	for name, data := range payloads {
		rel := "originals/" + owner.String() + "/" + name
		row := env.assetAt(t, rel)
		if row.ownerID != owner {
			t.Errorf("%s owner = %s, want %s", name, row.ownerID, owner)
		}
		if row.checksum != digestOf(data) {
			t.Errorf("%s checksum = %q, want the file's sha256 %q", name, row.checksum, digestOf(data))
		}
		if row.fileSize != int64(len(data)) {
			t.Errorf("%s file_size = %d, want %d", name, row.fileSize, len(data))
		}
		if row.fileName != filepath.Base(name) {
			t.Errorf("%s original_filename = %q, want %q", name, row.fileName, filepath.Base(name))
		}
		// Shaped like an upload's: blob storage, an image, the two-job
		// pipeline counted, and nothing component-shaped.
		if row.storageKind != dbgen.StorageKindBlob || row.isComponent {
			t.Errorf("%s storage/is_component = %s/%v, want blob/false", name, row.storageKind, row.isComponent)
		}
		if row.kind != dbgen.MediaKindImage || row.pendingJobs != 2 {
			t.Errorf("%s kind/pending = %s/%d, want image/2", name, row.kind, row.pendingJobs)
		}
		if row.mimeType != "image/jpeg" {
			t.Errorf("%s mime_type = %q, want image/jpeg", name, row.mimeType)
		}
		// The decoder's answer, not the upload's zeroes: adoption has
		// already decoded the bytes.
		if row.width != 4 || row.height != 3 {
			t.Errorf("%s dimensions = %dx%d, want the decoded 4x3", name, row.width, row.height)
		}
		if !env.syncAlbumMember(t, row.id) {
			t.Errorf("%s is not in the owner's sync album, want the restored membership", name)
		}
	}
}

// ---- A3 / A12 -------------------------------------------------------------

// TestAdoptSkipsReferencedFiles is A3 and A12 together: one file of a
// partly catalogued tree is adopted while the eight referenced ones are
// untouched, and a run over a fully catalogued tree writes nothing.
func TestAdoptSkipsReferencedFiles(t *testing.T) {
	env := newAdoptionEnv(t)
	owner := env.newUser(t, "ada")

	payloads := make([][]byte, 9)
	for i := range payloads {
		payloads[i] = jpegBytes(t, uint8(i*20))
		env.writeOriginal(t, owner, fmt.Sprintf("IMG_%02d.jpg", i), payloads[i])
	}
	// Eight of the nine already carry rows.
	for i := 0; i < 8; i++ {
		rel := fmt.Sprintf("originals/%s/IMG_%02d.jpg", owner, i)
		if _, err := env.pool.Exec(context.Background(), `
			INSERT INTO assets (id, owner_id, storage_kind, file_path, checksum,
				original_filename, file_size, mime_type, media_kind, width, height,
				taken_at, taken_at_source, pending_jobs)
			VALUES ($1, $2, 'blob', $3, $4, $5, 1, 'image/jpeg', 'image', 0, 0,
				now(), 'import', 0)`,
			uuid.Must(uuid.NewV7()), owner, rel, "existing-"+fmt.Sprint(i),
			fmt.Sprintf("IMG_%02d.jpg", i)); err != nil {
			t.Fatalf("seed row %d: %v", i, err)
		}
	}

	counts := env.run(t)
	if counts.Adopted != 1 {
		t.Fatalf("adopted = %d, want the one file without a row", counts.Adopted)
	}
	if counts.Referenced != 8 {
		t.Errorf("referenced = %d, want the eight catalogued files", counts.Referenced)
	}
	if counts.Batches != 1 {
		t.Errorf("batches = %d, want one batch of nine files", counts.Batches)
	}
	// The eight seeded rows are byte-for-byte untouched: their
	// checksums are still the filler, not the files' digests.
	for i := 0; i < 8; i++ {
		row := env.assetAt(t, fmt.Sprintf("originals/%s/IMG_%02d.jpg", owner, i))
		if row.checksum != "existing-"+fmt.Sprint(i) {
			t.Errorf("seeded row %d checksum = %q, want it untouched", i, row.checksum)
		}
	}

	// A12: the fully catalogued tree answers zero adoptions and zero
	// writes.
	before := env.assetCount(t, "true")
	albumsBefore := env.countRows(t, "SELECT count(*) FROM albums")
	counts = env.run(t)
	if counts.Adopted != 0 || counts.Referenced != 9 {
		t.Errorf("second run adopted/referenced = %d/%d, want 0/9", counts.Adopted, counts.Referenced)
	}
	if after := env.assetCount(t, "true"); after != before {
		t.Errorf("asset rows = %d after the no-op run, want %d (zero writes)", after, before)
	}
	if albumsAfter := env.countRows(t, "SELECT count(*) FROM albums"); albumsAfter != albumsBefore {
		t.Errorf("albums = %d after a no-op run, want %d (no album was created)", albumsAfter, albumsBefore)
	}
}

// countRows is a one-number scalar helper for the tables without a
// dedicated accessor.
func (e *adoptionEnv) countRows(t *testing.T, query string, args ...any) int {
	t.Helper()
	var n int
	if err := e.pool.QueryRow(context.Background(), query, args...).Scan(&n); err != nil {
		t.Fatalf("query %q: %v", query, err)
	}
	return n
}

// ---- A4 -------------------------------------------------------------------

// TestAdoptIsIdempotent is A4: a second run over the same tree creates
// no second row.
func TestAdoptIsIdempotent(t *testing.T) {
	env := newAdoptionEnv(t)
	owner := env.newUser(t, "ada")
	env.writeOriginal(t, owner, "IMG_0001.jpg", jpegBytes(t, 0x20))
	env.writeOriginal(t, owner, "IMG_0002.jpg", jpegBytes(t, 0x60))

	if counts := env.run(t); counts.Adopted != 2 {
		t.Fatalf("first run adopted = %d, want 2", counts.Adopted)
	}
	before := env.assetCount(t, "true")
	if counts := env.run(t); counts.Adopted != 0 || counts.Referenced != 2 {
		t.Errorf("second run adopted/referenced = %d/%d, want 0/2", counts.Adopted, counts.Referenced)
	}
	if after := env.assetCount(t, "true"); after != before {
		t.Errorf("asset rows = %d after the second run, want %d", after, before)
	}
	if albums := env.countRows(t, "SELECT count(*) FROM albums"); albums != 1 {
		t.Errorf("albums = %d, want the one sync album (not a second per run)", albums)
	}
	if memberships := env.countRows(t, "SELECT count(*) FROM album_items"); memberships != 2 {
		t.Errorf("album memberships = %d, want the 2 unchanged", memberships)
	}
}

// ---- A5 -------------------------------------------------------------------

// TestAdoptSkipsDeletedOwner is A5: a path whose UUID names no account
// is skipped and logged, and the file is NEVER reassigned to an
// administrator or to any other account.
func TestAdoptSkipsDeletedOwner(t *testing.T) {
	env := newAdoptionEnv(t)
	admin := env.newUser(t, "root")
	env.newUser(t, "ada")
	// One real owner's file, so the run has work it may do.
	env.writeOriginal(t, admin, "IMG_KEEP.jpg", jpegBytes(t, 0x30))
	// A deleted account's leftovers: a UUID no users row carries.
	gone := uuid.Must(uuid.NewV7())
	orphaned := env.writeOriginal(t, gone, "IMG_GONE.jpg", jpegBytes(t, 0x70))

	logger, records := captureLogger()
	counts, err := AdoptOrphanOriginals(context.Background(), env.pool, env.dataDir, decodeConfigDims, nil, logger)
	if err != nil {
		t.Fatalf("adopt: %v", err)
	}
	if counts.Adopted != 1 {
		t.Errorf("adopted = %d, want only the live owner's file", counts.Adopted)
	}
	if counts.Skipped.UnknownOwner != 1 {
		t.Errorf("skipped unknown owners = %d, want 1", counts.Skipped.UnknownOwner)
	}
	if records.countLines("no longer exists") != 1 {
		t.Errorf("the dead-owner log line = %d, want exactly 1 (once per owner, not per file)", records.countLines("no longer exists"))
	}

	// The file is still on disk and still has no row.
	if _, err := os.Stat(filepath.Join(env.dataDir, filepath.FromSlash(orphaned))); err != nil {
		t.Fatalf("the dead owner's file is gone, want it kept: %v", err)
	}
	if n := env.assetCount(t, "file_path = $1", orphaned); n != 0 {
		t.Errorf("rows at the dead owner's path = %d, want 0", n)
	}
	// Nothing was reassigned: every live row belongs to the one account
	// whose file was adopted, and no row names the deleted id.
	if n := env.assetCount(t, "owner_id = $1", gone); n != 0 {
		t.Errorf("rows owned by the deleted account = %d, want 0", n)
	}
	if got := env.countRows(t, "SELECT count(*) FROM users"); got != 2 {
		t.Errorf("users = %d, want the 2 seeded accounts (no invented owner)", got)
	}
}

// ---- A6 -------------------------------------------------------------------

// TestAdoptSkipsNonMedia is A6: tree noise (.DS_Store, a sidecar, an
// unknown extension) is skipped without an error and without a row.
func TestAdoptSkipsNonMedia(t *testing.T) {
	env := newAdoptionEnv(t)
	owner := env.newUser(t, "ada")
	env.writeOriginal(t, owner, "IMG_0001.jpg", jpegBytes(t, 0x50))
	env.writeOriginal(t, owner, ".DS_Store", []byte("noise"))
	env.writeOriginal(t, owner, "IMG_0001.jpg.xmp", []byte("<xmp/>"))
	env.writeOriginal(t, owner, "notes.txt", []byte("hello"))

	counts := env.run(t)
	if counts.Adopted != 1 {
		t.Errorf("adopted = %d, want only the JPEG", counts.Adopted)
	}
	if counts.Skipped.NotMedia != 3 {
		t.Errorf("skipped not-media = %d, want the 3 non-media entries", counts.Skipped.NotMedia)
	}
	if counts.Scanned != 4 {
		t.Errorf("scanned = %d, want all 4 files seen", counts.Scanned)
	}
	// The noise is still on disk: adoption deletes nothing.
	for _, name := range []string{".DS_Store", "IMG_0001.jpg.xmp", "notes.txt"} {
		if _, err := os.Stat(filepath.Join(env.dataDir, "originals", owner.String(), name)); err != nil {
			t.Errorf("%s was removed, want it kept: %v", name, err)
		}
	}
}

// ---- A7 -------------------------------------------------------------------

// TestAdoptSkipsUndecodable is A7: a truncated image is skipped and
// logged, and it does not stop the other files.
func TestAdoptSkipsUndecodable(t *testing.T) {
	env := newAdoptionEnv(t)
	owner := env.newUser(t, "ada")
	good := jpegBytes(t, 0x60)
	truncated := good[:len(good)/3] // a real JPEG head, cut before its scan ends
	env.writeOriginal(t, owner, "IMG_GOOD.jpg", good)
	env.writeOriginal(t, owner, "IMG_BROKEN.jpg", truncated)

	logger, records := captureLogger()
	counts, err := AdoptOrphanOriginals(context.Background(), env.pool, env.dataDir, decodeConfigDims, nil, logger)
	if err != nil {
		t.Fatalf("adopt: %v", err)
	}
	if counts.Adopted != 1 {
		t.Errorf("adopted = %d, want the one decodable file", counts.Adopted)
	}
	if counts.Skipped.Undecodable != 1 {
		t.Errorf("skipped undecodable = %d, want 1", counts.Skipped.Undecodable)
	}
	if records.countLines("undecodable") != 1 {
		t.Errorf("the undecodable log line = %d, want 1", records.countLines("undecodable"))
	}
	// The broken file keeps its place and has no row: a row would hand
	// the thumbnail job a file it can never finish.
	if n := env.assetCount(t, "file_path = $1", "originals/"+owner.String()+"/IMG_BROKEN.jpg"); n != 0 {
		t.Errorf("rows for the broken image = %d, want 0", n)
	}
	if _, err := os.Stat(filepath.Join(env.dataDir, "originals", owner.String(), "IMG_BROKEN.jpg")); err != nil {
		t.Errorf("the broken file was removed, want it kept: %v", err)
	}
}

// ---- A8 / A10 -------------------------------------------------------------

// TestAdoptDispatchesPipeline is A8 and A10: the adopted row's pipeline
// is dispatched through the existing fan-out -- metadata and thumbnail
// for an image, plus transcode for a video -- with the row counting
// exactly those jobs. The derived files themselves are the pipeline's
// own tests' subject; adoption's contract is that it enqueues the work
// the upload handler would.
func TestAdoptDispatchesPipeline(t *testing.T) {
	env := newAdoptionEnv(t)
	owner := env.newUser(t, "ada")
	env.writeOriginal(t, owner, "IMG_0001.jpg", jpegBytes(t, 0x11))
	env.writeOriginal(t, owner, "CLIP_0001.mp4", mp4Bytes())

	type enqueue struct {
		assetID uuid.UUID
		kind    dbgen.MediaKind
	}
	var enqueued []enqueue
	dispatch := func(_ context.Context, assetID uuid.UUID, kind dbgen.MediaKind) error {
		enqueued = append(enqueued, enqueue{assetID: assetID, kind: kind})
		return nil
	}

	counts, err := AdoptOrphanOriginals(context.Background(), env.pool, env.dataDir, decodeConfigDims, dispatch, quietLogger())
	if err != nil {
		t.Fatalf("adopt: %v", err)
	}
	if counts.Adopted != 2 {
		t.Fatalf("adopted = %d, want the image and the video", counts.Adopted)
	}

	imageRow := env.assetAt(t, "originals/"+owner.String()+"/IMG_0001.jpg")
	videoRow := env.assetAt(t, "originals/"+owner.String()+"/CLIP_0001.mp4")
	if videoRow.kind != dbgen.MediaKindVideo {
		t.Errorf("video row kind = %s, want video", videoRow.kind)
	}
	if videoRow.mimeType != "video/mp4" {
		t.Errorf("video row mime_type = %q, want video/mp4", videoRow.mimeType)
	}
	// The video count is the transcode's third job; the image's is two.
	if videoRow.pendingJobs != 3 {
		t.Errorf("video pending_jobs = %d, want 3 (metadata + thumbnail + transcode)", videoRow.pendingJobs)
	}
	if imageRow.pendingJobs != 2 {
		t.Errorf("image pending_jobs = %d, want 2", imageRow.pendingJobs)
	}
	// The seam was called once per adopted asset, with the row's kind.
	if len(enqueued) != 2 {
		t.Fatalf("dispatch calls = %d, want one per adopted asset", len(enqueued))
	}
	byKind := map[dbgen.MediaKind]uuid.UUID{}
	for _, call := range enqueued {
		byKind[call.kind] = call.assetID
	}
	if byKind[dbgen.MediaKindImage] != imageRow.id {
		t.Errorf("image dispatch asset = %s, want the image row %s", byKind[dbgen.MediaKindImage], imageRow.id)
	}
	if byKind[dbgen.MediaKindVideo] != videoRow.id {
		t.Errorf("video dispatch asset = %s, want the video row %s", byKind[dbgen.MediaKindVideo], videoRow.id)
	}
}

// ---- A9 -------------------------------------------------------------------

// TestAdoptResolvesTakenAt is A9: the capture instant comes from EXIF
// when the file carries a resolvable one, from the file's modification
// time when it does not, and taken_at_source says which.
func TestAdoptResolvesTakenAt(t *testing.T) {
	env := newAdoptionEnv(t)
	owner := env.newUser(t, "ada")

	// EXIF wall clock with its offset: 2023-07-14 10:15:30 +05:30, so
	// the instant is 04:45:30 UTC.
	exifFile := exifJPEG(t, nil, []exifTag{
		{tag: 0x9003, value: "2023:07:14 10:15:30"},
		{tag: 0x9010, value: "+05:30"},
	})
	exifRel := env.writeOriginal(t, owner, "IMG_EXIF.jpg", exifFile)

	// No EXIF at all: the modification time is the instant.
	plain := jpegBytes(t, 0x77)
	plainRel := env.writeOriginal(t, owner, "IMG_PLAIN.jpg", plain)
	mtime := time.Date(2021, 3, 4, 5, 6, 7, 0, time.UTC)
	plainAbs := filepath.Join(env.dataDir, filepath.FromSlash(plainRel))
	if err := os.Chtimes(plainAbs, mtime, mtime); err != nil {
		t.Fatalf("stamp the plain file's mtime: %v", err)
	}

	// EXIF wall clock WITHOUT any offset: read at the zero offset
	// (the wall clock as written), still 'exif' -- it beats the copy
	// mtime, which says nothing about the capture.
	bareFile := exifJPEG(t, nil, []exifTag{
		{tag: 0x9003, value: "2019:12:31 23:30:00"},
	})
	bareRel := env.writeOriginal(t, owner, "IMG_BARE.jpg", bareFile)
	bareAbs := filepath.Join(env.dataDir, filepath.FromSlash(bareRel))
	copied := time.Date(2026, 1, 1, 0, 0, 0, 0, time.UTC)
	if err := os.Chtimes(bareAbs, copied, copied); err != nil {
		t.Fatalf("stamp the bare file's mtime: %v", err)
	}

	env.run(t)

	exifRow := env.assetAt(t, exifRel)
	if want := time.Date(2023, 7, 14, 4, 45, 30, 0, time.UTC); !exifRow.takenAt.Equal(want) {
		t.Errorf("EXIF row taken_at = %v, want the offset-resolved %v", exifRow.takenAt, want)
	}
	if exifRow.takenAtSource != dbgen.TakenAtSourceExif {
		t.Errorf("EXIF row taken_at_source = %q, want exif", exifRow.takenAtSource)
	}

	plainRow := env.assetAt(t, plainRel)
	if !plainRow.takenAt.Equal(mtime) {
		t.Errorf("plain row taken_at = %v, want the file's mtime %v", plainRow.takenAt, mtime)
	}
	if plainRow.takenAtSource != dbgen.TakenAtSourceFile {
		t.Errorf("plain row taken_at_source = %q, want file", plainRow.takenAtSource)
	}

	bareRow := env.assetAt(t, bareRel)
	if want := time.Date(2019, 12, 31, 23, 30, 0, 0, time.UTC); !bareRow.takenAt.Equal(want) {
		t.Errorf("bare-EXIF row taken_at = %v, want the wall clock at zero offset %v (the mtime is the copy's)", bareRow.takenAt, want)
	}
	if bareRow.takenAtSource != dbgen.TakenAtSourceExif {
		t.Errorf("bare-EXIF row taken_at_source = %q, want exif", bareRow.takenAtSource)
	}
}

// ---- A2 -------------------------------------------------------------------

// TestAdoptBatchesLargeTree is A2: batching bounds a big tree.
//
// Two facts, both demonstrated rather than asserted from a constant:
//
//   - a full 10,000-file run adopts all of them in exactly the batch
//     count the size implies, and emits one progress line per batch --
//     the operator sees progress instead of a boot that says nothing
//     for ten minutes;
//   - a run cancelled at a batch boundary adopts AT MOST ONE BATCH,
//     however large the tree is (TestAdoptCancelledRunStopsWithinOneBatch).
//     That is the bound in action: the work a cancelled boot can
//     abandon is one batch, not the remaining library.
func TestAdoptBatchesLargeTree(t *testing.T) {
	const files = 10000

	env := newAdoptionEnv(t)
	owner := env.newUser(t, "ada")
	// Each file carries its own trailing bytes so the content key
	// never collapses two of them: the blob index is (owner, checksum),
	// and a library of 10,000 byte-identical files is not a library.
	payload := jpegBytes(t, 0x33)
	for i := 0; i < files; i++ {
		env.writeOriginal(t, owner, fmt.Sprintf("%02d/IMG_%05d.jpg", i%12, i), uniqueJPEG(payload, i))
	}

	logger, records := captureLogger()
	start := time.Now()
	counts, err := AdoptOrphanOriginals(context.Background(), env.pool, env.dataDir, nil, nil, logger)
	if err != nil {
		t.Fatalf("adopt 10,000 files: %v", err)
	}
	elapsed := time.Since(start)

	wantBatches := files / AdoptionBatchSize
	if counts.Adopted != files {
		t.Fatalf("adopted = %d, want all %d (skips: %+v)", counts.Adopted, files, counts.Skipped)
	}
	if wantBatches != 20 {
		t.Fatalf("the pinned batch size implies %d batches for %d files, want the plan's 20", wantBatches, files)
	}
	if counts.Batches != wantBatches {
		t.Errorf("batches = %d, want %d", counts.Batches, wantBatches)
	}
	if lines := records.countLines("batch complete"); lines != wantBatches {
		t.Errorf("progress lines = %d, want one per batch (%d)", lines, wantBatches)
	}
	t.Logf("adopted %d files in %s across %d batches", counts.Adopted, elapsed, counts.Batches)

	// Every file's bytes are still there: adoption is additive. (The
	// tree is counted through the same walk the runner used.)
	onDisk, err := storage.ListOriginals(env.dataDir)
	if err != nil {
		t.Fatalf("list the tree: %v", err)
	}
	if len(onDisk) != files {
		t.Errorf("files on disk = %d after the run, want all %d kept", len(onDisk), files)
	}
}

// uniqueJPEG appends a 4-byte trailer to a JPEG so two fixtures with
// the same pixels still have different bytes (and so different
// checksums). The trailer sits past the EOI marker, where every decoder
// ignores it.
func uniqueJPEG(base []byte, i int) []byte {
	out := make([]byte, 0, len(base)+4)
	out = append(out, base...)
	return binary.BigEndian.AppendUint32(out, uint32(i))
}

// TestAdoptCancelledRunStopsWithinOneBatch proves the bound A2 asks
// for: with a large tree and a context cancelled at the first batch
// boundary, the run stops after exactly one batch, so a boot that is
// interrupted (a supervisor's grace window, a shutdown signal, a
// crash loop) abandons one batch of work -- never the tree's tail.
func TestAdoptCancelledRunStopsWithinOneBatch(t *testing.T) {
	const files = 3 * AdoptionBatchSize // three batches' worth

	env := newAdoptionEnv(t)
	owner := env.newUser(t, "ada")
	payload := jpegBytes(t, 0x44)
	for i := 0; i < files; i++ {
		env.writeOriginal(t, owner, fmt.Sprintf("IMG_%05d.jpg", i), uniqueJPEG(payload, i))
	}

	// The cancellation lands when the first batch's progress line is
	// written: the runner checks the context at the batch boundary and
	// at every file, so the next check stops it with one batch
	// committed.
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	logger := slog.New(slog.NewTextHandler(&cancelOnLine{on: "batch complete", cancel: cancel}, nil))

	counts, err := AdoptOrphanOriginals(ctx, env.pool, env.dataDir, nil, nil, logger)
	if err == nil {
		t.Fatal("a cancelled run = nil error, want the context's")
	}
	if counts.Adopted != AdoptionBatchSize {
		t.Errorf("adopted = %d after the cancellation at the first boundary, want exactly one batch (%d) even with %d files on disk",
			counts.Adopted, AdoptionBatchSize, files)
	}
	if counts.Batches != 1 {
		t.Errorf("batches = %d, want the one completed batch", counts.Batches)
	}
	// The committed rows are durable: the cancelled run's work survived.
	if got := env.assetCount(t, "owner_id = $1", owner); got != AdoptionBatchSize {
		t.Errorf("committed rows = %d, want the one batch's %d", got, AdoptionBatchSize)
	}
}

// cancelOnLine is a log sink that cancels a context the first time a
// line carries the given substring.
type cancelOnLine struct {
	on     string
	cancel context.CancelFunc
	seen   bool
	mu     sync.Mutex
}

func (w *cancelOnLine) Write(p []byte) (int, error) {
	w.mu.Lock()
	fire := !w.seen && strings.Contains(string(p), w.on)
	if fire {
		w.seen = true
	}
	w.mu.Unlock()
	if fire {
		w.cancel()
	}
	return len(p), nil
}

// ---- A11 ------------------------------------------------------------------

// TestAdoptMidRunFailureResumes is A11: a failure partway through keeps
// the committed rows, and the next run continues from where it stopped
// with no duplicates.
//
// The failure is injected through the decoder seam, which runs once per
// image immediately before its insert: the second file to decode
// cancels the run's context, so the row for it and every later file has
// no chance to commit.
func TestAdoptMidRunFailureResumes(t *testing.T) {
	env := newAdoptionEnv(t)
	owner := env.newUser(t, "ada")
	var rels []string
	for i := 0; i < 4; i++ {
		rels = append(rels, env.writeOriginal(t, owner, fmt.Sprintf("IMG_%02d.jpg", i), jpegBytes(t, uint8(i*50))))
	}

	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()
	var decoded int
	dims := func(path string) (int, int, error) {
		decoded++
		if decoded == 2 {
			// The failure lands between the second file's inspection
			// and its insert: everything the first file committed is
			// already durable, and nothing after this point runs.
			cancel()
		}
		return decodeConfigDims(path)
	}

	counts, err := AdoptOrphanOriginals(ctx, env.pool, env.dataDir, dims, nil, quietLogger())
	if err == nil {
		t.Fatal("a mid-run cancellation = nil error, want the context's")
	}
	if counts.Adopted != 1 {
		t.Fatalf("adopted = %d before the failure, want the one committed row", counts.Adopted)
	}
	committed := env.assetCount(t, "owner_id = $1", owner)
	if committed != 1 {
		t.Fatalf("committed rows = %d after the failure, want the 1 that landed", committed)
	}

	// The re-run continues: three more rows, four in total, no
	// duplicates of the one the failed run left.
	counts, err = AdoptOrphanOriginals(context.Background(), env.pool, env.dataDir, decodeConfigDims, nil, quietLogger())
	if err != nil {
		t.Fatalf("resume: %v", err)
	}
	if counts.Adopted != 3 {
		t.Errorf("resume adopted = %d, want the 3 remaining files", counts.Adopted)
	}
	if counts.Referenced != 1 {
		t.Errorf("resume referenced = %d, want the one row the failed run landed", counts.Referenced)
	}
	if total := env.assetCount(t, "owner_id = $1", owner); total != 4 {
		t.Errorf("asset rows = %d after the resume, want the 4 files exactly once each", total)
	}
	// One row per path -- the strong form of "no duplicates".
	for _, rel := range rels {
		if n := env.assetCount(t, "file_path = $1", rel); n != 1 {
			t.Errorf("rows at %s = %d, want exactly 1", rel, n)
		}
	}
}

// ---- the caller-bug guards ------------------------------------------------

// TestAdoptRefusesUnwiredCallers pins the guards: a nil pool or an
// empty data root is a caller bug and fails loudly rather than walking
// a relative path or reporting a repair it never made.
func TestAdoptRefusesUnwiredCallers(t *testing.T) {
	env := newAdoptionEnv(t)
	if _, err := AdoptOrphanOriginals(context.Background(), nil, env.dataDir, nil, nil, quietLogger()); err == nil {
		t.Error("adoption with no pool = nil error, want a refusal")
	}
	if _, err := AdoptOrphanOriginals(context.Background(), env.pool, "", nil, nil, quietLogger()); err == nil {
		t.Error("adoption with an empty data root = nil error, want a refusal")
	}
}
