// The boot recovery of the upload staging directory: the second half
// of the upload's order. A row commits naming its final path, and the
// bytes move in afterwards, so the one crash window the order leaves
// is "row committed, file still staged" -- a state with a direction,
// which this walk repairs. The reverse state, a file in originals/
// no row names, is what staging outside the tree eliminates; the
// adoption remains for the genuinely lost database.

package storage

import (
	"context"
	"errors"
	"fmt"
	"io/fs"
	"log/slog"
	"os"
	"path/filepath"

	"github.com/google/uuid"
)

// UploadRow is what the recovery needs to know about one committed
// upload: where its bytes belong and what they must digest to.
type UploadRow struct {
	// FilePath is the row's stored file_path -- the FINAL path, since
	// the row commits before the move. The recovery resolves it
	// against the data root with the originals-tree guard.
	FilePath string
	// Checksum is the row's sha256 hex digest: the value the move
	// verifies on both sides.
	Checksum string
}

// UploadLookup answers the row a staged file's asset id names. ok is
// false when no row exists (the upload never committed); an error is
// a database failure the run cannot judge, and it stops the walk.
type UploadLookup func(ctx context.Context, assetID uuid.UUID) (row UploadRow, ok bool, err error)

// RecoverCounts is one recovery run's report: what the walk saw and
// what it did with it.
type RecoverCounts struct {
	// Scanned is the number of entries the staging directory held.
	Scanned int
	// Moved is the number of staged files landed at their row's final
	// path -- the crash-after-commit repair.
	Moved int
	// Deleted is the number of staged entries removed: no row (the
	// upload never committed), or a row whose bytes already sit at
	// its final path (the move ran and only the copy's removal did
	// not).
	Deleted int
	// Kept is the number of staged files left in place because
	// moving them was refused: a digest mismatch, a final path
	// occupied by different bytes, or an unreadable file. Every one
	// is logged; a later boot retries the same judgement.
	Kept int
	// Failed is the number of entries the walk could not even judge
	// (a listing or stat error). They are logged and left alone.
	Failed int
}

// RecoverUploads walks <dataDir>/upload at boot and settles every
// staged file against the committed rows:
//
//   - a staged file whose row exists and whose final path holds no
//     file -> MOVED there, digest-verified on both sides;
//   - a staged file whose row exists and whose final path already
//     holds the same bytes -> deleted (the move ran; only the
//     staged-side removal did not);
//   - a staged file with no row -> deleted (the upload genuinely
//     failed; the transaction never committed);
//   - anything else -> kept and logged.
//
// It runs before the HTTP server listens, so the first request sees
// the settled state, and it is idempotent: a second run over an
// unchanged staging directory moves nothing and deletes nothing that
// the first run left behind. A database failure stops the run with
// the counts so far -- the files stay staged, and the next boot
// resumes -- because guessing "no row" from an unreachable database
// would delete bytes a committed row names.
//
// The retired staging directory <dataDir>/tmp is emptied here too: a
// deployment upgraded past the link-then-insert flow may hold crash
// debris there, and nothing writes to it any more. Its files were by
// construction uncommitted (the old flow linked into originals/
// before the row existed), so removing the directory loses nothing.
func RecoverUploads(ctx context.Context, dataDir string, lookup UploadLookup, logger *slog.Logger) (RecoverCounts, error) {
	if dataDir == "" {
		return RecoverCounts{}, errors.New("storage recovery: empty data root")
	}
	if lookup == nil {
		return RecoverCounts{}, errors.New("storage recovery: no upload row lookup")
	}
	if logger == nil {
		logger = slog.Default()
	}
	var counts RecoverCounts

	staging := StagingDir(dataDir)
	entries, err := os.ReadDir(staging)
	if err != nil {
		return counts, fmt.Errorf("storage recovery: list upload staging %s: %w", staging, err)
	}
	counts.Scanned = len(entries)

	for _, entry := range entries {
		if err := ctx.Err(); err != nil {
			return counts, fmt.Errorf("storage recovery: stopped after %d of %d entries: %w", counts.Moved+counts.Deleted+counts.Kept+counts.Failed, len(entries), err)
		}
		if !entry.Type().IsRegular() {
			// The staging directory holds received files only; an
			// entry of another shape is not one, and guessing what it
			// is would be exactly the judgement this design removes.
			logger.Warn("upload recovery: leaving a non-file entry in staging", "path", filepath.Join(staging, entry.Name()))
			counts.Kept++
			continue
		}
		staged := filepath.Join(staging, entry.Name())
		assetID, parseErr := uuid.Parse(entry.Name())
		if parseErr != nil {
			// A name that is not an asset id cannot map to a row, so
			// nothing can own it: it is a failed upload's residue.
			if err := os.Remove(staged); err != nil {
				logger.Warn("upload recovery: cannot remove an unowned staged file", "path", staged, "error", err)
				counts.Failed++
				continue
			}
			logger.Info("upload recovery: removed a staged file no asset id names", "path", staged)
			counts.Deleted++
			continue
		}
		row, found, err := lookup(ctx, assetID)
		if err != nil {
			return counts, fmt.Errorf("storage recovery: look up asset %s: %w", assetID, err)
		}
		if !found {
			// The transaction never committed: the bytes are this
			// request's residue and nothing names them.
			if err := os.Remove(staged); err != nil {
				logger.Warn("upload recovery: cannot remove an uncommitted staged file", "path", staged, "error", err)
				counts.Failed++
				continue
			}
			logger.Info("upload recovery: removed a staged file whose row never committed",
				"path", staged, "asset_id", assetID)
			counts.Deleted++
			continue
		}

		target, err := ResolveStoredPath(dataDir, row.FilePath)
		if err != nil {
			logger.Error("upload recovery: the row's file path is unusable; leaving the staged bytes",
				"path", staged, "asset_id", assetID, "file_path", row.FilePath, "error", err)
			counts.Kept++
			continue
		}
		// The completed move's leftover: the bytes are already at the
		// final path. The digests decide whether the staged copy is
		// genuinely redundant -- a second file under the same name
		// must never be assumed.
		if _, statErr := os.Stat(target); statErr == nil {
			placedChecksum, _, _, readErr := ReadExternalFile(target)
			stagedChecksum, _, _, stagedErr := ReadExternalFile(staged)
			if readErr != nil || stagedErr != nil || placedChecksum != stagedChecksum {
				logger.Error("upload recovery: a staged file duplicates an occupied final path with different bytes; leaving both",
					"path", staged, "asset_id", assetID, "file_path", row.FilePath)
				counts.Kept++
				continue
			}
			if err := os.Remove(staged); err != nil {
				logger.Warn("upload recovery: cannot remove the redundant staged copy", "path", staged, "error", err)
				counts.Failed++
				continue
			}
			logger.Info("upload recovery: removed the staged copy of an already-placed file",
				"path", staged, "asset_id", assetID, "file_path", row.FilePath)
			counts.Deleted++
			continue
		} else if !errors.Is(statErr, fs.ErrNotExist) {
			logger.Warn("upload recovery: cannot stat the final path; leaving the staged bytes",
				"path", staged, "asset_id", assetID, "file_path", row.FilePath, "error", statErr)
			counts.Failed++
			continue
		}

		// The crash-after-commit repair: the row is durable and its
		// bytes are here. The move is the request path's own
		// primitive, digest-verified on both sides.
		if err := moveVerified(staged, row.FilePath, target, row.Checksum); err != nil {
			logger.Error("upload recovery: refusing to move a staged file into place",
				"path", staged, "asset_id", assetID, "file_path", row.FilePath, "error", err)
			counts.Kept++
			continue
		}
		logger.Info("upload recovery: moved a committed upload's bytes into place",
			"path", staged, "asset_id", assetID, "file_path", row.FilePath)
		counts.Moved++
	}

	// The retired staging directory: emptied, never created again.
	if err := sweepRetiredTmp(dataDir, logger); err != nil {
		return counts, err
	}
	return counts, nil
}

// sweepRetiredTmp clears <dataDir>/tmp, the staging directory of the
// retired link-then-insert flow. A missing directory is success (every
// boot after the upgrade); anything it holds is crash debris of a
// flow that no longer runs, so it goes unconditionally.
func sweepRetiredTmp(dataDir string, logger *slog.Logger) error {
	retired := filepath.Join(dataDir, "tmp")
	entries, err := os.ReadDir(retired)
	if errors.Is(err, fs.ErrNotExist) {
		return nil
	}
	if err != nil {
		return fmt.Errorf("storage recovery: list the retired staging %s: %w", retired, err)
	}
	for _, entry := range entries {
		path := filepath.Join(retired, entry.Name())
		if err := os.RemoveAll(path); err != nil {
			return fmt.Errorf("storage recovery: remove retired staged %s: %w", path, err)
		}
		logger.Info("upload recovery: removed debris of the retired staging directory", "path", path)
	}
	if err := os.Remove(retired); err != nil && !errors.Is(err, fs.ErrNotExist) {
		// A non-empty directory between the listing and the removal
		// means a stray writer; leaving it is a leak, not data loss.
		logger.Warn("upload recovery: cannot remove the retired staging directory", "path", retired, "error", err)
	}
	return nil
}
