// The LAN discovery switch's API test: the missing-row default, the
// save's read-back, the live toggle reaching the announcer seam, and
// the admin guard. The announcer is a recorder, so the test never
// opens a socket; the real announcement's own lifecycle is pinned in
// internal/lan.
package api

import (
	"context"
	"encoding/json"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync"
	"testing"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/welpher/lumemor/server/internal/db"
	dbgen "github.com/welpher/lumemor/server/internal/db/gen"
)

// lanAnnouncer records the switch values the save handed over.
type lanAnnouncer struct {
	mu     sync.Mutex
	values []bool
}

// SetEnabled implements LanAnnouncer.
func (a *lanAnnouncer) SetEnabled(enabled bool) {
	a.mu.Lock()
	defer a.mu.Unlock()
	a.values = append(a.values, enabled)
}

// calls answers the recorded switch values.
func (a *lanAnnouncer) calls() []bool {
	a.mu.Lock()
	defer a.mu.Unlock()
	return append([]bool(nil), a.values...)
}

// lanEnv provisions the environment: a migrated throwaway database, the
// router wired to the recording announcer, an administrator and a
// plain signed-in user.
type lanEnv struct {
	router   http.Handler
	pool     *pgxpool.Pool
	announce *lanAnnouncer
	cookie   *http.Cookie
	plain    *http.Cookie
}

func newLanEnv(t *testing.T) *lanEnv {
	t.Helper()
	pool := newSetupEnv(t)
	announce := &lanAnnouncer{}
	router := NewRouter(&Deps{Pool: pool, Version: testVersion, LanAnnounce: announce})

	rec := postAdmin(t, router, createAdminBody(t, "ada@example.com", testPassword, nil))
	if rec.Code != http.StatusCreated {
		t.Fatalf("create admin: status = %d, want %d (body %q)", rec.Code, http.StatusCreated, rec.Body.String())
	}
	cookie, _ := loginCookie(t, router, "ada@example.com", testPassword, "lan-tests")
	_, plainCookie := seedPlainUser(t, pool, "grace@example.com")
	return &lanEnv{router: router, pool: pool, announce: announce, cookie: cookie, plain: plainCookie}
}

// do performs one request with the cookie.
func (e *lanEnv) do(t *testing.T, method, path, body string, cookie *http.Cookie) *httptest.ResponseRecorder {
	t.Helper()
	var reader io.Reader
	if body != "" {
		reader = strings.NewReader(body)
	}
	req := httptest.NewRequest(method, path, reader)
	if body != "" {
		req.Header.Set("Content-Type", "application/json")
	}
	if cookie != nil {
		req.AddCookie(cookie)
	}
	rec := httptest.NewRecorder()
	e.router.ServeHTTP(rec, req)
	return rec
}

// enabledOf decodes one switch answer.
func enabledOf(t *testing.T, rec *httptest.ResponseRecorder) bool {
	t.Helper()
	var body map[string]any
	if err := json.Unmarshal(rec.Body.Bytes(), &body); err != nil {
		t.Fatalf("decode %q: %v", rec.Body.String(), err)
	}
	enabled, ok := body["enabled"].(bool)
	if !ok {
		t.Fatalf("body %q carries no boolean enabled", rec.Body.String())
	}
	return enabled
}

// TestLanDiscoverySettings pins the switch's whole face (A1, A2, A9):
// the missing row reads on, the save answers the saved value, the row
// reads back, and the running announcement follows the save.
func TestLanDiscoverySettings(t *testing.T) {
	env := newLanEnv(t)

	// A1: no row written yet -- discovery is on.
	read := env.do(t, http.MethodGet, "/api/v1/admin/settings/lan-discovery", "", env.cookie)
	if read.Code != http.StatusOK {
		t.Fatalf("get: status = %d, want %d (body %q)", read.Code, http.StatusOK, read.Body.String())
	}
	if !enabledOf(t, read) {
		t.Fatal("a missing row read as off, want the default (on)")
	}

	// A2: the save answers the saved value, writes the row, and hands
	// the value to the running announcement.
	saved := env.do(t, http.MethodPut, "/api/v1/admin/settings/lan-discovery", `{"enabled":false}`, env.cookie)
	if saved.Code != http.StatusOK {
		t.Fatalf("put false: status = %d, want %d (body %q)", saved.Code, http.StatusOK, saved.Body.String())
	}
	if enabledOf(t, saved) {
		t.Fatal("the save answered on, want off")
	}
	if got := env.announce.calls(); len(got) != 1 || got[0] != false {
		t.Fatalf("announcer calls = %v, want one false", got)
	}

	// A9's read-back: the stored row is what the next read serves.
	again := env.do(t, http.MethodGet, "/api/v1/admin/settings/lan-discovery", "", env.cookie)
	if again.Code != http.StatusOK {
		t.Fatalf("get after save: status = %d, want %d", again.Code, http.StatusOK)
	}
	if enabledOf(t, again) {
		t.Fatal("the read after the save answered on, want off")
	}

	// ... and back on, so the switch is a real switch, not one-way.
	back := env.do(t, http.MethodPut, "/api/v1/admin/settings/lan-discovery", `{"enabled":true}`, env.cookie)
	if back.Code != http.StatusOK {
		t.Fatalf("put true: status = %d, want %d", back.Code, http.StatusOK)
	}
	if !enabledOf(t, back) {
		t.Fatal("the re-enable answered off, want on")
	}
	if got := env.announce.calls(); len(got) != 2 || got[1] != true {
		t.Fatalf("announcer calls = %v, want false then true", got)
	}

	// The row, not a process memory, is the truth: a fresh read of
	// the accessor answers the saved value.
	stored, err := db.LanDiscoveryOf(context.Background(), dbgen.New(env.pool))
	if err != nil {
		t.Fatalf("read the stored switch: %v", err)
	}
	if !stored {
		t.Fatal("the stored switch reads off after the re-enable")
	}
}

// TestLanDiscoverySettingsGuards pins A3 and the body's contract: a
// plain user gets 403 with the row untouched, a missing field is a 400
// naming it, and an unknown field is refused the same way.
func TestLanDiscoverySettingsGuards(t *testing.T) {
	env := newLanEnv(t)

	for _, body := range []string{`{}`, `{"disabled":false}`, `not json`} {
		rec := env.do(t, http.MethodPut, "/api/v1/admin/settings/lan-discovery", body, env.cookie)
		if rec.Code != http.StatusBadRequest {
			t.Errorf("PUT %s: status = %d, want %d (body %q)", body, rec.Code, http.StatusBadRequest, rec.Body.String())
		}
	}

	if rec := env.do(t, http.MethodPut, "/api/v1/admin/settings/lan-discovery", `{"enabled":false}`, env.plain); rec.Code != http.StatusForbidden {
		t.Errorf("save as a plain user: status = %d, want %d", rec.Code, http.StatusForbidden)
	}
	if rec := env.do(t, http.MethodGet, "/api/v1/admin/settings/lan-discovery", "", env.plain); rec.Code != http.StatusForbidden {
		t.Errorf("read as a plain user: status = %d, want %d", rec.Code, http.StatusForbidden)
	}

	// The refusals wrote nothing and touched no announcement.
	stored, err := db.LanDiscoveryOf(context.Background(), dbgen.New(env.pool))
	if err != nil {
		t.Fatalf("read the switch: %v", err)
	}
	if !stored {
		t.Fatal("a refused save changed the switch")
	}
	if got := env.announce.calls(); len(got) != 0 {
		t.Fatalf("announcer calls after refused saves = %v, want none", got)
	}
}

// TestLanDiscoverySettingsWithoutAnnouncer pins the nil-safe wiring: a
// process with no announcer still stores and serves the switch.
func TestLanDiscoverySettingsWithoutAnnouncer(t *testing.T) {
	pool := newSetupEnv(t)
	router := NewRouter(&Deps{
		Pool:    pool,
		Version: testVersion,
		Logger:  slog.New(slog.NewTextHandler(io.Discard, nil)),
	})
	rec := postAdmin(t, router, createAdminBody(t, "ada@example.com", testPassword, nil))
	if rec.Code != http.StatusCreated {
		t.Fatalf("create admin: status = %d, want %d", rec.Code, http.StatusCreated)
	}
	cookie, _ := loginCookie(t, router, "ada@example.com", testPassword, "lan-nil-tests")

	env := &lanEnv{router: router, pool: pool, cookie: cookie}
	saved := env.do(t, http.MethodPut, "/api/v1/admin/settings/lan-discovery", `{"enabled":false}`, cookie)
	if saved.Code != http.StatusOK {
		t.Fatalf("put without an announcer: status = %d, want %d (body %q)", saved.Code, http.StatusOK, saved.Body.String())
	}
	stored, err := db.LanDiscoveryOf(context.Background(), dbgen.New(pool))
	if err != nil {
		t.Fatalf("read the switch: %v", err)
	}
	if stored {
		t.Fatal("the switch did not persist without an announcer")
	}
}
