package db

import (
	"context"
	"errors"
	"fmt"
	"io/fs"
	"strconv"
	"strings"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"

	"github.com/welpher/lumemor/server/migrations"
)

// ErrSchemaNewer reports a database whose applied schema is ahead of the
// migrations this build embeds: the image is older than the one that
// migrated the database. The schema belongs to the image tag, so the
// honest move is to stop here -- goose alone would find nothing to apply
// and let the old binary query a schema it does not know.
var ErrSchemaNewer = errors.New("database schema is newer than this build")

// Migrate applies every embedded goose migration to the database behind
// pool. It is idempotent: migrations already recorded in goose_db_version
// are skipped, so it is safe to run on every startup.
func Migrate(ctx context.Context, pool *pgxpool.Pool) error {
	// Closing the database/sql wrapper returns its connections to the pool
	// without closing the pool itself.
	sqlDB := stdlib.OpenDBFromPool(pool)
	defer func() { _ = sqlDB.Close() }()

	goose.SetBaseFS(migrations.FS)
	goose.SetLogger(goose.NopLogger())
	if err := goose.SetDialect("postgres"); err != nil {
		return fmt.Errorf("set goose dialect: %w", err)
	}
	if err := goose.UpContext(ctx, sqlDB, "."); err != nil {
		return fmt.Errorf("apply migrations: %w", err)
	}
	applied, err := goose.GetDBVersionContext(ctx, sqlDB)
	if err != nil {
		return fmt.Errorf("read the applied schema version: %w", err)
	}
	newest, err := newestEmbeddedVersion()
	if err != nil {
		return err
	}
	if applied > newest {
		return fmt.Errorf(
			"%w: the database is at migration %d, this build knows up to %d -- downgrades are not supported; "+
				"restore the backup taken before the upgrade, or run the newer image",
			ErrSchemaNewer, applied, newest,
		)
	}
	return nil
}

// newestEmbeddedVersion is the highest NNNNN prefix among the embedded
// migration files: the schema this build is built against.
func newestEmbeddedVersion() (int64, error) {
	names, err := fs.Glob(migrations.FS, "*.sql")
	if err != nil {
		return 0, fmt.Errorf("list embedded migrations: %w", err)
	}
	var newest int64
	for _, name := range names {
		prefix, _, ok := strings.Cut(name, "_")
		if !ok {
			return 0, fmt.Errorf("embedded migration %q has no NNNNN_ prefix", name)
		}
		version, err := strconv.ParseInt(prefix, 10, 64)
		if err != nil {
			return 0, fmt.Errorf("embedded migration %q: %w", name, err)
		}
		if version > newest {
			newest = version
		}
	}
	if newest == 0 {
		return 0, errors.New("no embedded migrations found")
	}
	return newest, nil
}
