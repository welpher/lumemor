// A3's own file: the delete a scan must not undo.
//
// The background is the block's most dangerous regression. Before the
// explicit state, the rescan's position-collision arm skipped a dead
// row only when it carried a valid trash_path -- "the bytes are in the
// server's area, so the walked file cannot be this row". That test was
// a proxy for "the user deleted it", and it held only because every
// user delete moved the file. The moment a delete stops moving files,
// a user-deleted row has NO trash_path, and the same skip condition
// reads it as the rescan's own orphan mark: the walk finds the file
// where it always was, revives the row, and the delete silently undoes
// itself on the next scan.
//
// The fix is the explicit status. This file pins both halves: the
// user-trashed row survives a scan (and its re-scan), while a genuinely
// MISSING row still revives when its file returns -- the behaviour the
// old skip condition was protecting.
package jobs

import (
	"context"
	"os"
	"path/filepath"
	"testing"
	"time"

	dbgen "github.com/welpher/lumemor/server/internal/db/gen"
)

// TestAlbumRescanDoesNotReviveUserTrashedFile is A3.
//
// The pre-fix failure, for the review: with the discriminator gated on
// trash_path alone, the second scan below would log "revive"-shaped
// behaviour -- the row's deleted_at clears, its status goes back to
// live, and the album wall shows a tile the owner deleted. That is the
// exact state this test's first assertion would catch: the row is
// asserted dead AFTER the scan, and the file is asserted untouched.
func TestAlbumRescanDoesNotReviveUserTrashedFile(t *testing.T) {
	e := newEnv(t)

	root := t.TempDir()
	source := filepath.Join(root, "family")
	if err := os.MkdirAll(source, 0o755); err != nil {
		t.Fatalf("create the source directory: %v", err)
	}
	stamp := time.Date(2026, 9, 2, 8, 0, 0, 0, time.UTC)
	photo := filepath.Join(source, "IMG_DELETED.jpg")
	writeSourceFile(t, photo, jpegBytes(t), stamp)
	// The anchor: a live member the scans below never touch. The gate
	// refuses a run that matches NONE of an album's live members (the
	// mount that did not come up), so the vanish staged here is the
	// partial disappearance the arm serves -- one member leaves while
	// the album plainly still has others.
	writeSourceFile(t, filepath.Join(source, "IMG_ANCHOR.jpg"),
		append(jpegBytes(t), []byte("anchor")...), stamp)

	album := e.createDirectoryAlbum(t, "Family archive", source)
	e.waitCreationScan(t, album)
	row, ok := e.rescanAssetByPath(t, e.ownerID, photo)
	if !ok {
		t.Fatal("the first scan created no row")
	}
	if row.deletedAt.Valid {
		t.Fatal("the first scan's row is dead, want a live position row")
	}

	// The USER deletes it: the record-only semantics -- the state and
	// the mark move, the file stays exactly where it is. Written
	// directly here so the test isolates the scan's reaction, not the
	// delete surface's (covered in the api package).
	if _, err := e.pool.Exec(context.Background(), `
		UPDATE assets
		SET deleted_at = now(), status = 'trashed', original_path = file_path, updated_at = now()
		WHERE id = $1`, pgUUID(row.id)); err != nil {
		t.Fatalf("trash the position row: %v", err)
	}
	if _, err := os.Stat(photo); err != nil {
		t.Fatalf("the source file left its folder on the delete: %v", err)
	}

	// The scan runs over the SAME folder, and the file is still there
	// at its position: the collision arm resolves against this row.
	// The delete must survive -- the row stays trashed, its state
	// unchanged, and no asset.added event announces a revival.
	if state := e.waitRescanFinished(t, e.rescan(t, album)); state != "succeeded" {
		t.Fatalf("the post-delete scan closed %s, want succeeded", state)
	}
	afterDelete, ok := e.rescanAssetByPath(t, e.ownerID, photo)
	if !ok {
		t.Fatal("the position row vanished from the scan's own read")
	}
	if !afterDelete.deletedAt.Valid {
		t.Error("the post-delete scan revived the user's delete, want the row still dead")
	}
	var status dbgen.AssetStatus
	if err := e.pool.QueryRow(context.Background(),
		"SELECT status FROM assets WHERE id = $1", pgUUID(row.id)).Scan(&status); err != nil {
		t.Fatalf("read the row's state: %v", err)
	}
	if status != dbgen.AssetStatusTrashed {
		t.Errorf("status after the scan = %q, want it still trashed", status)
	}
	if got := countEvents(e.bus, "asset.added"); got != 2 {
		t.Errorf("asset.added events = %d, want 2 (the creation scan's two ingests; the post-delete scan revives nothing)", got)
	}
	// And a SECOND scan is the idempotence the pin needs: no revival
	// accumulates over runs.
	if state := e.waitRescanFinished(t, e.rescan(t, album)); state != "succeeded" {
		t.Fatalf("the second post-delete scan closed %s, want succeeded", state)
	}
	if again, ok := e.rescanAssetByPath(t, e.ownerID, photo); !ok || !again.deletedAt.Valid {
		t.Error("the second post-delete scan revived the delete, want the row still dead")
	}

	// The contrast that proves the fix is a gate and not a blanket
	// freeze: a MISSING row -- the rescan's own orphan mark -- still
	// revives when its file returns. Take a second, LIVE fixture and
	// run the two-step the old behaviour depended on.
	missingPhoto := filepath.Join(source, "IMG_GONE.jpg")
	writeSourceFile(t, missingPhoto, append(jpegBytes(t), []byte("missing")...), stamp)
	if state := e.waitRescanFinished(t, e.rescan(t, album)); state != "succeeded" {
		t.Fatalf("the ingest scan closed %s, want succeeded", state)
	}
	missingRow, ok := e.rescanAssetByPath(t, e.ownerID, missingPhoto)
	if !ok {
		t.Fatal("the scan created no row for the second fixture")
	}
	// The file leaves: the vanish arm marks the row MISSING.
	if err := os.Remove(missingPhoto); err != nil {
		t.Fatalf("remove the second fixture: %v", err)
	}
	if state := e.waitRescanFinished(t, e.rescan(t, album)); state != "succeeded" {
		t.Fatalf("the vanish scan closed %s, want succeeded", state)
	}
	var missingStatus dbgen.AssetStatus
	if err := e.pool.QueryRow(context.Background(),
		"SELECT status FROM assets WHERE id = $1", pgUUID(missingRow.id)).Scan(&missingStatus); err != nil {
		t.Fatalf("read the vanished row's state: %v", err)
	}
	if missingStatus != dbgen.AssetStatusMissing {
		t.Fatalf("the vanished row's status = %q, want missing", missingStatus)
	}
	// The file returns: the same position revives the same row.
	writeSourceFile(t, missingPhoto, append(jpegBytes(t), []byte("revived")...), stamp.Add(6*time.Hour))
	if state := e.waitRescanFinished(t, e.rescan(t, album)); state != "succeeded" {
		t.Fatalf("the return scan closed %s, want succeeded", state)
	}
	revived, ok := e.rescanAssetByPath(t, e.ownerID, missingPhoto)
	if !ok {
		t.Fatal("the returning file has no row")
	}
	if revived.id != missingRow.id {
		t.Errorf("the returning file's row = %s, want the position's own row %s revived", revived.id, missingRow.id)
	}
	if revived.deletedAt.Valid {
		t.Error("the returning file's row is still dead, want it revived")
	}
}

// TestAlbumRescanDoesNotReviveChangedTrashedFile is A4: the same
// delete, but the file's bytes and mtime change while it is trashed
// (a camera re-used the name, a tool rewrote it). The scan sees a
// file the database does not hold as a live member -- the add arm
// runs -- and the position key resolves to the trashed row. The
// delete still stands: the changed bytes are not a reason to bring
// the row back, and the next scan (or the trash's own restore) is the
// only way the row leaves the trash.
func TestAlbumRescanDoesNotReviveChangedTrashedFile(t *testing.T) {
	e := newEnv(t)

	root := t.TempDir()
	source := filepath.Join(root, "family")
	if err := os.MkdirAll(source, 0o755); err != nil {
		t.Fatalf("create the source directory: %v", err)
	}
	stamp := time.Date(2026, 10, 6, 7, 0, 0, 0, time.UTC)
	photo := filepath.Join(source, "IMG_REWRITTEN.jpg")
	writeSourceFile(t, photo, jpegBytes(t), stamp)

	album := e.createDirectoryAlbum(t, "Family archive", source)
	e.waitCreationScan(t, album)
	row, ok := e.rescanAssetByPath(t, e.ownerID, photo)
	if !ok {
		t.Fatal("the first scan created no row")
	}
	if _, err := e.pool.Exec(context.Background(), `
		UPDATE assets
		SET deleted_at = now(), status = 'trashed', original_path = file_path, updated_at = now()
		WHERE id = $1`, pgUUID(row.id)); err != nil {
		t.Fatalf("trash the position row: %v", err)
	}

	// The file's bytes and mtime change in place: a fresh snapshot the
	// member list cannot match (the row is not a live member at all),
	// so the add arm's position collision is what answers.
	writeSourceFile(t, photo, append(jpegBytes(t), []byte("rewritten bytes")...), stamp.Add(72*time.Hour))

	if state := e.waitRescanFinished(t, e.rescan(t, album)); state != "succeeded" {
		t.Fatalf("the post-rewrite scan closed %s, want succeeded", state)
	}
	after, ok := e.rescanAssetByPath(t, e.ownerID, photo)
	if !ok {
		t.Fatal("the position row vanished from the scan's own read")
	}
	if after.id != row.id {
		t.Errorf("the rewritten file landed a new row %s, want the position key to resolve to %s", after.id, row.id)
	}
	if !after.deletedAt.Valid {
		t.Error("the rewritten file revived the user's delete, want the row still dead")
	}
	var status dbgen.AssetStatus
	if err := e.pool.QueryRow(context.Background(),
		"SELECT status FROM assets WHERE id = $1", pgUUID(row.id)).Scan(&status); err != nil {
		t.Fatalf("read the row's state: %v", err)
	}
	if status != dbgen.AssetStatusTrashed {
		t.Errorf("status after the rewrite scan = %q, want it still trashed", status)
	}
	if got := countEvents(e.bus, "asset.added"); got != 1 {
		t.Errorf("asset.added events = %d, want 1 (the creation scan's own; the rewrite scan revives nothing)", got)
	}
}
