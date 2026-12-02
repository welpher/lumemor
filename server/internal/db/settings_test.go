// The instance settings' storage leaves: the map's tile sources, and
// their compatibility facts -- an unwritten row and a row written
// before a field existed both read that field's zero value rather
// than fail or invent a source.
package db

import (
	"strings"
	"testing"

	"github.com/welpher/lumemor/server/internal/db/dbtest"
	dbgen "github.com/welpher/lumemor/server/internal/db/gen"
)

// TestTileSettingsRoundTrip pins the pair's write/read round-trip and
// the compatibility answers: no row and an old-shaped row both read
// as unconfigured, and the second save replaces both fields.
func TestTileSettingsRoundTrip(t *testing.T) {
	pool := dbtest.New(t)
	ctx := t.Context()
	if err := Migrate(ctx, pool); err != nil {
		t.Fatalf("Migrate() error = %v, want nil", err)
	}
	queries := dbgen.New(pool)

	// The shipped state: no row at all.
	unset, err := TileSettingsOf(ctx, queries)
	if err != nil {
		t.Fatalf("TileSettingsOf(unwritten) error = %v, want nil", err)
	}
	if unset != (TileSettings{}) {
		t.Fatalf("TileSettingsOf(unwritten) = %+v, want the zero pair", unset)
	}

	// A row written before the dark field existed: the dark style is
	// the struct's zero value, so the instance keeps one source for
	// both themes. Retired coordinate keys in the same old row are
	// ignored -- the library only ever stores WGS-84 now.
	if err := queries.SetInstanceSettingRaw(ctx, dbgen.SetInstanceSettingRawParams{
		Key:   TilesSettingsKey,
		Value: []byte(`{"tilejsonUrl":"https://tiles.example.net/osm/tilejson.json","gcj02":true,"darkGcj02":true}`),
	}); err != nil {
		t.Fatalf("write the old-shaped row: %v", err)
	}
	legacy, err := TileSettingsOf(ctx, queries)
	if err != nil {
		t.Fatalf("TileSettingsOf(old row) error = %v, want nil", err)
	}
	want := TileSettings{TileJSONURL: "https://tiles.example.net/osm/tilejson.json"}
	if legacy != want {
		t.Fatalf("TileSettingsOf(old row) = %+v, want %+v", legacy, want)
	}

	// The pair survives the round-trip verbatim.
	pair := TileSettings{
		TileJSONURL:     "https://tiles.example.net/osm/tilejson.json",
		DarkTileJSONURL: "https://tiles.example.net/osm-dark/tilejson.json",
	}
	if err := SaveTileSettings(ctx, queries, pair); err != nil {
		t.Fatalf("SaveTileSettings() error = %v, want nil", err)
	}
	saved, err := TileSettingsOf(ctx, queries)
	if err != nil {
		t.Fatalf("TileSettingsOf(saved) error = %v, want nil", err)
	}
	if saved != pair {
		t.Fatalf("TileSettingsOf(saved) = %+v, want %+v", saved, pair)
	}

	// The save replaces the document: clearing the dark style clears
	// it rather than leaving the old one behind, and the retired
	// coordinate keys do not survive the next write.
	if err := SaveTileSettings(ctx, queries, TileSettings{TileJSONURL: pair.TileJSONURL}); err != nil {
		t.Fatalf("SaveTileSettings(light only) error = %v, want nil", err)
	}
	cleared, err := TileSettingsOf(ctx, queries)
	if err != nil {
		t.Fatalf("TileSettingsOf(cleared) error = %v, want nil", err)
	}
	if cleared != (TileSettings{TileJSONURL: pair.TileJSONURL}) {
		t.Fatalf("TileSettingsOf(cleared) = %+v, want the light source alone", cleared)
	}
	raw, err := queries.GetInstanceSetting(ctx, TilesSettingsKey)
	if err != nil {
		t.Fatalf("read the saved row: %v", err)
	}
	if strings.Contains(string(raw), "gcj02") {
		t.Fatalf("saved row = %s, want the retired coordinate keys dropped", raw)
	}
}

// TestTileSettingsCorruptRowIsUnconfigured pins the corruption
// answer: a row that is not a JSON object reads as unconfigured with
// an error, never as a source the browser would load.
func TestTileSettingsCorruptRowIsUnconfigured(t *testing.T) {
	pool := dbtest.New(t)
	ctx := t.Context()
	if err := Migrate(ctx, pool); err != nil {
		t.Fatalf("Migrate() error = %v, want nil", err)
	}
	queries := dbgen.New(pool)
	if err := queries.SetInstanceSettingRaw(ctx, dbgen.SetInstanceSettingRawParams{
		Key:   TilesSettingsKey,
		Value: []byte(`[1,2,3]`),
	}); err != nil {
		t.Fatalf("write the corrupt row: %v", err)
	}
	settings, err := TileSettingsOf(ctx, queries)
	if err == nil {
		t.Fatal("TileSettingsOf(corrupt row) error = nil, want the corruption reported")
	}
	if settings != (TileSettings{}) {
		t.Fatalf("TileSettingsOf(corrupt row) = %+v, want the zero pair", settings)
	}
}

// TestLanDiscoverySwitch pins the LAN announcement's one truth (A1):
// a missing row reads as on, the pair round-trips both values, and a
// corrupt row answers the default with the corruption reported.
func TestLanDiscoverySwitch(t *testing.T) {
	pool := dbtest.New(t)
	ctx := t.Context()
	if err := Migrate(ctx, pool); err != nil {
		t.Fatalf("Migrate() error = %v, want nil", err)
	}
	queries := dbgen.New(pool)

	// The shipped state: no row at all.
	enabled, err := LanDiscoveryOf(ctx, queries)
	if err != nil {
		t.Fatalf("LanDiscoveryOf(unwritten) error = %v, want nil", err)
	}
	if !enabled {
		t.Fatal("LanDiscoveryOf(unwritten) = false, want the default (on)")
	}

	// The pair round-trips both values.
	for _, want := range []bool{false, true} {
		if err := SetLanDiscovery(ctx, queries, want); err != nil {
			t.Fatalf("SetLanDiscovery(%v) error = %v", want, err)
		}
		got, err := LanDiscoveryOf(ctx, queries)
		if err != nil {
			t.Fatalf("LanDiscoveryOf(after %v) error = %v", want, err)
		}
		if got != want {
			t.Fatalf("LanDiscoveryOf(after %v) = %v", want, got)
		}
	}

	// A row that is not a boolean reads as the default, with the
	// corruption reported for the caller's log line.
	if err := queries.SetInstanceSettingRaw(ctx, dbgen.SetInstanceSettingRawParams{
		Key:   LanDiscoveryKey,
		Value: []byte(`"sometimes"`),
	}); err != nil {
		t.Fatalf("write the corrupt row: %v", err)
	}
	enabled, err = LanDiscoveryOf(ctx, queries)
	if err == nil {
		t.Fatal("LanDiscoveryOf(corrupt row) error = nil, want the corruption reported")
	}
	if !enabled {
		t.Fatalf("LanDiscoveryOf(corrupt row) = false, want the default (on)")
	}
}
