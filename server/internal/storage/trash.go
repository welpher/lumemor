// The external asset's file operations: the ingest read, and the one
// WRITE the application performs on a family folder -- the permanent
// delete's removal of the source file.
//
// A directory album's referenced file is not copied at ingest (zero
// copy, zero move -- it stays wherever the family put it), and it does
// not move through the lifecycle either: a delete writes the record
// only, a restore clears it. The file moves exactly once, at the end
// of the retention window, when the owner's permanent delete finally
// removes it -- or immediately, when they delete permanently from the
// trash. That is the design's own words (删除 = 删应用记录 + 删磁盘
// 文件), and the refusal is honest: a source the process may not
// remove fails the delete explicitly, never silently skipping.
package storage

import (
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"fmt"
	"io"
	"net/http"
	"os"
	"path/filepath"
)

// sniffWindow is the leading byte count the external ingest reads
// for format sniffing -- the same 512-byte window the upload
// receiver captures while streaming (http.DetectContentType's own
// horizon), so a referenced file validates against exactly the
// sniffing discipline an uploaded one does.
const sniffWindow = 512

// ErrSourceOutsideRoot marks a source path that does not sit under the
// album root it was offered against. It is a distinct value because
// the callers legitimately try several roots (one asset may be a
// member of overlapping directory albums) and must tell "this root is
// not the one" apart from "the operating system refused".
var ErrSourceOutsideRoot = errors.New("storage: the source path is outside the album root")

// RemoveExternalSourceFileAmong removes one external asset's source
// file against the album roots the caller read from albums.root_path
// (most specific first, as ListAlbumRootsOfAsset orders them): the
// first root that contains the source is the one used, and a source
// under none of them is refused -- the app was never given a folder
// over that path, so it has nothing to remove and no business
// reaching for it.
//
// The set may be EMPTY for two ordinary states, and both remove
// nothing without complaint: a MISSING orphan mark whose file left
// its folder before anyone asked (the scan's business, not the
// delete's), and a position row whose album was removed first (the
// un-ingest never touched the family's file, so the row's later purge
// has no source to take). Silence is the honest answer there; only a
// root that DOES contain the path can produce the operating system's
// refusal, and that one is returned.
func RemoveExternalSourceFileAmong(albumRoots []string, sourcePath string) error {
	for _, root := range albumRoots {
		if root == "" || !filepath.IsAbs(root) {
			continue
		}
		err := RemoveExternalSourceFile(root, sourcePath)
		if errors.Is(err, ErrSourceOutsideRoot) {
			continue
		}
		return err
	}
	if len(albumRoots) == 0 {
		return nil
	}
	return fmt.Errorf("%w: source path %q sits under none of the %d album roots",
		ErrSourceOutsideRoot, sourcePath, len(albumRoots))
}

// RemoveExternalSourceFile removes one external asset's source file
// from the album's own root. This is the ONLY place the application
// deletes a file the family owns, so the two invariants are both
// enforced here and both refuse rather than guess:
//
//   - The ROOT comes from the album row (albums.root_path), never from
//     the asset row: the row's file_path is what a scan wrote, and a
//     corrupted row must not be able to widen the reach.
//   - The source, after filepath.Clean, must sit strictly UNDER the
//     cleaned root (the separator is appended before the prefix test,
//     so "/a/b-extra" does not pass as "/a/b", and the cleaned form
//     collapses ".." before the comparison).
//
// A file already gone is success: the expiry that owned it may race an
// equivalent delete, and the caller's row is being destroyed either
// way. Any other failure -- the operating system's permission above
// all -- is returned for the caller to answer honestly: the row is
// deleted only after this returns nil, so a refusal leaves the record
// and the file both in place.
func RemoveExternalSourceFile(albumRoot, sourcePath string) error {
	if albumRoot == "" {
		return fmt.Errorf("storage: RemoveExternalSourceFile: the album root is empty")
	}
	if !filepath.IsAbs(albumRoot) || !filepath.IsAbs(sourcePath) {
		return fmt.Errorf("storage: RemoveExternalSourceFile: album root %q and source %q must both be absolute",
			albumRoot, sourcePath)
	}
	// The root handed to the filesystem functions is THE cleaned root:
	// removing through the album's own directory never touches an
	// ancestor, and every component of the path below it is spelled
	// literally, so an intermediate symlink has nowhere to redirect the
	// unlink. (The final component is the source file itself, which the
	// walk admitted as a regular file, not a link.)
	root := filepath.Clean(albumRoot)
	clean := filepath.Clean(sourcePath)
	if !underManagedRoot(clean, root) || clean == root {
		return fmt.Errorf("%w: source path %q under album root %q", ErrSourceOutsideRoot, sourcePath, albumRoot)
	}
	return removeFileIfPresent(clean)
}

// ReadExternalFile reads one referenced file in a single pass and
// answers the values the rescan's ingest needs: the sha256 hex
// digest of the whole content, the byte count, and the leading
// sniff window (the upload receiver's own 512 bytes) for the format
// validation. The digest is computed over the same bytes the sniff
// window came from -- the read is one pass, head first.
func ReadExternalFile(path string) (checksum string, size int64, head []byte, err error) {
	file, err := os.Open(path)
	if err != nil {
		return "", 0, nil, fmt.Errorf("open the source file: %w", err)
	}
	defer func() { _ = file.Close() }()
	info, err := file.Stat()
	if err != nil {
		return "", 0, nil, fmt.Errorf("stat the source file: %w", err)
	}
	if !info.Mode().IsRegular() {
		return "", 0, nil, fmt.Errorf("the source file %q is not a regular file", path)
	}

	digest := sha256.New()
	head = make([]byte, sniffWindow)
	read, err := io.ReadFull(file, head)
	if err != nil && err != io.ErrUnexpectedEOF {
		return "", 0, nil, fmt.Errorf("read the source head: %w", err)
	}
	head = head[:read]
	if _, err := digest.Write(head); err != nil {
		return "", 0, nil, fmt.Errorf("hash the source head: %w", err)
	}
	copied, err := io.Copy(digest, file)
	if err != nil {
		return "", 0, nil, fmt.Errorf("hash the source body: %w", err)
	}
	return hex.EncodeToString(digest.Sum(nil)), int64(read) + copied, head, nil
}

// FormatMatchesHead reports whether a referenced file's leading
// bytes are consistent with the whitelisted extension it carries
// (canonical, lowercase, dotless): the same magic-byte validation
// the upload receiver's Seal applies over the streamed payload, on
// the same format table -- the rescan's reference-style ingest runs
// the content through the ingest pipeline's own gates rather than
// a parallel set. An extension outside the whitelist answers false
// with the caller's extension-lookup answer already distinguishing
// that case.
func FormatMatchesHead(ext string, head []byte) bool {
	rule, ok := uploadFormats[ext]
	if !ok {
		return false
	}
	return rule.consistentWith(http.DetectContentType(head), head)
}
