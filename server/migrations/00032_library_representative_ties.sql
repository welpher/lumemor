-- +goose Up
-- asset_library_representative learns the tie the revision column
-- makes representable: two LIVE BLOB rows sharing one content.
--
-- Why it is needed (and why it is a fix, not a new rule): the
-- predicate's blob arm read "a live blob row beats every position
-- row", which silently assumed AT MOST ONE live blob per
-- (owner, checksum) -- the assumption the total uniqueness enforced
-- until migration 00031 let a verified content change land beside a
-- twin. With two live blob twins the old shape answered false for
-- BOTH (each saw the other as a better-ranked live blob), so the
-- timeline showed ZERO tiles: the photo vanished, which is the exact
-- opposite of the owner's choice A ("the user's view does not
-- change").
--
-- The rank becomes three explicit levels, the blob level ties broken
-- the way the position level already was: a live blob (earliest
-- ingest wins), then a position row (earliest ingest wins), then
-- nothing. A dead row never represents. Every state that existed
-- before the revision column resolves EXACTLY as it did -- one live
-- blob still beats any number of position rows, several position
-- rows still yield their earliest, a dead row still yields to any
-- live twin -- so this widens the predicate only where the old shape
-- was undefined.
CREATE OR REPLACE FUNCTION asset_library_representative(target uuid)
RETURNS boolean
STABLE
LANGUAGE sql
AS $$
    SELECT NOT EXISTS (
        SELECT 1
        FROM assets a
        JOIN assets x
          ON x.owner_id = a.owner_id
         AND x.checksum = a.checksum
         AND x.id <> a.id
         AND x.deleted_at IS NULL
        WHERE a.id = target
          AND (
              a.deleted_at IS NOT NULL
              OR (
                  (CASE WHEN x.storage_kind = 'blob' THEN 0 ELSE 1 END, x.created_at, x.id)
                  <
                  (CASE WHEN a.storage_kind = 'blob' THEN 0 ELSE 1 END, a.created_at, a.id)
              )
          )
    )
$$;

-- +goose Down
-- The 00027 body verbatim: the blob arm back to "any live blob beats
-- everything". A down run while a content-revision group holds two
-- live blob twins restores the old ambiguity (both stop
-- representing); migration 00031's own down folds such a group back
-- to one row, which is the state this body is correct against.
CREATE OR REPLACE FUNCTION asset_library_representative(target uuid)
RETURNS boolean
STABLE
LANGUAGE sql
AS $$
    SELECT NOT EXISTS (
        SELECT 1
        FROM assets a
        JOIN assets x
          ON x.owner_id = a.owner_id
         AND x.checksum = a.checksum
         AND x.id <> a.id
         AND x.deleted_at IS NULL
         AND (
             x.storage_kind = 'blob'
             OR a.deleted_at IS NOT NULL
             OR (
                 a.storage_kind = 'external'
                 AND (x.created_at, x.id) < (a.created_at, a.id)
             )
         )
        WHERE a.id = target
    )
$$;