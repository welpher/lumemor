// The LAN discovery switch's admin pair (E46): GET and PUT
// /admin/settings/lan-discovery over the instance_settings row the
// boot and the announcer both read. The pair mirrors
// admin/settings/update-check in shape, permission and error
// handling -- the admin group's requireSession + requireAdmin guard
// answers 403 before any handler runs, an unparseable body answers 400
// VALIDATION_FAILED, and no error code is invented for either.
package api

import (
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"strings"

	apigen "github.com/welpher/lumemor/server/internal/api/gen"
	"github.com/welpher/lumemor/server/internal/db"
)

// GetLanDiscoverySettings implements GET
// /api/v1/admin/settings/lan-discovery: the mDNS announcement's
// switch. The accessor's corrupt-row discipline (the default, with the
// corruption logged) keeps the read honest over a row the save should
// have kept boolean.
func (s *server) GetLanDiscoverySettings(w http.ResponseWriter, r *http.Request) {
	if _, ok := authFrom(r.Context()); !ok {
		s.rejectUnauthenticated(w)
		return
	}
	enabled, err := db.LanDiscoveryOf(r.Context(), s.queries)
	if err != nil {
		s.logger.Error("read the LAN discovery setting; answering the default", "error", err)
	}
	s.writeJSON(w, http.StatusOK, apigen.LanDiscoverySettings{Enabled: enabled})
}

// UpdateLanDiscoverySettings implements PUT
// /api/v1/admin/settings/lan-discovery: validate the one field,
// persist it, then apply it to the running announcement. `enabled` is
// contract-required: an omitted value would decode as false and
// silently switch discovery off. The announcement follows the saved
// row in the same request -- no restart, and a failed write touches
// nothing.
func (s *server) UpdateLanDiscoverySettings(w http.ResponseWriter, r *http.Request) {
	if _, ok := authFrom(r.Context()); !ok {
		s.rejectUnauthenticated(w)
		return
	}
	body, err := io.ReadAll(r.Body)
	if err != nil {
		s.writeValidationIssues(w, "request body could not be read",
			issueMalformedBody("request body could not be read"))
		return
	}
	var req apigen.LanDiscoverySettings
	if err := json.Unmarshal(body, &req); err != nil {
		s.writeBodyDecodeError(w, err)
		return
	}
	var presence map[string]json.RawMessage
	_ = json.Unmarshal(body, &presence)
	if missing := missingFields(presence, "enabled"); len(missing) > 0 {
		s.writeValidationIssues(w, fmt.Sprintf("required fields missing: %s", strings.Join(missing, ", ")),
			issuesOn(missing, apigen.Required, "required field missing")...)
		return
	}
	if err := db.SetLanDiscovery(r.Context(), s.queries, req.Enabled); err != nil {
		s.internalError(w, r, "save the LAN discovery setting", err)
		return
	}
	// The applied state follows the saved one. A process without an
	// announcer (a test, a wiring order) stores the switch and
	// announces nothing -- nil-safe by design, the same posture a
	// loopback-only listener has.
	if s.lanAnnounce != nil {
		s.lanAnnounce.SetEnabled(req.Enabled)
	}
	s.writeJSON(w, http.StatusOK, apigen.LanDiscoverySettings{Enabled: req.Enabled})
}
