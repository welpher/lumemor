package db

import (
	"testing"

	"github.com/google/uuid"

	"github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"

	"github.com/welpher/lumemor/server/internal/db/dbtest"
	"github.com/welpher/lumemor/server/migrations"
)

// contentRevisionDownTarget is the version the down targets: the one
// below the content-revision migration (00031), so the downgrade runs
// that migration's own down against data the revision made
// representable.
const contentRevisionDownTarget = 30

// TestContentRevisionMigrationUp pins the schema 00031 lands: the
// column exists with the 1 default every existing row takes, and the
// blob content key is the widened (owner, checksum, revision) triple
// with upload idempotency intact -- a plain duplicate still violates
// it while a bumped twin does not.
func TestContentRevisionMigrationUp(t *testing.T) {
	pool := dbtest.New(t)
	ctx := t.Context()
	if err := Migrate(ctx, pool); err != nil {
		t.Fatalf("Migrate() error = %v", err)
	}

	var owner string
	if err := pool.QueryRow(ctx, `
		INSERT INTO users (id, name, email, password_hash)
		VALUES (gen_random_uuid(), 'Rev', 'rev@migration.invalid', 'x')
		RETURNING id::text`).Scan(&owner); err != nil {
		t.Fatalf("insert the fixture owner: %v", err)
	}
	insert := func(checksum string) (revision int) {
		t.Helper()
		if err := pool.QueryRow(ctx, `
			INSERT INTO assets (
				id, owner_id, storage_kind, file_path, checksum, original_filename,
				file_size, mime_type, media_kind, width, height, taken_at,
				taken_at_source, pending_jobs
			) VALUES (gen_random_uuid(), $1, 'blob', 'originals/rev/a.jpg', $2,
				'a.jpg', 10, 'image/jpeg', 'image', 0, 0, now(), 'import', 0)
			RETURNING content_revision`, owner, checksum).Scan(&revision); err != nil {
			t.Fatalf("insert the blob row: %v", err)
		}
		return revision
	}

	// The backfill's honest answer: every row lands at 1.
	if got := insert("sum-a"); got != 1 {
		t.Errorf("a fresh row's content_revision = %d, want the default 1", got)
	}
	// Upload idempotency, unchanged: a plain duplicate of the SAME
	// checksum at revision 1 still violates the key.
	if _, err := pool.Exec(ctx, `
		INSERT INTO assets (
			id, owner_id, storage_kind, file_path, checksum, original_filename,
			file_size, mime_type, media_kind, width, height, taken_at,
			taken_at_source, pending_jobs
		) VALUES (gen_random_uuid(), $1, 'blob', 'originals/rev/b.jpg', 'sum-a',
			'b.jpg', 10, 'image/jpeg', 'image', 0, 0, now(), 'import', 0)`, owner); err == nil {
		t.Error("a duplicate (owner, checksum) at revision 1 inserted without a violation, want the unique violation the upload idempotency reads")
	}

	// And the coexistence the column exists for: the same content at a
	// bumped revision is free.
	if _, err := pool.Exec(ctx, `
		INSERT INTO assets (
			id, owner_id, storage_kind, file_path, checksum, original_filename,
			file_size, mime_type, media_kind, width, height, taken_at,
			taken_at_source, pending_jobs, content_revision
		) VALUES (gen_random_uuid(), $1, 'blob', 'originals/rev/c.jpg', 'sum-a',
			'c.jpg', 10, 'image/jpeg', 'image', 0, 0, now(), 'import', 0, 2)`, owner); err != nil {
		t.Errorf("a same-content row at revision 2 was refused: %v (the column exists to let it land)", err)
	}
}

// TestContentRevisionMigrationDown pins the down's honesty: it folds a
// content-revision group back to one row (the old uniqueness cannot
// exist over twins), re-links the albums the folded rows fed, restores
// the (owner, checksum) index, and drops the column.
func TestContentRevisionMigrationDown(t *testing.T) {
	pool := dbtest.New(t)
	ctx := t.Context()
	if err := Migrate(ctx, pool); err != nil {
		t.Fatalf("Migrate() error = %v", err)
	}

	var owner, album string
	if err := pool.QueryRow(ctx, `
		INSERT INTO users (id, name, email, password_hash)
		VALUES (gen_random_uuid(), 'RevDown', 'revdown@migration.invalid', 'x')
		RETURNING id::text`).Scan(&owner); err != nil {
		t.Fatalf("insert the fixture owner: %v", err)
	}
	if err := pool.QueryRow(ctx, `
		INSERT INTO albums (id, owner_id, title, type)
		VALUES (gen_random_uuid(), $1, 'Memory', 'memory')
		RETURNING id::text`, owner).Scan(&album); err != nil {
		t.Fatalf("insert the fixture album: %v", err)
	}

	// The twin pair the revision makes representable, each in the
	// album -- so the fold has a membership to re-link.
	var keeper, folded string
	if err := pool.QueryRow(ctx, `
		INSERT INTO assets (
			id, owner_id, storage_kind, file_path, checksum, original_filename,
			file_size, mime_type, media_kind, width, height, taken_at,
			taken_at_source, pending_jobs, content_revision
		) VALUES (gen_random_uuid(), $1, 'blob', 'originals/rev/keeper.jpg', 'sum-twin',
			'keeper.jpg', 10, 'image/jpeg', 'image', 0, 0, now(), 'import', 0, 1)
		RETURNING id::text`, owner).Scan(&keeper); err != nil {
		t.Fatalf("insert the keeper row: %v", err)
	}
	if err := pool.QueryRow(ctx, `
		INSERT INTO assets (
			id, owner_id, storage_kind, file_path, checksum, original_filename,
			file_size, mime_type, media_kind, width, height, taken_at,
			taken_at_source, pending_jobs, content_revision
		) VALUES (gen_random_uuid(), $1, 'blob', 'originals/rev/folded.jpg', 'sum-twin',
			'folded.jpg', 10, 'image/jpeg', 'image', 0, 0, now(), 'import', 0, 2)
		RETURNING id::text`, owner).Scan(&folded); err != nil {
		t.Fatalf("insert the folded row: %v", err)
	}
	for _, id := range []string{keeper, folded} {
		if _, err := pool.Exec(ctx,
			`INSERT INTO album_items (album_id, asset_id, added_by) VALUES ($1, $2, $3)`,
			album, id, owner); err != nil {
			t.Fatalf("insert the album membership: %v", err)
		}
	}

	sqlDB := stdlib.OpenDBFromPool(pool)
	defer func() { _ = sqlDB.Close() }()
	goose.SetBaseFS(migrations.FS)
	goose.SetLogger(goose.NopLogger())
	if err := goose.SetDialect("postgres"); err != nil {
		t.Fatalf("set goose dialect: %v", err)
	}
	if err := goose.DownToContext(ctx, sqlDB, ".", contentRevisionDownTarget); err != nil {
		t.Fatalf("goose down to %d: %v", contentRevisionDownTarget, err)
	}

	// The column is gone.
	var exists bool
	if err := pool.QueryRow(ctx, `
		SELECT EXISTS (
			SELECT 1 FROM information_schema.columns
			WHERE table_name = 'assets' AND column_name = 'content_revision')`).Scan(&exists); err != nil {
		t.Fatalf("probe the column: %v", err)
	}
	if exists {
		t.Error("content_revision survived the down")
	}

	// One row remains, and the album still holds exactly one
	// membership -- the fold re-linked rather than orphaned.
	var rows int
	if err := pool.QueryRow(ctx,
		`SELECT count(*) FROM assets WHERE checksum = 'sum-twin'`).Scan(&rows); err != nil {
		t.Fatalf("count the folded group: %v", err)
	}
	if rows != 1 {
		t.Errorf("the group holds %d rows after the down, want the fold to leave exactly 1", rows)
	}
	var members int
	if err := pool.QueryRow(ctx,
		`SELECT count(*) FROM album_items WHERE album_id = $1`, album).Scan(&members); err != nil {
		t.Fatalf("count the album memberships: %v", err)
	}
	if members != 1 {
		t.Errorf("the album holds %d memberships after the down, want the keeper's single one", members)
	}

	// The old total uniqueness is back: a same-content insert collides.
	if _, err := pool.Exec(ctx, `
		INSERT INTO assets (
			id, owner_id, storage_kind, file_path, checksum, original_filename,
			file_size, mime_type, media_kind, width, height, taken_at,
			taken_at_source, pending_jobs
		) VALUES (gen_random_uuid(), $1, 'blob', 'originals/rev/again.jpg', 'sum-twin',
			'again.jpg', 10, 'image/jpeg', 'image', 0, 0, now(), 'import', 0)`, owner); err == nil {
		t.Error("a same-content insert succeeded after the down, want the restored total uniqueness to refuse it")
	}
}

// TestLibraryRepresentativeTies pins migration 00032's predicate: the
// pre-existing resolutions are untouched, and the one shape the
// revision column makes representable -- two LIVE BLOB rows sharing a
// checksum -- resolves to exactly one representative (the earliest
// ingest) instead of none.
func TestLibraryRepresentativeTies(t *testing.T) {
	pool := dbtest.New(t)
	ctx := t.Context()
	if err := Migrate(ctx, pool); err != nil {
		t.Fatalf("Migrate() error = %v", err)
	}

	var owner string
	if err := pool.QueryRow(ctx, `
		INSERT INTO users (id, name, email, password_hash)
		VALUES (gen_random_uuid(), 'Rep', 'rep@migration.invalid', 'x')
		RETURNING id::text`).Scan(&owner); err != nil {
		t.Fatalf("insert the fixture owner: %v", err)
	}
	insert := func(kind, checksum string, dead bool, revision int) string {
		t.Helper()
		var id string
		deleted := "NULL"
		status := "'live'"
		if dead {
			deleted = "now()"
			status = "'trashed'"
		}
		if err := pool.QueryRow(ctx, `
			INSERT INTO assets (
				id, owner_id, storage_kind, file_path, checksum, original_filename,
				file_size, mime_type, media_kind, width, height, taken_at,
				taken_at_source, pending_jobs, content_revision, deleted_at, status
			) VALUES (gen_random_uuid(), $1, $2, $3, $4, 'x.jpg', 10, 'image/jpeg',
				'image', 0, 0, now(), 'import', 0, $5, `+deleted+`, `+status+`)
			RETURNING id::text`, owner, kind,
			"originals/rep/"+checksum+kind+"/"+uuid.NewString()+".jpg", checksum, revision).Scan(&id); err != nil {
			t.Fatalf("insert the asset row: %v", err)
		}
		return id
	}
	represents := func(id string) bool {
		t.Helper()
		var ok bool
		if err := pool.QueryRow(ctx,
			`SELECT asset_library_representative($1::uuid)`, id).Scan(&ok); err != nil {
			t.Fatalf("evaluate the predicate: %v", err)
		}
		return ok
	}

	// The pre-existing shapes, unchanged:
	//   one live blob + one live position row -> the blob wins;
	blob := insert("blob", "sum-mixed", false, 1)
	position := insert("external", "sum-mixed", false, 1)
	if !represents(blob) {
		t.Error("the live blob lost its representation to a position row")
	}
	if represents(position) {
		t.Error("a position row represented over a live blob twin")
	}

	//   two live position rows -> the earliest wins;
	posA := insert("external", "sum-positions", false, 1)
	posB := insert("external", "sum-positions", false, 1)
	if !represents(posA) || represents(posB) {
		t.Errorf("the position-row pair resolved as (A=%v, B=%v), want only the earlier", represents(posA), represents(posB))
	}

	//   a dead row never represents.
	live := insert("blob", "sum-dead", false, 1)
	// The dead twin sits at revision 2: even with the widened key, a
	// live and a trashed row of one content still share revision 1.
	dead := insert("blob", "sum-dead", true, 2)
	if !represents(live) || represents(dead) {
		t.Errorf("the live/dead pair resolved as (live=%v, dead=%v), want the live one alone", represents(live), represents(dead))
	}

	// The shape the revision column makes representable: TWO live blob
	// rows sharing one checksum -- exactly ONE represents (the earliest
	// ingest), so the timeline shows the content once.
	first := insert("blob", "sum-twins", false, 1)
	second := insert("blob", "sum-twins", false, 2)
	if !represents(first) {
		t.Error("the earlier live blob twin does not represent, want it to")
	}
	if represents(second) {
		t.Error("the later live blob twin represents too, want exactly one tile for one content")
	}
}
