-- The originals verifier's queries: the file-is-truth sweep's
-- database half. One run walks the live blob rows page by page and
-- reconciles each row's recorded content facts against the file the
-- row names (originals/ has no periodic verification of its own; the
-- folder sync never touches the managed tree).
--
-- THE TWO-LEVEL JUDGEMENT (the rescan's own "never pre-read"
-- discipline, applied to the managed tree): the walk compares the
-- row's file_size + file_mtime against the file's stat first -- a
-- match is a no-op with no file read at all -- and only a differing
-- snapshot earns the full read that recomputes the checksum. The
-- checksum is therefore read only for files that provably moved.
--
-- THE CONTENT KEY: the write keeps the row's content_revision unless
-- the update would violate the blob domain's (owner, checksum,
-- revision) uniqueness -- the one branch where a verified content
-- change lands beside a twin that already holds the bytes. The
-- worker proves the collision by attempting the plain write first and
-- retrying with the revision bumped ONLY on the 23505, so the counter
-- never moves on a pass that did not actually collide (the parameter
-- the library faces' 34 statements pay for).

-- name: ListBlobRowsForVerification :many
-- One keyset page of the verification scope: every live blob row, in
-- id order, carrying the four columns the two-level judgement needs
-- -- the row's recorded content facts (checksum, size, mtime) and the
-- identity pair the guarded write matches on (id, checksum). The
-- path is the row's portable originals-relative form the resolver
-- turns into a real file. Component rows are INCLUDED: a Live Photo
-- component's bytes live in the same tree and the metadata
-- write-back rewrites them too, so the sweep is every stored
-- original, not the visible ones. The id keyset keeps the walk
-- stable while rows are corrected underneath it, and deleted_at
-- excludes the trash (its rows are headed for expiry, not
-- verification).
SELECT id, file_path, media_kind, checksum, file_size, file_mtime, content_revision
FROM assets
WHERE storage_kind = 'blob'
  AND deleted_at IS NULL
  AND id > sqlc.arg('cursor')
ORDER BY id
LIMIT sqlc.arg('limit_count');

-- name: CountBlobRowsForVerification :one
-- The run's enqueue-time total: how many stored originals the sweep
-- will walk. Used for job_runs.total so the panel's progress ratio is
-- meaningful from the first batch.
SELECT count(*)
FROM assets
WHERE storage_kind = 'blob'
  AND deleted_at IS NULL;

-- name: UpdateBlobVerifiedFacts :execrows
-- The verifier's write: the file's current facts land on the row --
-- the checksum (the content identity the serving ETags and the
-- upload's duplicate lookup read), the size half of the snapshot, and
-- the mtime half. The bump_revision arm is the constrained branch's
-- second attempt: the caller reaches it ONLY after the same statement
-- with bump_revision false violated the blob content key, so the
-- counter moves exactly once per real collision and never on an
-- ordinary pass. The guard is the optimistic one every file-read-then-
-- write path in the repo applies (A11): the row's checksum must still
-- be the value the walk read BEFORE it touched the file, so a user
-- edit landing in that window wins and this write matches zero rows
-- (the next run converges); storage_kind and deleted_at keep a row
-- that left the blob domain mid-run out of the write.
UPDATE assets SET
    checksum = sqlc.arg('checksum'),
    file_size = sqlc.arg('file_size'),
    file_mtime = sqlc.arg('file_mtime'),
    -- The bump arm takes the group's NEXT FREE revision, not simply
    -- the row's own + 1: a third twin already sitting at 2 must not
    -- make the write collide twice. The subquery reads the pre-update
    -- snapshot (the row itself still carries the OLD checksum, so it is
    -- not counted), which makes max+1 free by construction -- and an
    -- ordinary pass never enters this arm, so the counter is untouched.
    content_revision = CASE WHEN sqlc.arg('bump_revision')::boolean
        THEN (
            SELECT coalesce(max(x.content_revision), 0) + 1
            FROM assets x
            WHERE x.owner_id = assets.owner_id
              AND x.checksum = sqlc.arg('checksum')
              AND x.storage_kind = 'blob'
              AND x.id <> assets.id
        )
        ELSE content_revision END,
    updated_at = now()
WHERE assets.id = sqlc.arg('id')
  AND assets.storage_kind = 'blob'
  AND assets.deleted_at IS NULL
  AND assets.checksum = sqlc.arg('expected_checksum');