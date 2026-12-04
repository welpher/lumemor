package db

import (
	"strings"
	"testing"

	"github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"

	"github.com/welpher/lumemor/server/internal/db/dbtest"
	"github.com/welpher/lumemor/server/migrations"
)

// coverSampleDownTarget is the version the down targets: the one BELOW
// the cover-sample migration (00029), so the downgrade runs that
// migration's own down and nothing later. The cancelled job state
// (00028) sits below it and is untouched.
const coverSampleDownTarget = 28

// TestCoverSampleMigration pins A5: the one-time fold keeps each
// album's LATEST week, renames the store and its week column, and
// re-keys the table on the album alone. It also pins the Down's honest
// limit -- the shape is restored, the earlier weeks are not (they were
// unreadable by design), and the restored table carries exactly the
// group the fold kept.
func TestCoverSampleMigration(t *testing.T) {
	pool := dbtest.New(t)
	ctx := t.Context()
	if err := Migrate(ctx, pool); err != nil {
		t.Fatalf("Migrate() error = %v", err)
	}

	var owner string
	if err := pool.QueryRow(ctx, `
		INSERT INTO users (id, name, email, password_hash)
		VALUES (gen_random_uuid(), 'Cover', 'cover@migration.invalid', 'x')
		RETURNING id::text`).Scan(&owner); err != nil {
		t.Fatalf("insert the fixture owner: %v", err)
	}

	// Two albums' worth of history is what the fold reads, so the rows
	// must be written UNDER THE OLD SHAPE: down the migration first,
	// insert the weekly groups, then up again.
	sqlDB := stdlib.OpenDBFromPool(pool)
	defer func() { _ = sqlDB.Close() }()
	goose.SetBaseFS(migrations.FS)
	goose.SetLogger(goose.NopLogger())
	if err := goose.SetDialect("postgres"); err != nil {
		t.Fatalf("set goose dialect: %v", err)
	}
	if err := goose.DownToContext(ctx, sqlDB, ".", coverSampleDownTarget); err != nil {
		t.Fatalf("goose down to %d: %v", coverSampleDownTarget, err)
	}

	type frameRow struct {
		week     string
		position int
	}
	seedAlbum := func(title string, rows []frameRow) (string, []string) {
		t.Helper()
		var albumID string
		if err := pool.QueryRow(ctx, `
			INSERT INTO albums (id, owner_id, title, type)
			VALUES (gen_random_uuid(), $1, $2, 'memory')
			RETURNING id::text`, owner, title).Scan(&albumID); err != nil {
			t.Fatalf("insert album %s: %v", title, err)
		}
		ids := make([]string, 0, len(rows))
		for index, row := range rows {
			var assetID string
			if err := pool.QueryRow(ctx, `
				INSERT INTO assets (
					id, owner_id, storage_kind, file_path, checksum, original_filename,
					file_size, mime_type, media_kind, width, height, taken_at,
					taken_at_source, pending_jobs
				) VALUES (gen_random_uuid(), $1, 'blob', $2, $2, $2, 10,
					'image/jpeg', 'image', 0, 0, now(), 'import', 0)
				RETURNING id::text`, owner, title+"-"+string(rune('a'+index))).Scan(&assetID); err != nil {
				t.Fatalf("insert asset %d of %s: %v", index, title, err)
			}
			if _, err := pool.Exec(ctx,
				"INSERT INTO album_items (album_id, asset_id, added_by) VALUES ($1, $2, $3)",
				albumID, assetID, owner); err != nil {
				t.Fatalf("insert membership %d of %s: %v", index, title, err)
			}
			if _, err := pool.Exec(ctx,
				"INSERT INTO album_cover_week_picks (album_id, iso_week, position, asset_id) VALUES ($1, $2, $3, $4)",
				albumID, row.week, row.position, assetID); err != nil {
				t.Fatalf("insert week row %d of %s: %v", index, title, err)
			}
			ids = append(ids, assetID)
		}
		return albumID, ids
	}

	// Album one: two weeks of history, the later week holding four
	// frames. Album two: a single older week.
	turnedAlbum, turnedIDs := seedAlbum("Turned", []frameRow{
		{week: "2026-W45", position: 0},
		{week: "2026-W45", position: 1},
		{week: "2026-W46", position: 0},
		{week: "2026-W46", position: 1},
		{week: "2026-W46", position: 2},
		{week: "2026-W46", position: 3},
	})
	staleAlbum, staleIDs := seedAlbum("Stale", []frameRow{
		{week: "2026-W40", position: 0},
		{week: "2026-W40", position: 1},
	})

	// The up applies the fold.
	if err := goose.UpContext(ctx, sqlDB, "."); err != nil {
		t.Fatalf("goose up: %v", err)
	}

	// The table is renamed, its column is `sampled_week`, and the old
	// name is gone.
	var renamed, oldGone bool
	if err := pool.QueryRow(ctx, `
		SELECT to_regclass('public.album_cover_sample_picks') IS NOT NULL,
		       to_regclass('public.album_cover_week_picks') IS NULL`).Scan(&renamed, &oldGone); err != nil {
		t.Fatalf("inspect the table names: %v", err)
	}
	if !renamed || !oldGone {
		t.Fatalf("table rename = (sample %v, old gone %v), want both", renamed, oldGone)
	}
	var column string
	if err := pool.QueryRow(ctx, `
		SELECT column_name FROM information_schema.columns
		WHERE table_name = 'album_cover_sample_picks' AND column_name IN ('iso_week', 'sampled_week')`).
		Scan(&column); err != nil {
		t.Fatalf("inspect the week column: %v", err)
	}
	if column != "sampled_week" {
		t.Errorf("week column = %s, want sampled_week", column)
	}

	// The fold: the turned album keeps ONLY its latest week's four
	// rows, the stale album keeps its lone group untouched.
	assertRows := func(albumID, week string, count int) {
		t.Helper()
		var rows int
		if err := pool.QueryRow(ctx,
			"SELECT count(*) FROM album_cover_sample_picks WHERE album_id = $1", albumID).Scan(&rows); err != nil {
			t.Fatalf("count the kept rows: %v", err)
		}
		if rows != count {
			t.Errorf("kept rows of %s = %d, want %d", albumID, rows, count)
		}
		var weeks int
		if err := pool.QueryRow(ctx,
			"SELECT count(*) FROM album_cover_sample_picks WHERE album_id = $1 AND sampled_week = $2",
			albumID, week).Scan(&weeks); err != nil {
			t.Fatalf("count the kept week: %v", err)
		}
		if weeks != count {
			t.Errorf("rows stamped %s = %d, want %d", week, weeks, count)
		}
	}
	assertRows(turnedAlbum, "2026-W46", 4)
	assertRows(staleAlbum, "2026-W40", 2)

	// The keys rode the rename: the primary key is the album and the
	// position, and the album/asset pair is unique. The constraint
	// definitions are read rather than matched by name (the rename
	// keeps the old names), and `position` is a quoted identifier
	// there, so the assertions match on the columns they name.
	rows, err := pool.Query(ctx, `
		SELECT pg_get_constraintdef(oid)
		FROM pg_constraint
		WHERE conrelid = 'album_cover_sample_picks'::regclass
		  AND contype IN ('p', 'u')`)
	if err != nil {
		t.Fatalf("read the constraints: %v", err)
	}
	defer rows.Close()
	var definitions []string
	for rows.Next() {
		var definition string
		if err := rows.Scan(&definition); err != nil {
			t.Fatalf("scan a constraint: %v", err)
		}
		definitions = append(definitions, definition)
	}
	if err := rows.Err(); err != nil {
		t.Fatalf("iterate the constraints: %v", err)
	}
	var hasPositionKey, hasAssetKey bool
	for _, definition := range definitions {
		if strings.HasPrefix(definition, "PRIMARY KEY (album_id,") && strings.Contains(definition, "position") {
			hasPositionKey = true
		}
		if strings.HasPrefix(definition, "UNIQUE (album_id, asset_id)") {
			hasAssetKey = true
		}
	}
	if !hasPositionKey || !hasAssetKey {
		t.Errorf("constraints = %v, want a primary key on (album_id, position) and a unique (album_id, asset_id)",
			definitions)
	}

	// No constraint on the store may still be named after the retired
	// table: the rename would otherwise leave the schema talking about
	// a table that no longer exists.
	var staleName string
	if err := pool.QueryRow(ctx, `
		SELECT coalesce(min(conname), '')
		FROM pg_constraint
		WHERE conrelid = 'album_cover_sample_picks'::regclass
		  AND conname LIKE 'album_cover_week_picks%'`).Scan(&staleName); err != nil {
		t.Fatalf("read the constraint names: %v", err)
	}
	if staleName != "" {
		t.Errorf("constraint %q still carries the retired table's name", staleName)
	}

	// The Down restores the shape over the CURRENT group only: the
	// turned album's four rows come back labelled with the week they
	// were sampled in, and the dropped week does not reappear.
	if err := goose.DownToContext(ctx, sqlDB, ".", coverSampleDownTarget); err != nil {
		t.Fatalf("goose down: %v", err)
	}
	var restored int
	if err := pool.QueryRow(ctx,
		"SELECT count(*) FROM album_cover_week_picks WHERE album_id = $1 AND iso_week = '2026-W46'",
		turnedAlbum).Scan(&restored); err != nil {
		t.Fatalf("count the restored rows: %v", err)
	}
	if restored != 4 {
		t.Errorf("restored rows = %d, want 4 (the group the fold kept)", restored)
	}
	var recovered int
	if err := pool.QueryRow(ctx,
		"SELECT count(*) FROM album_cover_week_picks WHERE album_id = $1 AND iso_week = '2026-W45'",
		turnedAlbum).Scan(&recovered); err != nil {
		t.Fatalf("count the older week: %v", err)
	}
	if recovered != 0 {
		t.Errorf("rows of the dropped week after the down = %d, want 0 (unrecoverable by design)", recovered)
	}
	if len(turnedIDs) != 6 || len(staleIDs) != 2 {
		t.Errorf("fixture shape drifted: (%d, %d) ids", len(turnedIDs), len(staleIDs))
	}

	// The up again: the pair is a round trip on the current group.
	if err := goose.UpContext(ctx, sqlDB, "."); err != nil {
		t.Fatalf("goose up after the down: %v", err)
	}
	assertRows(turnedAlbum, "2026-W46", 4)
}
