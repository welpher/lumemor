-- +goose Up
-- An asset's state becomes ONE explicit column (live / trashed /
-- missing) instead of the field combination that used to imply it:
-- deleted_at for "gone", original_path for "a move recorded where it
-- came from", trash_path for "the server holds the bytes".
--
-- Why the combination had to go: it said two different things with
-- one shape. "deleted_at set, trash_path NULL" meant a rescan's
-- orphan mark (the file vanished from a source folder the app does
-- not own) AND -- once the external trash stops moving files -- a
-- user's own delete. The storage kind split those readings, which
-- worked only while every user delete moved the file and therefore
-- always wrote trash_path. The moment a delete records itself and
-- leaves the family's file where it lies (the same block), a
-- user-deleted row has no trash_path, and every reader that used the
-- absence as "missing" would treat a deliberate delete as a rescan
-- artifact: excluded from the trash view, revived by the next scan.
-- One explicit state answers "what is this row" without asking four
-- other columns, and the readers stop inferring.
--
-- The move semantics is retired in the same block: an external row
-- is a file the app references where the family put it, so a delete
-- writes the record only, a restore clears it, and the permanent
-- delete removes the source. trash_path stays (historical rows carry
-- it, and their restore still moves the server's copy back), but it
-- stops being a state discriminator.
CREATE TYPE asset_status AS ENUM ('live', 'trashed', 'missing');

ALTER TABLE assets ADD COLUMN status asset_status DEFAULT 'live'::asset_status;

-- The backfill. Its three-way rule is correct ONLY against
-- pre-change data, which is why it runs before any behaviour change
-- lands:
--
--   live    -- no deletion mark, whatever else the row carries;
--   missing -- external, deleted, and no original_path. Only the
--              rescan's vanish arm deletes an external row without
--              recording where the file came from (CreateExternalAsset
--              never writes original_path), so this is exactly the
--              orphan mark: the file left the folder and the trash
--              has no meaning for it;
--   trashed -- everything else that is deleted: a blob soft delete
--              (in place, no record columns) and an external row the
--              user trashed under the move semantics (original_path
--              and trash_path both written).
UPDATE assets SET status = CASE
    WHEN deleted_at IS NULL THEN 'live'::asset_status
    WHEN storage_kind = 'external' AND original_path IS NULL THEN 'missing'::asset_status
    ELSE 'trashed'::asset_status
END;

ALTER TABLE assets ALTER COLUMN status SET NOT NULL;

-- The two columns are one fact written twice, so the schema refuses
-- to let them drift: a row is live exactly when it carries no
-- deletion mark. Without this, a fixture (or a future write path)
-- that stamps deleted_at alone would leave a row the trash view,
-- the sweep and the rescan's revival each read differently -- the
-- exact failure the explicit column exists to end. trash_path stays
-- out of the invariant on purpose: historical rows still hold the
-- copy the retired move landed, and that is a location, not a state.
ALTER TABLE assets ADD CONSTRAINT assets_status_deleted_ck
    CHECK ((status = 'live') = (deleted_at IS NULL));

-- The trash view's own probe: one owner's rows of one state. The
-- predicates the readers already carry (owner + state) make it a
-- covering candidate; the existing per-owner indexes say nothing
-- about state and cannot answer "how much of this owner is dead".
CREATE INDEX assets_status_idx ON assets (owner_id, status);

-- +goose Down
-- The column is a derivation of columns that all survive, so the down
-- is clean: every state above is still readable from deleted_at,
-- storage_kind, original_path and trash_path (a 'missing' row is the
-- external + original_path NULL pair). Nothing a reader needs is lost
-- with it; the writers go back to the combination in the same move.
DROP INDEX IF EXISTS assets_status_idx;
ALTER TABLE assets DROP CONSTRAINT IF EXISTS assets_status_deleted_ck;
ALTER TABLE assets DROP COLUMN IF EXISTS status;
DROP TYPE IF EXISTS asset_status;