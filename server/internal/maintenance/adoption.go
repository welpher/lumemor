// Package maintenance carries the boot-time repairs of the storage tree:
// the work no request owns, run once against a quiet server.
//
// The repair here is ADOPTION: give back the rows a file in the
// originals tree names but no catalog row does. Nothing in
// originals/ is garbage -- the upload path stages into tmp/, places
// with a hard link that cannot overwrite, and removes the staged copy
// only after the link lands, so the one window that can strand a file
// is "link succeeded, row insert failed", and the code keeps that file
// on purpose (a commit error is not proof the rows did not land).
// A LARGE population of unreferenced files therefore says one thing
// only: the catalog lost its rows (a recreated volume, a mistaken
// deletion, a machine move that carried the photos but not the
// database). The answer is to rebuild the rows from the bytes, not to
// delete the bytes and not to stop at a threshold.
package maintenance

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	dbgen "github.com/welpher/lumemor/server/internal/db/gen"
	"github.com/welpher/lumemor/server/internal/storage"
)

// AdoptionBatchSize is how many files one batch adopts before the
// runner logs its progress and checks whether it should stop. It
// bounds three things at once: how much work a cancelled boot
// abandons (at most one batch, all of it already committed), how far
// a run can be from its last log line, and the counting the runner
// holds while it works. 500 is the plan's pinned size: small enough
// that a 30k-file library reports roughly every few seconds, large
// enough that the log stays one line per batch rather than per file.
const AdoptionBatchSize = 500

// DiagnosticDimensionFunc decodes one image's pixel dimensions. It is
// a seam rather than a direct media call so this package stays free of
// the libvips dependency (main wires media.ImageDimensions; the tests
// inject their own), and so a build without a decoder for a format can
// be told apart from a file that is simply broken.
type DiagnosticDimensionFunc func(path string) (width, height int, err error)

// AdoptDispatchFunc enqueues one adopted asset's pipeline: the
// metadata and thumbnail jobs every asset counts, plus the transcode
// job a video counts. It is the same fan-out the upload handler
// performs after its transaction commits, and the same seam shape the
// rescan worker exposes -- adoption triggers the existing pipeline, it
// never re-implements it.
type AdoptDispatchFunc func(ctx context.Context, assetID uuid.UUID, kind dbgen.MediaKind) error

// AdoptCounts is one adoption run's report: what the walk looked at,
// what it gave back, and why the rest was left alone. The counts are
// the run's single log line; per-file lines exist only for the
// conditions an operator must act on (a dead owner, an unreadable
// file, a row the catalog already holds under another path).
type AdoptCounts struct {
	// Scanned is the number of regular files the walk found.
	Scanned int
	// Referenced is the number of files a blob row already names --
	// the idempotency half: a second run over an unchanged tree
	// reports this count and adopts nothing.
	Referenced int
	// Adopted is the number of rows this run rebuilt.
	Adopted int
	// Skipped names the files the run deliberately did not adopt,
	// by reason. Not-media, an unknown owner, undecodable bytes, a
	// read error and a content duplicate are all skips: the file
	// stays exactly where it is.
	Skipped AdoptSkips
	// Batches is how many batches the run processed: a 10k-file
	// library reports 20.
	Batches int
}

// AdoptSkips counts the adoption's skip reasons. Each is a fact about
// the tree, never an error: the run continues past all of them.
type AdoptSkips struct {
	// NotMedia is a file outside the upload format whitelist --
	// .DS_Store, a sidecar, an extension the server cannot serve.
	NotMedia int
	// UnexpectedPath is an entry the layout cannot explain (not
	// originals/<owner>/..., or a second segment that is not a
	// UUID): a stray file, not a restorable photo.
	UnexpectedPath int
	// UnknownOwner is a file whose path names an account that no
	// longer exists. It is never reassigned to an administrator: an
	// invented owner is a wrong answer, an unadopted file is only an
	// unfinished repair.
	UnknownOwner int
	// Unreadable is a file the run could not open or hash.
	Unreadable int
	// Undecodable is an image whose bytes a present decoder refuses.
	// Video is never in this bucket: the upload path accepts a video
	// on its container magic alone, and adoption holds the same line
	// -- the pipeline judges the bytes.
	Undecodable int
	// Duplicate is a file whose bytes this owner already holds under
	// another path. The catalog keys a blob by (owner, checksum), so
	// the second physical copy is adopted by the first row and this
	// one stays a file without a row of its own -- the only state a
	// rebuilt catalog cannot represent, and deleting either copy is
	// not the repair's call.
	Duplicate int
}

// Total reports the skips together: the single number the boot's log
// lines carry, with logArgs giving the breakdown when it is wanted.
func (s AdoptSkips) Total() int {
	return s.NotMedia + s.UnexpectedPath + s.UnknownOwner + s.Unreadable + s.Undecodable + s.Duplicate
}

// LogArgs renders the skip counters as the key/value pairs the boot's
// single log line carries: the total tells an operator a run skipped
// something, and the breakdown tells them what to look at.
func (s AdoptSkips) LogArgs() []any {
	return []any{
		"skipped_not_media", s.NotMedia,
		"skipped_unexpected_path", s.UnexpectedPath,
		"skipped_unknown_owner", s.UnknownOwner,
		"skipped_unreadable", s.Unreadable,
		"skipped_undecodable", s.Undecodable,
		"skipped_duplicate", s.Duplicate,
	}
}

// adoptionDuplicateConstraint is the blob content index's name: the one
// constraint an adoption insert can violate, because a row for the same
// bytes already exists (the first physical copy of a duplicate). It is
// a skip, not a failure -- see AdoptSkips.Duplicate.
const adoptionDuplicateConstraint = "assets_owner_checksum_blob_uq"

// AdoptOrphanOriginals walks <dataDir>/originals and rebuilds the
// catalog row of every file no blob row names.
//
// The rebuilt row is the row the upload would have written: blob
// storage, the owner the path's first segment names, the file's name,
// size, sha256 and format from the bytes themselves, and the capture
// time resolved from the file (EXIF when the header carries a
// resolvable instant, the file's modification time otherwise). It then
// lands in the owner's sync album -- without that membership the photo
// is restored but invisible on every timeline -- and its pipeline is
// dispatched through dispatch, which is the upload's own fan-out
// (metadata, thumbnail, and transcode for a video).
//
// Four guarantees shape the run:
//
//  1. The owner must exist. A path whose UUID names a deleted account
//     is skipped and counted; the file is never reassigned, because
//     "which family member's photo is this" is not a question a boot
//     may answer by inventing one.
//
//  2. Idempotent. The lookup is the referenced file-path set (every
//     blob row's file_path, trash and components included), so a
//     second run creates nothing, and a trashed row's file is never
//     resurrected into a live one.
//
//  3. Batched. Files are processed AdoptionBatchSize at a time, one
//     transaction per file, and every batch boundary logs progress and
//     checks the context. A cancelled boot therefore abandons at most
//     one batch, every committed row survives, and the next boot's run
//     continues from there with no duplicates -- the mid-run failure
//     contract.
//
//  4. Nothing is fatal per file. A non-media name, an unreadable file,
//     an image the decoder refuses and a content duplicate all skip and
//     count. A DATABASE error is the one thing that stops the run: the
//     rows already committed stay, and the caller logs the partial
//     report (the operator's next boot resumes).
//
// dims may be nil: an image then keeps the upload's zero dimensions and
// the metadata job refines them. A nil dispatch still adopts the rows;
// the requeue sweep then owns their pipeline (main runs the adoption
// before the queue starts and the requeue sweep after, which is exactly
// that recovery).
func AdoptOrphanOriginals(ctx context.Context, pool *pgxpool.Pool, dataDir string, dims DiagnosticDimensionFunc, dispatch AdoptDispatchFunc, logger *slog.Logger) (AdoptCounts, error) {
	if pool == nil {
		return AdoptCounts{}, errors.New("maintenance: adopt originals: no database pool")
	}
	if dataDir == "" {
		return AdoptCounts{}, errors.New("maintenance: adopt originals: empty data root")
	}
	if logger == nil {
		logger = slog.Default()
	}
	queries := dbgen.New(pool)

	// The idempotency set: every stored path a blob row names. Trashed
	// and component rows count -- their bytes are still theirs, and a
	// trashed photo must not come back as a new live row because its
	// file is still on disk.
	paths, err := queries.ListBlobFilePaths(ctx)
	if err != nil {
		return AdoptCounts{}, fmt.Errorf("maintenance: adopt originals: list the referenced originals: %w", err)
	}
	referenced := make(map[string]struct{}, len(paths))
	for _, path := range paths {
		referenced[path] = struct{}{}
	}

	files, err := storage.ListOriginals(dataDir)
	if err != nil {
		return AdoptCounts{}, fmt.Errorf("maintenance: adopt originals: %w", err)
	}

	counts := AdoptCounts{Scanned: len(files)}
	// The owner check's cache: one query per distinct owner, not per
	// file. A deleted account's directory can hold thousands of files,
	// and each of them resolves to the same answer.
	owners := make(map[uuid.UUID]bool)
	// The per-owner sync album, resolved once and reused: the ensure
	// is idempotent, but a 30k-file library has no reason to issue 30k
	// upserts for one album id.
	albums := make(map[uuid.UUID]pgtype.UUID)

	for start := 0; start < len(files); start += AdoptionBatchSize {
		end := min(start+AdoptionBatchSize, len(files))
		if err := ctx.Err(); err != nil {
			// The bound in action: at most one batch of work is
			// abandoned, and every row committed before it is
			// already durable. The caller's next run resumes.
			return counts, fmt.Errorf("maintenance: adopt originals: stopped after %d of %d files: %w", start, len(files), err)
		}
		for index, rel := range files[start:end] {
			if err := ctx.Err(); err != nil {
				return counts, fmt.Errorf("maintenance: adopt originals: stopped after %d of %d files: %w", start+index, len(files), err)
			}
			if _, known := referenced[rel]; known {
				counts.Referenced++
				continue
			}
			outcome, err := adoptOne(ctx, queries, pool, dataDir, rel, owners, albums, dims, dispatch, logger)
			if err != nil {
				return counts, err
			}
			switch outcome {
			case adoptAdopted:
				counts.Adopted++
			case adoptNotMedia:
				counts.Skipped.NotMedia++
			case adoptUnexpectedPath:
				counts.Skipped.UnexpectedPath++
			case adoptUnknownOwner:
				counts.Skipped.UnknownOwner++
			case adoptUnreadable:
				counts.Skipped.Unreadable++
			case adoptUndecodable:
				counts.Skipped.Undecodable++
			case adoptDuplicate:
				counts.Skipped.Duplicate++
			}
		}
		counts.Batches++
		logger.Info("adopting originals: batch complete",
			"scanned", counts.Scanned, "processed", end, "adopted", counts.Adopted,
			"referenced", counts.Referenced, "skipped", counts.Skipped.Total(),
			"batches", counts.Batches)
	}
	return counts, nil
}

// adoptOutcome is what one file's attempt decided. It is an enum of the
// run's own, so the caller's switch is the single place a skip reason
// becomes a count.
type adoptOutcome int

const (
	adoptAdopted adoptOutcome = iota
	adoptNotMedia
	adoptUnexpectedPath
	adoptUnknownOwner
	adoptUnreadable
	adoptUndecodable
	adoptDuplicate
)

// adoptOne rebuilds one file's row: inspect the bytes, verify the
// owner, decode the dimensions, insert the row, sidecar and album
// membership in one transaction, then dispatch the pipeline after the
// commit (the upload handler's own order: the jobs read the rows the
// transaction wrote).
//
// A DATABASE failure is returned, not counted: it means the catalog is
// unreachable, every following file would fail the same way, and the
// committed rows are the honest partial result the next boot resumes
// from. Every other failure is a verdict about this one file.
func adoptOne(
	ctx context.Context,
	queries *dbgen.Queries,
	pool *pgxpool.Pool,
	dataDir, rel string,
	owners map[uuid.UUID]bool,
	albums map[uuid.UUID]pgtype.UUID,
	dims DiagnosticDimensionFunc,
	dispatch AdoptDispatchFunc,
	logger *slog.Logger,
) (adoptOutcome, error) {
	original, err := storage.InspectOriginal(dataDir, rel)
	if err != nil {
		switch {
		case errors.Is(err, storage.ErrNotMedia):
			return adoptNotMedia, nil
		case errors.Is(err, storage.ErrNotOriginalPath):
			return adoptUnexpectedPath, nil
		default:
			logger.Warn("adopting originals: skipping an unreadable file", "path", rel, "error", err)
			return adoptUnreadable, nil
		}
	}

	owner := original.OwnerID
	exists, cached := owners[owner]
	if !cached {
		exists, err = queries.UserExists(ctx, pgUUID(owner))
		if err != nil {
			return adoptAdopted, fmt.Errorf("maintenance: adopt originals: check the owner of %s: %w", rel, err)
		}
		owners[owner] = exists
		if !exists {
			// One line per dead owner, not per file: a deleted
			// account's whole folder resolves here.
			logger.Warn("adopting originals: the account these files name no longer exists; leaving them unadopted",
				"owner_id", owner, "path", rel)
		}
	}
	if !exists {
		return adoptUnknownOwner, nil
	}

	kind := dbgen.MediaKindImage
	pendingJobs := int32(2)
	if original.Video {
		kind = dbgen.MediaKindVideo
		pendingJobs = 3
	}

	width, height, outcome := adoptedDimensions(dataDir, original, dims, logger)
	if outcome != adoptAdopted {
		return outcome, nil
	}

	takenAt, takenAtSource := adoptedTakenAt(original)

	assetID, err := uuid.NewV7()
	if err != nil {
		return adoptAdopted, fmt.Errorf("maintenance: adopt originals: generate an asset id: %w", err)
	}
	tx, err := pool.Begin(ctx)
	if err != nil {
		return adoptAdopted, fmt.Errorf("maintenance: adopt originals: begin the insert of %s: %w", rel, err)
	}
	// The rollback is a no-op after a successful commit.
	defer func() { _ = tx.Rollback(ctx) }()
	txQueries := dbgen.New(tx)

	row, err := txQueries.CreateAdoptedAsset(ctx, dbgen.CreateAdoptedAssetParams{
		ID:               pgUUID(assetID),
		OwnerID:          pgUUID(owner),
		FilePath:         original.RelPath,
		Checksum:         original.Checksum,
		OriginalFilename: original.Filename,
		FileSize:         original.Size,
		MimeType:         original.MIMEType,
		MediaKind:        kind,
		Width:            int32(width),
		Height:           int32(height),
		TakenAt:          pgtype.Timestamptz{Time: takenAt, Valid: true},
		TakenAtSource:    takenAtSource,
		PendingJobs:      pendingJobs,
	})
	if err != nil {
		if isDuplicateContent(err) {
			_ = tx.Rollback(ctx)
			logger.Info("adopting originals: this owner already holds these bytes under another path; leaving the second copy unadopted",
				"path", rel, "checksum", original.Checksum)
			return adoptDuplicate, nil
		}
		return adoptAdopted, fmt.Errorf("maintenance: adopt originals: insert the row of %s: %w", rel, err)
	}

	// The sidecar placeholder: adoption has no device-reported fields,
	// so the payload is empty. The metadata job replaces it with the
	// file's extracted EXIF and upgrades the row -- the same refinement
	// an upload's placeholder receives.
	if err := txQueries.CreateExifPlaceholder(ctx, dbgen.CreateExifPlaceholderParams{
		AssetID: row.ID,
		Exif:    []byte("{}"),
	}); err != nil {
		return adoptAdopted, fmt.Errorf("maintenance: adopt originals: insert the exif placeholder of %s: %w", rel, err)
	}

	albumID, ok := albums[owner]
	if !ok {
		albumID, err = txQueries.EnsureSyncAlbum(ctx, dbgen.EnsureSyncAlbumParams{
			ID:      pgUUID(uuid.Must(uuid.NewV7())),
			OwnerID: pgUUID(owner),
		})
		if err != nil {
			return adoptAdopted, fmt.Errorf("maintenance: adopt originals: ensure the sync album of %s: %w", owner, err)
		}
		albums[owner] = albumID
	}
	// The membership is what puts the photo back on the timeline: a
	// blob row without its sync membership is restored and invisible.
	if err := txQueries.AddAssetToAlbum(ctx, dbgen.AddAssetToAlbumParams{
		AlbumID: albumID,
		AssetID: row.ID,
		AddedBy: pgUUID(owner),
	}); err != nil {
		return adoptAdopted, fmt.Errorf("maintenance: adopt originals: add %s to the sync album: %w", rel, err)
	}

	if err := tx.Commit(ctx); err != nil {
		return adoptAdopted, fmt.Errorf("maintenance: adopt originals: commit the row of %s: %w", rel, err)
	}

	if dispatch != nil {
		// The context is detached: the rows are durable, so a boot
		// cancelled in this window must not abandon the enqueue and
		// strand the counter. A failed enqueue is logged, not fatal --
		// the row is committed, pending_jobs already counts the missing
		// jobs, and the requeue sweep re-inserts them (main runs it
		// after the queue starts, later in the same boot).
		if err := dispatch(context.WithoutCancel(ctx), assetID, kind); err != nil {
			logger.Error("adopting originals: enqueue the adopted asset's pipeline", "error", err, "asset_id", assetID, "path", rel)
		}
	}
	logger.Info("adopting originals: adopted", "asset_id", assetID, "owner_id", owner,
		"path", rel, "kind", kind, "taken_at_source", takenAtSource)
	return adoptAdopted, nil
}

// adoptedDimensions resolves the row's width and height: the image's
// own pixels when a decoder is wired and accepts the bytes, the
// upload's zeroes when it is not.
//
// The three answers are deliberately distinct:
//
//   - an IMAGE a present decoder refuses is UNDECODABLE and skipped --
//     a truncated or mislabelled file would otherwise poison the
//     thumbnail job forever;
//   - an image whose format this build carries no decoder for (HEIC in
//     a libvips without libheif, AVIF in a CGO-less build) is adopted
//     with zero dimensions and refined by the metadata job, exactly as
//     an upload's row is;
//   - VIDEO is never decoded here at all: the upload path validates a
//     video on its container magic alone, and adoption holds that same
//     line -- the pipeline judges the bytes.
func adoptedDimensions(dataDir string, original storage.OriginalFile, dims DiagnosticDimensionFunc, logger *slog.Logger) (int, int, adoptOutcome) {
	if original.Video || dims == nil {
		return 0, 0, adoptAdopted
	}
	abs, err := storage.ResolveStoredPath(dataDir, original.RelPath)
	if err != nil {
		logger.Warn("adopting originals: cannot resolve the image to decode", "path", original.RelPath, "error", err)
		return 0, 0, adoptAdopted
	}
	width, height, err := dims(abs)
	if err == nil {
		return width, height, adoptAdopted
	}
	if decoderAbsent(original.Ext) {
		// The format is one this build cannot read at all: zero
		// dimensions and let the metadata job answer what it can.
		logger.Info("adopting originals: this build has no decoder for the format; adopting with unset dimensions",
			"path", original.RelPath, "ext", original.Ext, "error", err)
		return 0, 0, adoptAdopted
	}
	logger.Warn("adopting originals: skipping an undecodable image", "path", original.RelPath, "error", err)
	return 0, 0, adoptUndecodable
}

// decoderAbsent reports whether the extension names a format whose
// decoder is a build option rather than a given. HEIC/HEIF/AVIF all
// ride libheif and libvips without it (or a CGO-less build) decodes
// none of them; every other whitelisted image format is built into
// libvips itself, so a failure there is the file's.
func decoderAbsent(ext string) bool {
	switch ext {
	case "heic", "avif":
		return true
	}
	return false
}

// adoptedTakenAt resolves the capture instant the rebuilt row carries,
// with the provenance that instant actually has:
//
//   - the EXIF wall clock with a zone (OffsetTime, else
//     OffsetTimeOriginal) -- the exact instant the capture happened,
//     source 'exif';
//   - the EXIF wall clock WITHOUT a zone -- read as UTC, source
//     'exif'. Guessing a zone would be wrong by up to twelve hours,
//     but the alternative is the file's modification time, which after
//     a restore or a copy is the COPY's date and can be years from the
//     capture. A wall clock read at the zero offset is at worst a day
//     boundary away; the modified time is arbitrarily far away. The
//     metadata job still refines this row when it can resolve a zone;
//   - no EXIF at all -- the file's modification time, source 'file'.
//     This is the provenance the schema reserved for reading files in
//     place, and it is honest about where the value came from.
func adoptedTakenAt(original storage.OriginalFile) (time.Time, dbgen.TakenAtSource) {
	if instant, ok := original.Header.CaptureInstant(); ok {
		return instant.UTC(), dbgen.TakenAtSourceExif
	}
	if wall, ok := original.Header.CaptureWallClock(); ok {
		return wall.UTC(), dbgen.TakenAtSourceExif
	}
	return original.ModTime.UTC(), dbgen.TakenAtSourceFile
}

// isDuplicateContent reports whether err is the blob content index's
// unique violation: this owner already holds these bytes under another
// path.
func isDuplicateContent(err error) bool {
	var pgErr *pgconn.PgError
	return errors.As(err, &pgErr) && pgErr.Code == "23505" && pgErr.ConstraintName == adoptionDuplicateConstraint
}

// pgUUID wraps a uuid for the generated queries.
func pgUUID(id uuid.UUID) pgtype.UUID {
	return pgtype.UUID{Bytes: id, Valid: true}
}
