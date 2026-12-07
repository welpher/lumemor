package storage

import (
	"encoding/binary"
	"errors"
	"os"
	"path/filepath"
	"testing"
	"time"

	"github.com/google/uuid"
)

// requireLayout points the package's data-root helpers at a fresh tree
// and creates the originals directory under it.
func requireLayout(t *testing.T) string {
	t.Helper()
	dataDir := t.TempDir()
	if err := EnsureLayout(dataDir, t.TempDir()); err != nil {
		t.Fatalf("prepare the storage layout: %v", err)
	}
	return dataDir
}

// writeOriginalFile writes data at originals/<owner>/<name> and returns
// the stored relative path.
func writeOriginalFile(t *testing.T, dataDir string, owner uuid.UUID, name string, data []byte) string {
	t.Helper()
	rel := "originals/" + owner.String() + "/" + name
	abs := filepath.Join(dataDir, filepath.FromSlash(rel))
	if err := os.MkdirAll(filepath.Dir(abs), 0o755); err != nil {
		t.Fatalf("create the directory of %s: %v", rel, err)
	}
	if err := os.WriteFile(abs, data, 0o644); err != nil {
		t.Fatalf("write %s: %v", rel, err)
	}
	return rel
}

// TestListOriginals pins the walk's shape: every regular file in
// portable relative form, sorted by the walk's own lexical order, with
// a nested directory flattened into the same list and a symlink left
// out (an adopted asset must own bytes, not a pointer).
func TestListOriginals(t *testing.T) {
	dataDir := requireLayout(t)
	owner := uuid.Must(uuid.NewV7())
	for _, name := range []string{"a.jpg", "2023/07/b.jpg", "z/c.png"} {
		writeOriginalFile(t, dataDir, owner, name, jpegFixture(t))
	}
	// A symlink to a real file: it must not appear as its own entry.
	link := filepath.Join(dataDir, "originals", owner.String(), "link.jpg")
	if err := os.Symlink(filepath.Join(dataDir, "originals", owner.String(), "a.jpg"), link); err != nil {
		t.Skipf("symlinks are unavailable on this filesystem: %v", err)
	}

	paths, err := ListOriginals(dataDir)
	if err != nil {
		t.Fatalf("list originals: %v", err)
	}
	want := []string{
		"originals/" + owner.String() + "/2023/07/b.jpg",
		"originals/" + owner.String() + "/a.jpg",
		"originals/" + owner.String() + "/z/c.png",
	}
	if len(paths) != len(want) {
		t.Fatalf("paths = %v, want the three regular files %v", paths, want)
	}
	for i, path := range want {
		if paths[i] != path {
			t.Errorf("paths[%d] = %q, want %q (the walk's lexical order)", i, paths[i], path)
		}
	}

	// A missing tree is an error, not an empty listing: the caller must
	// not report a repair it never looked at.
	if _, err := ListOriginals(filepath.Join(t.TempDir(), "absent")); err == nil {
		t.Error("a missing originals tree = nil error, want the layout's failure")
	}
	if _, err := ListOriginals(""); err == nil {
		t.Error("an empty data root = nil error, want a refusal")
	}
}

// TestParseOriginalOwner pins the owner segment: the UUID between
// originals/ and the rest, and the honest refusal for anything that is
// not that shape.
func TestParseOriginalOwner(t *testing.T) {
	owner := uuid.Must(uuid.NewV7())
	parsed, err := ParseOriginalOwner("originals/" + owner.String() + "/2023/07/a.jpg")
	if err != nil {
		t.Fatalf("parse a well-formed path: %v", err)
	}
	if parsed != owner {
		t.Errorf("owner = %s, want %s", parsed, owner)
	}

	for name, rel := range map[string]string{
		"no owner segment": "originals/a.jpg",
		"not originals":    "thumbs/" + owner.String() + "/a.jpg",
		"owner not a uuid": "originals/owner/a.jpg",
		"only the root":    "originals",
		"empty":            "",
	} {
		t.Run(name, func(t *testing.T) {
			if _, err := ParseOriginalOwner(rel); !errors.Is(err, ErrNotOriginalPath) {
				t.Errorf("ParseOriginalOwner(%q) err = %v, want ErrNotOriginalPath", rel, err)
			}
		})
	}
}

// TestInspectOriginal pins the identity read: the digest, size, format
// and EXIF header of a real JPEG, and the two skip verdicts -- a
// non-media extension and a whitelisted extension whose bytes are
// something else (the upload receiver's own rejection).
func TestInspectOriginal(t *testing.T) {
	dataDir := requireLayout(t)
	owner := uuid.Must(uuid.NewV7())

	payload := jpegFixture(t)
	rel := writeOriginalFile(t, dataDir, owner, "2023/07/a.jpg", payload)
	stamp := time.Date(2022, 5, 6, 7, 8, 9, 0, time.UTC)
	if err := os.Chtimes(filepath.Join(dataDir, filepath.FromSlash(rel)), stamp, stamp); err != nil {
		t.Fatalf("stamp the file: %v", err)
	}

	original, err := InspectOriginal(dataDir, rel)
	if err != nil {
		t.Fatalf("inspect %s: %v", rel, err)
	}
	if original.OwnerID != owner {
		t.Errorf("owner = %s, want %s", original.OwnerID, owner)
	}
	if original.RelPath != rel || original.Filename != "a.jpg" {
		t.Errorf("path/name = %q/%q, want %q/a.jpg", original.RelPath, original.Filename, rel)
	}
	if original.Size != int64(len(payload)) {
		t.Errorf("size = %d, want %d", original.Size, len(payload))
	}
	if original.MIMEType != "image/jpeg" || original.Video {
		t.Errorf("mime/video = %q/%v, want image/jpeg/false", original.MIMEType, original.Video)
	}
	if original.Ext != "jpg" {
		t.Errorf("ext = %q, want jpg", original.Ext)
	}
	if !original.ModTime.Equal(stamp) {
		t.Errorf("mtime = %v, want the stamped %v", original.ModTime, stamp)
	}
	if original.Checksum == "" {
		t.Error("checksum is empty, want the file's digest")
	}
	// A plain JPEG carries no APP1 segment: the header answers empty
	// and the caller's mtime fallback governs.
	if original.Header.DateTimeOriginal != "" {
		t.Errorf("header DateTimeOriginal = %q, want none for a plain JPEG", original.Header.DateTimeOriginal)
	}

	// The video family: a minimal MP4 head is a whitelisted video.
	videoRel := writeOriginalFile(t, dataDir, owner, "clip.mp4", readFixture(t, "minimal.mp4"))
	video, err := InspectOriginal(dataDir, videoRel)
	if err != nil {
		t.Fatalf("inspect the video: %v", err)
	}
	if !video.Video || video.MIMEType != "video/mp4" {
		t.Errorf("video family = %v/%q, want true/video/mp4", video.Video, video.MIMEType)
	}

	// Skip verdicts.
	textRel := writeOriginalFile(t, dataDir, owner, "notes.txt", []byte("hello"))
	if _, err := InspectOriginal(dataDir, textRel); !errors.Is(err, ErrNotMedia) {
		t.Errorf("inspect a .txt = %v, want ErrNotMedia", err)
	}
	// A .jpg whose bytes are a PNG: the magic gate's rejection, the
	// same one Seal answers.
	mislabelled := writeOriginalFile(t, dataDir, owner, "fake.jpg", pngFixture(t))
	if _, err := InspectOriginal(dataDir, mislabelled); err == nil ||
		errors.Is(err, ErrNotMedia) || errors.Is(err, ErrNotOriginalPath) {
		t.Errorf("inspect a PNG named .jpg = %v, want a content rejection (not a skip verdict)", err)
	}
}

// TestInspectOriginalReadsExifHeader pins the EXIF side of the read:
// the narrow header parse runs over the same file the identity read
// used, so the adoption's time resolution needs no second open.
func TestInspectOriginalReadsExifHeader(t *testing.T) {
	dataDir := requireLayout(t)
	owner := uuid.Must(uuid.NewV7())
	tiff := buildExifTIFF(binary.LittleEndian,
		[]exifEntry{{tag: tagMake, value: "Lumemor"}},
		[]exifEntry{
			{tag: tagDateTimeOriginal, value: "2023:07:14 10:15:30"},
			{tag: tagOffsetTime, value: "+05:30"},
		})
	rel := writeOriginalFile(t, dataDir, owner, "IMG_EXIF.jpg", buildExifJPEG(t, tiff))

	original, err := InspectOriginal(dataDir, rel)
	if err != nil {
		t.Fatalf("inspect %s: %v", rel, err)
	}
	if original.Header.DateTimeOriginal != "2023:07:14 10:15:30" {
		t.Errorf("header DateTimeOriginal = %q, want the fixture's", original.Header.DateTimeOriginal)
	}
	instant, ok := original.Header.CaptureInstant()
	if !ok {
		t.Fatal("CaptureInstant reported no instant, want the +05:30 resolution")
	}
	if want := time.Date(2023, 7, 14, 4, 45, 30, 0, time.UTC); !instant.UTC().Equal(want) {
		t.Errorf("capture instant = %v, want %v", instant.UTC(), want)
	}
}

// TestCaptureInstantZoneChain pins the shared resolution the upload's
// path render and the adoption both call: the composite OffsetTime
// first, the per-tag OffsetTimeOriginal when that is absent, and a
// refusal for a wall clock carrying neither (the callers' fallbacks
// differ, so the primitive never guesses).
func TestCaptureInstantZoneChain(t *testing.T) {
	withOffset := MediaHeader{DateTimeOriginal: "2023:07:14 10:15:30", OffsetTime: "+05:30", OffsetTimeOriginal: "+09:00"}
	if instant, ok := withOffset.CaptureInstant(); !ok ||
		!instant.UTC().Equal(time.Date(2023, 7, 14, 4, 45, 30, 0, time.UTC)) {
		t.Errorf("OffsetTime resolution = %v/%v, want the composite offset's instant", instant.UTC(), ok)
	}

	perTag := MediaHeader{DateTimeOriginal: "2023:07:14 10:15:30", OffsetTimeOriginal: "-08:00"}
	if instant, ok := perTag.CaptureInstant(); !ok ||
		!instant.UTC().Equal(time.Date(2023, 7, 14, 18, 15, 30, 0, time.UTC)) {
		t.Errorf("OffsetTimeOriginal resolution = %v/%v, want the per-tag offset's instant", instant.UTC(), ok)
	}

	bare := MediaHeader{DateTimeOriginal: "2023:07:14 10:15:30"}
	if _, ok := bare.CaptureInstant(); ok {
		t.Error("a bare wall clock resolved an instant, want a refusal (the caller's fallback governs)")
	}
}

// TestListOriginalsSkipsTheStagingPrefix pins the capture-time
// rewrite's temp name out of every originals listing: adoption and the
// verifier must never read a crashed rewrite's residue as a photo.
func TestListOriginalsSkipsTheStagingPrefix(t *testing.T) {
	dataDir := t.TempDir()
	dir := filepath.Join(dataDir, "originals", testOwnerID, "2026", "01")
	if err := os.MkdirAll(dir, 0o755); err != nil {
		t.Fatalf("create the originals tree: %v", err)
	}
	real := filepath.Join(dir, "photo.jpg")
	temp := filepath.Join(dir, TempOriginalPrefix+"123456"+".jpg")
	for _, path := range []string{real, temp} {
		if err := os.WriteFile(path, []byte("x"), 0o644); err != nil {
			t.Fatalf("write %s: %v", path, err)
		}
	}
	listed, err := ListOriginals(dataDir)
	if err != nil {
		t.Fatalf("ListOriginals: %v", err)
	}
	if len(listed) != 1 || listed[0] != "originals/"+testOwnerID+"/2026/01/photo.jpg" {
		t.Errorf("ListOriginals() = %v, want only the real original", listed)
	}
	if IsMediaOriginal(temp) {
		t.Error("IsMediaOriginal(staging name) = true, want false")
	}
}
