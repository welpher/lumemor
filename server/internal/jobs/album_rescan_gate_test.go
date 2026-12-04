// The third root guard's tests: a walk that matches NONE of the
// album's live members refuses the run instead of marking the whole
// album vanished.
//
// The background is the state a photo-loss audit found: a directory
// album points at a mount that did not come up. The mount point
// exists (the kernel created it, or the desktop runtime did) and is
// an empty directory, so EvalSymlinks resolves the root, the walk
// succeeds with zero files, and before this guard every member went
// to the vanish arm -- and the retention window then cleared the
// rows: face names, album structure, descriptions. The photographs
// themselves stayed on the NAS, unreadable to an album that had
// forgotten they exist.
//
// The gate has a deliberate false positive: a family that really does
// delete every photo in an album gets a failed scan. These tests pin
// the deliberate trade-off -- the all-zero case fails, and the partial
// case (the normal way photos leave an album) keeps vanishing exactly
// as before.
package jobs

import (
	"bytes"
	"context"
	"log/slog"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/google/uuid"

	dbgen "github.com/welpher/lumemor/server/internal/db/gen"
)

// syncBuffer is a log sink the test may read while the worker writes:
// a plain bytes.Buffer races the queue's goroutine.
type syncBuffer struct {
	mu     sync.Mutex
	buffer bytes.Buffer
}

func (b *syncBuffer) Write(p []byte) (int, error) {
	b.mu.Lock()
	defer b.mu.Unlock()
	return b.buffer.Write(p)
}

func (b *syncBuffer) String() string {
	b.mu.Lock()
	defer b.mu.Unlock()
	return b.buffer.String()
}

// rescanAssetStatus loads one asset row's status by id.
func (e *env) rescanAssetStatus(t *testing.T, id uuid.UUID) dbgen.AssetStatus {
	t.Helper()
	var status dbgen.AssetStatus
	if err := e.pool.QueryRow(context.Background(),
		"SELECT status FROM assets WHERE id = $1", pgUUID(id)).Scan(&status); err != nil {
		t.Fatalf("read the row's status: %v", err)
	}
	return status
}

// seedRescanAlbum stages an album of three real source files and
// answers the album id together with the three paths, the creation
// scan already waited for: the state every gate test starts from.
func (e *env) seedRescanAlbum(t *testing.T, source string) (uuid.UUID, []string) {
	t.Helper()
	stamp := time.Date(2026, 11, 1, 9, 0, 0, 0, time.UTC)
	var paths []string
	for i, name := range []string{"a.jpg", "b.jpg", "c.jpg"} {
		path := filepath.Join(source, name)
		// Distinct trailing bytes keep the three files distinct
		// content (the folder's own positions are what the diff
		// matches on, but distinct bytes keep every debug readout
		// unambiguous).
		content := append(jpegBytes(t), []byte(strings.Repeat("x", i))...)
		writeSourceFile(t, path, content, stamp)
		paths = append(paths, path)
	}
	albumID := e.createDirectoryAlbum(t, "Family archive", source)
	e.waitCreationScan(t, albumID)
	if got := e.albumMemberCount(t, albumID); got != 3 {
		t.Fatalf("the creation scan landed %d members, want 3", got)
	}
	return albumID, paths
}

// TestAlbumRescanRefusesAllZeroMatch is G2-1: the mount that did not
// come up. The directory is still there and still empty; the walk
// succeeds; the diff must refuse rather than mark three members
// vanished.
//
// The pre-fix failure, for the review: without the guard this run
// closes succeeded, all three rows carry deleted_at (status missing),
// and the next month's retention sweep deletes them -- the fixture
// below would read (succeeded, 3 dead) instead of (failed, 3 live).
// With the gate, the run reads failed and every member is untouched.
func TestAlbumRescanRefusesAllZeroMatch(t *testing.T) {
	// The log is the operator's only way to tell "the mount went
	// away" from "the family deleted everything": the test pins the
	// line and its two populations.
	logs := &syncBuffer{}
	e := newEnvLogger(t, nil, slog.New(slog.NewTextHandler(logs, nil)), nil, nil)

	root := t.TempDir()
	source := filepath.Join(root, "nas", "photos")
	if err := os.MkdirAll(source, 0o755); err != nil {
		t.Fatalf("create the source directory: %v", err)
	}
	album, paths := e.seedRescanAlbum(t, source)

	// The unmount: the directory survives, its contents do not.
	for _, path := range paths {
		if err := os.Remove(path); err != nil {
			t.Fatalf("empty the album directory: %v", err)
		}
	}

	run := e.rescan(t, album)
	if state := e.waitRescanFinished(t, run); state != "failed" {
		t.Fatalf("the all-zero rescan closed %s, want failed (the gate must refuse)", state)
	}
	for _, path := range paths {
		row, ok := e.rescanAssetByPath(t, e.ownerID, path)
		if !ok {
			t.Fatalf("the refused run removed the row of %s, want every row kept", path)
		}
		if row.deletedAt.Valid {
			t.Errorf("%s is marked dead after the refused run, want it untouched", path)
		}
		if status := e.rescanAssetStatus(t, row.id); status != dbgen.AssetStatusLive {
			t.Errorf("status of %s = %q, want live", path, status)
		}
	}
	if got := countEvents(e.bus, "asset.trashed"); got != 0 {
		t.Errorf("asset.trashed events = %d, want 0 (the vanish arm never ran)", got)
	}
	line := logs.String()
	if !strings.Contains(line, "the rescan matched none of the album's members") {
		t.Errorf("the refused run's log does not name the refusal; got %q", line)
	}
	for _, want := range []string{"members=3", "walked=0"} {
		if !strings.Contains(line, want) {
			t.Errorf("the refused run's log lacks %q; got %q", want, line)
		}
	}
}

// TestAlbumRescanAllZeroMatchDoesNotAccumulate is G2-2: a second scan
// over the same empty directory fails the same way and marks nothing.
// The gate is not a one-shot -- a mount that stays down keeps the
// album alive for as long as the mount is broken.
func TestAlbumRescanAllZeroMatchDoesNotAccumulate(t *testing.T) {
	e := newEnv(t)

	root := t.TempDir()
	source := filepath.Join(root, "nas", "photos")
	if err := os.MkdirAll(source, 0o755); err != nil {
		t.Fatalf("create the source directory: %v", err)
	}
	album, paths := e.seedRescanAlbum(t, source)
	for _, path := range paths {
		if err := os.Remove(path); err != nil {
			t.Fatalf("empty the album directory: %v", err)
		}
	}

	for attempt := 1; attempt <= 2; attempt++ {
		if state := e.waitRescanFinished(t, e.rescan(t, album)); state != "failed" {
			t.Fatalf("rescan attempt %d closed %s, want failed", attempt, state)
		}
		for _, path := range paths {
			row, ok := e.rescanAssetByPath(t, e.ownerID, path)
			if !ok || row.deletedAt.Valid {
				t.Fatalf("after attempt %d, %s = (present %v, deleted %v), want it present and live",
					attempt, path, ok, row.deletedAt.Valid)
			}
		}
	}
	// The membership rows never moved either: the gate returns before
	// every arm, the convergence included.
	if got := e.albumMemberCount(t, album); got != 3 {
		t.Errorf("membership rows after two refused runs = %d, want 3", got)
	}
}

// TestAlbumRescanVanishesPartialDisappearance is G2-3, the review's
// second focus: three members, two files deleted -- the normal way a
// family edits an album. The gate must NOT catch this: the two gone
// files vanish, the third stays live, and the run succeeds.
//
// The pre-fix risk this test guards is the gate overshooting into "a
// rescan that finds fewer files than the database refuses" -- that
// would turn every ordinary deletion into a failed scan.
func TestAlbumRescanVanishesPartialDisappearance(t *testing.T) {
	e := newEnv(t)

	root := t.TempDir()
	source := filepath.Join(root, "family")
	if err := os.MkdirAll(source, 0o755); err != nil {
		t.Fatalf("create the source directory: %v", err)
	}
	stamp := time.Date(2026, 11, 2, 9, 0, 0, 0, time.UTC)
	paths := []string{
		filepath.Join(source, "keep.jpg"),
		filepath.Join(source, "gone-1.jpg"),
		filepath.Join(source, "gone-2.jpg"),
	}
	for i, path := range paths {
		writeSourceFile(t, path, append(jpegBytes(t), []byte(strings.Repeat("y", i))...), stamp)
	}
	album := e.createDirectoryAlbum(t, "Family archive", source)
	e.waitCreationScan(t, album)
	if got := e.albumMemberCount(t, album); got != 3 {
		t.Fatalf("the creation scan landed %d members, want 3", got)
	}

	for _, path := range paths[1:] {
		if err := os.Remove(path); err != nil {
			t.Fatalf("remove %s: %v", path, err)
		}
	}

	if state := e.waitRescanFinished(t, e.rescan(t, album)); state != "succeeded" {
		t.Fatalf("the partial rescan closed %s, want succeeded (the gate must not catch this)", state)
	}
	for _, path := range paths[1:] {
		row, ok := e.rescanAssetByPath(t, e.ownerID, path)
		if !ok || !row.deletedAt.Valid {
			t.Errorf("%s = (present %v, deleted %v), want it marked vanished", path, ok, row.deletedAt.Valid)
		}
		if status := e.rescanAssetStatus(t, row.id); status != dbgen.AssetStatusMissing {
			t.Errorf("status of %s = %q, want missing (the vanish arm's own state)", path, status)
		}
	}
	kept, ok := e.rescanAssetByPath(t, e.ownerID, paths[0])
	if !ok || kept.deletedAt.Valid {
		t.Fatalf("the surviving %s = (present %v, deleted %v), want it live", paths[0], ok, kept.deletedAt.Valid)
	}
	if got := countEvents(e.bus, "asset.trashed"); got != 2 {
		t.Errorf("asset.trashed events = %d, want the two vanished files", got)
	}
	if got := e.albumMemberCount(t, album); got != 3 {
		t.Errorf("membership rows after the partial vanish = %d, want 3 (soft delete keeps them)", got)
	}
}

// TestAlbumRescanAddsIntoAnEmptyAlbum is G2-4: an album with no
// members whose folder holds files. The gate's condition needs
// len(members) > 0, so this direction is untouched -- the add arm
// ingests normally, including on the creation scan over an album that
// started empty.
func TestAlbumRescanAddsIntoAnEmptyAlbum(t *testing.T) {
	e := newEnv(t)

	root := t.TempDir()
	source := filepath.Join(root, "family")
	if err := os.MkdirAll(source, 0o755); err != nil {
		t.Fatalf("create the source directory: %v", err)
	}

	// The creation scan runs over the EMPTY folder: zero members,
	// zero files, and nothing to refuse.
	album := e.createDirectoryAlbum(t, "Empty album", source)
	e.waitCreationScan(t, album)
	if got := e.albumMemberCount(t, album); got != 0 {
		t.Fatalf("the empty album holds %d members after creation, want 0", got)
	}

	stamp := time.Date(2026, 11, 3, 9, 0, 0, 0, time.UTC)
	first := filepath.Join(source, "first.jpg")
	writeSourceFile(t, first, jpegBytes(t), stamp)

	if state := e.waitRescanFinished(t, e.rescan(t, album)); state != "succeeded" {
		t.Fatalf("the first-file rescan closed %s, want succeeded", state)
	}
	row, ok := e.rescanAssetByPath(t, e.ownerID, first)
	if !ok {
		t.Fatal("the scan ingested nothing into the empty album")
	}
	if row.deletedAt.Valid {
		t.Error("the ingested file's row is dead, want a live member")
	}
	if got := e.albumMemberCount(t, album); got != 1 {
		t.Errorf("membership rows = %d, want 1", got)
	}
	if got := countEvents(e.bus, "asset.added"); got != 1 {
		t.Errorf("asset.added events = %d, want the one ingest", got)
	}
}

// TestAlbumRescanAllZeroMatchRootGuardIsUnchanged is G2-5: the root
// that no longer exists still closes through the EXISTING
// EvalSymlinks arm, not through the new one. The behaviour is pinned
// beside its older sibling so a rewrite of either cannot quietly
// merge them: a vanished root is an unresolved path, an empty root is
// a resolved path with nothing under it.
func TestAlbumRescanAllZeroMatchRootGuardIsUnchanged(t *testing.T) {
	e := newEnv(t)

	root := t.TempDir()
	source := filepath.Join(root, "family")
	if err := os.MkdirAll(source, 0o755); err != nil {
		t.Fatalf("create the source directory: %v", err)
	}
	photo := filepath.Join(source, "only.jpg")
	writeSourceFile(t, photo, jpegBytes(t), time.Date(2026, 11, 4, 9, 0, 0, 0, time.UTC))

	album := e.createDirectoryAlbum(t, "Family archive", source)
	e.waitCreationScan(t, album)

	if err := os.RemoveAll(source); err != nil {
		t.Fatalf("remove the source root: %v", err)
	}
	if state := e.waitRescanFinished(t, e.rescan(t, album)); state != "failed" {
		t.Fatalf("the vanished-root rescan closed %s, want failed", state)
	}
	row, ok := e.rescanAssetByPath(t, e.ownerID, photo)
	if !ok || row.deletedAt.Valid {
		t.Errorf("the member after the vanished-root run = (present %v, deleted %v), want it live",
			ok, row.deletedAt.Valid)
	}
	if got := countEvents(e.bus, "asset.trashed"); got != 0 {
		t.Errorf("asset.trashed events = %d, want 0", got)
	}
}
