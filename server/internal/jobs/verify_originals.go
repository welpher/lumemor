// The originals verifier: the managed tree's periodic content check.
// The file is the root -- the app rewrites originals in place (the
// capture-time write-back), and if the row commit that follows fails,
// the file's bytes and the row's recorded checksum disagree and
// NOTHING else in the system notices: the folder sync never touches
// the managed tree by design, no pipeline job recomputes a blob's
// checksum, and the drift is permanent -- the next metadata edit
// answers 409 "the asset changed while the edit ran", which is true
// but unexplained. This run is what makes the owner's expectation
// ("a failed library update is made up by the next scan") actually
// true.
//
// THE JUDGEMENT IS TWO-LEVEL, mirroring the directory rescan's own
// "never pre-read" discipline (ListAlbumExternalMembers):
//
//	step 1  file_size + file_mtime against the row   (stat only)
//	step 2  only when they differ, recompute the checksum (full read)
//
// The checksum is therefore read only for files that provably moved:
// an unchanged library pays one stat per row and nothing else.
//
// THE RESOLUTIONS (the boundary table this block is accepted on):
//
//	size+mtime equal           skip; no file read, no write
//	checksum equal (touched)   update file_mtime only; no event
//	checksum differs, free     update row, re-dispatch metadata,
//	                           emit asset.updated
//	checksum differs, occupied revision++, then update (above)
//	file unreadable            skip + log; the row is untouched
//
// THE REVISION CONSTRAINT, the parameter this block must not get
// wrong: content_revision grows ONLY when the checksum actually
// changed AND the new value is already held by another live row of
// this owner. It never moves on a plain pass, on a touched file, or
// on a content change whose new checksum is free. The proof is
// structural, not a comment's promise: the plain write is attempted
// first and the bumped write runs ONLY as its 23505 retry, so the
// counter cannot advance without a real collision. That matters
// because asset_library_representative groups by (owner, checksum)
// and runs in 34 statements -- a counter that drifted up on every
// pass would grow every timeline query's group size.
//
// THE COLLISION IS DETECTED, NOT LOOKED UP. A pre-read of the
// occupied set would race the write it guards; the write itself is
// the probe, and its violation is the answer. This is the upload
// path's own shape (a violation IS the duplicate answer there).
package jobs

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"fmt"
	"io"
	"log/slog"
	"os"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/riverqueue/river"

	dbgen "github.com/welpher/lumemor/server/internal/db/gen"
	"github.com/welpher/lumemor/server/internal/events"
	"github.com/welpher/lumemor/server/internal/storage"
)

// VerifyOriginalsKind is the job_runs kind of the originals
// verification runs and the River job kind of their driver.
const VerifyOriginalsKind = "verify_originals"

// verifyOriginalsTimeout raises the worker's execution envelope above
// River's one minute default: a first pass over a family library
// reads every file the stat check cannot clear (a fresh install's
// rows carry no file_mtime at all, so the first run is the worst
// case -- it reads everything), and an expired attempt hands the job
// to the retry, whose re-entry resumes from the persisted cursor.
const verifyOriginalsTimeout = 2 * time.Hour

// verifyOriginalsBatch bounds one page of the walk. The batch is the
// cancel and budget boundary too: the flag is read between batches,
// never mid-batch, so a stopped run's already-corrected rows keep
// their writes (A9).
const verifyOriginalsBatch = 500

// verifyOriginalsProgressInterval paces the run's progress events
// onto the activity stream: at most one per interval, read off the
// walk's own clock. The job_runs row itself updates per batch.
const verifyOriginalsProgressInterval = time.Second

// verifyBumpAttempts bounds the revision-bump retry: the bump reads
// the group's next free revision from the pre-update snapshot, so only
// a concurrent writer claiming the same value can collide, and a few
// tries settle that. Anything beyond it is reported, never spun on.
const verifyBumpAttempts = 5

// blobContentConstraint is the blob domain's content key, whose
// violation IS the "another live row already holds these bytes"
// answer. Migration 00031 rebuilt it over (owner, checksum,
// content_revision).
const blobContentConstraint = "assets_owner_checksum_blob_uq"

// VerifyOriginalsArgs identifies the run the worker walks.
type VerifyOriginalsArgs struct {
	JobRunID uuid.UUID `json:"jobRunId"`
}

// Kind is River's stable job kind identifier.
func (VerifyOriginalsArgs) Kind() string { return VerifyOriginalsKind }

// VerifyOriginalsWorker runs one verification pass.
type VerifyOriginalsWorker struct {
	river.WorkerDefaults[VerifyOriginalsArgs]

	pool    *pgxpool.Pool
	bus     *events.Bus
	dataDir string
	logger  *slog.Logger
	// budget is the background work's gate: the class is metadata's
	// (the run does the metadata pipeline's own kind of work -- read
	// the file, refresh its facts, re-dispatch refinement), so a
	// deployment that paused metadata pauses this too rather than
	// having a second switch for one disk-touching walk. Nil gates
	// nothing (the directly constructed workers of the unit tests).
	budget *Budget
	// dispatch re-runs one corrected asset's metadata job: the seam
	// whose production wiring is the queue's EnqueueMetadata. Nil
	// leaves the row corrected but its derivations stale, so a
	// directly constructed worker logs and continues rather than
	// failing a pass whose database half already committed.
	dispatch func(ctx context.Context, assetID uuid.UUID) error
}

// Timeout is the worker's execution envelope; see
// verifyOriginalsTimeout.
func (w *VerifyOriginalsWorker) Timeout(job *river.Job[VerifyOriginalsArgs]) time.Duration {
	return verifyOriginalsTimeout
}

// VerifyCounts is one pass's outcome: the rows walked, the ones
// actually corrected (checksum and/or mtime written), the collisions
// that needed the revision bump, and the files that could not be read.
type VerifyCounts struct {
	Scanned   int
	Corrected int
	Collided  int
	Failed    int
}

// Work executes one verification pass: the row flips to running and
// job.started fires, the budget's metadata class gates the walk, the
// live blob rows are swept batch by batch with a stop check at every
// boundary, and the run closes with the converged counts and
// job.finished -- cancelled when the stop flag ended it, failed when
// any row failed to resolve, succeeded otherwise.
func (w *VerifyOriginalsWorker) Work(ctx context.Context, job *river.Job[VerifyOriginalsArgs]) error {
	jobRunID := job.Args.JobRunID
	queries := dbgen.New(w.pool)

	flagged, err := queries.MarkJobRunRunning(ctx, pgUUID(jobRunID))
	if err != nil {
		return fmt.Errorf("mark the verification run %s running: %w", jobRunID, err)
	}
	if flagged == 0 {
		// Two ways the pickup matched nothing: the cancel closed the
		// run while it sat queued, or this attempt IS a retry
		// resuming an interrupted run (the interrupted attempt left
		// the row running; the work proceeds below).
		run, err := queries.GetJobRun(ctx, pgUUID(jobRunID))
		if err != nil {
			return fmt.Errorf("load the verification run %s: %w", jobRunID, err)
		}
		if run.State == dbgen.JobStateCancelled {
			return nil
		}
	}
	run, err := queries.GetJobRun(ctx, pgUUID(jobRunID))
	if err != nil {
		return fmt.Errorf("load the verification run %s: %w", jobRunID, err)
	}
	total := int(run.Total)
	w.bus.Publish("job.started", jobEventPayload(jobRunID, VerifyOriginalsKind, total, 0, 0, dbgen.JobStateRunning))

	// The gate, once at the start: a paused metadata class holds the
	// whole walk (the run is one disk-touching pass, and its own stop
	// flag plus the per-batch boundary are what make it interruptible
	// mid-flight). Snoozing here costs no worker slot.
	if w.budget != nil {
		if hold := w.budget.Hold(ctx, classMetadata); hold > 0 {
			return river.JobSnooze(hold)
		}
	}

	// The re-entry: the persisted cursor is the id of the last row
	// this walk finished, so an interrupted or window-held attempt
	// resumes past it instead of re-reading the library from zero.
	cursor := run.ResumeFrom
	if !cursor.Valid {
		cursor = pgUUID(uuid.Nil)
	}

	counts := VerifyCounts{}
	lastEvent := time.Now()
	cancelled := false
	for {
		stop, err := queries.GetJobRunStopRequested(ctx, pgUUID(jobRunID))
		if err != nil {
			return fmt.Errorf("check the stop flag of verification run %s: %w", jobRunID, err)
		}
		if stop {
			cancelled = true
			w.logger.Info("verification run stopped at its batch boundary",
				"job_run_id", jobRunID, "scanned", counts.Scanned)
			break
		}

		rows, err := queries.ListBlobRowsForVerification(ctx, dbgen.ListBlobRowsForVerificationParams{
			Cursor:     cursor,
			LimitCount: verifyOriginalsBatch,
		})
		if err != nil {
			return fmt.Errorf("list the verification scope of run %s: %w", jobRunID, err)
		}
		if len(rows) == 0 {
			break
		}

		for _, row := range rows {
			cursor = row.ID
			counts.Scanned++
			outcome := w.verifyRow(ctx, queries, row)
			switch {
			case outcome.unreadable:
				// The file cannot be read: the row is the only
				// remaining record of what it held, so it is left
				// exactly as it stands (A7). The log names it; the
				// next pass tries again (a transient mount, a
				// permissions fix, a replaced disk).
				counts.Failed++
				w.logger.Warn("originals verification could not read a file; the row is untouched",
					"job_run_id", jobRunID,
					"asset_id", uuid.UUID(row.ID.Bytes),
					"path", row.FilePath,
					"error", outcome.err)
			case outcome.err != nil:
				counts.Failed++
				w.logger.Warn("originals verification failed a row", "job_run_id", jobRunID,
					"asset_id", uuid.UUID(row.ID.Bytes), "path", row.FilePath, "error", outcome.err)
			case outcome.corrected:
				counts.Corrected++
				if outcome.collided {
					counts.Collided++
				}
			}
		}

		if err := queries.UpdateJobRunProgress(ctx, dbgen.UpdateJobRunProgressParams{
			ID:   pgUUID(jobRunID),
			Done: int32(counts.Scanned),
		}); err != nil {
			return fmt.Errorf("record the verification progress of run %s: %w", jobRunID, err)
		}
		// The breakpoint: the cursor persists after the batch's rows,
		// so a re-entry resumes at the next batch (an interruption
		// mid-batch redoes at most that batch).
		if err := queries.SetJobRunResumeFrom(ctx, dbgen.SetJobRunResumeFromParams{
			ID:         pgUUID(jobRunID),
			ResumeFrom: cursor,
		}); err != nil {
			return fmt.Errorf("persist the verification cursor of run %s: %w", jobRunID, err)
		}
		if now := time.Now(); now.Sub(lastEvent) >= verifyOriginalsProgressInterval {
			lastEvent = now
			w.bus.Publish("job.progress",
				jobEventPayload(jobRunID, VerifyOriginalsKind, total, counts.Scanned, counts.Failed, dbgen.JobStateRunning))
		}
	}

	state := dbgen.JobStateSucceeded
	if cancelled {
		state = dbgen.JobStateCancelled
	} else if counts.Failed > 0 {
		state = dbgen.JobStateFailed
	}
	w.logger.Info("originals verification complete", "job_run_id", jobRunID,
		"state", state, "scanned", counts.Scanned, "corrected", counts.Corrected,
		"collided", counts.Collided, "failed", counts.Failed)
	return w.finishVerify(ctx, jobRunID, total, counts, state)
}

// verifyOutcome is one row's resolution.
type verifyOutcome struct {
	// corrected reports that the row's recorded facts were written.
	corrected bool
	// collided reports that the write needed the revision bump.
	collided bool
	// unreadable separates "the file cannot be read" (A7: the row is
	// left alone) from every other failure.
	unreadable bool
	err        error
}

// verifyRow applies the two-level judgement to one row: the stat
// comparison first (a match returns without opening the file), then --
// only for a snapshot that moved -- the full read that recomputes the
// checksum and the write that lands the file's current facts.
func (w *VerifyOriginalsWorker) verifyRow(ctx context.Context, queries *dbgen.Queries, row dbgen.ListBlobRowsForVerificationRow) verifyOutcome {
	path, err := storage.ResolveStoredPath(w.dataDir, row.FilePath)
	if err != nil {
		// A corrupted row (the resolver's guard is defense in depth
		// against exactly this). Not a file problem: the row fails
		// the pass and the log names it.
		return verifyOutcome{err: err}
	}

	// STEP 1 -- the stat only. A file that is gone is not this run's
	// business (adoption owns the missing-file path), so it stays
	// unreadable-and-untouched like an I/O failure: the row is what
	// remembers the photo.
	info, err := os.Stat(path)
	if err != nil {
		return verifyOutcome{unreadable: true, err: err}
	}
	// The snapshot comparison runs at microsecond precision: the
	// column is timestamptz (PostgreSQL truncates to microseconds),
	// and a filesystem mtime carrying nanoseconds would compare
	// unequal against its own stored round-trip forever -- every pass
	// would re-read an unchanged file. Both sides truncate, the
	// rescan's own discipline.
	mtime := info.ModTime().Truncate(time.Microsecond)
	if row.FileSize == info.Size() && row.FileMtime.Valid &&
		row.FileMtime.Time.Truncate(time.Microsecond).Equal(mtime) {
		// A1: nothing moved. No read, no write, no event -- and the
		// return sits before the regular-file proof below on purpose:
		// "the stat matches the row" is the whole of step 1, and a
		// path this pass never has to open is answered here.
		return verifyOutcome{}
	}

	// STEP 2 -- only now the file is opened. The regular-file proof
	// guards the read: a path that is not a regular file (a replaced
	// directory, a device node, a socket) has no bytes this row can
	// claim, so it is unreadable by definition rather than readable
	// as something else.
	if !info.Mode().IsRegular() {
		return verifyOutcome{unreadable: true, err: fmt.Errorf("not a regular file")}
	}
	checksum, size, err := readStoredFile(path)
	if err != nil {
		return verifyOutcome{unreadable: true, err: err}
	}
	if size != info.Size() {
		// The file grew or shrank while it was being read (a writer
		// racing the pass). The read is not a coherent snapshot, so
		// the row keeps its facts and the next pass re-judges.
		return verifyOutcome{unreadable: true, err: fmt.Errorf("the file changed size while it was read")}
	}

	// A2: the bytes are the recorded bytes -- the file was only
	// touched (a copy that preserved content, a backup restore). The
	// snapshot re-stamps so the next pass takes the cheap arm again;
	// no pipeline re-run, no event: nothing about the photo changed.
	if checksum == row.Checksum {
		rows, err := queries.UpdateBlobVerifiedFacts(ctx, dbgen.UpdateBlobVerifiedFactsParams{
			ID:               row.ID,
			Checksum:         checksum,
			FileSize:         size,
			FileMtime:        pgtype.Timestamptz{Time: mtime, Valid: true},
			BumpRevision:     false,
			ExpectedChecksum: row.Checksum,
		})
		if err != nil {
			return verifyOutcome{err: err}
		}
		return verifyOutcome{corrected: rows > 0}
	}

	// A3 / A4: the content changed. The plain write is the probe --
	// it succeeds when the new checksum is free (A3) and violates the
	// blob content key when another live row already holds it (A4).
	outcome := w.writeChangedFacts(ctx, queries, row, checksum, size, mtime)
	if outcome.err != nil || !outcome.corrected {
		return outcome
	}
	// The event and the pipeline re-run ride the committed write. The
	// metadata job re-extracts the file's own truth (the capture time
	// the write-back changed, the dimensions, the GPS): the row's
	// derivations are stale against the bytes it now records.
	if w.dispatch != nil {
		if err := w.dispatch(context.WithoutCancel(ctx), uuid.UUID(row.ID.Bytes)); err != nil {
			outcome.err = fmt.Errorf("re-run the corrected asset's metadata: %w", err)
			return outcome
		}
	}
	w.bus.Publish("asset.updated", map[string]string{
		"assetId": uuid.UUID(row.ID.Bytes).String(),
		"kind":    string(row.MediaKind),
	})
	return outcome
}

// writeChangedFacts lands a changed file's facts, proving the
// collision rather than looking it up: the plain update first, the
// revision-bumped update ONLY as its unique violation's retry. That
// ordering is what keeps content_revision from growing without a real
// collision (the constraint this block is accepted on).
func (w *VerifyOriginalsWorker) writeChangedFacts(ctx context.Context, queries *dbgen.Queries, row dbgen.ListBlobRowsForVerificationRow, checksum string, size int64, mtime time.Time) verifyOutcome {
	params := dbgen.UpdateBlobVerifiedFactsParams{
		ID:               row.ID,
		Checksum:         checksum,
		FileSize:         size,
		FileMtime:        pgtype.Timestamptz{Time: mtime, Valid: true},
		BumpRevision:     false,
		ExpectedChecksum: row.Checksum,
	}
	rows, err := queries.UpdateBlobVerifiedFacts(ctx, params)
	if err == nil {
		// A3: the new checksum was free. The revision stays put.
		return verifyOutcome{corrected: rows > 0}
	}
	if !isBlobContentCollision(err) {
		return verifyOutcome{err: err}
	}
	// A4: another live row of this owner already holds these bytes.
	// The bump takes the group's next free revision, so the same
	// update lands. The row keeps its own identity -- nothing merges
	// (the owner's explicit rejection), the two rows simply coexist
	// and the library faces keep showing the content once.
	//
	// The loop is bounded: the bump statement reads max+1 from the
	// pre-update snapshot, so a CONCURRENT writer claiming the same
	// value can still collide once. A few retries settle it; a
	// collision that survives them is a real error the run reports
	// rather than a spin (the next pass retries the whole row).
	params.BumpRevision = true
	for attempt := 0; ; attempt++ {
		rows, err = queries.UpdateBlobVerifiedFacts(ctx, params)
		if err == nil {
			break
		}
		if !isBlobContentCollision(err) || attempt >= verifyBumpAttempts {
			return verifyOutcome{err: err}
		}
	}
	if rows == 0 {
		// The optimistic guard lost: the row moved under the pass
		// (a user edit landed between the read and the write). The
		// user's write wins; the next pass converges.
		return verifyOutcome{}
	}
	return verifyOutcome{corrected: true, collided: true}
}

// isBlobContentCollision reports whether err is the blob content
// key's unique violation -- the one error the verifier resolves by
// bumping the revision instead of failing.
func isBlobContentCollision(err error) bool {
	var pgErr *pgconn.PgError
	return errors.As(err, &pgErr) &&
		pgErr.Code == uniqueViolationCode &&
		pgErr.ConstraintName == blobContentConstraint
}

// finishVerify converges the row and announces the close. The final
// bookkeeping runs detached from the job context so the row and the
// finished event land even when the run consumed the last moments; a
// failure here returns the error and River retries the job, whose
// re-entry re-converges the row.
func (w *VerifyOriginalsWorker) finishVerify(ctx context.Context, jobRunID uuid.UUID, total int, counts VerifyCounts, state dbgen.JobState) error {
	finishCtx := context.WithoutCancel(ctx)
	queries := dbgen.New(w.pool)
	if err := queries.FinishJobRun(finishCtx, dbgen.FinishJobRunParams{
		ID:     pgUUID(jobRunID),
		State:  state,
		Done:   int32(counts.Scanned),
		Failed: int32(counts.Failed),
	}); err != nil {
		return fmt.Errorf("finish the verification run %s: %w", jobRunID, err)
	}
	if err := queries.ClearJobRunResumeFrom(finishCtx, pgUUID(jobRunID)); err != nil {
		return fmt.Errorf("clear the verification cursor of run %s: %w", jobRunID, err)
	}
	w.bus.Publish("job.finished", jobEventPayload(jobRunID, VerifyOriginalsKind, total, counts.Scanned, counts.Failed, state))
	return nil
}

// readStoredFile reads one managed original in a single pass and
// answers its sha256 hex digest and byte count. It is the verifier's
// own reader rather than the rescan's external one on purpose: the
// managed tree's files are ours, so the sniff window and the format
// gate do not apply to bytes we wrote ourselves.
func readStoredFile(path string) (checksum string, size int64, err error) {
	file, err := os.Open(path)
	if err != nil {
		return "", 0, err
	}
	defer func() { _ = file.Close() }()
	digest := sha256.New()
	copied, err := io.Copy(digest, file)
	if err != nil {
		return "", 0, err
	}
	return hex.EncodeToString(digest.Sum(nil)), copied, nil
}

// EnqueueVerifyOriginals starts one verification run: the job_runs
// row (the kind, the live blob count as its total) and the River job
// land in ONE transaction, so an enqueue that fails halfway leaves
// neither behind. The row starts queued; the worker flips it to
// running when the walk begins. The endpoint's in-flight join runs
// BEFORE this, so a repeated click joins the running pass.
func (q *Queue) EnqueueVerifyOriginals(ctx context.Context) (uuid.UUID, error) {
	id, err := uuid.NewV7()
	if err != nil {
		return uuid.Nil, fmt.Errorf("generate the verification run id: %w", err)
	}
	tx, err := q.pool.Begin(ctx)
	if err != nil {
		return uuid.Nil, fmt.Errorf("begin the verification enqueue: %w", err)
	}
	// The rollback is a no-op after a successful commit; arguments
	// are captured while the request context is still live.
	defer func() { _ = tx.Rollback(ctx) }()

	queries := dbgen.New(tx)
	total, err := queries.CountBlobRowsForVerification(ctx)
	if err != nil {
		return uuid.Nil, fmt.Errorf("count the verification scope: %w", err)
	}
	if err := queries.InsertJobRun(ctx, dbgen.InsertJobRunParams{
		ID:    pgUUID(id),
		Kind:  VerifyOriginalsKind,
		Total: int32(total),
	}); err != nil {
		return uuid.Nil, fmt.Errorf("insert the verification run row: %w", err)
	}
	if _, err := q.client.InsertTx(ctx, tx, VerifyOriginalsArgs{JobRunID: id}, nil); err != nil {
		return uuid.Nil, fmt.Errorf("insert the verification job: %w", err)
	}
	if err := tx.Commit(ctx); err != nil {
		return uuid.Nil, fmt.Errorf("commit the verification enqueue: %w", err)
	}
	return id, nil
}

// verifyOriginalsPeriodicJobs registers the weekly pass. The
// registration exists so an instance with an idle family still
// converges its own drift; the FIRST pass of a large library is the
// administrator's manual trigger (hours of reads the panel shows),
// never a schedule that starts unannounced in the night. RunOnStart
// stays off for the same reason the other maintenance jobs keep it
// off: a boot is not a verification trigger.
func verifyOriginalsPeriodicJobs() []*river.PeriodicJob {
	return []*river.PeriodicJob{
		river.NewPeriodicJob(verifyOriginalsSchedule(), verifyOriginalsJobConstructor,
			&river.PeriodicJobOpts{ID: verifyOriginalsPeriodicJobID}),
	}
}

// verifyOriginalsPeriodicJobID identifies the registration in River's
// periodic bundle, so the registration is assertable by RemoveByID.
const verifyOriginalsPeriodicJobID = "originals-verifier"

// VerifyOriginalsInterval is the periodic cadence: weekly. Daily would
// keep a large library's disks busy every night for a drift the family
// would not notice in a week; the manual trigger covers the case where
// an operator knows something changed. Split out so the cadence is
// unit-testable without waiting a week.
const VerifyOriginalsInterval = 7 * 24 * time.Hour

// verifyOriginalsSchedule is the periodic schedule.
func verifyOriginalsSchedule() river.PeriodicSchedule {
	return river.PeriodicInterval(VerifyOriginalsInterval)
}

// verifyOriginalsJobConstructor is the periodic insert payload: the
// argumentless run on the default queue at default priority, like
// every other maintenance registration.
func verifyOriginalsJobConstructor() (river.JobArgs, *river.InsertOpts) {
	return VerifyOriginalsArgs{}, nil
}
