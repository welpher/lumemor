// The originals verification surface: the instance-wide content check's
// start and its in-flight join. The run is a JOB -- it lists on the task
// panel with the four states, it is pausable through the metadata
// class's pause switch, and its stop closes it at a batch boundary --
// so this handler only creates or joins the run: the reads live on the
// queue.
//
// WHY A MANUAL TRIGGER EXISTS AT ALL: the periodic registration is
// weekly, and a large library's FIRST pass is hours of disk reads. An
// administrator who knows the box was restored from a backup, or that a
// capture-time edit failed halfway, should not have to wait for the
// schedule; and a first pass that starts itself at 03:00 on a NAS is
// exactly the surprise the owner ruled out.
package api

import (
	"errors"
	"net/http"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	apigen "github.com/welpher/lumemor/server/internal/api/gen"
)

// verifyOriginalsKind is the job_runs kind of the originals
// verification runs (the jobs package's pinned vocabulary, mirrored
// here for the in-flight join the way every other batch kind is).
const verifyOriginalsKind = "verify_originals"

// VerifyOriginals implements POST /api/v1/admin/originals/verify: one
// verification pass over the instance's stored originals. A pass still
// in flight answers 200 with its identifier (the request joins it,
// starts nothing); anything else enqueues a fresh run and answers 202.
func (s *server) VerifyOriginals(w http.ResponseWriter, r *http.Request) {
	if _, ok := authFrom(r.Context()); !ok {
		s.rejectUnauthenticated(w)
		return
	}
	ctx := r.Context()

	// The in-flight join is instance-wide: a second click must never
	// start a second walk over the same tree (the reads are the cost).
	if run, err := s.queries.FindInFlightJobRunByKind(ctx, verifyOriginalsKind); err == nil {
		s.writeJSON(w, http.StatusOK, apigen.VerifyOriginalsResponse{JobRunId: uuid.UUID(run.ID.Bytes)})
		return
	} else if !errors.Is(err, pgx.ErrNoRows) {
		s.internalError(w, r, "find the in-flight originals verification", err)
		return
	}

	if s.originalsVerifications == nil {
		s.logger.Error("originals verification requested without a job queue")
		s.writeError(w, http.StatusInternalServerError, apigen.INTERNAL,
			"the verification could not be started", nil)
		return
	}
	jobRunID, err := s.originalsVerifications.EnqueueVerifyOriginals(ctx)
	if err != nil {
		s.logger.Error("enqueue the originals verification", "error", err)
		s.writeError(w, http.StatusInternalServerError, apigen.INTERNAL,
			"the verification could not be started", nil)
		return
	}
	s.writeJSON(w, http.StatusAccepted, apigen.VerifyOriginalsResponse{JobRunId: jobRunID})
}
