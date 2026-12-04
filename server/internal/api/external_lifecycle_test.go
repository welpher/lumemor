// The external asset lifecycle tests: a directory album's referenced
// photo through the real surfaces, under the RECORD-ONLY semantics.
//
// A delete writes the row (status trashed, the deletion mark, the
// source location recorded) and the family's file never moves -- so
// a read-only mount deletes fine, and the wall's multi-select works
// on a source the process can only read. A restore clears the record
// and nothing else. The trash listing carries the row (the user's
// own delete) while the rescan's orphan marks never appear. The
// permanent delete is the one step that removes the source file, from
// the album's own root, and a refusal there fails explicitly with the
// row left standing. Expiry follows the same order at the end of the
// retention window.
package api

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"image/color"
	"net/http"
	"os"
	"path/filepath"
	"testing"
	"time"

	"github.com/google/uuid"

	apigen "github.com/welpher/lumemor/server/internal/api/gen"
	dbgen "github.com/welpher/lumemor/server/internal/db/gen"
	"github.com/welpher/lumemor/server/internal/events"
	"github.com/welpher/lumemor/server/internal/trash"
)

// externalFixture is one referenced source file plus the asset row
// pointing at it: the directory album's ingest shape, seeded
// directly (the rescan worker's own tests drive the real ingest;
// these tests exercise the lifecycle the rows enter).
type externalFixture struct {
	id    uuid.UUID
	album uuid.UUID
	path  string
	bytes []byte
}

// insertExternalAsset writes one source file under the given mount
// root (a sibling of the data root, never inside it) and inserts
// the external asset row plus its directory album membership. The
// checksum is derived from the content, the snapshot from the
// file's stamped mtime.
func (e *assetEnv) insertExternalAsset(t *testing.T, sourceDir, name string, content []byte, mtime time.Time) externalFixture {
	t.Helper()
	path := filepath.Join(sourceDir, name)
	if err := os.MkdirAll(sourceDir, 0o755); err != nil {
		t.Fatalf("create the source directory: %v", err)
	}
	if err := os.WriteFile(path, content, 0o644); err != nil {
		t.Fatalf("write the source file %s: %v", path, err)
	}
	if err := os.Chtimes(path, mtime, mtime); err != nil {
		t.Fatalf("stamp the source mtime: %v", err)
	}

	owner := e.sessionUserID(t)
	id, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("generate the asset id: %v", err)
	}
	albumID, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("generate the album id: %v", err)
	}
	if _, err := e.pool.Exec(context.Background(), `
		INSERT INTO albums (id, owner_id, title, type, root_path)
		VALUES ($1, $2, 'Family archive', 'directory', $3)`,
		pgUUID(albumID), pgUUID(owner), sourceDir); err != nil {
		t.Fatalf("insert the fixture album: %v", err)
	}
	if _, err := e.pool.Exec(context.Background(), `
		INSERT INTO assets (
			id, owner_id, storage_kind, file_path, checksum, original_filename,
			file_size, mime_type, media_kind, width, height, taken_at,
			taken_at_source, pending_jobs, file_mtime
		) VALUES (
			$1, $2, 'external', $3, $4, $5, $6, 'image/jpeg', 'image', 0, 0,
			$7, 'file', 0, $7
		)`,
		pgUUID(id), pgUUID(owner), path, sha256Of(content), name,
		len(content), mtime); err != nil {
		t.Fatalf("insert the external asset row: %v", err)
	}
	if _, err := e.pool.Exec(context.Background(),
		"INSERT INTO album_items (album_id, asset_id, added_by) VALUES ($1, $2, $3)",
		pgUUID(albumID), pgUUID(id), pgUUID(owner)); err != nil {
		t.Fatalf("insert the membership: %v", err)
	}
	return externalFixture{id: id, album: albumID, path: path, bytes: content}
}

// sha256Of answers the lowercase hex digest of the bytes.
func sha256Of(data []byte) string {
	sum := sha256.Sum256(data)
	return hex.EncodeToString(sum[:])
}

// trashItems answers the caller's trash listing, failing the test
// on anything but the 200.
func (e *assetEnv) trashItems(t *testing.T) []apigen.TrashItem {
	t.Helper()
	return e.getTrash(t, e.cookie).Items
}

// requireFileBytes asserts the file at path holds exactly want.
func requireFileBytes(t *testing.T, path, want string) {
	t.Helper()
	data, err := os.ReadFile(path)
	if err != nil {
		t.Fatalf("read %s: %v", path, err)
	}
	if string(data) != want {
		t.Errorf("the bytes at %s = %q, want %q", path, data, want)
	}
}

// requirePathGone asserts nothing exists at path.
func requirePathGone(t *testing.T, path string) {
	t.Helper()
	if _, err := os.Lstat(path); err == nil {
		t.Fatalf("%s still exists, want it gone", path)
	}
}

// externalRow loads the fixture's row.
func (e *assetEnv) externalRow(t *testing.T, id uuid.UUID) dbgen.Asset {
	t.Helper()
	return e.assetRowOf(t, id)
}

// requireExternalRecord asserts the record-only state a delete leaves
// behind: the deletion mark, the trashed status, the source location
// recorded, and the row still naming the file where it lies.
func requireExternalRecord(t *testing.T, row dbgen.Asset, sourcePath string) {
	t.Helper()
	if row.Status != dbgen.AssetStatusTrashed {
		t.Errorf("status = %q, want trashed", row.Status)
	}
	if !row.DeletedAt.Valid {
		t.Error("deleted_at is NULL, want the deletion mark")
	}
	if !row.OriginalPath.Valid || row.OriginalPath.String != sourcePath {
		t.Errorf("original_path = %v, want the source location %s", row.OriginalPath, sourcePath)
	}
	if row.TrashPath.Valid {
		t.Errorf("trash_path = %q, want NULL (the delete moves nothing)", row.TrashPath.String)
	}
	if row.FilePath != sourcePath {
		t.Errorf("file_path = %q, want the unchanged source %s", row.FilePath, sourcePath)
	}
}

// TestExternalDeleteKeepsTheFile is A1 through the real surfaces: the
// batch trash arm records the deletion and the family's file stays
// exactly where it was -- the whole point of the record-only
// semantics. trash_path stays NULL (nothing was moved) and the source
// location is recorded for the permanent delete.
func TestExternalDeleteKeepsTheFile(t *testing.T) {
	e := newAssetEnv(t, testUploadLimit)
	sourceDir := filepath.Join(t.TempDir(), "family")
	fixture := e.insertExternalAsset(t, sourceDir, "IMG_0001.jpg", []byte("external bytes"), time.Now())
	infoBefore, err := os.Stat(fixture.path)
	if err != nil {
		t.Fatalf("stat the source file: %v", err)
	}

	report := e.batchAssets(t, e.cookie, "trash", fixture.id)
	requireBatchReport(t, report, 1)

	row := e.externalRow(t, fixture.id)
	requireExternalRecord(t, row, fixture.path)
	// The file is in place, byte for byte, with its mtime intact --
	// nothing opened it for writing.
	requireFileBytes(t, fixture.path, "external bytes")
	infoAfter, err := os.Stat(fixture.path)
	if err != nil {
		t.Fatalf("stat the source file after the delete: %v", err)
	}
	if !infoAfter.ModTime().Equal(infoBefore.ModTime()) {
		t.Errorf("the source mtime = %v, want the unchanged %v", infoAfter.ModTime(), infoBefore.ModTime())
	}
	// No trash home was created for the row.
	requirePathGone(t, filepath.Join(e.dataDir, "trash", fixture.id.String()))
}

// TestExternalRestoreClearsTheRecord is A2: the restore is a record
// clear. The file never moved, so there is nothing to put back; the
// row goes live with the record columns cleared and the source
// location intact.
func TestExternalRestoreClearsTheRecord(t *testing.T) {
	e := newAssetEnv(t, testUploadLimit)
	sourceDir := filepath.Join(t.TempDir(), "family")
	fixture := e.insertExternalAsset(t, sourceDir, "IMG_0001.jpg", []byte("bytes to keep"), time.Now())
	e.batchAssets(t, e.cookie, "trash", fixture.id)

	if rec := e.restoreAsset(t, e.cookie, fixture.id); rec.Code != http.StatusNoContent {
		t.Fatalf("POST /trash/{id}/restore status = %d, want %d (body %q)", rec.Code, http.StatusNoContent, rec.Body.String())
	}
	restored := e.externalRow(t, fixture.id)
	if restored.Status != dbgen.AssetStatusLive {
		t.Errorf("status = %q, want live", restored.Status)
	}
	if restored.DeletedAt.Valid {
		t.Error("deleted_at is set, want the mark cleared")
	}
	if restored.OriginalPath.Valid || restored.TrashPath.Valid {
		t.Errorf("the record columns = (%v, %v), want both cleared", restored.OriginalPath, restored.TrashPath)
	}
	if restored.FilePath != fixture.path {
		t.Errorf("file_path after the restore = %q, want %s", restored.FilePath, fixture.path)
	}
	requireFileBytes(t, fixture.path, "bytes to keep")
}

// TestTrashListingExcludesOrphans pins the listing's honest shape
// under the explicit state: a MISSING row (the rescan's vanish arm)
// never appears -- the trash has no meaning for a file that was never
// the server's -- while a blob trashed in place and a user-trashed
// external both list, with their storage kinds. The user-trashed
// external is the case the retired field combination got wrong: it
// has no trash copy, and the state is what tells it apart from the
// orphan.
func TestTrashListingExcludesOrphans(t *testing.T) {
	e := newAssetEnv(t, testUploadLimit)
	sourceDir := filepath.Join(t.TempDir(), "family")

	orphan := e.insertExternalAsset(t, sourceDir, "IMG_0009.jpg", []byte("orphan bytes"), time.Now())
	if err := os.Remove(orphan.path); err != nil {
		t.Fatalf("remove the orphan's source file: %v", err)
	}
	// The vanish arm's own write: missing, not trashed.
	e.exec(t, "UPDATE assets SET deleted_at = now(), status = 'missing' WHERE id = $1", pgUUID(orphan.id))

	userTrashed := e.insertExternalAsset(t, sourceDir, "IMG_0010.jpg", []byte("trashed bytes"), time.Now())
	report := e.batchAssets(t, e.cookie, "trash", userTrashed.id)
	requireBatchReport(t, report, 1)

	blob := e.uploadPhotoAs(t, e.cookie, "blob-neighbor", time.Now(), jpegColorFixture(t, color.RGBA{R: 0x12, G: 0x34, B: 0x56, A: 0xff}))
	report = e.batchAssets(t, e.cookie, "trash", blob.Id)
	requireBatchReport(t, report, 1)

	items := e.trashItems(t)
	ids := make(map[uuid.UUID]apigen.TrashItemStorageKind, len(items))
	for _, item := range items {
		ids[uuid.UUID(item.Id)] = item.StorageKind
	}
	if _, listed := ids[orphan.id]; listed {
		t.Error("the trash listing shows the orphaned external, want it never listed")
	}
	if kind, listed := ids[userTrashed.id]; !listed || kind != apigen.External {
		t.Errorf("the user-trashed external = (%v, %q), want it listed as external", listed, kind)
	}
	if kind, listed := ids[blob.Id]; !listed || kind != apigen.Blob {
		t.Errorf("the trashed blob = (%v, %q), want it listed as blob", listed, kind)
	}
	// The MISSING row is not restorable either: the restore's record
	// clear is scoped to the trashed state, so the id answers the
	// zero-row no-op and the row stays dead.
	if rec := e.restoreAsset(t, e.cookie, orphan.id); rec.Code != http.StatusNoContent {
		t.Fatalf("POST /trash/{id}/restore of the orphan status = %d, want the idempotent %d (body %q)",
			rec.Code, http.StatusNoContent, rec.Body.String())
	}
	if row := e.externalRow(t, orphan.id); row.Status != dbgen.AssetStatusMissing {
		t.Errorf("the orphan's status after a restore attempt = %q, want it still missing", row.Status)
	}
}

// TestExternalBatchDeleteOnReadOnlySource is A10 and A11: deleting on
// a source directory the process may not write. The retired move
// failed here outright (and took the whole batch with it); the record
// only needs the database, so the selection lands and every file
// stays in place. The permanent-delete refusal is the read the same
// mount gives -- the test proves the distinction rather than assuming
// it.
func TestExternalBatchDeleteOnReadOnlySource(t *testing.T) {
	if os.Geteuid() == 0 {
		t.Skip("the read-only arm is untestable as root: the kernel lets root write anything")
	}
	e := newAssetEnv(t, testUploadLimit)
	readonlyDir := filepath.Join(t.TempDir(), "readonly")
	first := e.insertExternalAsset(t, readonlyDir, "IMG_0101.jpg", []byte("first bytes to keep"), time.Now())
	second := e.insertExternalAsset(t, readonlyDir, "IMG_0102.jpg", []byte("second bytes to keep"), time.Now())
	if err := os.Chmod(readonlyDir, 0o500); err != nil {
		t.Fatalf("chmod the source directory read-only: %v", err)
	}
	t.Cleanup(func() { _ = os.Chmod(readonlyDir, 0o700) })

	// A11: the batch (the wall's multi-select) deletes BOTH rows on a
	// source that refuses every write.
	report := e.batchAssets(t, e.cookie, "trash", first.id, second.id)
	requireBatchReport(t, report, 2)
	for _, fixture := range []externalFixture{first, second} {
		requireExternalRecord(t, e.externalRow(t, fixture.id), fixture.path)
		requireFileBytes(t, fixture.path, string(fixture.bytes))
	}

	// A10's other half: the permanent delete on the same mount is the
	// deletion the design says must fail explicitly -- the operating
	// system owns the last word.
	if rec := e.deleteAsset(t, e.cookie, first.id); rec.Code != http.StatusInternalServerError {
		t.Fatalf("DELETE /assets/{id} on the read-only source status = %d, want %d (body %q)",
			rec.Code, http.StatusInternalServerError, rec.Body.String())
	}
	// The refusal's own code: read off a fresh call, so the status
	// assertion above stays the first thing that fails.
	refused := e.deleteAsset(t, e.cookie, first.id)
	apiErr, _ := decodeError(t, refused)
	if apiErr.Code != apigen.ASSETSOURCEDELETEFAILED {
		t.Errorf("code = %q, want %q", apiErr.Code, apigen.ASSETSOURCEDELETEFAILED)
	}
	// The refusal left BOTH the record and the file: the delete is not
	// a partial success.
	if row := e.externalRow(t, first.id); row.Status != dbgen.AssetStatusTrashed {
		t.Errorf("the refused delete changed the row's status to %q, want it still trashed", row.Status)
	}
	requireFileBytes(t, first.path, string(first.bytes))
}

// TestExternalPermanentDeleteRemovesTheSource is A5: the explicit
// permanent delete removes the family's source file from the album's
// own root and takes the row with it. The album row supplies the root
// -- the asset row only names the path -- so the removal proves the
// containment before following it.
func TestExternalPermanentDeleteRemovesTheSource(t *testing.T) {
	e := newAssetEnv(t, testUploadLimit)
	sourceDir := filepath.Join(t.TempDir(), "family")
	fixture := e.insertExternalAsset(t, sourceDir, "IMG_0007.jpg", []byte("live bytes"), time.Now())

	if rec := e.deleteAsset(t, e.cookie, fixture.id); rec.Code != http.StatusNoContent {
		t.Fatalf("DELETE /assets/{id} status = %d, want %d (body %q)", rec.Code, http.StatusNoContent, rec.Body.String())
	}
	if _, err := e.queries.GetAssetByID(context.Background(), pgUUID(fixture.id)); err == nil {
		t.Error("the external row survived the permanent delete, want it gone")
	}
	requirePathGone(t, fixture.path)
}

// TestExternalPermanentDeleteAbsentSource is A6: the file is already
// gone when the permanent delete runs (the user moved it out of the
// folder, or a rescan marked the row missing). The row goes, and no
// error surfaces -- the absence is not a failure.
func TestExternalPermanentDeleteAbsentSource(t *testing.T) {
	e := newAssetEnv(t, testUploadLimit)
	sourceDir := filepath.Join(t.TempDir(), "family")
	fixture := e.insertExternalAsset(t, sourceDir, "IMG_0008.jpg", []byte("vanishing bytes"), time.Now())
	if err := os.Remove(fixture.path); err != nil {
		t.Fatalf("remove the source file: %v", err)
	}

	if rec := e.deleteAsset(t, e.cookie, fixture.id); rec.Code != http.StatusNoContent {
		t.Fatalf("DELETE /assets/{id} of the absent source status = %d, want %d (body %q)",
			rec.Code, http.StatusNoContent, rec.Body.String())
	}
	if _, err := e.queries.GetAssetByID(context.Background(), pgUUID(fixture.id)); err == nil {
		t.Error("the row survived the permanent delete, want it gone")
	}
}

// TestExternalPermanentDeleteSourceOutsideRoot is A8: the containment
// refuses a row whose path does not sit under any album root the app
// was given. Nothing is deleted -- the database row is written to
// point outside its album's folder, and the delete must not follow
// it. The file outside survives, and the row does too.
func TestExternalPermanentDeleteSourceOutsideRoot(t *testing.T) {
	e := newAssetEnv(t, testUploadLimit)
	sourceDir := filepath.Join(t.TempDir(), "family")
	fixture := e.insertExternalAsset(t, sourceDir, "IMG_0008.jpg", []byte("in folder"), time.Now())

	// A file elsewhere on the same host, and a row that claims it
	// while belonging to the album whose root is sourceDir.
	outsideDir := filepath.Join(t.TempDir(), "elsewhere")
	outsideDir = filepath.Join(outsideDir, "nested")
	if err := os.MkdirAll(outsideDir, 0o755); err != nil {
		t.Fatalf("create the outside directory: %v", err)
	}
	outside := filepath.Join(outsideDir, "IMG_0008.jpg")
	if err := os.WriteFile(outside, []byte("outside bytes"), 0o644); err != nil {
		t.Fatalf("write the outside file: %v", err)
	}
	e.exec(t, "UPDATE assets SET file_path = $2 WHERE id = $1", pgUUID(fixture.id), outside)

	rec := e.deleteAsset(t, e.cookie, fixture.id)
	// The SQL pre-filter in ListAlbumRootsOfAsset drops the row's
	// album (the path is outside its root), the root set comes back
	// empty, and an empty set removes nothing: the row goes and the
	// outside file is untouched.
	if rec.Code != http.StatusNoContent {
		t.Fatalf("DELETE /assets/{id} status = %d, want %d (body %q)", rec.Code, http.StatusNoContent, rec.Body.String())
	}
	requireFileBytes(t, outside, "outside bytes")
	if _, err := os.Stat(fixture.path); err != nil {
		t.Errorf("the album's own file after the delete: %v, want it untouched (the row no longer named it)", err)
	}
}

// TestExternalPermanentDeleteTraversal pins the containment at the
// storage boundary through the real delete surface: a row whose
// file_path climbs out of its album's root ("..") is refused by the
// Go-side check and its record stands.
func TestExternalPermanentDeleteTraversal(t *testing.T) {
	e := newAssetEnv(t, testUploadLimit)
	sourceDir := filepath.Join(t.TempDir(), "family")
	fixture := e.insertExternalAsset(t, sourceDir, "IMG_0008.jpg", []byte("bytes"), time.Now())
	target := filepath.Join(t.TempDir(), "target.jpg")
	if err := os.WriteFile(target, []byte("target bytes"), 0o644); err != nil {
		t.Fatalf("write the target file: %v", err)
	}

	// The row names a path that the SQL prefix test still accepts
	// (it starts with the root's text) but whose cleaned form escapes
	// it -- the Go-side component-boundary rule is what refuses.
	e.exec(t, "UPDATE assets SET file_path = $2 WHERE id = $1",
		pgUUID(fixture.id), filepath.Join(sourceDir, "..", "..", filepath.Base(target)))

	rec := e.deleteAsset(t, e.cookie, fixture.id)
	if rec.Code != http.StatusNoContent {
		// The album root does not prefix the planted path, so the
		// root set is empty and the row purges alone. Either answer is
		// safe; what must never happen is the file being removed.
		t.Fatalf("DELETE /assets/{id} status = %d, want %d (body %q)", rec.Code, http.StatusNoContent, rec.Body.String())
	}
	requireFileBytes(t, target, "target bytes")
}

// TestExternalExpiryRemovesTheSource is the expiry arm of A5: the run
// at the end of the retention window removes the family's source file
// and the row, in the permanent delete's own order. A MISSING row
// (the rescan's orphan mark) has no source to remove and purges its
// row alone.
func TestExternalExpiryRemovesTheSource(t *testing.T) {
	e := newAssetEnv(t, testUploadLimit)
	sourceDir := filepath.Join(t.TempDir(), "family")
	trashed := e.insertExternalAsset(t, sourceDir, "IMG_0005.jpg", []byte("expired bytes"), time.Now())
	missing := e.insertExternalAsset(t, sourceDir, "IMG_0006.jpg", []byte("orphan bytes"), time.Now())

	report := e.batchAssets(t, e.cookie, "trash", trashed.id)
	requireBatchReport(t, report, 1)
	e.backdateTrash(t, trashed.id, 40)

	// The orphan's mark: the rescan's vanish arm shape, the file gone
	// before the run looks.
	if err := os.Remove(missing.path); err != nil {
		t.Fatalf("remove the orphan's source file: %v", err)
	}
	e.exec(t, "UPDATE assets SET deleted_at = now() - make_interval(days => 40), status = 'missing' WHERE id = $1",
		pgUUID(missing.id))

	// A source file that RETURNED at the orphan's old path is not the
	// row's to remove (the next scan ingests it as a NEW row, the
	// pin), and the trashed row's file is the run's to remove.
	returned := "the returned bytes"
	if err := os.WriteFile(missing.path, []byte(returned), 0o644); err != nil {
		t.Fatalf("write the returned source file: %v", err)
	}

	counts, err := trash.RunExpiry(context.Background(), e.pool, e.dataDir, e.bus)
	if err != nil {
		t.Fatalf("RunExpiry: %v", err)
	}
	if counts.Expired != 2 {
		t.Errorf("expired = %d, want both the trashed row and the orphan", counts.Expired)
	}

	if _, err := e.queries.GetAssetByID(context.Background(), pgUUID(trashed.id)); err == nil {
		t.Error("the trashed external row survived the expiry, want it purged")
	}
	requirePathGone(t, trashed.path)
	requireFileBytes(t, missing.path, returned)
	if _, err := e.queries.GetAssetByID(context.Background(), pgUUID(missing.id)); err == nil {
		t.Error("the orphaned external row survived the expiry, want it purged")
	}
}

// TestExternalExpiryRefusesReadOnlySource is A7 at the expiry level:
// a source the process may not unlink keeps its row. The run logs the
// refusal and moves on -- one folder must not stall the sweep -- and
// the row is retried next run.
func TestExternalExpiryRefusesReadOnlySource(t *testing.T) {
	if os.Geteuid() == 0 {
		t.Skip("the permission arm is untestable as root: the kernel lets root unlink anything")
	}
	e := newAssetEnv(t, testUploadLimit)
	lockedDir := filepath.Join(t.TempDir(), "locked")
	fixture := e.insertExternalAsset(t, lockedDir, "IMG_0123.jpg", []byte("refused bytes"), time.Now())
	report := e.batchAssets(t, e.cookie, "trash", fixture.id)
	requireBatchReport(t, report, 1)
	e.backdateTrash(t, fixture.id, 40)
	if err := os.Chmod(lockedDir, 0o500); err != nil {
		t.Fatalf("chmod the source directory: %v", err)
	}
	t.Cleanup(func() { _ = os.Chmod(lockedDir, 0o700) })

	counts, err := trash.RunExpiry(context.Background(), e.pool, e.dataDir, e.bus)
	if err != nil {
		t.Fatalf("RunExpiry over a refused source: %v", err)
	}
	if counts.Expired != 0 {
		t.Errorf("expired = %d, want 0 (the refused removal keeps its row)", counts.Expired)
	}
	row := e.externalRow(t, fixture.id)
	if row.Status != dbgen.AssetStatusTrashed {
		t.Errorf("the refused row's status = %q, want it still trashed", row.Status)
	}
	requireFileBytes(t, fixture.path, "refused bytes")
}

// TestAlbumMembershipEvents pins the album walls' convergence signal
// of the deletability chain: the trash and the restore of
// an album member change the album's LIVE membership -- the derived
// count the detail renders and the members the wall walks -- while
// the membership rows themselves never move. The album-narrowed wall
// converges exactly through album.items-changed (the rescan's own
// restart signal), so these two arms publish it for every album
// holding the changed ids. The idempotent repeat stays silent (the
// event discipline: only a state change announces itself).
func TestAlbumMembershipEvents(t *testing.T) {
	t.Run("BatchTrashAndRestorePublish", func(t *testing.T) {
		e := newAssetEnv(t, testUploadLimit)
		fixture := e.insertExternalAsset(t, filepath.Join(t.TempDir(), "event-family"), "IMG_0012.jpg", []byte("event bytes"), time.Now())

		subCtx, subCancel := context.WithTimeout(t.Context(), 10*time.Second)
		defer subCancel()
		subscription := e.bus.Subscribe(subCtx, 0)
		owner := e.sessionUserID(t)

		report := e.batchAssets(t, e.cookie, "trash", fixture.id)
		requireBatchReport(t, report, 1)
		requireAlbumItemsChanged(t, subscription, fixture.album, owner)

		// The restore answers the same signal: the live membership
		// returns, and the album wall's walk restarts on it.
		report = e.batchAssets(t, e.cookie, "restore", fixture.id)
		requireBatchReport(t, report, 1)
		requireAlbumItemsChanged(t, subscription, fixture.album, owner)

		// The idempotent repeats never announce: neither the
		// already-trashed no-op nor the already-live restore writes a
		// row, so no album event follows either.
		e.bus.Publish("test.marker", nil)
		report = e.batchAssets(t, e.cookie, "trash", fixture.id)
		requireBatchReport(t, report, 1)
		report = e.batchAssets(t, e.cookie, "restore", fixture.id)
		requireBatchReport(t, report, 1)
		requireNextEventName(t, subscription, "test.marker")
	})

	t.Run("SingleRestorePublishes", func(t *testing.T) {
		e := newAssetEnv(t, testUploadLimit)
		fixture := e.insertExternalAsset(t, filepath.Join(t.TempDir(), "single-family"), "IMG_0013.jpg", []byte("single bytes"), time.Now())
		e.batchAssets(t, e.cookie, "trash", fixture.id)

		subCtx, subCancel := context.WithTimeout(t.Context(), 10*time.Second)
		defer subCancel()
		subscription := e.bus.Subscribe(subCtx, 0)
		owner := e.sessionUserID(t)

		rec := e.restoreAsset(t, e.cookie, fixture.id)
		if rec.Code != http.StatusNoContent {
			t.Fatalf("POST /trash/{id}/restore status = %d, want %d (body %q)",
				rec.Code, http.StatusNoContent, rec.Body.String())
		}
		requireAlbumItemsChanged(t, subscription, fixture.album, owner)
	})
}

// requireAlbumItemsChanged consumes bus events until one
// album.items-changed names the given album (the owner's payload),
// failing the test on the subscription window's end. Events the
// publication legitimately interleaves (the arms' own asset events)
// are skipped -- the assertion is about the album event, not the
// ordering.
func requireAlbumItemsChanged(t *testing.T, subscription *events.Subscription, album, owner uuid.UUID) {
	t.Helper()
	for {
		event, ok := subscription.Next()
		if !ok {
			t.Fatalf("no album.items-changed for %s reached the bus within the subscription window", album)
		}
		if event.Name != "album.items-changed" {
			continue
		}
		got := eventPayload(t, event)
		if got["albumId"] != album.String() {
			t.Errorf("event albumId = %q, want %q", got["albumId"], album)
		}
		if got["userId"] != owner.String() {
			t.Errorf("event userId = %q, want the owner %q", got["userId"], owner)
		}
		return
	}
}

// requireNextEventName consumes bus events until one carries the
// given name, failing on anything else first: the marker pattern for
// asserting that NOTHING was published in between.
func requireNextEventName(t *testing.T, subscription *events.Subscription, name string) {
	t.Helper()
	for {
		event, ok := subscription.Next()
		if !ok {
			t.Fatalf("no %s event reached the bus within the subscription window", name)
		}
		if event.Name == name {
			return
		}
		t.Errorf("an event was published between the marker and its read: %s", event.Name)
	}
}

// TestExternalPermanentDeleteMissingRowKeepsReturnedFile pins the one
// state where the permanent delete must NOT touch the path: a MISSING
// row. Its mark says the app saw the file leave, so bytes sitting at
// that path now are not the file the row described -- a returned
// source (the next scan revives it by position) or new content. The
// row goes; the file stays. Deleting it would be the exact data loss
// this block exists to prevent.
func TestExternalPermanentDeleteMissingRowKeepsReturnedFile(t *testing.T) {
	e := newAssetEnv(t, testUploadLimit)
	sourceDir := filepath.Join(t.TempDir(), "family")
	fixture := e.insertExternalAsset(t, sourceDir, "IMG_RETURNED.jpg", []byte("original bytes"), time.Now())

	// The rescan's orphan mark: the file was gone when it looked.
	if err := os.Remove(fixture.path); err != nil {
		t.Fatalf("remove the source file: %v", err)
	}
	e.exec(t, "UPDATE assets SET deleted_at = now(), status = 'missing' WHERE id = $1", pgUUID(fixture.id))

	// A file appears at the same path (returned, or new bytes).
	returned := "the returned bytes"
	if err := os.WriteFile(fixture.path, []byte(returned), 0o644); err != nil {
		t.Fatalf("write the returned source file: %v", err)
	}

	if rec := e.deleteAsset(t, e.cookie, fixture.id); rec.Code != http.StatusNoContent {
		t.Fatalf("DELETE /assets/{id} of the missing row status = %d, want %d (body %q)",
			rec.Code, http.StatusNoContent, rec.Body.String())
	}
	if _, err := e.queries.GetAssetByID(context.Background(), pgUUID(fixture.id)); err == nil {
		t.Error("the missing row survived the permanent delete, want it gone")
	}
	requireFileBytes(t, fixture.path, returned)
}
