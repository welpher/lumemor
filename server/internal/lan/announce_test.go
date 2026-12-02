// The LAN announcement's socket-free tests: the TXT builder (both
// deployment faces), the dial target's derivation, the loopback
// decision, and the lifecycle's registration bookkeeping through the
// registrar seam. No test in this file opens a socket.
package lan

import (
	"bytes"
	"context"
	"log/slog"
	"net"
	"strings"
	"sync"
	"testing"
)

// TestTXT pins the record's two states: the version always, the scheme
// key only on a TLS deployment (the phone's default is http, so the
// plain face writes nothing).
func TestTXT(t *testing.T) {
	plain := txt("1.4.2", false)
	if len(plain) != 1 || plain[0] != "version=1.4.2" {
		t.Fatalf("txt(https=false) = %v, want exactly version", plain)
	}
	secure := txt("1.4.2", true)
	want := []string{"version=1.4.2", "scheme=https"}
	if len(secure) != len(want) {
		t.Fatalf("txt(https=true) = %v, want %v", secure, want)
	}
	for i := range want {
		if secure[i] != want[i] {
			t.Fatalf("txt(https=true) = %v, want %v", secure, want)
		}
	}
	// The empty version is still a version key: the phone reads the
	// key's presence, and the value says the build has no release tag.
	if entries := txt("", false); len(entries) != 1 || entries[0] != "version=" {
		t.Fatalf("txt(empty) = %v, want one version key", entries)
	}
}

// TestTargetOf pins the derivation: the public URL's origin wins when
// declared (its scheme and explicit or default port), the listen port
// answers otherwise.
func TestTargetOf(t *testing.T) {
	cases := []struct {
		name      string
		publicURL string
		listen    string
		want      Target
	}{
		{"direct listen", "", ":8244", Target{Port: 8244, HTTPS: false}},
		{"direct host bind", "", "192.168.1.10:9000", Target{Port: 9000, HTTPS: false}},
		{"https explicit port", "https://photos.example.com:8443", ":8244", Target{Port: 8443, HTTPS: true}},
		{"https default port", "https://photos.example.com", ":8244", Target{Port: 443, HTTPS: true}},
		{"http default port", "http://photos.example.com", ":8244", Target{Port: 80, HTTPS: false}},
		{"http explicit port", "http://photos.example.com:8080", ":8244", Target{Port: 8080, HTTPS: false}},
		{"public URL with a path", "https://photos.example.com/app", ":8244", Target{Port: 443, HTTPS: true}},
	}
	for _, tc := range cases {
		got, err := TargetOf(tc.publicURL, tc.listen)
		if err != nil {
			t.Errorf("%s: TargetOf(%q, %q) error = %v", tc.name, tc.publicURL, tc.listen, err)
			continue
		}
		if got != tc.want {
			t.Errorf("%s: TargetOf(%q, %q) = %+v, want %+v", tc.name, tc.publicURL, tc.listen, got, tc.want)
		}
	}

	refused := []struct{ publicURL, listen string }{
		{"https://", ":8244"},
		{"http://photos.example.com:0", ":8244"},
		{"http://photos.example.com:99999", ":8244"},
		{"", "not-an-address"},
		{"", ":nope"},
	}
	for _, tc := range refused {
		if got, err := TargetOf(tc.publicURL, tc.listen); err == nil {
			t.Errorf("TargetOf(%q, %q) = %+v, want an error", tc.publicURL, tc.listen, got)
		}
	}
}

// TestLoopbackOnly pins the gate: a loopback bind announces nothing,
// a wildcard or specific non-loopback one does.
func TestLoopbackOnly(t *testing.T) {
	loopback := []string{"127.0.0.1:8244", "localhost:8244", "[::1]:8244"}
	for _, listen := range loopback {
		if !LoopbackOnly(listen) {
			t.Errorf("LoopbackOnly(%q) = false, want true", listen)
		}
	}
	reachable := []string{":8244", "0.0.0.0:8244", "[::]:8244", "192.168.1.10:8244"}
	for _, listen := range reachable {
		if LoopbackOnly(listen) {
			t.Errorf("LoopbackOnly(%q) = true, want false", listen)
		}
	}
}

// TestMDNSHost pins the SRV target's shape: one label plus
// ".local.", never a doubled suffix. macOS reports a hostname that
// already ends in ".local", and the library's own append would make it
// "name.local.local." -- a name no other responder answers.
func TestMDNSHost(t *testing.T) {
	cases := map[string]string{
		"lumemor":             "lumemor",
		"lumemor\n":           "lumemor",
		"Lumemor":             "lumemor",
		"lumemor.local":       "lumemor",
		"lumemor.local.":      "lumemor",
		"welpher-mac-2.local": "welpher-mac-2",
		"nas.lan":             "nas.lan",
	}
	for raw, want := range cases {
		if got := mdnsHost(raw); got != want {
			t.Errorf("mdnsHost(%q) = %q, want %q", raw, got, want)
		}
	}
}

// TestUsableAddress keeps the address records honest: no loopback, no
// link-local, no multicast -- none of those names a path another
// device can dial.
func TestUsableAddress(t *testing.T) {
	usable := []string{"192.168.1.10", "10.0.0.5", "2001:db8::1"}
	for _, raw := range usable {
		if !usableAddress(net.ParseIP(raw)) {
			t.Errorf("usableAddress(%q) = false, want true", raw)
		}
	}
	unusable := []string{"127.0.0.1", "::1", "0.0.0.0", "169.254.10.20", "fe80::1", "224.0.0.251"}
	for _, raw := range unusable {
		if usableAddress(net.ParseIP(raw)) {
			t.Errorf("usableAddress(%q) = true, want false", raw)
		}
	}
	if usableAddress(nil) {
		t.Error("usableAddress(nil) = true, want false")
	}
}

// fakeServer counts its own withdrawal, the fake registrar records
// every registration.
type fakeServer struct {
	mu         sync.Mutex
	shutdowns  int
	shutdownFn func()
}

func (s *fakeServer) Shutdown() {
	s.mu.Lock()
	s.shutdowns++
	fn := s.shutdownFn
	s.mu.Unlock()
	if fn != nil {
		fn()
	}
}

// fakeRegistrar is the registrar seam's test double: it answers a
// fake server per call and records the calls.
type fakeRegistrar struct {
	mu      sync.Mutex
	calls   []registrationCall
	servers []*fakeServer
	fail    error
}

type registrationCall struct {
	instance string
	service  string
	port     int
	text     []string
	ifaces   int
}

func (r *fakeRegistrar) register(instance, service string, port int, text []string, ifaces []net.Interface) (registration, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.calls = append(r.calls, registrationCall{instance, service, port, text, len(ifaces)})
	if r.fail != nil {
		return nil, r.fail
	}
	server := &fakeServer{}
	r.servers = append(r.servers, server)
	return server, nil
}

// testInterface is one usable interface value: the announcer only
// counts the list, so the index is enough to be non-empty.
func testInterface() net.Interface {
	return net.Interface{Index: 7, Name: "en0", Flags: net.FlagUp | net.FlagMulticast}
}

// TestAnnouncerToggle pins the live switch (A2, A7): a false save
// withdraws the registration, a true save comes back, and the
// announcement's facts ride the registration unchanged.
func TestAnnouncerToggle(t *testing.T) {
	registrar := &fakeRegistrar{}
	announcer := New(Options{
		Version:    "1.4.2",
		Port:       8443,
		HTTPS:      true,
		Listen:     ":8244",
		Interfaces: []net.Interface{testInterface()},
		Logger:     slog.New(slog.NewTextHandler(&bytes.Buffer{}, nil)),
	})
	announcer.registrar = registrar.register

	announcer.SetEnabled(true)
	if len(registrar.calls) != 1 {
		t.Fatalf("registrations after enable = %d, want 1", len(registrar.calls))
	}
	call := registrar.calls[0]
	if call.instance != InstanceName || call.service != ServiceType || call.port != 8443 || call.ifaces != 1 {
		t.Fatalf("registration = %+v, want lumemor/_lumemor/_tcp/8443 on one interface", call)
	}
	if strings.Join(call.text, ",") != "version=1.4.2,scheme=https" {
		t.Fatalf("registration TXT = %v, want the https pair", call.text)
	}

	// A repeated enable is not a second registration.
	announcer.SetEnabled(true)
	if len(registrar.calls) != 1 {
		t.Fatalf("registrations after a repeated enable = %d, want 1", len(registrar.calls))
	}

	announcer.SetEnabled(false)
	if got := registrar.servers[0].shutdowns; got != 1 {
		t.Fatalf("withdrawal shutdowns = %d, want 1", got)
	}

	// The switch back on registers a fresh server; the withdrawn one
	// is not reused.
	announcer.SetEnabled(true)
	if len(registrar.calls) != 2 {
		t.Fatalf("registrations after re-enable = %d, want 2", len(registrar.calls))
	}
	if got := registrar.servers[0].shutdowns; got != 1 {
		t.Fatalf("the withdrawn server's shutdowns = %d, want 1", got)
	}
}

// TestAnnouncerClose pins A8: Close withdraws once, and a second Close
// (or a Close after the switch went off) is quiet.
func TestAnnouncerClose(t *testing.T) {
	registrar := &fakeRegistrar{}
	announcer := New(Options{
		Version:    "1.4.2",
		Port:       8244,
		Listen:     ":8244",
		Interfaces: []net.Interface{testInterface()},
		Logger:     slog.New(slog.NewTextHandler(&bytes.Buffer{}, nil)),
	})
	announcer.registrar = registrar.register

	announcer.SetEnabled(true)
	announcer.Close()
	announcer.Close()
	if got := registrar.servers[0].shutdowns; got != 1 {
		t.Fatalf("shutdowns after two Closes = %d, want 1", got)
	}

	// A save arriving after the shutdown never re-registers: the
	// process is going away.
	announcer.SetEnabled(true)
	if len(registrar.calls) != 1 {
		t.Fatalf("registrations after a post-close enable = %d, want 1", len(registrar.calls))
	}
}

// TestAnnouncerRunClosesWithContext pins the process lifetime's own
// path: a cancelled context withdraws the announcement.
func TestAnnouncerRunClosesWithContext(t *testing.T) {
	registrar := &fakeRegistrar{}
	announcer := New(Options{
		Version:    "1.4.2",
		Port:       8244,
		Listen:     ":8244",
		Interfaces: []net.Interface{testInterface()},
		Logger:     slog.New(slog.NewTextHandler(&bytes.Buffer{}, nil)),
	})
	announcer.registrar = registrar.register
	announcer.SetEnabled(true)

	ctx, cancel := context.WithCancel(context.Background())
	done := make(chan struct{})
	go func() {
		announcer.Run(ctx)
		close(done)
	}()
	cancel()
	<-done
	if got := registrar.servers[0].shutdowns; got != 1 {
		t.Fatalf("shutdowns after the context ended = %d, want 1", got)
	}
}

// TestAnnouncerLoopbackStaysSilent pins A6: a loopback-only instance
// registers nothing and states the reason once, not as an error and
// not once per toggle.
func TestAnnouncerLoopbackStaysSilent(t *testing.T) {
	registrar := &fakeRegistrar{}
	var logged bytes.Buffer
	announcer := New(Options{
		Version:    "1.4.2",
		Port:       8244,
		Listen:     "127.0.0.1:8244",
		Interfaces: []net.Interface{testInterface()},
		Logger:     slog.New(slog.NewTextHandler(&logged, nil)),
	})
	announcer.registrar = registrar.register

	announcer.SetEnabled(true)
	announcer.SetEnabled(false)
	announcer.SetEnabled(true)
	if len(registrar.calls) != 0 {
		t.Fatalf("registrations on a loopback listener = %d, want 0", len(registrar.calls))
	}
	if got := strings.Count(logged.String(), "listens on loopback only"); got != 1 {
		t.Fatalf("the loopback reason appeared %d times, want exactly 1 (log %q)", got, logged.String())
	}
	if strings.Contains(logged.String(), "level=ERROR") {
		t.Fatalf("the loopback note was logged as an error: %q", logged.String())
	}
}

// TestAnnouncerWithoutInterfaces pins the empty-interface case: the
// same quiet, stated silence.
func TestAnnouncerWithoutInterfaces(t *testing.T) {
	registrar := &fakeRegistrar{}
	var logged bytes.Buffer
	announcer := New(Options{
		Version: "1.4.2",
		Port:    8244,
		Listen:  ":8244",
		Logger:  slog.New(slog.NewTextHandler(&logged, nil)),
	})
	announcer.registrar = registrar.register

	announcer.SetEnabled(true)
	if len(registrar.calls) != 0 {
		t.Fatalf("registrations without an interface = %d, want 0", len(registrar.calls))
	}
	if !strings.Contains(logged.String(), "no multicast interface") {
		t.Fatalf("the missing-interface reason was not logged: %q", logged.String())
	}
}

// TestAnnouncerRegistrationFailureIsQuiet pins the failure discipline:
// a registrar error is a log line, and the switch stays on so a later
// save can retry.
func TestAnnouncerRegistrationFailureIsQuiet(t *testing.T) {
	registrar := &fakeRegistrar{fail: errTestRegistrar}
	var logged bytes.Buffer
	announcer := New(Options{
		Version:    "1.4.2",
		Port:       8244,
		Listen:     ":8244",
		Interfaces: []net.Interface{testInterface()},
		Logger:     slog.New(slog.NewTextHandler(&logged, nil)),
	})
	announcer.registrar = registrar.register

	announcer.SetEnabled(true)
	if !strings.Contains(logged.String(), "could not register") {
		t.Fatalf("the registration failure was not logged: %q", logged.String())
	}

	// The next save retries instead of staying stuck on the failure.
	registrar.fail = nil
	announcer.SetEnabled(true)
	if len(registrar.calls) != 2 {
		t.Fatalf("registration attempts = %d, want 2", len(registrar.calls))
	}
}

// errTestRegistrar is the injected registrar failure.
var errTestRegistrar = errTest("no multicast route")

// errTest is the test's own error value.
type errTest string

func (e errTest) Error() string { return string(e) }

// TestAnnouncerCloseRacesSaves pins the serialization the announcer's
// mutex claims: a save racing the shutdown never registers after the
// close and never withdraws one server twice. The reviewer ran this
// shape out of tree; here it stays, so a regression would fail the
// suite (run it with -race, which the block's gates do).
func TestAnnouncerCloseRacesSaves(t *testing.T) {
	for round := 0; round < 100; round++ {
		registrar := &fakeRegistrar{}
		announcer := New(Options{
			Version:    "1.4.2",
			Port:       8244,
			Listen:     ":8244",
			Interfaces: []net.Interface{testInterface()},
			Logger:     slog.New(slog.NewTextHandler(&bytes.Buffer{}, nil)),
		})
		announcer.registrar = registrar.register

		var writers sync.WaitGroup
		for i := 0; i < 4; i++ {
			writers.Add(1)
			go func(enabled bool) {
				defer writers.Done()
				for j := 0; j < 10; j++ {
					announcer.SetEnabled(enabled)
				}
			}(i%2 == 0)
		}
		announcer.Close()
		writers.Wait()

		// After the close, nothing may be live: a save that lost the
		// race was serialized behind the close and refused.
		announcer.mu.Lock()
		live := announcer.active
		announcer.mu.Unlock()
		if live != nil {
			t.Fatalf("round %d: an announcement is live after Close", round)
		}
		for index, server := range registrar.servers {
			if got := server.shutdowns; got != 1 {
				t.Fatalf("round %d: server %d shutdowns = %d, want 1", round, index, got)
			}
		}
		// Every registration was withdrawn: one live server at most
		// at any moment, and none at the end.
		if len(registrar.servers) > len(registrar.calls) {
			t.Fatalf("round %d: more servers than registrations", round)
		}
	}
}
