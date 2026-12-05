// The originals verifier's tests: the two-level judgement's arms
// (A1-A11 of the block's boundary table), driven through the REAL
// worker over a real queue and a real database -- the pass reads and
// writes files on disk, so the unit under test is the whole walk, not
// a mocked row.
//
// THE ACCEPTANCE TEST IS TestOriginalsVerifierLetsAContentChangeLand
// (the block's own acceptance criterion). An e2e cannot produce it: a
// clean stack cannot be made to rewrite a managed original behind the
// application's back, which is exactly the state the run exists to
// converge. The scenario is therefore a Go integration test, and it
// asserts the OUTCOME the owner chose (option A), not merely that a
// checksum moved:
//
//	two photos whose bytes differ only in one EXIF byte
//	-> rewrite one so its bytes become identical to the other
//	-> run the verifier
//	-> the update SUCCEEDED (content_revision = 2),
//	   the timeline still shows EXACTLY ONE tile,
//	   and both rows are still reachable by id.
package jobs

import (
	"context"
	"encoding/json"
	"os"
	"path/filepath"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"

	apigen "github.com/welpher/lumemor/server/internal/api/gen"
	dbgen "github.com/welpher/lumemor/server/internal/db/gen"
)

// verifyFixture writes one blob asset the way an upload lands it: the
// bytes under originals/, the row naming them with the matching
// checksum/size/mtime snapshot, and the sync album membership the
// timeline reads. It answers the asset id and the path on disk.
func (e *env) verifyFixture(t *testing.T, content []byte) (uuid.UUID, string) {
	t.Helper()

	id, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new asset id: %v", err)
	}
	rel := "originals/verify/" + id.String() + ".jpg"
	path := filepath.Join(e.dataDir, filepath.FromSlash(rel))
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		t.Fatalf("create fixture directory: %v", err)
	}
	if err := os.WriteFile(path, content, 0o644); err != nil {
		t.Fatalf("write fixture file: %v", err)
	}
	info, err := os.Stat(path)
	if err != nil {
		t.Fatalf("stat fixture file: %v", err)
	}
	mtime := info.ModTime().Truncate(time.Microsecond)

	if _, err := e.queries.CreateAsset(context.Background(), dbgen.CreateAssetParams{
		ID:               pgUUID(id),
		OwnerID:          pgUUID(e.ownerID),
		FilePath:         rel,
		Checksum:         sha256Hex(content),
		OriginalFilename: filepath.Base(rel),
		FileSize:         int64(len(content)),
		MimeType:         "image/jpeg",
		MediaKind:        dbgen.MediaKindImage,
		TakenAt:          pgtype.Timestamptz{Time: mtime, Valid: true},
		PendingJobs:      0,
	}); err != nil {
		t.Fatalf("insert the fixture row: %v", err)
	}
	// The snapshot the upload path records: the verifier's step 1
	// compares against it, so a fixture without it would be judged
	// "changed" on its first pass and never exercise the skip arm.
	if _, err := e.pool.Exec(context.Background(),
		"UPDATE assets SET file_mtime = $2 WHERE id = $1",
		pgUUID(id), pgtype.Timestamptz{Time: mtime, Valid: true}); err != nil {
		t.Fatalf("stamp the fixture snapshot: %v", err)
	}
	if err := e.addToSyncAlbum(t, id); err != nil {
		t.Fatalf("add the fixture to the sync album: %v", err)
	}
	return id, path
}

// addToSyncAlbum links one asset into the owner's sync album -- the
// timeline's core stream.
func (e *env) addToSyncAlbum(t *testing.T, id uuid.UUID) error {
	t.Helper()
	var albumID uuid.UUID
	if err := e.pool.QueryRow(context.Background(),
		"SELECT id FROM albums WHERE owner_id = $1 AND type = 'sync'", pgUUID(e.ownerID)).Scan(&albumID); err != nil {
		return err
	}
	_, err := e.pool.Exec(context.Background(),
		"INSERT INTO album_items (album_id, asset_id, added_by) VALUES ($1, $2, $3)",
		pgUUID(albumID), pgUUID(id), pgUUID(e.ownerID))
	return err
}

// verifyRowOf reads the verifier-relevant columns of one asset row.
type verifyRow struct {
	checksum  string
	fileSize  int64
	fileMtime pgtype.Timestamptz
	revision  int32
}

func (e *env) verifyRowOf(t *testing.T, id uuid.UUID) verifyRow {
	t.Helper()
	var row verifyRow
	if err := e.pool.QueryRow(context.Background(), `
		SELECT checksum, file_size, file_mtime, content_revision FROM assets WHERE id = $1`, pgUUID(id)).
		Scan(&row.checksum, &row.fileSize, &row.fileMtime, &row.revision); err != nil {
		t.Fatalf("read the asset row %s: %v", id, err)
	}
	return row
}

// timelineTiles answers the caller's timeline as the HTTP surface
// renders it -- the library faces' own dedup included, so a "one tile"
// assertion is about the product's view, never the raw row count.
func (e *env) timelineTiles(t *testing.T) []apigen.TimelineItem {
	t.Helper()
	rec := e.serveGet(t, "/api/v1/assets/timeline?locale=en", nil)
	if rec.Code != 200 {
		t.Fatalf("timeline status = %d, want 200 (body %q)", rec.Code, rec.Body.String())
	}
	var page apigen.TimelineResponse
	if err := json.Unmarshal(rec.Body.Bytes(), &page); err != nil {
		t.Fatalf("decode the timeline page %q: %v", rec.Body.String(), err)
	}
	return page.Items
}

// runVerifier drives one verification run through the real queue and
// waits for the row to close, answering the run's identifier.
func (e *env) runVerifier(t *testing.T) uuid.UUID {
	t.Helper()
	runID, err := e.queue.EnqueueVerifyOriginals(context.Background())
	if err != nil {
		t.Fatalf("enqueue the verification run: %v", err)
	}
	eventually(t, jobWaitTimeout, "the verification run to close", func() bool {
		var state string
		if err := e.pool.QueryRow(context.Background(),
			"SELECT state FROM job_runs WHERE id = $1", pgUUID(runID)).Scan(&state); err != nil {
			return false
		}
		return state != "queued" && state != "running"
	})
	return runID
}

// verifyRunState reads one run's closed state.
func (e *env) verifyRunState(t *testing.T, runID uuid.UUID) string {
	t.Helper()
	var state string
	if err := e.pool.QueryRow(context.Background(),
		"SELECT state FROM job_runs WHERE id = $1", pgUUID(runID)).Scan(&state); err != nil {
		t.Fatalf("read the verification run %s: %v", runID, err)
	}
	return state
}

// TestOriginalsVerifierLetsAContentChangeLand is THIS BLOCK'S
// ACCEPTANCE TEST.
//
// Two photos whose bytes differ in exactly one EXIF byte. One is
// rewritten so its bytes become identical to the other's -- the state
// the metadata write-back leaves behind when its row commit fails. The
// verifier runs. The assertions are the owner's option A, stated as
// outcome rather than as implementation:
//
//   - the update SUCCEEDED: the rewritten row's checksum is the new
//     content's and its content_revision is 2 (the plain write
//     collided with the twin's revision-1 row and the bump made room);
//   - the timeline still shows EXACTLY ONE tile -- "the user's view
//     does not change" is the whole reason option A was chosen;
//   - BOTH rows are still reachable by id: nothing merged (the owner
//     explicitly rejected merging), so the library's reference to the
//     second row is intact.
func TestOriginalsVerifierLetsAContentChangeLand(t *testing.T) {
	e := newEnv(t)

	// The pair: identical bytes except one trailing EXIF-ish byte, so
	// the two contents are genuinely different files with different
	// checksums.
	first := append(jpegBytes(t), []byte("exif-time=10:15:30")...)
	second := append(jpegBytes(t), []byte("exif-time=10:15:31")...)

	firstID, firstPath := e.verifyFixture(t, first)
	secondID, _ := e.verifyFixture(t, second)

	secondChecksum := sha256Hex(second)
	if got := e.verifyRowOf(t, secondID).checksum; got != secondChecksum {
		t.Fatalf("the second row's checksum = %q, want %q", got, secondChecksum)
	}
	// The premise: two tiles before the rewrite.
	if tiles := e.timelineTiles(t); len(tiles) != 2 {
		t.Fatalf("timeline tiles before the rewrite = %d, want 2", len(tiles))
	}

	// THE REWRITE: the first file's bytes become the second's -- what
	// the capture-time write-back does when it lands the same instant
	// on two photos, minus the row commit that normally follows.
	if err := os.WriteFile(firstPath, second, 0o644); err != nil {
		t.Fatalf("rewrite the first original: %v", err)
	}

	runID := e.runVerifier(t)
	if state := e.verifyRunState(t, runID); state != "succeeded" {
		t.Fatalf("the verification run closed %s, want succeeded", state)
	}

	// The update SUCCEEDED: the row follows the file, and the bump is
	// the proof the collision was real and was resolved (not that the
	// write slipped past an unconstrained index).
	row := e.verifyRowOf(t, firstID)
	if row.checksum != secondChecksum {
		t.Errorf("rewritten row checksum = %q, want the file's new content %q", row.checksum, secondChecksum)
	}
	if row.revision != 2 {
		t.Errorf("rewritten row content_revision = %d, want 2 (the content change collided with the twin and bumped)", row.revision)
	}
	// And the twin kept its identity: the bump moved only the row that
	// needed room.
	if twin := e.verifyRowOf(t, secondID); twin.revision != 1 {
		t.Errorf("the untouched twin's content_revision = %d, want the unmoved 1", twin.revision)
	}

	// THE USER'S VIEW: still exactly one tile for one piece of content.
	tiles := e.timelineTiles(t)
	if len(tiles) != 1 {
		t.Errorf("timeline tiles after the rewrite = %d, want exactly 1 (one content, one tile)", len(tiles))
	}
	if len(tiles) == 1 && tiles[0].Id != secondID && tiles[0].Id != firstID {
		t.Errorf("the visible tile is %s, want one of the twins", tiles[0].Id)
	}

	// BOTH ROWS REACHABLE: nothing merged, both ids still answer.
	for _, id := range []uuid.UUID{firstID, secondID} {
		rec := e.serveGet(t, "/api/v1/assets/"+id.String(), nil)
		if rec.Code != 200 {
			t.Errorf("asset %s detail status = %d, want 200 (body %q)", id, rec.Code, rec.Body.String())
		}
	}
}

// TestOriginalsVerifierSkipsAnUntouchedFile pins A1 with the strongest
// available evidence that no read happened: the file is made
// UNREADABLE while its stat stays intact, and the pass must still
// report success with the row untouched. A pass that read every file
// would fail here.
func TestOriginalsVerifierSkipsAnUntouchedFile(t *testing.T) {
	e := newEnv(t)

	content := append(jpegBytes(t), []byte("untouched")...)
	id, path := e.verifyFixture(t, content)
	before := e.verifyRowOf(t, id)

	// The file's recorded snapshot still matches its stat, so step 1
	// answers "skip" -- and the permissions prove nothing opened it
	// (the tests run as a user that can open it unless we remove the
	// bit; a 000 mode is unreadable even for the owner).
	if err := os.Chmod(path, 0o000); err != nil {
		t.Fatalf("make the fixture unreadable: %v", err)
	}
	t.Cleanup(func() { _ = os.Chmod(path, 0o644) })

	runID := e.runVerifier(t)
	if state := e.verifyRunState(t, runID); state != "succeeded" {
		t.Errorf("the run over an untouched file closed %s, want succeeded (step 1 must never open the file)", state)
	}
	after := e.verifyRowOf(t, id)
	if after != before {
		t.Errorf("the untouched row changed: before %+v, after %+v", before, after)
	}
	if got := countEvents(e.bus, "asset.updated"); got != 0 {
		t.Errorf("asset.updated events = %d, want 0 for an untouched file", got)
	}
}

// TestOriginalsVerifierRestampsATouchedFile pins A2: the bytes are the
// recorded bytes, only the mtime moved (a copy that preserved content,
// a restore that re-stamped). The row takes the new snapshot -- so the
// next pass is cheap again -- and NOTHING else happens: no pipeline
// re-run, no event. A "changed" verdict here would re-run the metadata
// pipeline over every file a backup tool touched.
func TestOriginalsVerifierRestampsATouchedFile(t *testing.T) {
	e := newEnv(t)

	content := append(jpegBytes(t), []byte("touched-only")...)
	id, path := e.verifyFixture(t, content)
	before := e.verifyRowOf(t, id)

	// The content is untouched; only the mtime advances.
	newMtime := time.Now().Add(-time.Hour).Truncate(time.Microsecond)
	if err := os.Chtimes(path, newMtime, newMtime); err != nil {
		t.Fatalf("touch the fixture: %v", err)
	}

	runID := e.runVerifier(t)
	if state := e.verifyRunState(t, runID); state != "succeeded" {
		t.Fatalf("the run closed %s, want succeeded", state)
	}

	after := e.verifyRowOf(t, id)
	if after.checksum != before.checksum {
		t.Errorf("checksum = %q, want the unchanged %q (the bytes never moved)", after.checksum, before.checksum)
	}
	if !after.fileMtime.Valid || !after.fileMtime.Time.Truncate(time.Microsecond).Equal(newMtime) {
		t.Errorf("file_mtime = %v, want the touched %v", after.fileMtime.Time, newMtime)
	}
	if after.revision != 1 {
		t.Errorf("content_revision = %d, want the untouched 1 (a touch is not a content change)", after.revision)
	}
	if got := countEvents(e.bus, "asset.updated"); got != 0 {
		t.Errorf("asset.updated events = %d, want 0: a touched file announces nothing", got)
	}
	if got := e.riverJobsOf(t, id)["metadata"]; got != 0 {
		t.Errorf("metadata jobs = %d, want 0: a touched file re-runs no pipeline", got)
	}
}

// TestOriginalsVerifierCorrectsAChangedFile pins A3 and A6: the bytes
// changed and the new checksum is free. The row takes the file's facts,
// the metadata pipeline re-runs (the derivations are stale against the
// bytes the row now records), and asset.updated fires. This is also
// the convergence A6 promises for a write-back whose commit failed.
func TestOriginalsVerifierCorrectsAChangedFile(t *testing.T) {
	e := newEnv(t)

	id, path := e.verifyFixture(t, append(jpegBytes(t), []byte("before")...))
	changed := append(jpegBytes(t), []byte("after-the-write-back")...)
	if err := os.WriteFile(path, changed, 0o644); err != nil {
		t.Fatalf("rewrite the original: %v", err)
	}

	runID := e.runVerifier(t)
	if state := e.verifyRunState(t, runID); state != "succeeded" {
		t.Fatalf("the run closed %s, want succeeded", state)
	}

	row := e.verifyRowOf(t, id)
	if want := sha256Hex(changed); row.checksum != want {
		t.Errorf("checksum = %q, want the file's new content %q", row.checksum, want)
	}
	if row.fileSize != int64(len(changed)) {
		t.Errorf("file_size = %d, want the file's %d", row.fileSize, len(changed))
	}
	if row.revision != 1 {
		t.Errorf("content_revision = %d, want 1: the new checksum was free, so nothing bumped", row.revision)
	}
	eventually(t, jobWaitTimeout, "the corrected asset's metadata job to run", func() bool {
		return e.riverJobsOf(t, id)["metadata"] >= 1
	})
	if got := countEvents(e.bus, "asset.updated"); got != 1 {
		t.Errorf("asset.updated events = %d, want exactly 1", got)
	}
}

// TestOriginalsVerifierSkipsAnUnreadableFile pins A7: the file cannot
// be read as a file, so the row is left EXACTLY as it stands -- it is
// the only remaining record of what the file held, and a run that
// nulled it would destroy the one thing a recovery could use. The
// unreadable state is staged by replacing the path with a directory:
// the stat succeeds (so step 2 runs), the snapshot differs (so the
// read is attempted), and opening it as a regular file cannot yield
// the row's bytes.
func TestOriginalsVerifierSkipsAnUnreadableFile(t *testing.T) {
	e := newEnv(t)

	content := append(jpegBytes(t), []byte("corrupt")...)
	id, path := e.verifyFixture(t, content)
	before := e.verifyRowOf(t, id)

	// The file is replaced by a directory at the SAME path: it still
	// stats, its size and mtime differ from the row's snapshot, and it
	// is not a regular file.
	if err := os.Remove(path); err != nil {
		t.Fatalf("remove the fixture: %v", err)
	}
	if err := os.Mkdir(path, 0o755); err != nil {
		t.Fatalf("replace the fixture with a directory: %v", err)
	}

	runID := e.runVerifier(t)
	// The run is honest: one row failed.
	if state := e.verifyRunState(t, runID); state != "failed" {
		t.Errorf("the run closed %s, want failed (one row could not be read)", state)
	}
	after := e.verifyRowOf(t, id)
	if after != before {
		t.Errorf("the unreadable row changed: before %+v, after %+v", before, after)
	}
	if got := countEvents(e.bus, "asset.updated"); got != 0 {
		t.Errorf("asset.updated events = %d, want 0: an unreadable file announces nothing", got)
	}
}

// TestOriginalsVerifierLeavesAMissingFileToAdoption pins A8: a file
// that is GONE is not this run's business -- adoption owns the
// missing-file path, and the verifier must not pre-empt it by
// rewriting or deleting the row. The row is untouched and the failure
// is reported.
func TestOriginalsVerifierLeavesAMissingFileToAdoption(t *testing.T) {
	e := newEnv(t)

	id, path := e.verifyFixture(t, append(jpegBytes(t), []byte("gone")...))
	before := e.verifyRowOf(t, id)
	if err := os.Remove(path); err != nil {
		t.Fatalf("remove the fixture: %v", err)
	}

	e.runVerifier(t)
	if after := e.verifyRowOf(t, id); after != before {
		t.Errorf("the missing file's row changed: before %+v, after %+v", before, after)
	}
}

// TestOriginalsVerifierRevisionsDoNotGrowOnRepeatedPasses is the pin
// the block calls its "must not get wrong" parameter, asserted the
// only way that proves it: run the SAME correction twice and watch
// the counter hold. The first pass bumps (a real collision); the
// second finds the snapshot already current, so it does not even read
// the file -- and a counter that advanced per pass would be visible
// here as 3.
func TestOriginalsVerifierRevisionsDoNotGrowOnRepeatedPasses(t *testing.T) {
	e := newEnv(t)

	first := append(jpegBytes(t), []byte("twin-a")...)
	second := append(jpegBytes(t), []byte("twin-b")...)
	firstID, firstPath := e.verifyFixture(t, first)
	e.verifyFixture(t, second)

	if err := os.WriteFile(firstPath, second, 0o644); err != nil {
		t.Fatalf("rewrite the first original: %v", err)
	}
	e.runVerifier(t)
	if row := e.verifyRowOf(t, firstID); row.revision != 2 {
		t.Fatalf("after the first pass content_revision = %d, want 2", row.revision)
	}

	// The second, third and fourth passes: the row's facts now match
	// the file, so every arm is the skip arm.
	for pass := 2; pass <= 4; pass++ {
		e.runVerifier(t)
		if row := e.verifyRowOf(t, firstID); row.revision != 2 {
			t.Fatalf("after pass %d content_revision = %d, want the unchanged 2 (the counter must never advance on a pass)", pass, row.revision)
		}
	}
	// And the timeline's group never grew: one content, one tile.
	if tiles := e.timelineTiles(t); len(tiles) != 1 {
		t.Errorf("timeline tiles = %d, want exactly 1 after repeated passes", len(tiles))
	}
}

// TestOriginalsVerifierFindsTheNextFreeRevision pins the bump's own
// arithmetic: when a THIRD row already sits at revision 2, a content
// change into that group must still land -- the bump takes the group's
// next free revision, never the row's own + 1 (which would collide a
// second time and fail the pass).
func TestOriginalsVerifierFindsTheNextFreeRevision(t *testing.T) {
	e := newEnv(t)

	content := append(jpegBytes(t), []byte("the-shared-bytes")...)
	// Two rows already sharing the content: revisions 1 and 2.
	firstID, firstPath := e.verifyFixture(t, append(jpegBytes(t), []byte("first")...))
	keeperID, _ := e.verifyFixture(t, content)
	// The second member of the group carries the SAME bytes at
	// revision 2 -- the state a verified change leaves behind.
	twinID, _ := e.verifyFixture(t, append(jpegBytes(t), []byte("to-be-a-twin")...))
	if _, err := e.pool.Exec(context.Background(), `
		UPDATE assets SET checksum = $2, content_revision = 2 WHERE id = $1`,
		pgUUID(twinID), sha256Hex(content)); err != nil {
		t.Fatalf("stage the group's revision 2: %v", err)
	}
	// The twin's own file must match its staged row, or the verifier
	// would correct it back before the interesting row is reached.
	twinPath := filepath.Join(e.dataDir, "originals", "verify", twinID.String()+".jpg")
	if err := os.WriteFile(twinPath, content, 0o644); err != nil {
		t.Fatalf("sync the staged twin's file: %v", err)
	}
	if got := e.verifyRowOf(t, twinID).revision; got != 2 {
		t.Fatalf("the staged twin's revision = %d, want 2", got)
	}

	// The third row's bytes are rewritten into the same content: its
	// bump must take revision 3, the group's next free value.
	if err := os.WriteFile(firstPath, content, 0o644); err != nil {
		t.Fatalf("rewrite the third original: %v", err)
	}
	runID := e.runVerifier(t)
	if state := e.verifyRunState(t, runID); state != "succeeded" {
		t.Fatalf("the run closed %s, want succeeded (the bump must find a free revision)", state)
	}

	row := e.verifyRowOf(t, firstID)
	if want := sha256Hex(content); row.checksum != want {
		t.Errorf("checksum = %q, want %q", row.checksum, want)
	}
	if row.revision != 3 {
		t.Errorf("content_revision = %d, want the group's next free 3", row.revision)
	}
	// The other two kept their revisions.
	if got := e.verifyRowOf(t, keeperID).revision; got != 1 {
		t.Errorf("the keeper's revision = %d, want the untouched 1", got)
	}
	if got := e.verifyRowOf(t, twinID).revision; got != 2 {
		t.Errorf("the twin's revision = %d, want the untouched 2", got)
	}
	// And one content still renders as one tile.
	if tiles := e.timelineTiles(t); len(tiles) != 1 {
		t.Errorf("timeline tiles = %d, want exactly 1", len(tiles))
	}
}

// TestOriginalsVerifierStopsAtABatchBoundary pins A9: a cancelled run
// stops at a batch boundary and keeps the corrections it already
// committed. The stop flag is set BEFORE the run starts, so the first
// boundary check ends it -- the run closes cancelled with zero rows
// walked, which is the honest report of a run that never began.
func TestOriginalsVerifierStopsAtABatchBoundary(t *testing.T) {
	e := newEnv(t)

	id, _ := e.verifyFixture(t, append(jpegBytes(t), []byte("cancel-me")...))

	// The run row is created queued and immediately asked to stop --
	// the queued-then-cancelled shape the shared chunk protocol
	// defines (the flag is checked before the first batch).
	runID, err := e.queue.EnqueueVerifyOriginals(context.Background())
	if err != nil {
		t.Fatalf("enqueue the verification run: %v", err)
	}
	if _, err := e.pool.Exec(context.Background(),
		"UPDATE job_runs SET stop_requested = true WHERE id = $1", pgUUID(runID)); err != nil {
		t.Fatalf("flag the run asked-to-stop: %v", err)
	}

	eventually(t, jobWaitTimeout, "the cancelled run to close", func() bool {
		var state string
		if err := e.pool.QueryRow(context.Background(),
			"SELECT state FROM job_runs WHERE id = $1", pgUUID(runID)).Scan(&state); err != nil {
			return false
		}
		return state == "cancelled"
	})

	// The run closed cancelled and claims no work: it never walked a
	// batch, so its done count is zero and the row it would have
	// verified carries an untouched revision.
	var done int
	if err := e.pool.QueryRow(context.Background(),
		"SELECT done FROM job_runs WHERE id = $1", pgUUID(runID)).Scan(&done); err != nil {
		t.Fatalf("read the run's done count: %v", err)
	}
	if done != 0 {
		t.Errorf("the cancelled run's done = %d, want 0 (it stopped before its first batch)", done)
	}
	if row := e.verifyRowOf(t, id); row.revision != 1 {
		t.Errorf("content_revision = %d, want the untouched 1", row.revision)
	}
}

// TestOriginalsVerifierPeriodicRegistration pins the schedule wiring:
// the weekly registration exists in the started queue's bundle, and its
// constructor is the argumentless run on the default queue at default
// priority.
func TestOriginalsVerifierPeriodicRegistration(t *testing.T) {
	if got := len(verifyOriginalsPeriodicJobs()); got != 1 {
		t.Errorf("verification periodic jobs = %d, want exactly the one registration", got)
	}
	if got := VerifyOriginalsInterval; got != 7*24*time.Hour {
		t.Errorf("VerifyOriginalsInterval = %s, want the weekly 168h", got)
	}
	args, opts := verifyOriginalsJobConstructor()
	if _, ok := args.(VerifyOriginalsArgs); !ok {
		t.Errorf("periodic job args = %T, want VerifyOriginalsArgs", args)
	}
	if args.Kind() != VerifyOriginalsKind {
		t.Errorf("periodic job kind = %q, want %q", args.Kind(), VerifyOriginalsKind)
	}
	if opts != nil {
		t.Errorf("periodic job insert opts = %+v, want the defaults (nil)", opts)
	}

	e := newEnv(t)
	if !e.queue.client.PeriodicJobs().RemoveByID(verifyOriginalsPeriodicJobID) {
		t.Error("the originals verifier periodic job is not registered in the started queue")
	}
}

// TestVerifyOriginalsEnqueueRecordsTheScope pins the enqueue's own
// contract: the job_runs row lands with the live blob row count as its
// total (the panel's progress denominator) and the River job carries
// the run's id.
func TestVerifyOriginalsEnqueueRecordsTheScope(t *testing.T) {
	e := newEnv(t)

	e.verifyFixture(t, append(jpegBytes(t), []byte("counted-1")...))
	e.verifyFixture(t, append(jpegBytes(t), []byte("counted-2")...))
	// A trashed row is outside the scope: it is headed for expiry, not
	// verification.
	trashedID, _ := e.verifyFixture(t, append(jpegBytes(t), []byte("trashed")...))
	if _, err := e.pool.Exec(context.Background(),
		"UPDATE assets SET deleted_at = now(), status = 'trashed' WHERE id = $1", pgUUID(trashedID)); err != nil {
		t.Fatalf("trash the third fixture: %v", err)
	}

	runID, err := e.queue.EnqueueVerifyOriginals(context.Background())
	if err != nil {
		t.Fatalf("enqueue the verification run: %v", err)
	}
	var total int
	if err := e.pool.QueryRow(context.Background(),
		"SELECT total FROM job_runs WHERE id = $1", pgUUID(runID)).Scan(&total); err != nil {
		t.Fatalf("read the run's total: %v", err)
	}
	if total != 2 {
		t.Errorf("run total = %d, want 2 (the live blob rows only)", total)
	}
	var jobs int
	if err := e.pool.QueryRow(context.Background(),
		"SELECT count(*) FROM river_job WHERE kind = $1 AND args->>'jobRunId' = $2",
		VerifyOriginalsKind, runID.String()).Scan(&jobs); err != nil {
		t.Fatalf("count the run's river jobs: %v", err)
	}
	if jobs != 1 {
		t.Errorf("river jobs of the run = %d, want 1", jobs)
	}
}

// TestOriginalsVerifierThroughTheRealtimeQueue drives the worker
// through River (not a direct Work call): the registered worker must
// pick up and complete a job it did not itself create, which is the
// wiring proof the periodic registration depends on.
func TestOriginalsVerifierThroughTheRealtimeQueue(t *testing.T) {
	e := newEnv(t)

	id, path := e.verifyFixture(t, append(jpegBytes(t), []byte("queued-path")...))
	changed := append(jpegBytes(t), []byte("queued-path-changed")...)
	if err := os.WriteFile(path, changed, 0o644); err != nil {
		t.Fatalf("rewrite the original: %v", err)
	}

	// The run row the bare job addresses: the enqueue's own shape,
	// written directly so the test controls the River insert.
	runID := uuid.MustParse("00000000-0000-0000-0000-0000000000e1")
	if _, err := e.pool.Exec(context.Background(), `
		INSERT INTO job_runs (id, kind, total) VALUES ($1, $2, 1)`,
		pgUUID(runID), VerifyOriginalsKind); err != nil {
		t.Fatalf("insert the run row: %v", err)
	}
	if _, err := e.queue.client.Insert(context.Background(),
		VerifyOriginalsArgs{JobRunID: runID}, nil); err != nil {
		t.Fatalf("insert the verification job: %v", err)
	}
	eventually(t, jobWaitTimeout, "the corrected row to land through the queue", func() bool {
		return e.verifyRowOf(t, id).checksum == sha256Hex(changed)
	})
	if state := e.verifyRunState(t, runID); state != "succeeded" {
		t.Errorf("the run closed %s, want succeeded", state)
	}
}

// TestOriginalsVerifierRefusesAPathOutsideTheTree pins the resolver
// guard: a corrupted blob row whose file_path escapes originals/ is a
// failed row, never a read of some other file on the box.
func TestOriginalsVerifierRefusesAPathOutsideTheTree(t *testing.T) {
	e := newEnv(t)

	if _, err := e.queries.CreateAsset(context.Background(), dbgen.CreateAssetParams{
		ID:               pgUUID(uuid.MustParse("00000000-0000-0000-0000-0000000000cd")),
		OwnerID:          pgUUID(e.ownerID),
		FilePath:         "../etc/passwd",
		Checksum:         "bogus",
		OriginalFilename: "passwd",
		FileSize:         4,
		MimeType:         "image/jpeg",
		MediaKind:        dbgen.MediaKindImage,
		TakenAt:          pgtype.Timestamptz{Time: time.Now(), Valid: true},
		PendingJobs:      0,
	}); err != nil {
		t.Fatalf("insert the escaped row: %v", err)
	}

	runID := e.runVerifier(t)
	if state := e.verifyRunState(t, runID); state != "failed" {
		t.Errorf("the run closed %s, want failed (the row's path escapes the tree)", state)
	}
	if got := e.verifyRowOf(t, uuid.MustParse("00000000-0000-0000-0000-0000000000cd")).checksum; got != "bogus" {
		t.Errorf("the escaped row's checksum = %q, want the untouched 'bogus'", got)
	}
}

// riverJobsOfFiltered counts the queued jobs of the named kinds across
// the whole test database.
func (e *env) riverJobsOfFiltered(t *testing.T, kinds ...string) map[string]int {
	t.Helper()
	counts := map[string]int{}
	for _, kind := range kinds {
		counts[kind] = 0
	}
	rows, err := e.pool.Query(context.Background(),
		"SELECT kind, count(*) FROM river_job WHERE kind = ANY($1) GROUP BY kind", kinds)
	if err != nil {
		t.Fatalf("count the river jobs: %v", err)
	}
	defer rows.Close()
	for rows.Next() {
		var kind string
		var count int
		if err := rows.Scan(&kind, &count); err != nil {
			t.Fatalf("scan the river job counts: %v", err)
		}
		counts[kind] = count
	}
	if err := rows.Err(); err != nil {
		t.Fatalf("iterate the river job counts: %v", err)
	}
	return counts
}
