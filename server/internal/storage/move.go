// The verified move: how a staged upload's bytes reach the originals
// tree, and how the boot recovery finishes a move the process died
// before. One primitive serves both -- the request path and the
// recovery must land the bytes the same way, or a crash-repaired move
// could differ from an ordinary one.

package storage

import (
	"errors"
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
)

// moveVerified renames a staged file to its final path and verifies
// its sha256 hex digest BEFORE and AFTER the rename.
//
// The digest cannot change across a rename, so the two reads are not
// a corruption guard: they are an accident vaccine. The before-read
// proves the source is the bytes the caller recorded for this asset;
// the after-read proves the file now under the final name is those
// same bytes. Under concurrency a name mix-up or a reused staging
// path would otherwise point a committed row at somebody else's file,
// and no later reader would notice.
//
// The final path must be free. A rename would silently replace an
// existing original, and a template path names a file the owner can
// recognize: the move therefore refuses a target that exists (the
// resolver reserved the name, so an entry here is another writer's).
// The parent directory is created first, which is also what makes the
// recovery able to land a file whose date folder never existed.
//
// A failure before the rename leaves the staged file exactly where it
// was: the caller has a committed row naming targetRel and no bytes
// there, which is the recoverable state the boot recovery completes.
// A failure AFTER the rename (the destination re-read) is the one
// state the move cannot undo -- something replaced the file inside
// the rename window -- so it is reported loudly and the file is left
// where it is: deleting it would trade a detectable wrong file for an
// undetectable absent one.
func moveVerified(stagedPath, targetRel, targetAbs, checksum string) error {
	stagedChecksum, _, _, err := ReadExternalFile(stagedPath)
	if err != nil {
		return fmt.Errorf("verify staged file %s: %w", stagedPath, err)
	}
	if stagedChecksum != checksum {
		return fmt.Errorf("staged file %s digest %s is not the recorded %s; refusing the move", stagedPath, stagedChecksum, checksum)
	}
	if err := os.MkdirAll(filepath.Dir(targetAbs), 0o755); err != nil {
		return fmt.Errorf("create %s: %w", filepath.Dir(targetAbs), err)
	}
	if _, err := os.Lstat(targetAbs); err == nil {
		return fmt.Errorf("%s already exists; refusing to replace it", targetRel)
	} else if !errors.Is(err, fs.ErrNotExist) {
		return fmt.Errorf("stat %s: %w", targetAbs, err)
	}
	if err := os.Rename(stagedPath, targetAbs); err != nil {
		return fmt.Errorf("rename %s to %s: %w", stagedPath, targetAbs, err)
	}
	placedChecksum, _, _, err := ReadExternalFile(targetAbs)
	if err != nil {
		return fmt.Errorf("verify placed file %s: %w", targetAbs, err)
	}
	if placedChecksum != checksum {
		return fmt.Errorf("placed file %s digest %s is not the recorded %s", targetAbs, placedChecksum, checksum)
	}
	return nil
}
