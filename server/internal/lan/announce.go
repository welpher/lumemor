// Package lan announces the instance on the local network over mDNS,
// the mobile app's pairing main path: the phone browses
// _lumemor._tcp and dials the address the SRV record names.
//
// THE DISCIPLINE (what the announcement is and is never):
//
//   - The TXT record carries two keys at most: the build version
//     always, and scheme=https only on a TLS deployment. There is no
//     instance name, no library identifier, no account and no photo
//     fact: the announcement says "a lumemor is here" and nothing
//     else.
//   - The port is the one a phone should dial: the public URL's when
//     the deployment declares one, the listen port otherwise.
//   - The instance switch (instance_settings' lan_discovery row) is
//     the only truth. Turning it off withdraws the announcement
//     immediately; no restart is needed and no environment variable
//     opens or closes it.
//   - A loopback-only listener announces nothing: nothing on the
//     network could reach it. That is a quiet, stated state, not an
//     error.
//   - Every failure is a log line. The instance is fully usable with
//     discovery down; the manual address and the QR code remain.
//
// The announcement's mechanics (the TXT builder, the port and scheme
// derivation, the loopback decision) are pure functions so they are
// testable without opening a socket; the mDNS library sits behind the
// registrar seam the lifecycle calls.
package lan

import (
	"context"
	"fmt"
	"log/slog"
	"net"
	"net/url"
	"os"
	"strconv"
	"strings"
	"sync"

	"github.com/grandcat/zeroconf"
)

const (
	// ServiceType is the DNS-SD service the mobile app browses. The
	// domain is appended by the library (local.).
	ServiceType = "_lumemor._tcp"

	// InstanceName is the service instance's label. It is fixed: the
	// library performs no collision rename, so a second instance on the
	// same segment publishes the same service name (its SRV target and
	// port still differ -- a listing merges the two cards). The phone
	// falls back to this label when no friendly name is broadcast.
	InstanceName = "lumemor"

	// mdnsTTL is how long a peer may cache the records: the mDNS
	// default for a continuously announced service (120s), so a
	// withdrawn announcement fades out on the segment as fast as a
	// cache window allows.
	mdnsTTL = 120
)

// Target is where a phone should dial this instance.
type Target struct {
	// Port is the port the phone connects to.
	Port int
	// HTTPS reports whether the deployment answers over TLS. It is
	// the TXT scheme key's source.
	HTTPS bool
}

// TargetOf derives the dial target from the deployment's configuration.
//
// When the deployment declares a public URL, its origin is the one a
// phone can reach (a proxy-terminated TLS deployment's listen port is
// not the port the browser or the app uses), so its scheme and port
// win -- the port being the explicit one or the scheme's default.
// Without a public URL the instance is reached directly: the listen
// port, plain http.
func TargetOf(publicURL, listen string) (Target, error) {
	if declared := strings.TrimSpace(publicURL); declared != "" {
		parsed, err := url.Parse(declared)
		if err != nil {
			return Target{}, fmt.Errorf("lan: parse the public URL %q: %w", declared, err)
		}
		if parsed.Host == "" {
			return Target{}, fmt.Errorf("lan: public URL %q names no host", declared)
		}
		https := strings.EqualFold(parsed.Scheme, "https")
		port := parsed.Port()
		if port == "" {
			port = "80"
			if https {
				port = "443"
			}
		}
		number, err := strconv.Atoi(port)
		if err != nil || number <= 0 || number > 65535 {
			return Target{}, fmt.Errorf("lan: public URL %q names the invalid port %q", declared, port)
		}
		return Target{Port: number, HTTPS: https}, nil
	}

	_, port, err := net.SplitHostPort(listen)
	if err != nil {
		return Target{}, fmt.Errorf("lan: split the listen address %q: %w", listen, err)
	}
	number, err := strconv.Atoi(port)
	if err != nil || number <= 0 || number > 65535 {
		return Target{}, fmt.Errorf("lan: listen address %q names the invalid port %q", listen, port)
	}
	return Target{Port: number, HTTPS: false}, nil
}

// LoopbackOnly reports whether the listen address is a loopback host:
// the instance would announce itself to a network that cannot reach
// it.
func LoopbackOnly(listen string) bool {
	host, _, err := net.SplitHostPort(listen)
	if err != nil {
		host = listen
	}
	if host == "" {
		// A wildcard bind ("": every address) is reachable from the
		// segment.
		return false
	}
	if strings.EqualFold(host, "localhost") {
		return true
	}
	ip := net.ParseIP(host)
	return ip != nil && ip.IsLoopback()
}

// Interfaces answers the interfaces an announcement belongs to: the
// ones the mDNS library can carry it on (up, multicast-capable) minus
// loopback. An empty answer means the instance has no segment to
// announce on.
func Interfaces() []net.Interface {
	all, err := net.Interfaces()
	if err != nil {
		return nil
	}
	var usable []net.Interface
	for _, iface := range all {
		if iface.Flags&net.FlagUp == 0 || iface.Flags&net.FlagMulticast == 0 || iface.Flags&net.FlagLoopback != 0 {
			continue
		}
		usable = append(usable, iface)
	}
	return usable
}

// txt builds the announcement's TXT record: the build version always,
// and the scheme only when the deployment speaks TLS (a plain http
// deployment omits the key; the phone's default is http, so writing it
// would be noise).
func txt(version string, https bool) []string {
	entries := []string{"version=" + version}
	if https {
		entries = append(entries, "scheme=https")
	}
	return entries
}

// registration is one live announcement: the thing Close withdraws.
type registration interface {
	Shutdown()
}

// registrar registers one service instance on the given interfaces.
// It is the seam between the lifecycle and the mDNS library, so the
// lifecycle is testable with a fake and no socket.
type registrar func(instance, service string, port int, text []string, ifaces []net.Interface) (registration, error)

// mdnsHost normalizes the machine's hostname into the label the SRV
// target carries. The library appends ".local." itself and only skips
// the append when the name already ends with the domain IN ITS
// DOTLESS COMPARISON -- a hostname ending in ".local" (macOS reports
// one) would come out as "name.local.local.", a name no other
// responder on the segment answers. Trimming the dot and the suffix
// here keeps the target one everybody can resolve.
func mdnsHost(raw string) string {
	host := strings.TrimSpace(raw)
	host = strings.TrimSuffix(host, ".")
	host = strings.TrimSuffix(host, ".local")
	return strings.ToLower(host)
}

// usableAddress reports whether an interface address belongs in the
// announcement: a unicast, non-loopback, non-link-local address. A
// link-local IPv6 or a 169.254 IPv4 names no reachable path from
// another device, and a loopback address names this host alone.
func usableAddress(ip net.IP) bool {
	if ip == nil || ip.IsLoopback() || ip.IsUnspecified() ||
		ip.IsMulticast() || ip.IsLinkLocalUnicast() || ip.IsLinkLocalMulticast() {
		return false
	}
	return true
}

// addresses collects the announcement's address records from the
// interfaces it rides: what a phone resolves the SRV target to. The
// first address of each family leads (the library answers every
// query with the full list, so order only shapes a client's pick).
func addresses(ifaces []net.Interface) []string {
	var out []string
	seen := map[string]bool{}
	for _, iface := range ifaces {
		addrs, err := iface.Addrs()
		if err != nil {
			continue
		}
		for _, addr := range addrs {
			ipNet, ok := addr.(*net.IPNet)
			if !ok || !usableAddress(ipNet.IP) {
				continue
			}
			text := ipNet.IP.String()
			if seen[text] {
				continue
			}
			seen[text] = true
			out = append(out, text)
		}
	}
	return out
}

// registerMDNS is the production registrar: the mDNS server answering
// the segment's queries. The proxy form is the one that lets the host
// label and the address records come from here rather than from the
// library's own hostname guess (see mdnsHost).
func registerMDNS(instance, service string, port int, text []string, ifaces []net.Interface) (registration, error) {
	host, err := os.Hostname()
	if err != nil {
		return nil, fmt.Errorf("read the host name: %w", err)
	}
	ips := addresses(ifaces)
	if len(ips) == 0 {
		return nil, fmt.Errorf("no announceable address on %d interface(s)", len(ifaces))
	}
	server, err := zeroconf.RegisterProxy(instance, service, "local.", port, mdnsHost(host), ips, text, ifaces)
	if err != nil {
		return nil, err
	}
	server.TTL(mdnsTTL)
	return server, nil
}

// Options carries the announcer's dependencies and the announcement's
// own facts. The switch is NOT one of them: the instance's settings row
// alone decides, and SetEnabled is how it arrives.
type Options struct {
	// Version is the running build's version string, verbatim
	// (buildinfo.Version).
	Version string
	// Port is the port a phone should dial (TargetOf's answer).
	Port int
	// HTTPS reports whether the deployment answers over TLS
	// (TargetOf's answer).
	HTTPS bool
	// Listen is the address the HTTP server binds to. It decides the
	// loopback case only: a loopback-only instance announces
	// nothing.
	Listen string
	// Interfaces are the interfaces the announcement rides
	// (Interfaces' answer). Empty keeps it silent, stated once.
	Interfaces []net.Interface
	// Logger receives the lifecycle's lines; nil falls back to
	// slog.Default().
	Logger *slog.Logger
}

// Announcer owns the instance's announcement: it registers the service
// when the switch is on, withdraws it when the switch goes off, and
// answers the process lifetime.
type Announcer struct {
	logger    *slog.Logger
	version   string
	port      int
	https     bool
	listen    string
	ifaces    []net.Interface
	registrar registrar

	// mu serializes the switch and guards the registration: a PUT's
	// save and the shutdown path meet here, so this process never
	// registers twice at once and never withdraws a registration it
	// already dropped. (The library's own probe goroutine outlives
	// Shutdown by a few seconds and may still emit a goodbye plus one
	// stray announcement on the wire; nothing here can shorten that,
	// and the record's TTL is what makes it fade.)
	mu      sync.Mutex
	active  registration
	enabled bool
	closed  bool
	// notedSilent records the one line a loopback-only or
	// interface-less instance gets, so a toggle does not repeat it.
	notedSilent bool
}

// New builds an announcer under the options. It announces nothing until
// SetEnabled(true) arrives: the boot reads the settings row and hands
// it over through the same call a save uses.
func New(options Options) *Announcer {
	logger := options.Logger
	if logger == nil {
		logger = slog.Default()
	}
	ifaces := make([]net.Interface, len(options.Interfaces))
	copy(ifaces, options.Interfaces)
	return &Announcer{
		logger:    logger,
		version:   options.Version,
		port:      options.Port,
		https:     options.HTTPS,
		listen:    options.Listen,
		ifaces:    ifaces,
		registrar: registerMDNS,
	}
}

// Run keeps the announcement for the process lifetime: it returns when
// ctx is cancelled, withdrawing the registration on the way out.
func (a *Announcer) Run(ctx context.Context) {
	<-ctx.Done()
	a.Close()
}

// SetEnabled applies the instance switch: true announces, false
// withdraws. It is idempotent and serialized, so a repeated save is
// quiet and a save racing the shutdown cannot re-register.
func (a *Announcer) SetEnabled(enabled bool) {
	a.mu.Lock()
	defer a.mu.Unlock()
	a.enabled = enabled
	if enabled {
		a.registerLocked()
		return
	}
	a.withdrawLocked()
}

// Close withdraws the announcement and stops the announcer for good.
// It is idempotent.
func (a *Announcer) Close() {
	a.mu.Lock()
	defer a.mu.Unlock()
	a.closed = true
	a.withdrawLocked()
}

// registerLocked announces the service when it is wanted, possible and
// not already live. The reasons it is neither are stated once each.
func (a *Announcer) registerLocked() {
	if a.closed || !a.enabled || a.active != nil {
		return
	}
	if LoopbackOnly(a.listen) {
		a.noteSilentOnce("LAN discovery is on, but the server listens on loopback only; nothing is announced",
			"listen", a.listen)
		return
	}
	if len(a.ifaces) == 0 {
		a.noteSilentOnce("LAN discovery is on, but no multicast interface is available; nothing is announced")
		return
	}
	if a.port <= 0 {
		a.noteSilentOnce("LAN discovery is on, but no dialable port is known; nothing is announced",
			"port", a.port)
		return
	}
	server, err := a.registrar(InstanceName, ServiceType, a.port, txt(a.version, a.https), a.ifaces)
	if err != nil {
		// A failed registration is a quiet degradation: the manual
		// address and the QR code still pair devices.
		a.logger.Warn("LAN discovery could not register the mDNS service", "error", err)
		return
	}
	a.active = server
	a.logger.Info("LAN discovery announced",
		"service", ServiceType, "port", a.port, "https", a.https, "version", a.version)
}

// noteSilentOnce writes the instance's one "nothing is announced"
// line. A toggle re-enters the same state; the reason has not changed
// and repeating it would be noise.
func (a *Announcer) noteSilentOnce(message string, args ...any) {
	if a.notedSilent {
		return
	}
	a.notedSilent = true
	a.logger.Info(message, args...)
}

// withdrawLocked unregisters the live announcement, if any. The
// registration is dropped from the field BEFORE the shutdown, so a
// second withdrawal (SetEnabled(false) after Close, the shutdown path
// after both) never reaches the same server twice.
func (a *Announcer) withdrawLocked() {
	if a.active == nil {
		return
	}
	server := a.active
	a.active = nil
	server.Shutdown()
	a.logger.Info("LAN discovery withdrawn")
}

// ensure the production registration still satisfies the seam's
// interface at compile time.
var _ registration = (*zeroconf.Server)(nil)
