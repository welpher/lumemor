package storage

import (
	"context"
	"errors"
	"image/color"
	"io"
	"log/slog"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"testing"

	"github.com/google/uuid"
)

// recoveryEnv is one recovery run's fixture: a fresh layout, a
// staging directory, and the in-memory row table the lookup seam
// answers from -- the real query's shape without a database, so the
// walk's decisions are the subject rather than the SQL.
type recoveryEnv struct {
	dataDir   string
	staging   string
	mu        sync.Mutex
	rows      map[uuid.UUID]UploadRow
	failWith  error
	lookupHit int
}

func newRecoveryEnv(t *testing.T) *recoveryEnv {
	t.Helper()
	dataDir, staging := setupLayout(t)
	return &recoveryEnv{dataDir: dataDir, staging: staging, rows: map[uuid.UUID]UploadRow{}}
}

// committed registers a row for the asset and answers the final path
// its bytes belong at, creating nothing.
func (e *recoveryEnv) committed(t *testing.T, filePath, checksum string) uuid.UUID {
	t.Helper()
	assetID := uuid.Must(uuid.NewV7())
	e.rows[assetID] = UploadRow{FilePath: filePath, Checksum: checksum}
	return assetID
}

// stage writes bytes at the staging name of an asset id and answers
// the staged path -- the residue a crash between commit and move (or
// between receive and commit) leaves.
func (e *recoveryEnv) stage(t *testing.T, assetID uuid.UUID, data []byte) string {
	t.Helper()
	path := filepath.Join(e.staging, assetID.String())
	if err := os.WriteFile(path, data, 0o600); err != nil {
		t.Fatalf("write staged file: %v", err)
	}
	return path
}

// lookup is the recovery seam under test.
func (e *recoveryEnv) lookup(_ context.Context, assetID uuid.UUID) (UploadRow, bool, error) {
	e.lookupHit++
	if e.failWith != nil {
		return UploadRow{}, false, e.failWith
	}
	row, ok := e.rows[assetID]
	return row, ok, nil
}

// run recovers the env's staging directory.
func (e *recoveryEnv) run(t *testing.T) RecoverCounts {
	t.Helper()
	counts, err := RecoverUploads(context.Background(), e.dataDir, e.lookup, quietLogger())
	if err != nil {
		t.Fatalf("RecoverUploads() error = %v", err)
	}
	return counts
}

func quietLogger() *slog.Logger {
	return slog.New(slog.NewTextHandler(io.Discard, nil))
}

// requireStaged fails when the staged directory still holds entries.
func (e *recoveryEnv) requireStagedEmpty(t *testing.T) {
	t.Helper()
	requireEmptyDir(t, e.staging)
}

// requireFile reads the file at rel under the data root and asserts
// its bytes; a missing file fails the test.
func (e *recoveryEnv) requireFile(t *testing.T, rel string, want []byte) {
	t.Helper()
	got, err := os.ReadFile(filepath.Join(e.dataDir, filepath.FromSlash(rel)))
	if err != nil {
		t.Fatalf("read %s: %v", rel, err)
	}
	if string(got) != string(want) {
		t.Errorf("%s holds %q, want %q", rel, got, want)
	}
}

// A3 -- CRASH AFTER COMMIT, BEFORE THE MOVE.
//
// The test cannot exist under the retired order, where the file was
// linked into originals/ BEFORE the row: the state below -- a
// committed row naming a final path with no file there, its bytes
// still in staging -- is exactly what row-first-then-move produces,
// and it must be repaired by a boot.
//
// The fixture is the production sequence, cut at the crash:
//
//	receive+seal -> ResolveTarget (row would commit here) -> STOP.
//
// No file exists in originals/ (the row exists, the move did not),
// the bytes sit in data/upload/<assetID>, and the row carries the
// FINAL path. Then the boot runs: RecoverUploads finds the file,
// matches the row by the staged name, and moves it into place.
func TestRecoverMovesFileCommittedBeforeTheMove(t *testing.T) {
	env := newRecoveryEnv(t)
	payload := jpegFixture(t)

	// receive + seal + resolve: the receiver holds the bytes and the
	// final path the transaction will commit. We capture the resolved
	// path, then DROP the receiver -- the process died before the
	// move.
	rec := sealReceiver(t, env.staging, payload, "jpg")
	relPath, err := rec.ResolveTarget(context.Background(), testOwnerID, "2026/12/crash", "jpg", nil)
	if err != nil {
		t.Fatalf("ResolveTarget() error = %v", err)
	}
	assetID := rec.assetID
	// The row the transaction committed: file_path is the FINAL path.
	env.rows[assetID] = UploadRow{FilePath: relPath, Checksum: rec.Checksum()}

	// The crash window's shape: row yes, file no.
	if _, err := os.Stat(filepath.Join(env.dataDir, filepath.FromSlash(relPath))); !errors.Is(err, os.ErrNotExist) {
		t.Fatalf("final path exists before the move (stat error = %v), want it absent -- that is the crash state", err)
	}
	if _, err := os.Stat(rec.stagedPath); err != nil {
		t.Fatalf("staged bytes are gone before the recovery: %v", err)
	}

	counts := env.run(t)

	if counts.Moved != 1 || counts.Deleted != 0 || counts.Kept != 0 {
		t.Errorf("counts = %+v, want one moved file", counts)
	}
	env.requireStagedEmpty(t)
	env.requireFile(t, relPath, payload)
}

// A10 -- A STAGED FILE WITH NO ROW IS DELETED.
//
// The upload's transaction never committed (a validation failure
// after the stream, a rollback), so nothing names the bytes: they are
// the request's residue and the boot removes them. originals/ is
// untouched, and no row was invented.
func TestRecoverDeletesStagedFileWhoseRowNeverCommitted(t *testing.T) {
	env := newRecoveryEnv(t)

	staged := env.stage(t, uuid.Must(uuid.NewV7()), jpegFixture(t))

	counts := env.run(t)

	if counts.Deleted != 1 || counts.Moved != 0 || counts.Kept != 0 {
		t.Errorf("counts = %+v, want one deleted file", counts)
	}
	if _, err := os.Stat(staged); !errors.Is(err, os.ErrNotExist) {
		t.Errorf("staged file survived the recovery (stat error = %v), want it deleted", err)
	}
	env.requireStagedEmpty(t)
	if n := countFiles(t, filepath.Join(env.dataDir, "originals")); n != 0 {
		t.Errorf("originals holds %d files, want 0 (the recovery moves nothing without a row)", n)
	}
}

// The recovery is IDEMPOTENT: a second run over an unchanged staging
// directory does nothing and reports nothing, whether the first run
// moved or deleted.
func TestRecoverIsIdempotent(t *testing.T) {
	env := newRecoveryEnv(t)
	payload := jpegFixture(t)

	// One committed leftover, one uncommitted one.
	committedID := uuid.Must(uuid.NewV7())
	relPath := "originals/" + testOwnerID + "/2026/12/idempotent.jpg"
	env.rows[committedID] = UploadRow{FilePath: relPath, Checksum: sha256Hex(payload)}
	env.stage(t, committedID, payload)
	env.stage(t, uuid.Must(uuid.NewV7()), jpegFixture(t))

	first := env.run(t)
	if first.Moved != 1 || first.Deleted != 1 {
		t.Fatalf("first run counts = %+v, want one moved and one deleted", first)
	}

	second := env.run(t)
	if second.Scanned != 0 || second.Moved != 0 || second.Deleted != 0 || second.Kept != 0 || second.Failed != 0 {
		t.Errorf("second run counts = %+v, want all zero (an unchanged staging directory)", second)
	}
	env.requireFile(t, relPath, payload)
}

// The completed move's leftover: the bytes are already at the final
// path and only the staged copy's removal did not run. The recovery
// must delete the copy -- and only when the two files agree, which
// the mismatch half of this test pins.
func TestRecoverDeletesTheRedundantStagedCopy(t *testing.T) {
	env := newRecoveryEnv(t)
	payload := jpegFixture(t)

	assetID := uuid.Must(uuid.NewV7())
	relPath := "originals/" + testOwnerID + "/2026/12/both.jpg"
	env.rows[assetID] = UploadRow{FilePath: relPath, Checksum: sha256Hex(payload)}
	env.stage(t, assetID, payload)
	final := filepath.Join(env.dataDir, filepath.FromSlash(relPath))
	if err := os.MkdirAll(filepath.Dir(final), 0o755); err != nil {
		t.Fatalf("create final dir: %v", err)
	}
	if err := os.WriteFile(final, payload, 0o644); err != nil {
		t.Fatalf("write final file: %v", err)
	}

	counts := env.run(t)
	if counts.Deleted != 1 || counts.Moved != 0 || counts.Kept != 0 {
		t.Fatalf("counts = %+v, want the redundant staged copy deleted", counts)
	}
	env.requireStagedEmpty(t)
	env.requireFile(t, relPath, payload)
}

// A4 -- THE LIVE PHOTO'S SECOND MOVE FAILS.
//
// The two renames cannot be atomic, and the pair is photo-first by
// design: the still is the asset the family sees, so a motion in place
// without its still is the unusable half the order forbids. This test
// builds the half-done state exactly as the request path can leave it
// -- the still moved, the motion's move refused -- then lets the boot
// recovery finish it.
//
// The failure is a transient obstruction: a regular file where the
// motion's directory must be. The move fails with ENOTDIR (which even
// a root process cannot bypass, unlike a permission bit); the
// obstruction is then removed, as a restarted deployment would have
// it. The assertions are the order's two invariants:
//
//  1. the still is in place BEFORE the recovery runs, and the recovery
//     does not touch it (it has nothing to repair there);
//  2. the motion ends in place, and it was never the file the request
//     moved first.
func TestRecoverCompletesTheHalfMovedLivePhoto(t *testing.T) {
	env := newRecoveryEnv(t)
	still := jpegFixture(t)
	motion := videoFixture(t)

	photoRec := sealReceiver(t, env.staging, still, "jpg")
	motionRec := sealReceiver(t, env.staging, motion, "mp4")

	photoPath, err := photoRec.ResolveTarget(context.Background(), testOwnerID, "2026/12/IMG_LIVE", "jpg", nil)
	if err != nil {
		t.Fatalf("resolve the still: %v", err)
	}
	motionPath, err := motionRec.ResolveTarget(context.Background(), testOwnerID, "2026/12/IMG_LIVE", "mp4", nil)
	if err != nil {
		t.Fatalf("resolve the motion: %v", err)
	}
	// The rows the transaction committed: both file_paths are FINAL.
	env.rows[photoRec.assetID] = UploadRow{FilePath: photoPath, Checksum: photoRec.Checksum()}
	env.rows[motionRec.assetID] = UploadRow{FilePath: motionPath, Checksum: motionRec.Checksum()}

	// The request path's order: the still first. It lands.
	if err := photoRec.MoveIntoPlace(); err != nil {
		t.Fatalf("the still's move failed: %v", err)
	}

	// The motion's move is obstructed: a directory squats on its final
	// name between the resolve and the move. The rename must refuse
	// rather than replace, so the move fails and the bytes stay
	// staged.
	if err := os.MkdirAll(filepath.Join(env.dataDir, filepath.FromSlash(motionPath)), 0o755); err != nil {
		t.Fatalf("place the obstruction: %v", err)
	}
	if err := motionRec.MoveIntoPlace(); err == nil {
		t.Fatal("the motion's move succeeded through the obstruction, want failure")
	}
	// The half-done state: still in place, motion still staged.
	env.requireFile(t, photoPath, still)
	if _, err := os.Stat(filepath.Join(env.staging, motionRec.assetID.String())); err != nil {
		t.Fatalf("the motion's staged bytes are gone after the failed move: %v", err)
	}

	// The obstruction clears (the restarted deployment), and the boot
	// recovery finishes the pair.
	if err := os.Remove(filepath.Join(env.dataDir, filepath.FromSlash(motionPath))); err != nil {
		t.Fatalf("clear the obstruction: %v", err)
	}
	counts := env.run(t)
	if counts.Moved != 1 {
		t.Fatalf("counts = %+v, want exactly the motion moved", counts)
	}
	env.requireStagedEmpty(t)
	// Both halves are in place, each with its own bytes: the still was
	// already there and the recovery left it alone, and the motion
	// arrived second.
	env.requireFile(t, photoPath, still)
	env.requireFile(t, motionPath, motion)
}

// videoFixture is a minimal MP4 the receiver's structural fallback
// accepts: an ftyp box with an isom brand.
func videoFixture(t *testing.T) []byte {
	t.Helper()
	return ftypBox("isom", "isom", "mp41")
}

// A5 -- A MOVE'S DIGEST CHECK REFUSES A WRONG SOURCE.
//
// The vaccine's target is a wrong-source read under concurrency, but
// the observable rule is the same for any digest mismatch: the move
// REFUSES, the staged bytes stay, the final path stays empty, and the
// error names both digests. The tampered-staged-file recovery test
// covers the boot's arm of this rule; this pins the request path's.
func TestMoveRefusesAStagedFileThatIsNotTheSealedBytes(t *testing.T) {
	dataDir, stagingDir := setupLayout(t)
	payload := pngFixture(t)
	other := jpegColorUpload(t, color.RGBA{R: 0xAA, G: 0xBB, B: 0xCC, A: 0xff})

	rec := sealReceiver(t, stagingDir, payload, "png")
	relPath, err := rec.ResolveTarget(context.Background(), testOwnerID, "2026/12/swapped", "png", nil)
	if err != nil {
		t.Fatalf("ResolveTarget() error = %v", err)
	}
	// Something replaced the staged bytes after the seal -- the shape
	// a name mix-up or a reused staging path would take.
	if err := os.WriteFile(rec.stagedPath, other, 0o600); err != nil {
		t.Fatalf("replace the staged bytes: %v", err)
	}

	err = rec.MoveIntoPlace()
	if err == nil {
		t.Fatal("MoveIntoPlace() accepted a staged file that is not the sealed bytes")
	}
	if !strings.Contains(err.Error(), "digest") {
		t.Errorf("move error = %v, want it to name the digest mismatch", err)
	}
	// Refused, not cleaned: the staged bytes remain and the final
	// path is empty. The row (in production) keeps its final path and
	// the boot recovery judges the file by its row.
	if _, statErr := os.Stat(rec.stagedPath); statErr != nil {
		t.Errorf("staged file was removed on a refused move (stat error = %v), want it kept", statErr)
	}
	if _, statErr := os.Stat(filepath.Join(dataDir, filepath.FromSlash(relPath))); !errors.Is(statErr, os.ErrNotExist) {
		t.Errorf("final path exists after a refused move (stat error = %v), want it absent", statErr)
	}
}

// A9 -- A READ-ONLY ORIGINALS TREE FAILS THE MOVE HONESTLY.
//
// The bytes cannot reach the tree, so the move errors and the staged
// file survives for the boot recovery (which retries once the mount
// is writable). The row is untouched -- in production it committed
// and names the final path -- so this is a delayed upload, never a
// lost one.
func TestMoveOnAReadOnlyOriginalsTreeKeepsTheStagedBytes(t *testing.T) {
	if os.Geteuid() == 0 {
		t.Skip("running as root: read-only directories do not block renames")
	}
	dataDir, stagingDir := setupLayout(t)
	payload := pngFixture(t)

	rec := sealReceiver(t, stagingDir, payload, "png")
	if _, err := rec.ResolveTarget(context.Background(), testOwnerID, "2026/12/readonly", "png", nil); err != nil {
		t.Fatalf("ResolveTarget() error = %v", err)
	}
	// The parent of the target must be read-only BEFORE the move
	// creates it, so the move's MkdirAll fails.
	parent := filepath.Join(dataDir, "originals", testOwnerID, "2026")
	if err := os.MkdirAll(parent, 0o755); err != nil {
		t.Fatalf("create the parent: %v", err)
	}
	if err := os.Chmod(parent, 0o555); err != nil {
		t.Fatalf("make the parent read-only: %v", err)
	}
	t.Cleanup(func() { _ = os.Chmod(parent, 0o755) })

	if err := rec.MoveIntoPlace(); err == nil {
		t.Fatal("MoveIntoPlace() succeeded on a read-only tree, want failure")
	}
	if _, err := os.Stat(rec.stagedPath); err != nil {
		t.Errorf("staged file was removed on a read-only failure (stat error = %v), want it kept for the boot", err)
	}
	if got := rec.Checksum(); got == "" {
		t.Error("Checksum() after a read-only failure = empty, want the sealed digest kept")
	}
}

// A staged file whose final path holds DIFFERENT bytes is never
// assumed redundant: the recovery keeps both and logs. Deleting
// either could destroy the other's content, and "which one is real"
// is not a boot's question.
func TestRecoverKeepsAStagedFileWhoseFinalPathDiffers(t *testing.T) {
	env := newRecoveryEnv(t)
	payload := jpegFixture(t)
	other := jpegColorUpload(t, color.RGBA{R: 0x11, G: 0x22, B: 0x33, A: 0xff})

	assetID := uuid.Must(uuid.NewV7())
	relPath := "originals/" + testOwnerID + "/2026/12/conflict.jpg"
	env.rows[assetID] = UploadRow{FilePath: relPath, Checksum: sha256Hex(payload)}
	staged := env.stage(t, assetID, payload)
	final := filepath.Join(env.dataDir, filepath.FromSlash(relPath))
	if err := os.MkdirAll(filepath.Dir(final), 0o755); err != nil {
		t.Fatalf("create final dir: %v", err)
	}
	if err := os.WriteFile(final, other, 0o644); err != nil {
		t.Fatalf("write the occupying file: %v", err)
	}

	counts := env.run(t)
	if counts.Kept != 1 || counts.Moved != 0 || counts.Deleted != 0 {
		t.Fatalf("counts = %+v, want the conflicting staged file kept", counts)
	}
	// Both files survive, each with its own bytes.
	if _, err := os.Stat(staged); err != nil {
		t.Errorf("staged file was removed (stat error = %v), want it kept", err)
	}
	env.requireFile(t, relPath, other)
}

// The retired tmp/ staging directory of an upgraded deployment is
// emptied at boot: the flow that wrote there no longer runs, and its
// files were by construction uncommitted.
func TestRecoverEmptiesTheRetiredTmpStaging(t *testing.T) {
	env := newRecoveryEnv(t)
	retired := filepath.Join(env.dataDir, "tmp")
	if err := os.MkdirAll(retired, 0o755); err != nil {
		t.Fatalf("create retired staging: %v", err)
	}
	if err := os.WriteFile(filepath.Join(retired, "upload-abc"), []byte("debris"), 0o644); err != nil {
		t.Fatalf("write retired debris: %v", err)
	}

	env.run(t)

	if _, err := os.Stat(retired); !errors.Is(err, os.ErrNotExist) {
		t.Errorf("retired staging survives (stat error = %v), want it gone", err)
	}
}

// A database failure mid-walk stops the run instead of guessing: the
// staged files stay (deleting them on "no row" from an unreachable
// database could destroy bytes a committed row names), and the error
// names the asset.
func TestRecoverStopsWhenTheRowLookupFails(t *testing.T) {
	env := newRecoveryEnv(t)
	staged := env.stage(t, uuid.Must(uuid.NewV7()), jpegFixture(t))
	env.failWith = errors.New("database unreachable")

	_, err := RecoverUploads(context.Background(), env.dataDir, env.lookup, quietLogger())
	if err == nil {
		t.Fatal("RecoverUploads() error = nil, want the lookup failure")
	}
	// The bytes stay: the row may exist in a database the boot could
	// not reach, and deleting on that answer would be the loss.
	if _, err := os.Stat(staged); err != nil {
		t.Errorf("staged file was removed on a failed lookup (stat error = %v), want it kept", err)
	}
}

// A staged file whose bytes were tampered with after the seal is
// refused: the digest check protects the row from naming somebody
// else's bytes, so the recovery keeps the file staged and logs rather
// than moving it.
func TestRecoverRefusesATamperedStagedFile(t *testing.T) {
	env := newRecoveryEnv(t)
	payload := jpegFixture(t)
	tampered := jpegColorUpload(t, color.RGBA{R: 0x10, G: 0x20, B: 0x30, A: 0xff})

	assetID := uuid.Must(uuid.NewV7())
	relPath := "originals/" + testOwnerID + "/2026/12/tampered.jpg"
	env.rows[assetID] = UploadRow{FilePath: relPath, Checksum: sha256Hex(payload)}
	env.stage(t, assetID, tampered)

	counts := env.run(t)
	if counts.Kept != 1 || counts.Moved != 0 {
		t.Errorf("counts = %+v, want the tampered file kept", counts)
	}
	if _, err := os.Stat(filepath.Join(env.dataDir, filepath.FromSlash(relPath))); !errors.Is(err, os.ErrNotExist) {
		t.Errorf("final path exists after a refused move (stat error = %v), want it absent", err)
	}
}
