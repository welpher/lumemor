package storage

import (
	"errors"
	"os"
	"path/filepath"
	"testing"
)

// writeStorageFixture writes one file and returns its path, failing
// the test on any error.
func writeStorageFixture(t *testing.T, dir, name, content string) string {
	t.Helper()
	if err := os.MkdirAll(dir, 0o755); err != nil {
		t.Fatalf("create %s: %v", dir, err)
	}
	path := filepath.Join(dir, name)
	if err := os.WriteFile(path, []byte(content), 0o644); err != nil {
		t.Fatalf("write fixture %s: %v", path, err)
	}
	return path
}

// requireGone fails the test when path still exists.
func requireGone(t *testing.T, path string) {
	t.Helper()
	if _, err := os.Lstat(path); err == nil {
		t.Fatalf("%s still exists, want it gone", path)
	}
}

// TestRemoveExternalSourceFile pins the source-deletion primitive's
// containment: a file strictly under the album root goes, a file
// already gone is success (the racing delete's own case), and a path
// that escapes the root -- through ".." or through a shared name
// prefix -- is refused without touching anything. The root argument
// is the album row's, never the asset row's; the primitive's job is
// to prove the source really sits under it.
func TestRemoveExternalSourceFile(t *testing.T) {
	root := t.TempDir()
	source := writeStorageFixture(t, filepath.Join(root, "2026"), "IMG_0001.jpg", "bytes")

	if err := RemoveExternalSourceFile(root, source); err != nil {
		t.Fatalf("RemoveExternalSourceFile: %v", err)
	}
	requireGone(t, source)

	// Already gone: the racing expiry's second attempt, not an error.
	if err := RemoveExternalSourceFile(root, source); err != nil {
		t.Fatalf("removing an absent source = %v, want the idempotent success", err)
	}

	// Escapes: ".." collapse, a sibling root with a matching name
	// prefix, the root itself, and a relative path. None may delete.
	outside := writeStorageFixture(t, t.TempDir(), "IMG_0002.jpg", "outside bytes")
	sibling := filepath.Join(root+"-extra", "IMG_0003.jpg")
	writeStorageFixture(t, filepath.Join(root+"-extra"), "IMG_0003.jpg", "sibling bytes")
	for _, candidate := range []string{
		filepath.Join(root, "..", filepath.Base(outside)),
		sibling,
		root,
		"relative/IMG_0004.jpg",
	} {
		if err := RemoveExternalSourceFile(root, candidate); err == nil {
			t.Errorf("RemoveExternalSourceFile(%q, %q) = nil, want the containment refusal", root, candidate)
		}
	}
	if _, err := os.Stat(outside); err != nil {
		t.Errorf("the file outside the root after the refused call: %v, want it untouched", err)
	}
	if _, err := os.Stat(sibling); err != nil {
		t.Errorf("the sibling-prefix file after the refused call: %v, want it untouched", err)
	}

	// An empty root is refused outright: it would otherwise mean the
	// filesystem's own root.
	if err := RemoveExternalSourceFile("", source); err == nil {
		t.Error("an empty album root = nil error, want the refusal")
	}
}

// TestRemoveExternalSourceFileAmong pins the multi-root resolution:
// the first root that CONTAINS the source is the one used (the caller
// passes them most-specific-first), a source under none of them is
// refused with ErrSourceOutsideRoot so the caller can tell the
// containment answer from an operating-system refusal, and an empty
// root set removes nothing -- the two ordinary states (a missing
// orphan mark, and a position whose album was already removed) both
// arrive that way.
func TestRemoveExternalSourceFileAmong(t *testing.T) {
	outer := t.TempDir()
	inner := filepath.Join(outer, "inner")
	inInner := writeStorageFixture(t, inner, "IMG_0001.jpg", "bytes")

	// Most-specific first, as the query orders them: the tighter root
	// is the one used, and either would have contained the file.
	if err := RemoveExternalSourceFileAmong([]string{inner, outer}, inInner); err != nil {
		t.Fatalf("RemoveExternalSourceFileAmong: %v", err)
	}
	requireGone(t, inInner)

	// No root contains it: a distinct sentinel, not an OS error.
	elsewhere := writeStorageFixture(t, t.TempDir(), "IMG_0002.jpg", "bytes")
	err := RemoveExternalSourceFileAmong([]string{inner, outer}, elsewhere)
	if !errors.Is(err, ErrSourceOutsideRoot) {
		t.Fatalf("the outside-root error = %v, want ErrSourceOutsideRoot", err)
	}
	if _, statErr := os.Stat(elsewhere); statErr != nil {
		t.Errorf("the source under no root: %v, want it untouched", statErr)
	}

	// The empty set: nothing to remove, and no complaint.
	if err := RemoveExternalSourceFileAmong(nil, elsewhere); err != nil {
		t.Errorf("an empty root set = %v, want the silent no-op", err)
	}
	if err := RemoveExternalSourceFileAmong([]string{}, elsewhere); err != nil {
		t.Errorf("an empty root slice = %v, want the silent no-op", err)
	}
	if _, statErr := os.Stat(elsewhere); statErr != nil {
		t.Errorf("the source after the empty-set calls: %v, want it untouched", statErr)
	}
}

// TestRemoveExternalSourceFilePermission pins the refusal the design
// asks for explicitly (无权 → 删除明确失败): a source the process may
// not unlink answers an error, the file survives, and the caller can
// leave its record standing. The repository's read-only bind mounts
// are the deployment shape of this arm; the test builds a directory
// the unlink needs write permission on.
func TestRemoveExternalSourceFilePermission(t *testing.T) {
	if os.Geteuid() == 0 {
		t.Skip("the permission arm is untestable as root: the kernel lets root unlink anything")
	}
	root := t.TempDir()
	locked := filepath.Join(root, "locked")
	source := writeStorageFixture(t, locked, "IMG_0001.jpg", "bytes")
	if err := os.Chmod(locked, 0o500); err != nil {
		t.Fatalf("chmod the source directory: %v", err)
	}
	t.Cleanup(func() { _ = os.Chmod(locked, 0o700) })

	if err := RemoveExternalSourceFile(root, source); err == nil {
		t.Fatal("RemoveExternalSourceFile error = nil, want the operating system's refusal")
	}
	if data, err := os.ReadFile(source); err != nil || string(data) != "bytes" {
		t.Errorf("the refused source = (%q, %v), want it untouched", data, err)
	}
}

// TestResolveAssetPath pins the kind-aware resolver's two eras: a
// blob row's relative path resolves inside the originals tree (and
// a path escaping it refuses), an external row's absolute path
// resolves to its cleaned self, and an external path that is not
// absolute or that points inside the managed tree refuses -- the
// invariants the rescan's ingest guarantees and the resolver keeps
// defended.
func TestResolveAssetPath(t *testing.T) {
	dataDir := t.TempDir()

	if got, err := ResolveAssetPath(dataDir, "originals/owner/a.jpg", StorageKindBlob); err != nil {
		t.Errorf("blob resolution of a stored path: %v", err)
	} else if want := filepath.Join(dataDir, "originals", "owner", "a.jpg"); got != want {
		t.Errorf("blob path = %q, want %q", got, want)
	}
	if _, err := ResolveAssetPath(dataDir, "storage/thumbs/x", StorageKindBlob); err == nil {
		t.Error("blob resolution of a path escaping the originals tree = nil error, want the refusal")
	}

	external := filepath.Join(t.TempDir(), "family", "IMG_0001.jpg")
	if got, err := ResolveAssetPath(dataDir, external+"/.", StorageKindExternal); err != nil {
		t.Errorf("external resolution: %v", err)
	} else if got != external {
		t.Errorf("external path = %q, want the cleaned %q", got, external)
	}
	if _, err := ResolveAssetPath(dataDir, "family/IMG_0001.jpg", StorageKindExternal); err == nil {
		t.Error("external resolution of a relative path = nil error, want the refusal")
	}
	if _, err := ResolveAssetPath(dataDir, filepath.Join(dataDir, "trash", "x.jpg"), StorageKindExternal); err == nil {
		t.Error("external resolution of a path inside the managed tree = nil error, want the refusal")
	}
}

// TestRemoveExternalAssetFiles pins the derived-files cleanup: the
// derived trees always go, a HISTORICAL trash copy goes with its
// directory, no trash path (the ordinary row, whose source already
// left through the removal primitive) removes no original, and a
// trash path outside the trash area refuses rather than following a
// corrupted row's path.
func TestRemoveExternalAssetFiles(t *testing.T) {
	dataDir := t.TempDir()
	if err := EnsureLayout(dataDir, t.TempDir()); err != nil {
		t.Fatalf("EnsureLayout: %v", err)
	}
	assetID := "0192f8a1-0b1c-2d3e-4f5a-6b7c8d9e0f13"
	thumbs := filepath.Join(dataDir, "storage", "thumbs", assetID)
	encoded := filepath.Join(dataDir, "storage", "encoded", assetID)
	for _, dir := range []string{thumbs, encoded} {
		writeStorageFixture(t, dir, "tile.avif", "x")
	}

	// A historical trash copy: written where the retired move put it,
	// removed with its directory.
	historical := writeStorageFixture(t, filepath.Join(dataDir, "trash", assetID), "IMG_0004.jpg", "bytes")
	if err := RemoveExternalAssetFiles(dataDir, historical, assetID); err != nil {
		t.Errorf("RemoveExternalAssetFiles of the historical copy: %v", err)
	}
	requireGone(t, historical)
	requireGone(t, filepath.Join(dataDir, "trash", assetID))
	requireGone(t, thumbs)
	requireGone(t, encoded)

	// The ordinary row: no trash path, the derived trees alone. A
	// source file that reappeared at the row's old path must survive
	// the cleanup -- the next scan ingests it as a NEW row.
	returned := writeStorageFixture(t, t.TempDir(), "IMG_0004.jpg", "bytes")
	if err := RemoveExternalAssetFiles(dataDir, "", assetID); err != nil {
		t.Errorf("RemoveExternalAssetFiles of the ordinary row: %v", err)
	}
	if _, err := os.Stat(returned); err != nil {
		t.Errorf("the source file after the cleanup: %v, want it untouched", err)
	}

	// A trash path outside the trash area: the refusal, never a
	// removal of some other file.
	foreign := writeStorageFixture(t, t.TempDir(), "IMG_0005.jpg", "bytes")
	if err := RemoveExternalAssetFiles(dataDir, foreign, assetID); err == nil {
		t.Error("RemoveExternalAssetFiles of a path outside the trash area = nil error, want the refusal")
	}
	if _, err := os.Stat(foreign); err != nil {
		t.Errorf("the foreign file after the refused removal: %v, want it untouched", err)
	}

	// An empty asset id would remove the whole trees: refused.
	if err := RemoveExternalAssetFiles(dataDir, "", ""); err == nil {
		t.Error("an empty asset id = nil error, want the refusal")
	}
}
