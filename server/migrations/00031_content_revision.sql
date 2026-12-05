-- +goose Up
-- The blob content key gains a revision counter so a verified content
-- CHANGE can land without violating it.
--
-- Why the key needs it: the app rewrites originals in place (the
-- capture-time write-back), and the row then carries the file's new
-- checksum. Two files whose bytes differ only in one EXIF tag can be
-- rewritten into each other's bytes -- and when that happens the new
-- checksum is already held by the other live blob row, so the plain
-- (owner, checksum) uniqueness refuses the update. The file is the
-- root; the row must be able to follow it.
--
-- Why the uniqueness still means what it meant: the violation IS the
-- upload idempotency (an upload inserts revision 1, always). Every row
-- of an ordinary library sits at 1, so a duplicate upload still
-- violates the index and still routes into the three-state lookup.
-- The counter moves ONLY when a verification pass finds the file's
-- bytes changed AND the new checksum is already held by another
-- revision-1 row of the same owner -- the single branch that needs the
-- two rows to coexist. It never moves on a plain pass, on a touched
-- file, or on a content change whose checksum is free: those either
-- write nothing or write the new checksum in place.
--
-- The display stays the content's: asset_library_representative keeps
-- grouping by (owner, checksum), revision or no revision, so the extra
-- row is an internal mechanism and the timeline still shows the
-- content once.
ALTER TABLE assets ADD COLUMN content_revision integer NOT NULL DEFAULT 1;

DROP INDEX assets_owner_checksum_blob_uq;
CREATE UNIQUE INDEX assets_owner_checksum_blob_uq
    ON assets (owner_id, checksum, content_revision)
    WHERE storage_kind = 'blob';

-- +goose Down
-- The column's values are not recoverable downward: a group holding a
-- bumped row (two live blob rows on one checksum) cannot satisfy the
-- old total uniqueness, so the down folds those groups back to ONE
-- row first -- the survivor is the earliest-created (the revision-1
-- row when the group has one, the upload's own semantics), and every
-- album membership the folded rows fed re-links onto it, exactly the
-- collapse migration 00027's own down performs for its twins. The
-- folded rows' files stay on disk (nothing here owns bytes); the row
-- is what merges. This is a LOSSY down -- the folded rows' ids, their
-- album memberships beyond the keeper's and their descriptions do not
-- come back -- and it says so here rather than pretending a column
-- drop would suffice.
DROP INDEX IF EXISTS assets_owner_checksum_blob_uq;

CREATE TEMPORARY TABLE content_revision_keepers ON COMMIT DROP AS
SELECT id,
       first_value(id) OVER (
           PARTITION BY owner_id, checksum
           ORDER BY content_revision, created_at, id
       ) AS keeper_id
FROM assets
WHERE storage_kind = 'blob';

INSERT INTO album_items (album_id, asset_id, added_by, added_at)
SELECT ai.album_id, k.keeper_id, ai.added_by, ai.added_at
FROM album_items ai
JOIN content_revision_keepers k ON k.id = ai.asset_id
WHERE k.keeper_id <> k.id
ON CONFLICT DO NOTHING;

DELETE FROM assets a
USING content_revision_keepers k
WHERE a.id = k.id
  AND k.keeper_id <> k.id;

CREATE UNIQUE INDEX assets_owner_checksum_blob_uq
    ON assets (owner_id, checksum)
    WHERE storage_kind = 'blob';

ALTER TABLE assets DROP COLUMN IF EXISTS content_revision;