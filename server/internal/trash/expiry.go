// Package trash runs the expiry side of the trash lifecycle: the
// physical deletion of soft-deleted assets whose
// retention window closed. It closes the pipeline's hard-gate handoff,
// the shared-file rule, spanning both storage eras: legacy
// content-addressed rows store identical bytes of any owner under one
// physical file (the count of referencing rows over the assets table decides --
// another row on the same file_path keeps the file, only the row
// goes), while template-era rows are per-owner and unique. The
// derived copies (thumbs, encoded) are keyed by the asset id alone
// and always go.
//
// The package is deliberately free of the job queue and the media
// pipeline: RunExpiry is the pure database-and-filesystem operation
// that the boot wiring, the River periodic worker, and the tests all
// share, and keeping it here lets the HTTP-layer tests exercise the
// real expiry without pulling the CGO media dependency in.
package trash

import (
	"context"
	"errors"
	"fmt"
	"log/slog"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/welpher/lumemor/server/internal/db"
	dbgen "github.com/welpher/lumemor/server/internal/db/gen"
	"github.com/welpher/lumemor/server/internal/events"
	"github.com/welpher/lumemor/server/internal/storage"
)

// ExpiryBatchLimit caps one expiry run's row deletions. A bounded
// loop per run keeps every hourly job short no matter how large the
// expired backlog is; the remainder waits for the next run (an hour
// at most). 500 rows is far beyond a family instance's daily delete
// volume, so in practice the bound never bites.
const ExpiryBatchLimit = 500

// ExpiryCounts reports one expiry run: the rows it deleted and the
// original files it removed (announcements are not counted -- every
// non-component purge publishes one asset.deleted, component purges
// none, so the rows are the honest number). A shared blob
// (another row still referencing the file) keeps the file, so the
// row and file counts diverge by design; the counts are the single
// log line each run emits.
type ExpiryCounts struct {
	Expired      int
	FilesRemoved int
}

// RunExpiry purges the expired trash rows: rows whose deletion_at
// fell past the instance's retention window (instance settings key
// trash_retention_days, default 30). The retention window is read
// once per run and parameterizes both the candidate listing and the
// guarded delete, and each statement computes the deadline itself
// on the database's own clock -- the same clock that stamped the
// deletion marks, so an application clock drifting against the
// database's (a separate container in the compose deployment, or
// the test host against the throwaway database container) can never
// shift the boundary. A corrupt setting row degrades to the default
// (logged, never fatal) so one bad row cannot silently stop the
// lifecycle.
//
// Per candidate: the shared-blob reference count is taken first, the
// guarded delete runs (the face cluster sweep and it share one
// transaction -- a cluster's representative face must re-home or
// dissolve before the cascade removes the row's faces), and only a
// row the delete actually removed has its files removed -- the guard
// (still trashed, still past the cutoff, inside the deleting
// statement itself) is what makes a restore racing the run safe: the
// restored row matches nothing and its files are never touched, and
// its sweep rolls back with the delete. The file removal follows the
// row delete's commit deliberately: a failure in between is a storage
// leak, never data loss, so it is logged and the run continues.
//
// The bus, when wired, receives one asset.deleted event per purged
// row -- the trash view of a connected client follows the expiry the
// same way it follows every other lifecycle transition. A Live
// Photo's component row is the one exception: its purge stays
// silent, because the trash view never listed components (the pair
// is represented by its photo), so an announcement for one would be
// noise no client can act on -- the row still goes, only the event
// is suppressed. A nil bus publishes nothing.
//
// THE EXTERNAL ARM REMOVES THE SOURCE, and it does so BEFORE the row
// delete (the same order the explicit delete pins): a file the
// operating system refuses to remove must leave the record standing,
// so the retry finds the row. A refusal therefore keeps the row and
// the file, and the run logs it and moves on -- it does not fail the
// whole sweep over one unmounted folder. A MISSING row (the rescan's
// orphan mark) has no source to remove and purges its row alone.
func RunExpiry(ctx context.Context, pool *pgxpool.Pool, dataDir string, bus *events.Bus) (ExpiryCounts, error) {
	queries := dbgen.New(pool)

	retention, err := db.TrashRetentionDays(ctx, queries)
	if err != nil {
		// A corrupt setting row: the accessor already fell back to
		// the default, and the run proceeds on it -- one bad settings
		// row must not stop the lifecycle. The condition is logged
		// for the operator; the counts and the deadline stay honest.
		slog.Error("trash expiry: retention setting is corrupt, using the default", "error", err)
	}

	rows, err := queries.ListExpiredAssets(ctx, dbgen.ListExpiredAssetsParams{
		RetentionDays: int32(retention),
		LimitCount:    ExpiryBatchLimit,
	})
	if err != nil {
		return ExpiryCounts{}, fmt.Errorf("trash expiry: list expired assets: %w", err)
	}

	counts := ExpiryCounts{}
	for _, row := range rows {
		assetID := uuid.UUID(row.ID.Bytes)

		// The external arm: its own transaction first (the state lock,
		// then the source removal, then the guarded delete), so the
		// file goes only while the row is frozen. The row's stored
		// trash_path is the HISTORICAL copy an older version moved
		// into data/trash/<assetID>/; it is cleaned up after the
		// commit like the derived trees, because it was the server's
		// own file.
		if row.StorageKind == dbgen.StorageKindExternal {
			deleted, removedSource, err := expireExternalAsset(ctx, pool, row, int32(retention))
			if err != nil {
				// A refused source removal keeps the row and the file:
				// the row retries next run, once the operator has
				// fixed the permission. One folder must not stall the
				// whole sweep.
				slog.Error("trash expiry: an external source file could not be removed, the row stays",
					"error", err, "asset_id", assetID, "path", row.FilePath)
				continue
			}
			if deleted == 0 {
				continue
			}
			counts.Expired++
			var trashPath string
			if row.TrashPath.Valid {
				trashPath = row.TrashPath.String
			}
			if err := storage.RemoveExternalAssetFiles(dataDir, trashPath, assetID.String()); err != nil {
				// Best-effort by design: the row is already deleted,
				// so the failure is a leak, not data loss, and
				// failing the run here would only retry a no-op.
				slog.Error("trash expiry: remove files of expired external asset", "error", err, "asset_id", assetID)
			}
			if removedSource || trashPath != "" {
				// The source file this run removed, or the historical
				// trash copy it cleaned: either way one file of the
				// purge's left the disk.
				counts.FilesRemoved++
			}
			if bus != nil && !row.IsComponent {
				bus.Publish("asset.deleted", map[string]string{
					"assetId": assetID.String(),
					"kind":    string(row.MediaKind),
				})
			}
			continue
		}

		// A SHARED MOTION SURVIVES ITS FIRST STILL. A Live Photo's
		// component can be referenced by more than one still (a burst
		// by checksum), and the trash marks the whole pair when any
		// one of them is trashed. Expiring the component while another
		// LIVE still still plays it would break that still's motion,
		// so a live reference keeps the row and its bytes; the still's
		// own expiry (later) is the run that finally lets it go.
		if row.IsComponent {
			stills, err := queries.ListLivePhotoStillsOfMotion(ctx, row.ID)
			if err != nil {
				return counts, fmt.Errorf("trash expiry: list the stills of %s: %w", assetID, err)
			}
			liveReferences := 0
			for _, still := range stills {
				if !still.DeletedAt.Valid {
					liveReferences++
				}
			}
			if liveReferences > 0 {
				continue
			}
		}

		// The shared-blob reference count runs BEFORE the row delete
		// and excludes the row itself by id, so it answers the same
		// whichever side of the delete it runs on. Every OTHER row
		// counts, trashed rows included: a trashed row can still be
		// restored, and restoring it must find its file.
		refs, err := queries.CountAssetFileReferences(ctx, dbgen.CountAssetFileReferencesParams{
			FilePath: row.FilePath,
			ID:       row.ID,
		})
		if err != nil {
			return counts, fmt.Errorf("trash expiry: count file references of asset %s: %w", assetID, err)
		}

		// The guarded delete: a row restored (or already purged by a
		// concurrent run) since the listing matches nothing, and the
		// run skips its files -- the restore-vs-expiry race guard, in
		// the statement itself. The face cluster sweep shares its
		// transaction (a face of the row can be a cluster's
		// representative, and the schema's foreign key demands the
		// re-home or the dissolve before the cascade), so a guard that
		// matches nothing rolls the sweep back with it.
		deleted, err := expireAsset(ctx, pool, row, int32(retention))
		if err != nil {
			return counts, fmt.Errorf("trash expiry: expire asset %s: %w", assetID, err)
		}
		if deleted == 0 {
			continue
		}
		counts.Expired++

		if err := storage.RemoveAssetFiles(dataDir, row.FilePath, assetID.String(), refs); err != nil {
			// Best-effort by design: the row is already deleted, so
			// the failure is a leak, not data loss, and failing the
			// run here would only retry a no-op.
			slog.Error("trash expiry: remove files of expired asset", "error", err, "asset_id", assetID)
		}
		if refs == 0 {
			counts.FilesRemoved++
		}
		if bus != nil && !row.IsComponent {
			// Components stay silent (see the function comment): the
			// row is purged above like any other, but no client view
			// ever listed it, so there is nothing to announce.
			bus.Publish("asset.deleted", map[string]string{
				"assetId": assetID.String(),
				"kind":    string(row.MediaKind),
			})
		}
	}
	return counts, nil
}

// expireExternalAsset purges one expired external row. The order is
// the explicit delete's, and it is the opposite of the blob arm's on
// purpose: the SOURCE file is the family's, so it goes before the row
// -- a removal the operating system refuses must leave the record
// standing, or the family loses its last trace of a photo that is
// still on disk. So one transaction holds the state lock, the source
// removal, the face cluster sweep and the guarded row delete; a
// refusal rolls the whole thing back and the caller keeps the row for
// the next run.
//
// The lock's answer is the run's authority, not the listing's. A
// restore that committed between the listing and this lock has
// already flipped the row live; this transaction waits for it to
// commit, reads 'live', and leaves the row and its file alone -- the
// stale listing must never send os.Remove at a row the family just
// restored. ExpireAsset's deleted_at guard would then match zero rows
// and roll the sweep back, but the source removal would not roll
// back. The blob arm is safe without this check only because its file
// removal follows a delete that the same guard already refused; the
// external arm removes the file first, so the guard has to happen
// before it.
//
// removedSource reports whether a file actually left the disk: false
// for a MISSING orphan mark (its source went on its own, nothing to
// remove) and for a row with no album root covering its path.
func expireExternalAsset(ctx context.Context, pool *pgxpool.Pool, row dbgen.ListExpiredAssetsRow, retentionDays int32) (deleted int64, removedSource bool, err error) {
	tx, err := pool.Begin(ctx)
	if err != nil {
		return 0, false, fmt.Errorf("begin the external expiry transaction: %w", err)
	}
	// The rollback is a no-op after a successful commit.
	defer func() { _ = tx.Rollback(ctx) }()
	queries := dbgen.New(tx)

	// The state lock first: the file removal below must not race a
	// restore that would put the row back in the library.
	locked, err := queries.LockAssetForPurge(ctx, row.ID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			// The row left (a purge or a restore raced the listing).
			return 0, false, nil
		}
		return 0, false, fmt.Errorf("lock the expired external asset: %w", err)
	}
	if locked.Status == dbgen.AssetStatusLive {
		// The listing is stale: the row was restored between it and
		// this lock, and the restore won. Nothing of a live row is
		// the expiry's to remove, and the rollback undoes nothing
		// because nothing ran yet.
		return 0, false, nil
	}

	// The source, against the roots the album rows name. A row inside
	// the retention window's listing but with no root covering its
	// path removes nothing -- the app was never given that folder --
	// and a MISSING row removes nothing either: its mark says the app
	// saw the file leave, so anything at that path now belongs to
	// someone else (a returned file the next scan revives, or new
	// bytes). Both purge their row alone.
	roots, err := queries.ListAlbumRootsOfAsset(ctx, dbgen.ListAlbumRootsOfAssetParams{
		AssetID:  row.ID,
		FilePath: row.FilePath,
	})
	if err != nil {
		return 0, false, fmt.Errorf("read the album roots of the expired asset: %w", err)
	}
	if locked.Status != dbgen.AssetStatusMissing {
		if err := storage.RemoveExternalSourceFileAmong(roots, row.FilePath); err != nil {
			return 0, false, fmt.Errorf("remove the source file: %w", err)
		}
		removedSource = len(roots) > 0
	}

	if err := queries.RehomeClusterRepresentatives(ctx, dbgen.RehomeClusterRepresentativesParams{
		AssetID: row.ID,
	}); err != nil {
		return 0, false, fmt.Errorf("rehome the clusters of the asset's faces: %w", err)
	}
	if err := queries.DissolveVacatedClusters(ctx, dbgen.DissolveVacatedClustersParams{
		AssetID: row.ID,
	}); err != nil {
		return 0, false, fmt.Errorf("dissolve the clusters the asset's faces held: %w", err)
	}

	deleted, err = queries.ExpireAsset(ctx, dbgen.ExpireAssetParams{
		ID:            row.ID,
		RetentionDays: retentionDays,
	})
	if err != nil {
		return 0, false, err
	}
	if deleted == 0 {
		// Restored or already purged concurrently: nothing happened,
		// and the rollback undoes the sweep. The source was already
		// removed, which the caller's counts deliberately do not
		// claim (they count purged rows).
		return 0, false, nil
	}
	if err := tx.Commit(ctx); err != nil {
		return 0, false, fmt.Errorf("commit the asset expiry: %w", err)
	}
	return deleted, removedSource, nil
}

// expireAsset purges one expired row inside a transaction that also
// carries the face cluster sweep: the cluster representatives re-home
// or dissolve before the cascade removes the row's faces (the
// schema's foreign key holds every representative to a live face --
// see the db package's faces.sql sweep queries), and the guarded
// delete keeps the restore-vs-expiry race safe -- a row restored
// since the listing matches nothing and the whole transaction,
// sweep included, rolls back.
func expireAsset(ctx context.Context, pool *pgxpool.Pool, row dbgen.ListExpiredAssetsRow, retentionDays int32) (int64, error) {
	tx, err := pool.Begin(ctx)
	if err != nil {
		return 0, fmt.Errorf("begin the asset expiry transaction: %w", err)
	}
	// The rollback is a no-op after a successful commit.
	defer func() { _ = tx.Rollback(ctx) }()
	queries := dbgen.New(tx)

	if err := queries.RehomeClusterRepresentatives(ctx, dbgen.RehomeClusterRepresentativesParams{
		AssetID: row.ID,
	}); err != nil {
		return 0, fmt.Errorf("rehome the clusters of the asset's faces: %w", err)
	}
	if err := queries.DissolveVacatedClusters(ctx, dbgen.DissolveVacatedClustersParams{
		AssetID: row.ID,
	}); err != nil {
		return 0, fmt.Errorf("dissolve the clusters the asset's faces held: %w", err)
	}

	deleted, err := queries.ExpireAsset(ctx, dbgen.ExpireAssetParams{
		ID:            row.ID,
		RetentionDays: retentionDays,
	})
	if err != nil {
		return 0, err
	}
	if deleted == 0 {
		// Restored or already purged concurrently: nothing happened,
		// and the rollback undoes the sweep.
		return 0, nil
	}
	if err := tx.Commit(ctx); err != nil {
		return 0, fmt.Errorf("commit the asset expiry: %w", err)
	}
	return deleted, nil
}
