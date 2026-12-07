// The originals-tree read of the boot adoption: what the managed tree
// can still tell a rebuild about the files in it. The layout the upload
// receiver writes (originals/<ownerID>/<rendered>.<ext>, Place) is the
// whole provenance left after a catalog loss, so the reader below
// derives the content identity from the bytes themselves -- the digest,
// the size, the format the magic bytes prove, the narrow EXIF header --
// and the owner from the first path segment. Nothing here writes.
//
// The parse stops at what storage owns: dimensions and duration are the
// decode layer's (media imports this package, so this package cannot
// import it back), and the adoption's time resolution, row shape and
// pipeline dispatch belong to maintenance.

package storage

import (
	"errors"
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
	"strings"
	"time"

	"github.com/google/uuid"
)

// ErrNotMedia marks an original whose extension is outside the upload
// format whitelist: a stray file the tree must keep and the adoption
// must not turn into an asset. It is a skip, never a failure.
var ErrNotMedia = errors.New("storage: original is not a whitelisted media file")

// ErrNotOriginalPath marks a tree entry that is not shaped like an
// uploaded original -- no originals/ prefix, or no owner segment. The
// adoption skips it: an entry the layout cannot explain is not a
// restorable photo, and guessing an owner for it is the one wrong
// answer the adoption may not give.
var ErrNotOriginalPath = errors.New("storage: not an originals-tree path")

// OriginalFile is one regular file found in the originals tree, read
// far enough to rebuild its asset row: the identity the upload's
// insert recorded (path, name, size, digest, format) plus the two
// values the disk still carries and a row cannot (the modification
// time and the EXIF capture header).
type OriginalFile struct {
	// RelPath is the portable slash-separated path relative to the
	// data root exactly as a blob row's file_path carries it.
	RelPath string
	// OwnerID is the UUID the first path segment names.
	OwnerID uuid.UUID
	// Filename is the file name the tree shows -- the row's
	// original_filename, and the only trace of the name the owner
	// once saw.
	Filename string
	// Size is the byte count, and Checksum the sha256 hex digest, of
	// the file as read.
	Size     int64
	Checksum string
	// MIMEType is the canonical content type of the whitelisted
	// format the file's extension names, recorded the way an upload
	// records it.
	MIMEType string
	// Video reports the video family (the row's media_kind derives
	// from it, as on the upload path).
	Video bool
	// Ext is the normalized extension the format was looked up by.
	Ext string
	// ModTime is the file's modification time -- the capture-time
	// fallback when the bytes carry no resolvable EXIF instant.
	ModTime time.Time
	// Header is the narrow EXIF capture header the ingest parse
	// understands (JPEG and TIFF only). It may be empty; the caller's
	// fallback chain then governs.
	Header MediaHeader
}

// TempOriginalPrefix names the app's own staging files for a capture-
// time rewrite (metawrite's staged copy): a file carrying it is never
// an original -- it is either in flight or crash residue -- so no
// listing, adoption, verification or source scan may treat it as
// media. Managed originals stage outside the tree; a directory album's
// source must stage beside itself (the family's folder may be another
// filesystem, and the commit is a rename), which is why the name --
// not the location -- is what every reader filters on.
const TempOriginalPrefix = ".lumemor-meta-"

// IsTempOriginal reports whether a name is one of the app's staging
// files (see TempOriginalPrefix).
func IsTempOriginal(name string) bool {
	return strings.HasPrefix(filepath.Base(filepath.FromSlash(name)), TempOriginalPrefix)
}

// ListOriginals walks <dataDir>/originals and returns every regular
// file's portable relative path, in the lexical order the walk yields.
// The listing is deliberately dumb: it classifies nothing, so the
// caller can report what it skipped and why. Symbolic links are not
// followed and are not returned -- the walk's own rule, and the right
// one here: an adopted asset must own bytes, never a pointer that can
// vanish from under the row.
//
// A missing tree is an error rather than an empty listing: EnsureLayout
// creates it before anything calls this, so a missing root means the
// data root is wrong, and answering "no originals" would let the boot
// report a completed repair it never looked at.
func ListOriginals(dataDir string) ([]string, error) {
	if dataDir == "" {
		return nil, errors.New("storage: list originals: empty data root")
	}
	root := filepath.Join(dataDir, "originals")
	paths := make([]string, 0, 64)
	err := filepath.WalkDir(root, func(path string, entry fs.DirEntry, err error) error {
		if err != nil {
			return err
		}
		if !entry.Type().IsRegular() {
			return nil
		}
		if IsTempOriginal(entry.Name()) {
			// A crashed capture-time rewrite's staged copy: never an
			// original, whatever its extension says.
			return nil
		}
		rel, err := filepath.Rel(dataDir, path)
		if err != nil {
			return err
		}
		paths = append(paths, filepath.ToSlash(rel))
		return nil
	})
	if err != nil {
		return nil, fmt.Errorf("storage: list originals: %w", err)
	}
	return paths, nil
}

// ParseOriginalOwner reads the owner id an original's relative path
// names: the segment between "originals/" and the rest, which Place
// wrote from the owning account. A path without that shape -- a stray
// file at the tree root, a deeper entry whose second segment is not a
// UUID -- answers ErrNotOriginalPath.
func ParseOriginalOwner(rel string) (uuid.UUID, error) {
	segments := strings.Split(filepath.ToSlash(rel), "/")
	if len(segments) < 3 || segments[0] != "originals" {
		return uuid.Nil, fmt.Errorf("%w: %q is not originals/<owner>/<path>", ErrNotOriginalPath, rel)
	}
	owner, err := uuid.Parse(segments[1])
	if err != nil {
		return uuid.Nil, fmt.Errorf("%w: %q names no owner id", ErrNotOriginalPath, rel)
	}
	return owner, nil
}

// IsMediaOriginal reports whether an original's extension is inside the
// upload format whitelist -- the cheap half of the media test, decidable
// from the name alone. It answers exactly the extensions InspectOriginal
// accepts a format for; a false answer there and here never disagree.
func IsMediaOriginal(rel string) bool {
	if IsTempOriginal(rel) {
		return false
	}
	_, ok := uploadFormats[originalExt(rel)]
	return ok
}

// originalExt returns the canonical (lower-case, alias-folded) dotless
// extension of the file name in rel.
func originalExt(rel string) string {
	name := filepath.Base(filepath.ToSlash(rel))
	return NormalizeExt(strings.TrimPrefix(extOf(name), "."))
}

// InspectOriginal reads one original once and answers everything the
// disk can still say about it: the digest, the size, the format the
// magic bytes prove, and the EXIF capture header. The read is the same
// one-pass identity read the directory rescan applies to its source
// files (ReadExternalFile), and the format gate is the upload
// receiver's own (FormatMatchesHead): a whitelisted extension whose
// bytes belong to something else is rejected, exactly as Seal rejects
// it, so adoption can never mint a row for a mislabelled file.
//
// ErrNotMedia and ErrNotOriginalPath are skip verdicts; any other error
// means the bytes could not be read (permissions, a vanished entry) and
// is likewise the caller's skip, not a fatal.
func InspectOriginal(dataDir, rel string) (OriginalFile, error) {
	owner, err := ParseOriginalOwner(rel)
	if err != nil {
		return OriginalFile{}, err
	}
	ext := originalExt(rel)
	format, ok := LookupUploadFormat(ext)
	if !ok {
		return OriginalFile{}, fmt.Errorf("%w: %q", ErrNotMedia, rel)
	}
	abs, err := ResolveStoredPath(dataDir, rel)
	if err != nil {
		return OriginalFile{}, err
	}
	checksum, size, head, err := ReadExternalFile(abs)
	if err != nil {
		return OriginalFile{}, fmt.Errorf("read original %s: %w", rel, err)
	}
	if !FormatMatchesHead(ext, head) {
		return OriginalFile{}, fmt.Errorf("original %s: the content does not match its %q extension", rel, ext)
	}
	info, err := os.Stat(abs)
	if err != nil {
		return OriginalFile{}, fmt.Errorf("stat original %s: %w", rel, err)
	}
	header, _ := ReadMediaHeader(abs)
	return OriginalFile{
		RelPath:  rel,
		OwnerID:  owner,
		Filename: filepath.Base(rel),
		Size:     size,
		Checksum: checksum,
		MIMEType: format.MIMEType,
		Video:    format.Video,
		Ext:      ext,
		ModTime:  info.ModTime(),
		Header:   header,
	}, nil
}
