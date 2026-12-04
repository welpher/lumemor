-- Trash queries: the write side of the trash lifecycle
-- -- soft delete, restore, the owner-scoped listing -- plus the
-- expiry machinery: the expired-row candidates, the blob reference
-- count, and the guarded delete. The shared-blob rule closes the
-- upload handoff: content addressing stores
-- two owners' identical uploads as ONE physical file referenced by
-- two rows, so no delete path may remove the file while any other
-- row points at it.
--
-- The Live Photo pair moves through the trash as one asset: every
-- write below addresses the pair through
-- (id = $1 OR live_photo_video_id = $1), so trashing or restoring
-- the photo carries its component video row along. Soft delete does
-- NOT touch album_items (the timeline and every live view filter on
-- deleted_at, so membership rows simply stop mattering while the
-- asset is trashed) -- which is also what makes restore a single
-- UPDATE: no membership re-insertion exists to do.

-- name: SoftDeleteAsset :execrows
-- The trash entry point (the batch handler calls this with
-- the caller's owner guard): stamps deleted_at on the asset and,
-- when the asset is a Live Photo, on its linked component video row.
-- The predicate addresses the pair from either side: by the photo id
-- (the subquery resolves the component the photo links to) or by the
-- component id (the live_photo_video_id arm resolves the photo that
-- links to it) -- the pair moves through the trash as ONE asset,
-- whichever row names it. The deleted_at IS NULL arm makes the
-- write a no-op on already-trashed rows -- the set semantics of the
-- batch actions: a repeat trash reports zero affected rows, which
-- the handler answers as the same 204 success. Only the rows
-- change: the blob stays in place (the file system half of the
-- soft-delete contract) and the pipeline state is left alone (a
-- trashed asset that finishes its pipeline is harmless; its
-- readiness just never surfaces anywhere). BLOB rows only -- the
-- external rows' own entry point is SoftDeleteExternalAsset (the
-- record-only semantics; the storage kind is the discriminator).
--
-- status rides deleted_at in every lifecycle write: the explicit
-- state is what the readers branch on (the trash view, the sweep
-- listing, the rescan's revival), and a row whose mark moved without
-- its state would answer the wrong question -- the exact field
-- combination this column retired.
UPDATE assets SET
    deleted_at = now(),
    status = 'trashed',
    updated_at = now()
WHERE (assets.id = $1
       OR assets.live_photo_video_id = $1
       OR assets.id = (SELECT src.live_photo_video_id FROM assets src WHERE src.id = $1))
  AND assets.deleted_at IS NULL
  AND assets.owner_id = $2
  AND assets.storage_kind = 'blob';

-- name: SoftDeleteExternalAsset :execrows
-- The external row's trash entry point, the RECORD-ONLY semantics:
-- the row's state becomes trashed and the deletion mark lands, but
-- the family's file does not move. An external row references a file
-- where the family keeps it (a directory album's source, typically a
-- NAS), so the app does not own those bytes and has no business
-- relocating them: the move this statement used to require failed
-- outright on a read-only mount (the wall's whole multi-select delete
-- with it), and its restore could overwrite a newer file at the
-- original path. Whatever a delete means to the user, it does not
-- mean "reorganize my folder".
--
-- original_path keeps the source location the permanent delete needs
-- (the row's own file_path already names it, but the column is the
-- historical record of where the file came from and the delete path
-- reads it). trash_path stays untouched here -- the column survives
-- for historical rows whose bytes the server does hold, never
-- written by this arm. No pair predicate: external rows are
-- standalone by construction (the rescan ingests one row per file, no
-- Live Photo pairing), and the deleted_at IS NULL arm keeps the
-- repeat trash a zero-row no-op like the blob arm's.
UPDATE assets SET
    deleted_at = now(),
    status = 'trashed',
    original_path = COALESCE(original_path, file_path),
    updated_at = now()
WHERE id = sqlc.arg('id')
  AND owner_id = sqlc.arg('owner_id')
  AND storage_kind = 'external'
  AND deleted_at IS NULL;

-- name: ListTrash :many
-- The trash view of one owner: every trashed, non-component asset
-- newest deletion first, each with the countdown of whole days
-- until the expiry job removes it. The countdown is computed HERE,
-- against the database's own clock -- the deletion mark came from
-- now() on that same clock, so the two can never disagree about
-- "moments ago" (a host clock a fraction ahead or behind would
-- otherwise flip the days at the boundary). make_interval carries
-- the retention the caller read from the instance settings; CEIL
-- rounds up (an asset trashed moments ago with the default 30-day
-- retention shows 30, not 29), and the GREATEST arm clamps the
-- window between a passed deadline and the next hourly run to 0.
-- Component video rows never appear -- the Live Photo pair is
-- represented by its photo. The bound caps the response (the trash
-- is a recovery view for recent deletes; older items age out
-- through expiry on their own), and the ordering is what the
-- client's trash page renders.
--
-- The state arm: a MISSING row never appears. Those are the
-- rescan's orphan marks -- the file vanished from the source, the
-- row is dead, and the trash has no meaning for it (the file was
-- never the server's, there is nothing of ours to restore or expire
-- away). Every TRASHED row lists honestly whatever its storage
-- kind: a blob in place, and an external row the user deleted --
-- which, since the delete stopped moving files, still sits in the
-- family's folder exactly where it always did.
SELECT a.*,
       GREATEST(
           CEIL(EXTRACT(epoch FROM (a.deleted_at + make_interval(days => sqlc.arg('retention_days')::int) - now())) / 86400),
           0
       )::int AS remaining_days
FROM assets a
WHERE a.owner_id = $1
  AND a.deleted_at IS NOT NULL
  AND a.is_component = false
  AND a.status <> 'missing'
ORDER BY a.deleted_at DESC
LIMIT sqlc.arg('limit_count');

-- name: ResolveTrashedAssets :many
-- The trash batch's id resolution for both of its actions: which of
-- the request's ids are IN THE CALLER'S TRASH at the time of the
-- request. The trash-scoped guard is the deliberate difference from
-- ResolveBatchAssets's state-agnostic owner guard: an already-live
-- row, an already-purged row and a foreign or unknown id all resolve
-- to no row and land in the response's missing list together (the
-- anti-enumeration discipline -- the caller cannot probe an id's
-- state apart). The view's own exclusions ride along: component
-- video rows never surface in the trash (the pair is represented by
-- its photo, which carries the restore and the delete), and a
-- MISSING row is the rescan's orphan mark the trash view never
-- listed -- an id the caller could only know from outside the view.
-- media_kind rides along for the per-row events, the same (id, kind)
-- pair every asset event carries.
SELECT id, media_kind
FROM assets
WHERE id = ANY(sqlc.arg('ids')::uuid[])
  AND owner_id = sqlc.arg('owner_id')
  AND deleted_at IS NOT NULL
  AND is_component = false
  AND status <> 'missing';

-- name: ListTrashedForSweep :many
-- The whole-trash sweeps' candidate listing (restore-all, empty):
-- every row of one owner's trash right now, oldest deletion first,
-- bounded per chunk so one request's sweep stays a bounded
-- transaction-and-filesystem pass -- the caller loops the query until
-- it comes back empty (a purge removes the rows, so each chunk
-- advances the sweep). The predicate is the trash view's own: the
-- component rows never sweep alone (their purge rides their photo's
-- through the pair semantics), a MISSING row (the rescan's orphan
-- mark) is not the trash's business, and the full row shape is what
-- the per-row restore and delete semantics need (the historical
-- trash copies the retire-able rows still carry, the media kinds,
-- the storage eras).
SELECT a.*
FROM assets a
WHERE a.owner_id = $1
  AND a.deleted_at IS NOT NULL
  AND a.is_component = false
  AND a.status <> 'missing'
ORDER BY a.deleted_at
LIMIT sqlc.arg('limit_count');

-- name: RestoreAsset :execrows
-- Clears the trash mark on the asset and, when the asset is a Live
-- Photo, on its linked component video row -- the same pair
-- predicate as the soft delete, addressed from either side, because
-- the pair restores as ONE asset. The deleted_at IS NOT NULL arm is
-- the set-semantics guard: restoring an already-live row
-- is a no-op (zero affected rows), which the handler answers as the
-- same 204 -- the row is already in the desired state. The owner
-- guard is the permission check: a foreign id matches no row,
-- exactly like an unknown one. No membership re-insertion runs
-- anywhere: soft delete never removed the album_items rows, and the
-- timeline's deleted_at filter is what hid the asset, so clearing
-- the mark is the whole restore. BLOB rows only -- the external
-- rows' own restore is RestoreExternalAsset (the record-only
-- semantics; the storage kind is the discriminator).
UPDATE assets SET
    deleted_at = NULL,
    status = 'live',
    updated_at = now()
WHERE (assets.id = $1
       OR assets.live_photo_video_id = $1
       OR assets.id = (SELECT src.live_photo_video_id FROM assets src WHERE src.id = $1))
  AND assets.deleted_at IS NOT NULL
  AND assets.owner_id = $2
  AND assets.storage_kind = 'blob';

-- name: RestoreExternalAsset :execrows
-- The external row's restore, the RECORD-ONLY semantics: the state
-- goes back to live and the deletion record clears. Because the
-- delete never moved the file, there is nothing to put back -- the
-- family's file has sat at its own path the whole time (file_path is
-- COALESCE'd so a historical row, whose file_path names the trash
-- copy the old move landed, returns to the source the record kept).
--
-- The status = 'trashed' arm is the discriminator, exactly as the
-- trash view's own predicate: a MISSING row (the rescan's orphan
-- mark -- the file left its folder) is not restorable, and clearing
-- its mark would claim a file the app never had. Its return is the
-- next scan's business (the position-key revival). A live row
-- matches nothing, so the idempotent repeat converges to zero rows,
-- never an error.
UPDATE assets SET
    deleted_at = NULL,
    status = 'live',
    file_path = COALESCE(original_path, file_path),
    original_path = NULL,
    trash_path = NULL,
    updated_at = now()
WHERE id = sqlc.arg('id')
  AND owner_id = sqlc.arg('owner_id')
  AND storage_kind = 'external'
  AND status = 'trashed';

-- name: ListExpiredAssets :many
-- The expiry job's candidates: trashed rows whose retention window
-- closed, oldest first, bounded per run so one hour's sweep can
-- never turn into an unbounded delete loop (v1 scale: 500 rows per
-- run; anything deeper waits for the next run). The deadline is
-- computed HERE, against the database's own clock -- the deletion
-- mark was stamped by now() on that same clock (SoftDeleteAsset
-- above), so the two can never disagree about "moments ago" (an
-- application container a fraction ahead or behind the database
-- would otherwise shift every boundary, the same drift the trash
-- listing's countdown already avoids by computing on this clock).
-- file_path rides along because the blob reference check below
-- needs it before the row goes away; media_kind rides along for the
-- asset.deleted event the run publishes per purged row (the same
-- id-plus-kind payload every asset event carries); is_component
-- rides along so the run can keep the component rows' purges
-- SILENT -- the trash view never lists components (the pair is
-- represented by its photo), so their expiry events would be noise.
-- storage_kind, status, original_path and trash_path ride along: an
-- external row's expired purge is what finally removes the family's
-- source file (the permanent delete's own order -- file first, row
-- second), while a MISSING row -- the rescan's orphan mark, whose
-- source file already left its folder -- has nothing to remove and
-- purges its row alone. The candidate set is deliberately the
-- deletion mark alone (not the state): a missing row ages out on the
-- same retention window the trash does, which is the pre-existing
-- rule the block keeps -- no new sweep for orphan marks.
SELECT id, file_path, media_kind, is_component, storage_kind, status,
       original_path, trash_path
FROM assets
WHERE deleted_at IS NOT NULL
  AND deleted_at < now() - make_interval(days => sqlc.arg('retention_days')::int)
ORDER BY deleted_at
LIMIT sqlc.arg('limit_count');

-- name: CountAssetFileReferences :one
-- The shared-blob reference count, pinned verbatim: how many
-- OTHER asset rows reference the same physical
-- file. Content addressing makes another owner's row of the same
-- bytes -- or any other row at all, live or trashed -- point at the
-- same file_path, and a trashed row may still be restored, so every
-- row counts. The candidate's own id is excluded by the id <> $2
-- arm: the count is meaningful both before and after the row itself
-- is deleted, which is what lets the expiry job (and the explicit
-- delete) count first, delete the row, then decide about the file.
SELECT count(*) FROM assets
WHERE file_path = $1
  AND id <> $2;

-- name: ExpireAsset :execrows
-- The expiry job's guarded delete: the row goes only if it is still
-- trashed AND still past the deadline inside the deleting statement
-- itself -- the deadline recomputed on the database's own clock,
-- exactly as the candidate listing computed it, so the guard and the
-- listing can never disagree across clocks (and time only moves
-- forward, so a row the listing found past the deadline stays past
-- it here). This is the restore-vs-expiry race guard: a
-- row restored between the job's candidate listing and this
-- statement fails the deleted_at IS NOT NULL arm, the delete
-- matches nothing, and the job skips the row's files -- a restored
-- asset must never be purged. A concurrent expiry run that already
-- deleted the row answers zero rows the same way. The cascades
-- (album_items, exif, favorites) take the row's dependents with it.
DELETE FROM assets
WHERE id = $1
  AND deleted_at IS NOT NULL
  AND deleted_at < now() - make_interval(days => sqlc.arg('retention_days')::int);

-- name: DeleteAssetPermanently :execrows
-- The explicit permanent delete of DELETE /assets/{id}: the row goes
-- whatever its state (the caller asked for the asset's destruction,
-- not its trash). No owner guard lives here because the permission
-- decision (owner or administrator) ran on the row the handler
-- already read; a concurrent delete that got there first matches
-- nothing and the handler answers 404 -- the asset no longer exists,
-- exactly like an unknown id.
DELETE FROM assets
WHERE id = $1;

-- name: DeleteTrashedAssetPermanently :execrows
-- The SWEEP arms' guarded permanent delete: the whole-trash empty and
-- the trash batch's delete remove a row only while it is still in the
-- trash. This is the restore-vs-sweep race guard, the mirror of
-- ExpireAsset's: a row the sweep listed and then the user RESTORED is
-- live again, so the guard matches nothing and the caller leaves both
-- the row and its file alone. The unguarded statement above would
-- delete that live row and -- its reference count now zero -- the
-- server's only copy of the bytes. The two statements exist side by
-- side deliberately: the explicit delete's contract is "destroy
-- whatever its state", the sweep's is "empty the trash", and the
-- sweep must prove the row is still trash before destroying anything.
-- A concurrently purged row matches nothing either, the same
-- set-semantics answer both callers already handle.
DELETE FROM assets
WHERE id = $1
  AND deleted_at IS NOT NULL;

-- name: GetAssetByID :one
-- The permission-decision read of the explicit delete: the full row
-- behind an id with NO owner filter, because the caller may be the
-- owner OR an administrator, and telling the two cases apart needs
-- the row's owner. A plain non-owner user resolves the row and is
-- refused by the handler with the same 404 an unknown id answers --
-- the anti-enumeration discipline holds because the refusal, not
-- the read, shapes the response.
SELECT * FROM assets
WHERE id = $1;

-- name: LockAssetForPurge :one
-- The permanent delete's state lock, taken before the source file
-- removal: the file goes first (a refusal must leave the record
-- standing), so the row's state must be frozen while that happens --
-- otherwise a restore landing in that window would flip the row live
-- and the delete would take the family's file from under it. The
-- restore waits on this lock and then finds no row. status alone is
-- enough: it is the guard's own column (the sweep arms destroy only
-- 'trashed' rows) and the pair's file answer needs nothing else.
SELECT id, status FROM assets
WHERE id = $1
FOR UPDATE;
