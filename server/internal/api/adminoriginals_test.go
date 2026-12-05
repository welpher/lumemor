// The originals verification endpoint's tests: the 202/200 in-flight
// join, the admin gate, and the unwired-queue 500 -- the rescan and
// rebuild endpoints' own contract shape, applied to this seam.
package api

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"github.com/google/uuid"
	oapitypes "github.com/oapi-codegen/runtime/types"

	apigen "github.com/welpher/lumemor/server/internal/api/gen"
)

// stubOriginalsVerifications records the enqueues the endpoint made and
// answers the configured result.
type stubOriginalsVerifications struct {
	calls int
	err   error
	id    uuid.UUID
}

// EnqueueVerifyOriginals implements VerifyOriginalsEnqueuer.
func (s *stubOriginalsVerifications) EnqueueVerifyOriginals(context.Context) (uuid.UUID, error) {
	s.calls++
	if s.err != nil {
		return uuid.Nil, s.err
	}
	return s.id, nil
}

// verifyRequest fires POST /admin/originals/verify with the given
// cookie (nil sends it unauthenticated).
func verifyRequest(t *testing.T, router http.Handler, cookie *http.Cookie) *httptest.ResponseRecorder {
	t.Helper()
	req := httptest.NewRequest(http.MethodPost, "/api/v1/admin/originals/verify", nil)
	if cookie != nil {
		req.AddCookie(cookie)
	}
	rec := httptest.NewRecorder()
	router.ServeHTTP(rec, req)
	return rec
}

// createViewer creates one non-admin account through the admin surface
// and signs it in, answering its session cookie.
func createViewer(t *testing.T, router http.Handler, adminCookie *http.Cookie, email string) *http.Cookie {
	t.Helper()
	role := apigen.UserRole("user")
	body, err := json.Marshal(apigen.AdminCreateUserRequest{
		Email:    oapitypes.Email(email),
		Password: testPassword,
		Role:     &role,
	})
	if err != nil {
		t.Fatalf("marshal the viewer body: %v", err)
	}
	req := httptest.NewRequest(http.MethodPost, "/api/v1/admin/users", strings.NewReader(string(body)))
	req.Header.Set("Content-Type", "application/json")
	req.AddCookie(adminCookie)
	rec := httptest.NewRecorder()
	router.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK && rec.Code != http.StatusCreated {
		t.Fatalf("create viewer: status = %d (body %q)", rec.Code, rec.Body.String())
	}
	cookie, _ := loginCookie(t, router, email, testPassword, "verify-endpoint-tests")
	return cookie
}

// TestVerifyOriginalsEndpoint pins the endpoint's answers: 202 with the
// fresh run, 200 with the in-flight one the request joins (and NO
// second enqueue), and the admin gate on every arm.
func TestVerifyOriginalsEndpoint(t *testing.T) {
	pool := newSetupEnv(t)
	stub := &stubOriginalsVerifications{id: uuid.MustParse("0192f8b2-1d3e-4f5a-8b6c-7d8e9f0a1b2c")}
	router := NewRouter(&Deps{
		Pool:                   pool,
		Version:                testVersion,
		OriginalsVerifications: stub,
	})
	rec := postAdmin(t, router, createAdminBody(t, "ada@example.com", testPassword, nil))
	if rec.Code != http.StatusOK {
		t.Fatalf("create admin: status = %d, want %d (body %q)", rec.Code, http.StatusOK, rec.Body.String())
	}
	cookie, _ := loginCookie(t, router, "ada@example.com", testPassword, "verify-endpoint-tests")

	// The fresh start: 202 with the enqueue's identifier.
	rec = verifyRequest(t, router, cookie)
	if rec.Code != http.StatusAccepted {
		t.Fatalf("verify status = %d, want 202 (body %q)", rec.Code, rec.Body.String())
	}
	var started apigen.VerifyOriginalsResponse
	if err := json.Unmarshal(rec.Body.Bytes(), &started); err != nil {
		t.Fatalf("decode the start response %q: %v", rec.Body.String(), err)
	}
	if started.JobRunId != stub.id {
		t.Errorf("start response jobRunId = %s, want the stub's %s", started.JobRunId, stub.id)
	}
	if stub.calls != 1 {
		t.Errorf("enqueue calls = %d, want 1", stub.calls)
	}

	// The in-flight join: a run of the kind already queued answers 200
	// with ITS id and starts nothing.
	inflight := uuid.MustParse("0192f8b2-aaaa-7bbb-8ccc-dddddddddddd")
	if _, err := pool.Exec(context.Background(), `
		INSERT INTO job_runs (id, kind, total) VALUES ($1, $2, 3)`,
		pgUUID(inflight), "verify_originals"); err != nil {
		t.Fatalf("seed the in-flight run: %v", err)
	}
	rec = verifyRequest(t, router, cookie)
	if rec.Code != http.StatusOK {
		t.Fatalf("joined verify status = %d, want 200 (body %q)", rec.Code, rec.Body.String())
	}
	var joined apigen.VerifyOriginalsResponse
	if err := json.Unmarshal(rec.Body.Bytes(), &joined); err != nil {
		t.Fatalf("decode the join response %q: %v", rec.Body.String(), err)
	}
	if joined.JobRunId != inflight {
		t.Errorf("join response jobRunId = %s, want the in-flight %s", joined.JobRunId, inflight)
	}
	if stub.calls != 1 {
		t.Errorf("enqueue calls after the join = %d, want the unchanged 1 (a join enqueues nothing)", stub.calls)
	}

	// The gates: a signed-in non-admin is refused, and so is an
	// anonymous caller.
	viewerCookie := createViewer(t, router, cookie, "bob@example.com")
	if rec := verifyRequest(t, router, viewerCookie); rec.Code != http.StatusForbidden {
		t.Errorf("non-admin verify status = %d, want 403", rec.Code)
	}
	if rec := verifyRequest(t, router, nil); rec.Code != http.StatusUnauthorized {
		t.Errorf("anonymous verify status = %d, want 401", rec.Code)
	}
}

// TestVerifyOriginalsEndpointWithoutAQueue pins the unwired-queue
// answer: the endpoint refuses with the generic internal error instead
// of pretending a run started.
func TestVerifyOriginalsEndpointWithoutAQueue(t *testing.T) {
	pool := newSetupEnv(t)
	router := NewRouter(&Deps{Pool: pool, Version: testVersion})
	rec := postAdmin(t, router, createAdminBody(t, "ada@example.com", testPassword, nil))
	if rec.Code != http.StatusOK {
		t.Fatalf("create admin: status = %d, want %d (body %q)", rec.Code, http.StatusOK, rec.Body.String())
	}
	cookie, _ := loginCookie(t, router, "ada@example.com", testPassword, "verify-endpoint-tests")
	rec = verifyRequest(t, router, cookie)
	if rec.Code != http.StatusInternalServerError {
		t.Fatalf("verify without a queue status = %d, want 500 (body %q)", rec.Code, rec.Body.String())
	}
}

// TestVerifyOriginalsEndpointEnqueueFailure pins the failed-enqueue
// arm: the seam's error is the 500, never a 202 for a run that does
// not exist.
func TestVerifyOriginalsEndpointEnqueueFailure(t *testing.T) {
	pool := newSetupEnv(t)
	stub := &stubOriginalsVerifications{err: context.DeadlineExceeded}
	router := NewRouter(&Deps{
		Pool:                   pool,
		Version:                testVersion,
		OriginalsVerifications: stub,
	})
	rec := postAdmin(t, router, createAdminBody(t, "ada@example.com", testPassword, nil))
	if rec.Code != http.StatusOK {
		t.Fatalf("create admin: status = %d, want %d", rec.Code, http.StatusOK)
	}
	cookie, _ := loginCookie(t, router, "ada@example.com", testPassword, "verify-endpoint-tests")
	rec = verifyRequest(t, router, cookie)
	if rec.Code != http.StatusInternalServerError {
		t.Fatalf("verify with a failing enqueue status = %d, want 500 (body %q)", rec.Code, rec.Body.String())
	}
}
