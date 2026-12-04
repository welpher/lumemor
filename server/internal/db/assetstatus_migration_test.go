package db

import (
	"testing"

	"github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"

	"github.com/welpher/lumemor/server/internal/db/dbtest"
	"github.com/welpher/lumemor/server/migrations"
)

// assetStatusDownTarget is the version the down targets: the one
// BELOW the status migration (00030), so the downgrade runs that
// migration's own down and nothing later.
const assetStatusDownTarget = 29

// TestAssetStatusMigrationBackfill pins the migration's three-way
// classification against rows written UNDER THE PRE-CHANGE SHAPE --
// which is the only shape the rule is correct against, so the rows
// must be seeded after a down to 00029 and before the up. The states
// the old code could produce are exactly these four:
//
//	live              no deletion mark
//	trashed (blob)    a deletion mark, in place, no record columns
//	trashed (extern)  a deletion mark, original_path and trash_path
//	                  written by the retired move semantics
//	missing (extern)  a deletion mark, no original_path -- the
//	                  rescan's vanish arm, whose CreateExternalAsset
//	                  never wrote that column
//
// A fifth row covers the ordering hazard the plan calls out: an
// external row the NEW code would delete (deletion mark,
// original_path set by the record-only write, no trash_path) must
// still classify as trashed, not missing -- the rule keys on
// original_path alone, so the trash_path's absence cannot flip it.
func TestAssetStatusMigrationBackfill(t *testing.T) {
	pool := dbtest.New(t)
	ctx := t.Context()
	if err := Migrate(ctx, pool); err != nil {
		t.Fatalf("Migrate() error = %v", err)
	}

	sqlDB := stdlib.OpenDBFromPool(pool)
	defer func() { _ = sqlDB.Close() }()
	goose.SetBaseFS(migrations.FS)
	goose.SetLogger(goose.NopLogger())
	if err := goose.SetDialect("postgres"); err != nil {
		t.Fatalf("set goose dialect: %v", err)
	}
	if err := goose.DownToContext(ctx, sqlDB, ".", assetStatusDownTarget); err != nil {
		t.Fatalf("goose down to %d: %v", assetStatusDownTarget, err)
	}

	var owner string
	if err := pool.QueryRow(ctx, `
		INSERT INTO users (id, name, email, password_hash)
		VALUES (gen_random_uuid(), 'Status', 'status@migration.invalid', 'x')
		RETURNING id::text`).Scan(&owner); err != nil {
		t.Fatalf("insert the fixture owner: %v", err)
	}

	// Under the old shape every row below is written without a status
	// column at all: the down dropped it.
	insert := func(kind, path, checksum string, deleted bool, originalPath, trashPath *string) string {
		t.Helper()
		var id string
		if err := pool.QueryRow(ctx, `
			INSERT INTO assets (
				id, owner_id, storage_kind, file_path, checksum, original_filename,
				file_size, mime_type, media_kind, width, height, taken_at,
				taken_at_source, pending_jobs, deleted_at, original_path, trash_path
			) VALUES (gen_random_uuid(), $1, $2::storage_kind, $3, $4, 'a.jpg', 10,
				'image/jpeg', 'image', 0, 0, now(), 'import', 0,
				CASE WHEN $5 THEN now() - interval '2 days' ELSE NULL END, $6, $7)
			RETURNING id::text`,
			owner, kind, path, checksum, deleted, originalPath, trashPath).Scan(&id); err != nil {
			t.Fatalf("insert the %s row %s: %v", kind, path, err)
		}
		return id
	}
	text := func(s string) *string { return &s }

	live := insert("blob", "originals/live.jpg", "sum-live", false, nil, nil)
	blobTrashed := insert("blob", "originals/trashed.jpg", "sum-blob-trashed", true, nil, nil)
	externalMoved := insert("external", "/srv/family/moved.jpg", "sum-external-moved", true,
		text("/srv/family/moved.jpg"), text("/data/trash/x/moved.jpg"))
	externalOrphan := insert("external", "/srv/family/gone.jpg", "sum-external-orphan", true, nil, nil)
	externalRecordOnly := insert("external", "/srv/family/new-delete.jpg", "sum-external-new", true,
		text("/srv/family/new-delete.jpg"), nil)

	// The up applies the backfill.
	if err := goose.UpContext(ctx, sqlDB, "."); err != nil {
		t.Fatalf("goose up: %v", err)
	}

	want := map[string]string{
		live:               "live",
		blobTrashed:        "trashed",
		externalMoved:      "trashed",
		externalOrphan:     "missing",
		externalRecordOnly: "trashed",
	}
	for id, expected := range want {
		var got string
		if err := pool.QueryRow(ctx, "SELECT status::text FROM assets WHERE id = $1", id).Scan(&got); err != nil {
			t.Fatalf("read the backfilled status of %s: %v", id, err)
		}
		if got != expected {
			t.Errorf("status of %s = %q, want %q", id, got, expected)
		}
	}

	// The column is NOT NULL and the state agrees with the mark
	// everywhere; the index the listing reads is in place.
	var nullable string
	if err := pool.QueryRow(ctx, `
		SELECT is_nullable FROM information_schema.columns
		WHERE table_name = 'assets' AND column_name = 'status'`).Scan(&nullable); err != nil {
		t.Fatalf("inspect the status column: %v", err)
	}
	if nullable != "NO" {
		t.Errorf("status is_nullable = %q, want NO", nullable)
	}
	var drift int
	if err := pool.QueryRow(ctx, `
		SELECT count(*) FROM assets
		WHERE (status = 'live') <> (deleted_at IS NULL)`).Scan(&drift); err != nil {
		t.Fatalf("count the state drift: %v", err)
	}
	if drift != 0 {
		t.Errorf("rows whose state disagrees with the deletion mark = %d, want 0", drift)
	}
	var hasIndex bool
	if err := pool.QueryRow(ctx, `
		SELECT EXISTS (SELECT 1 FROM pg_indexes WHERE indexname = 'assets_status_idx')`).Scan(&hasIndex); err != nil {
		t.Fatalf("inspect the index: %v", err)
	}
	if !hasIndex {
		t.Error("assets_status_idx is missing, want the listing's probe")
	}

	// The Down restores the old shape cleanly: the column goes and
	// every reader is back on the surviving columns.
	if err := goose.DownToContext(ctx, sqlDB, ".", assetStatusDownTarget); err != nil {
		t.Fatalf("goose down after the up: %v", err)
	}
	var hasColumn bool
	if err := pool.QueryRow(ctx, `
		SELECT EXISTS (
			SELECT 1 FROM information_schema.columns
			WHERE table_name = 'assets' AND column_name = 'status')`).Scan(&hasColumn); err != nil {
		t.Fatalf("inspect the column after the down: %v", err)
	}
	if hasColumn {
		t.Error("the status column survived the down, want it dropped")
	}
	if err := goose.UpContext(ctx, sqlDB, "."); err != nil {
		t.Fatalf("goose up after the down: %v", err)
	}
	for id, expected := range want {
		var got string
		if err := pool.QueryRow(ctx, "SELECT status::text FROM assets WHERE id = $1", id).Scan(&got); err != nil {
			t.Fatalf("read the status of %s after the round trip: %v", id, err)
		}
		if got != expected {
			t.Errorf("status of %s after the round trip = %q, want %q", id, got, expected)
		}
	}
}

// TestAssetStatusCheckConstraint pins the invariant the migration
// installs: the explicit state and the deletion mark cannot drift.
// Every write path sets both, and the schema refuses a row that
// carries one without the other -- the exact failure the explicit
// column exists to make impossible.
func TestAssetStatusCheckConstraint(t *testing.T) {
	pool := dbtest.New(t)
	ctx := t.Context()
	if err := Migrate(ctx, pool); err != nil {
		t.Fatalf("Migrate() error = %v", err)
	}

	var owner string
	if err := pool.QueryRow(ctx, `
		INSERT INTO users (id, name, email, password_hash)
		VALUES (gen_random_uuid(), 'Check', 'check@migration.invalid', 'x')
		RETURNING id::text`).Scan(&owner); err != nil {
		t.Fatalf("insert the fixture owner: %v", err)
	}

	insert := func(path, checksum, status string, deleted bool) error {
		_, err := pool.Exec(ctx, `
			INSERT INTO assets (
				id, owner_id, storage_kind, file_path, checksum, original_filename,
				file_size, mime_type, media_kind, width, height, taken_at,
				taken_at_source, pending_jobs, deleted_at, status
			) VALUES (gen_random_uuid(), $1, 'blob', $2, $3, 'a.jpg', 10,
				'image/jpeg', 'image', 0, 0, now(), 'import', 0,
				CASE WHEN $4 THEN now() ELSE NULL END, $5::asset_status)`,
			owner, path, checksum, deleted, status)
		return err
	}

	// The two agreeing shapes land.
	if err := insert("originals/ok-live.jpg", "sum-ok-live", "live", false); err != nil {
		t.Errorf("a live row with no mark: %v, want it accepted", err)
	}
	if err := insert("originals/ok-dead.jpg", "sum-ok-dead", "trashed", true); err != nil {
		t.Errorf("a trashed row with a mark: %v, want it accepted", err)
	}
	// The two drifting shapes are refused.
	if err := insert("originals/bad-live.jpg", "sum-bad-live", "live", true); err == nil {
		t.Error("a live row WITH a deletion mark = nil error, want the constraint's refusal")
	}
	if err := insert("originals/bad-dead.jpg", "sum-bad-dead", "trashed", false); err == nil {
		t.Error("a trashed row WITHOUT a deletion mark = nil error, want the constraint's refusal")
	}
}
