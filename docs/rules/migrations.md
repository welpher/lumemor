# Migrations and instance defaults

The schema is the goose files under `server/migrations/`; they run at
startup (`server/internal/db/migrate.go`) before the API listens. Those
files are the schema's only definition -- there is no second schema source
to drift from, which is why there is no runtime drift check.

## Writing a migration

- `NNNNN_snake_description.sql`, `-- +goose Up` and `-- +goose Down` in the
  same file. goose runs each file in a transaction unless the file says
  `-- +goose NO TRANSACTION`; do not say it unless the statements cannot
  run in one.
- A `down` that cannot truly restore says so honestly in its comment, and a
  down that has to fold data (two rows back into one) folds it in the
  statement, not in a comment.
- A data migration (a backfill, a fold) ships with a
  `server/internal/db/<name>_migration_test.go` that pins the backfill and
  the down fold against real rows (`assetstatus_migration_test.go`,
  `positionrows_migration_test.go` are the exemplars).

## Changing a default is a migration too

Instance settings live in `instance_settings` as rows; an absent row means
the default in code (`server/internal/db/settings.go`). So changing a
default constant silently changes every instance that never saved that
setting.

Before changing a default, answer: should an existing instance keep the old
behaviour? If yes, ship a data migration in the same block that writes the
old value into `instance_settings` for the instances that already exist --
and only those; fresh installs still get the new default. Never branch on
instance age or version in the running code.

## Downgrades are not supported

The schema belongs to the image tag. `db.Migrate` refuses to start when
the database's applied schema is ahead of this build's newest embedded
migration (`ErrSchemaNewer`): restore the backup taken before the upgrade,
or run the newer image. `docs/deploy-docker.md`'s Upgrading section says the
same for users.
