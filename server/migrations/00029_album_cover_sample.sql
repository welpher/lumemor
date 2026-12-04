-- +goose Up
-- The cover sample becomes ONE GROUP PER ALBUM (E49). The store was
-- per-(album, ISO week) because the weekly rotation froze a group for
-- the week; but the only reader asks for the CURRENT week (the week
-- number never enters the contract, so no client can request a past
-- one), and the sampling is deterministic over (album, week) -- a past
-- week's rows are unreadable and recomputable, i.e. history nothing
-- could ever read. Keeping them meant a sweep nobody ran.
--
-- So: one album, one group, replaced whole when the week turns. The
-- table is renamed to say what it now holds, `iso_week` becomes the
-- plain `sampled_week` column (which group this is -- a fact, not a
-- key), and the position key collapses onto the album.
--
-- The one-time fold keeps each album's LATEST week: that is the group
-- a current-week read would have answered anyway, and the rows it
-- drops belong to weeks the resolver can re-derive but never asks for.
-- This is data tidying inside a migration (auditable, reversible), not
-- a runtime sweep -- no code path deletes by week afterwards.
DELETE FROM album_cover_week_picks picks
WHERE picks.iso_week <> (
    SELECT max(kept.iso_week)
    FROM album_cover_week_picks kept
    WHERE kept.album_id = picks.album_id
);

ALTER TABLE album_cover_week_picks RENAME TO album_cover_sample_picks;
ALTER TABLE album_cover_sample_picks RENAME COLUMN iso_week TO sampled_week;

-- The old keys ride the rename (PostgreSQL keeps constraint names), so
-- they are dropped under their original names and the new shape is
-- keyed on the album alone: one group per album, one cell per position,
-- one frame per album.
ALTER TABLE album_cover_sample_picks DROP CONSTRAINT album_cover_week_picks_pkey;
ALTER TABLE album_cover_sample_picks DROP CONSTRAINT album_cover_week_picks_album_id_iso_week_asset_id_key;
ALTER TABLE album_cover_sample_picks ADD PRIMARY KEY (album_id, position);
ALTER TABLE album_cover_sample_picks ADD UNIQUE (album_id, asset_id);

-- The keys and checks that ride the rename keep their old names unless
-- they are said out loud; the store must not mention a table that no
-- longer exists, so every leftover name is rewritten with it.
ALTER TABLE album_cover_sample_picks
    RENAME CONSTRAINT album_cover_week_picks_album_id_fkey TO album_cover_sample_picks_album_id_fkey;
ALTER TABLE album_cover_sample_picks
    RENAME CONSTRAINT album_cover_week_picks_asset_id_fkey TO album_cover_sample_picks_asset_id_fkey;
ALTER TABLE album_cover_sample_picks
    RENAME CONSTRAINT album_cover_week_picks_position_check TO album_cover_sample_picks_position_check;

-- +goose Down
-- HONEST LIMIT: the Down restores the SHAPE, never the history. The
-- earlier weeks' rows are gone (they were unreadable by design and
-- recomputable from (album, week)), so the current group is re-labelled
-- `iso_week = sampled_week` and re-keyed under that week. The week
-- before is unrecoverable by this migration and is not pretended
-- otherwise: a reader of the restored table finds exactly one group,
-- the one the fold kept.
ALTER TABLE album_cover_sample_picks
    RENAME CONSTRAINT album_cover_sample_picks_album_id_fkey TO album_cover_week_picks_album_id_fkey;
ALTER TABLE album_cover_sample_picks
    RENAME CONSTRAINT album_cover_sample_picks_asset_id_fkey TO album_cover_week_picks_asset_id_fkey;
ALTER TABLE album_cover_sample_picks
    RENAME CONSTRAINT album_cover_sample_picks_position_check TO album_cover_week_picks_position_check;
ALTER TABLE album_cover_sample_picks DROP CONSTRAINT album_cover_sample_picks_pkey;
ALTER TABLE album_cover_sample_picks DROP CONSTRAINT album_cover_sample_picks_album_id_asset_id_key;
ALTER TABLE album_cover_sample_picks RENAME COLUMN sampled_week TO iso_week;
ALTER TABLE album_cover_sample_picks RENAME TO album_cover_week_picks;
ALTER TABLE album_cover_week_picks ADD PRIMARY KEY (album_id, iso_week, position);
ALTER TABLE album_cover_week_picks ADD UNIQUE (album_id, iso_week, asset_id);