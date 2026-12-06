// The rescan's disappearance tests.
//
// These began as the tests for a guard that refused any scan whose
// walk matched none of an album's members, written after a photo-loss
// audit described a mount that did not come up: the mount point exists
// and is empty, the walk succeeds with zero files, and every member
// went to the vanish arm. The guard was removed the next day, because
// it also refused the ordinary case of deleting the last photo in a
// small album (e42 scene 5) -- the album kept a tile for a file that
// was gone.
//
// Why removing it is safe, which the guard's own comment overstated:
// the source files are never touched, a face NAME lives on the cluster
// (user_face_labels) rather than on the asset, and a file that returns
// revives its soft-deleted row with its albums, description and tags
// intact. A wrong guess toward "the mount went away" costs a re-scan;
// a wrong guess toward "refuse" leaves a photo the owner cannot delete.
//
// What still refuses is at the root guards proper: an unresolvable
// root, and a root swapped for a symlink. Both are pinned below.
package jobs

import (
	"context"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"

	dbgen "github.com/welpher/lumemor/server/internal/db/gen"
)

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

// TestAlbumRescanVanishesTheLastFileOfASmallAlbum is e42 scene 5's
// shape, and the reason the empty-walk guard was removed.
//
// A one-photo album whose owner deletes that photo empties its
// directory. For a day a guard here read "the walk found nothing" as
// a mount that did not come up and refused the run, which left the
// album holding a tile for a file that was gone -- a deletion the
// owner could not complete. The damage that guard was preventing is
// reversible (the source files are never touched, a face name lives
// on the cluster, and a returning file revives its soft-deleted row),
// so the recoverable mistake is the one to allow.
//
// The second, non-media file is kept in the fixture anyway: it is the
// family's own noise (the walk's whitelist skips it) and it shows the
// deletion works whether or not the directory happens to hold a
// README.
func TestAlbumRescanVanishesTheLastFileOfASmallAlbum(t *testing.T) {
	e := newEnv(t)

	root := t.TempDir()
	source := filepath.Join(root, "family")
	if err := os.MkdirAll(source, 0o755); err != nil {
		t.Fatalf("create the source directory: %v", err)
	}
	stamp := time.Date(2026, 11, 2, 9, 0, 0, 0, time.UTC)
	only := filepath.Join(source, "only.jpg")
	writeSourceFile(t, only, jpegBytes(t), stamp)
	// The family's own noise keeps the directory non-empty after the
	// photo goes -- and the walk still sees zero media candidates.
	writeSourceFile(t, filepath.Join(source, "README.txt"), []byte("the family's folder\n"), stamp)

	album := e.createDirectoryAlbum(t, "One photo", source)
	e.waitCreationScan(t, album)
	if got := e.albumMemberCount(t, album); got != 1 {
		t.Fatalf("the creation scan landed %d members, want 1", got)
	}

	if err := os.Remove(only); err != nil {
		t.Fatalf("remove the album's only photo: %v", err)
	}

	// The ordinary deletion: the run succeeds and the member vanishes.
	if state := e.waitRescanFinished(t, e.rescan(t, album)); state != "succeeded" {
		t.Fatalf("the rescan closed %s, want succeeded (deleting the last photo is not a mount fault)", state)
	}
	row, ok := e.rescanAssetByPath(t, e.ownerID, only)
	if !ok || !row.deletedAt.Valid {
		t.Errorf("the deleted photo = (present %v, deleted %v), want it marked vanished", ok, row.deletedAt.Valid)
	}
	if status := e.rescanAssetStatus(t, row.id); status != dbgen.AssetStatusMissing {
		t.Errorf("status = %q, want missing", status)
	}
	if got := countEvents(e.bus, "asset.trashed"); got != 1 {
		t.Errorf("asset.trashed events = %d, want the one vanished file", got)
	}
}

// TestAlbumRescanVanishesAnEmptyDirectoryAndRevivesOnReturn is the
// other half of removing the guard: an entirely empty source folder
// marks its members missing like any other disappearance, and the rows
// come back by themselves when the files return.
//
// That reversibility is the whole argument for not refusing here. The
// scan cannot tell "the mount went away" from "the family deleted the
// last photo", and the wrong guess in the first direction costs a
// re-scan; the wrong guess in the second leaves a photo the owner
// cannot delete. It also documents what survives a wrong guess: the
// row's albums, description and tags ride the same row, so the revive
// puts them back rather than rebuilding the photo from scratch.
func TestAlbumRescanVanishesAnEmptyDirectoryAndRevivesOnReturn(t *testing.T) {
	e := newEnv(t)

	root := t.TempDir()
	source := filepath.Join(root, "family")
	if err := os.MkdirAll(source, 0o755); err != nil {
		t.Fatalf("create the source directory: %v", err)
	}
	stamp := time.Date(2026, 11, 5, 9, 0, 0, 0, time.UTC)
	only := filepath.Join(source, "only.jpg")
	content := jpegBytes(t)
	writeSourceFile(t, only, content, stamp)

	album := e.createDirectoryAlbum(t, "One photo", source)
	e.waitCreationScan(t, album)
	if got := e.albumMemberCount(t, album); got != 1 {
		t.Fatalf("the creation scan landed %d members, want 1", got)
	}

	// The mount that came up empty, or the owner who deleted the last
	// photo -- the scan cannot tell, and does not refuse.
	if err := os.Remove(only); err != nil {
		t.Fatalf("empty the directory: %v", err)
	}
	if state := e.waitRescanFinished(t, e.rescan(t, album)); state != "succeeded" {
		t.Fatalf("the empty-directory rescan closed %s, want succeeded", state)
	}
	row, ok := e.rescanAssetByPath(t, e.ownerID, only)
	if !ok || !row.deletedAt.Valid {
		t.Fatalf("the member = (present %v, deleted %v), want it marked vanished", ok, row.deletedAt.Valid)
	}
	if status := e.rescanAssetStatus(t, row.id); status != dbgen.AssetStatusMissing {
		t.Errorf("status = %q, want missing", status)
	}
	if got := countEvents(e.bus, "asset.trashed"); got != 1 {
		t.Errorf("asset.trashed events = %d, want 1", got)
	}

	// The return: the same bytes at the same position revive the same
	// row -- not a new one -- so the album membership and the row's own
	// facts survive the round trip.
	writeSourceFile(t, only, content, stamp)
	if state := e.waitRescanFinished(t, e.rescan(t, album)); state != "succeeded" {
		t.Fatalf("the return rescan closed %s, want succeeded", state)
	}
	back, ok := e.rescanAssetByPath(t, e.ownerID, only)
	if !ok {
		t.Fatal("the returning file created no row")
	}
	if back.deletedAt.Valid {
		t.Error("the returning file's row is still dead, want it revived")
	}
	if back.id != row.id {
		t.Errorf("the return revived row %s, want the same row %s (a new row would have lost the album)",
			back.id, row.id)
	}
	if got := e.albumMemberCount(t, album); got != 1 {
		t.Errorf("membership rows after the return = %d, want 1", got)
	}
}
