package maintenance

import (
	"context"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/welpher/lumemor/server/internal/db"
	"github.com/welpher/lumemor/server/internal/db/dbtest"
	dbgen "github.com/welpher/lumemor/server/internal/db/gen"
)

// seedAsset inserts one asset row naming a stored file and records its
// state: the sweep's whole input is (the rows' file paths, the tree),
// so the fixture writes the rows directly -- no pipeline runs, and the
// media metadata is filler. trashed stamps deleted_at, which must NOT
// exempt the row's file from being referenced.
func seedAsset(t *testing.T, pool *pgxpool.Pool, owner uuid.UUID, filePath, checksum string, external, isComponent, trashed bool) {
	t.Helper()
	kind := "blob"
	if external {
		kind = "external"
	}
	var deletedAt any
	if trashed {
		deletedAt = time.Now()
	}
	if _, err := pool.Exec(context.Background(), `
		INSERT INTO assets (
			id, owner_id, storage_kind, file_path, checksum, original_filename,
			file_size, mime_type, media_kind, is_component, width, height,
			taken_at, taken_at_source, pending_jobs, deleted_at, status
		) VALUES ($1, $2, '`+kind+`', $3, $4, $5, 1024, 'image/jpeg', 'image', $6, 0, 0,
			now(), 'import', 0, $7,
			CASE WHEN $7::timestamptz IS NULL THEN 'live'::asset_status ELSE 'trashed'::asset_status END)`,
		uuid.Must(uuid.NewV7()), owner, filePath, checksum,
		filepath.Base(filePath), isComponent, deletedAt); err != nil {
		t.Fatalf("insert the %s fixture row %s: %v", kind, filePath, err)
	}
}

// TestSweepOrphanOriginals pins the three states the sweep separates:
// a file a blob row references stays (live, trashed and component rows
// alike), a file no row references and older than the window goes, an
// external row's source file is outside the managed tree and is never
// touched, and a young orphan is left for the next run.
func TestSweepOrphanOriginals(t *testing.T) {
	pool := dbtest.New(t)
	if err := db.Migrate(context.Background(), pool); err != nil {
		t.Fatalf("apply migrations: %v", err)
	}
	queries := dbgen.New(pool)
	dataDir := t.TempDir()
	if err := os.MkdirAll(filepath.Join(dataDir, "originals", "owner"), 0o755); err != nil {
		t.Fatalf("create the originals tree: %v", err)
	}

	owner := uuid.Must(uuid.NewV7())
	if _, err := pool.Exec(context.Background(), `
		INSERT INTO users (id, name, email, password_hash)
		VALUES ($1, 'Ada', 'ada@example.com', 'x')`, owner); err != nil {
		t.Fatalf("insert the owner: %v", err)
	}

	// The tree: the referenced files, one old orphan, one young
	// orphan. The external row's file lives outside the data root.
	liveRel := "originals/owner/live.jpg"
	trashedRel := "originals/owner/trashed.jpg"
	componentRel := "originals/owner/component.mov"
	orphanRel := "originals/owner/orphan.jpg"
	youngRel := "originals/owner/young.jpg"
	externalPath := filepath.Join(t.TempDir(), "from-a-folder.jpg")
	for _, rel := range []string{liveRel, trashedRel, componentRel, orphanRel, youngRel} {
		writeFixture(t, filepath.Join(dataDir, filepath.FromSlash(rel)))
	}
	writeFixture(t, externalPath)

	seedAsset(t, pool, owner, liveRel, "checksum-live", false, false, false)
	seedAsset(t, pool, owner, trashedRel, "checksum-trashed", false, false, true)
	seedAsset(t, pool, owner, componentRel, "checksum-component", false, true, false)
	seedAsset(t, pool, owner, externalPath, "checksum-external", true, false, false)

	// Age everything well past the window; the young orphan keeps its
	// fresh mtime.
	old := time.Now().Add(-2 * time.Hour)
	for _, rel := range []string{liveRel, trashedRel, componentRel, orphanRel} {
		ageFixture(t, filepath.Join(dataDir, filepath.FromSlash(rel)), old)
	}

	result, err := SweepOrphanOriginals(context.Background(), queries, dataDir, time.Hour, time.Now())
	if err != nil {
		t.Fatalf("sweep orphan originals: %v", err)
	}
	if result.Scanned != 5 {
		t.Errorf("scanned = %d, want the tree's 5 files", result.Scanned)
	}
	if result.Removed != 1 {
		t.Errorf("removed = %d, want the one old unreferenced file", result.Removed)
	}

	for _, rel := range []string{liveRel, trashedRel, componentRel, youngRel} {
		requirePresent(t, filepath.Join(dataDir, filepath.FromSlash(rel)), true)
	}
	requirePresent(t, filepath.Join(dataDir, filepath.FromSlash(orphanRel)), false)
	requirePresent(t, externalPath, true)

	// The second run is idempotent: nothing new to remove.
	result, err = SweepOrphanOriginals(context.Background(), queries, dataDir, time.Hour, time.Now())
	if err != nil {
		t.Fatalf("second sweep: %v", err)
	}
	if result.Removed != 0 {
		t.Errorf("second run removed = %d, want 0", result.Removed)
	}
}

// TestSweepOrphanOriginalsRefusesNoLister pins the caller-bug guards:
// an unwired lister or an empty data root must fail loudly rather than
// sweep a relative path.
func TestSweepOrphanOriginalsRefusesNoLister(t *testing.T) {
	if _, err := SweepOrphanOriginals(context.Background(), nil, t.TempDir(), time.Minute, time.Now()); err == nil {
		t.Error("sweep with no lister = nil error, want a refusal")
	}
	if _, err := SweepOrphanOriginals(context.Background(), staticPaths(nil), "", time.Minute, time.Now()); err == nil {
		t.Error("sweep with an empty data root = nil error, want a refusal")
	}
}

// TestSweepOrphanOriginalsRefusesEmptyLibraryOnFullDisk is the gate's
// whole point: a database that lost its rows answers an empty listing
// while the originals tree still holds the family's library. The
// sweep must refuse rather than treat every original as a leak.
//
// The pre-fix failure, for the review: without the gate this exact
// fixture removes all 101 files, answers no error, and leaves an
// empty tree -- the state no backup of the rows can undo, because the
// bytes are the originals.
func TestSweepOrphanOriginalsRefusesEmptyLibraryOnFullDisk(t *testing.T) {
	dataDir := t.TempDir()
	paths := make([]string, 0, 101)
	for i := 0; i < 101; i++ {
		rel := filepath.ToSlash(filepath.Join("originals", "owner", fmt.Sprintf("IMG_%04d.jpg", i)))
		writeFixture(t, filepath.Join(dataDir, filepath.FromSlash(rel)))
		ageFixture(t, filepath.Join(dataDir, filepath.FromSlash(rel)), time.Now().Add(-2*time.Hour))
		paths = append(paths, rel)
	}

	result, err := SweepOrphanOriginals(context.Background(), staticPaths(nil), dataDir, time.Hour, time.Now())
	if err == nil {
		t.Fatal("an empty listing over 101 files = nil error, want a refusal")
	}
	if !errors.Is(err, ErrOrphanSweepRefused) {
		t.Errorf("the refusal = %v, want it to wrap ErrOrphanSweepRefused (the boot logs the two cases apart)", err)
	}
	if result.Removed != 0 {
		t.Errorf("removed = %d, want 0 -- the gate removes nothing", result.Removed)
	}
	if result.Scanned != 101 {
		t.Errorf("scanned = %d, want the tree's 101 files reported", result.Scanned)
	}
	for _, rel := range paths {
		requirePresent(t, filepath.Join(dataDir, filepath.FromSlash(rel)), true)
	}
}

// TestSweepOrphanOriginalsEmptyLibraryFloor pins the floor's edges: an
// empty tree (a brand-new deployment) sweeps clean, a handful of files
// (a test, a fresh install with a stray upload) sweeps clean, and the
// floor itself is the last size that still sweeps -- the refusal
// starts ABOVE it. Below the floor the pre-existing behaviour stands:
// an unreferenced file is removed, because at that size the listing is
// believed.
func TestSweepOrphanOriginalsEmptyLibraryFloor(t *testing.T) {
	t.Run("EmptyTree", func(t *testing.T) {
		dataDir := t.TempDir()
		if err := os.MkdirAll(filepath.Join(dataDir, "originals"), 0o755); err != nil {
			t.Fatalf("create the originals tree: %v", err)
		}
		result, err := SweepOrphanOriginals(context.Background(), staticPaths(nil), dataDir, time.Hour, time.Now())
		if err != nil {
			t.Fatalf("the empty-tree sweep = %v, want a clean new deployment", err)
		}
		if result.Scanned != 0 || result.Removed != 0 {
			t.Errorf("the empty-tree sweep = (scanned %d, removed %d), want (0, 0)", result.Scanned, result.Removed)
		}
	})

	t.Run("BelowTheFloor", func(t *testing.T) {
		dataDir := t.TempDir()
		for i := 0; i < 50; i++ {
			rel := filepath.ToSlash(filepath.Join("originals", "owner", fmt.Sprintf("IMG_%04d.jpg", i)))
			writeFixture(t, filepath.Join(dataDir, filepath.FromSlash(rel)))
			ageFixture(t, filepath.Join(dataDir, filepath.FromSlash(rel)), time.Now().Add(-2*time.Hour))
		}
		result, err := SweepOrphanOriginals(context.Background(), staticPaths(nil), dataDir, time.Hour, time.Now())
		if err != nil {
			t.Fatalf("the 50-file sweep = %v, want no refusal below the floor", err)
		}
		if result.Removed != 50 {
			t.Errorf("removed = %d, want the 50 unreferenced files (the floor is not a freeze)", result.Removed)
		}
	})

	t.Run("AtTheFloor", func(t *testing.T) {
		dataDir := t.TempDir()
		for i := 0; i < orphanSweepEmptyLibraryFloor; i++ {
			rel := filepath.ToSlash(filepath.Join("originals", "owner", fmt.Sprintf("IMG_%04d.jpg", i)))
			writeFixture(t, filepath.Join(dataDir, filepath.FromSlash(rel)))
			ageFixture(t, filepath.Join(dataDir, filepath.FromSlash(rel)), time.Now().Add(-2*time.Hour))
		}
		result, err := SweepOrphanOriginals(context.Background(), staticPaths(nil), dataDir, time.Hour, time.Now())
		if err != nil {
			t.Fatalf("the at-the-floor sweep = %v, want no refusal (the gate starts above it)", err)
		}
		if result.Removed != orphanSweepEmptyLibraryFloor {
			t.Errorf("removed = %d, want the floor's %d files", result.Removed, orphanSweepEmptyLibraryFloor)
		}
	})
}

// TestSweepOrphanOriginalsGateSparesReferencedFiles is the
// non-regression half of the gate: a listing that names ANY row is a
// listing the rows exist for, so a full tree beside it sweeps exactly
// as it always did. Half referenced, half orphaned: the orphans go and
// the referenced files stay; and an all-orphan tree over a listing
// that names rows elsewhere (their files already gone) still sweeps --
// the gate is about an EMPTY listing, not about an empty-looking disk.
func TestSweepOrphanOriginalsGateSparesReferencedFiles(t *testing.T) {
	t.Run("HalfReferenced", func(t *testing.T) {
		dataDir := t.TempDir()
		referenced := make([]string, 0, 60)
		orphaned := make([]string, 0, 60)
		for i := 0; i < 60; i++ {
			keep := filepath.ToSlash(filepath.Join("originals", "owner", fmt.Sprintf("keep_%04d.jpg", i)))
			drop := filepath.ToSlash(filepath.Join("originals", "owner", fmt.Sprintf("drop_%04d.jpg", i)))
			for _, rel := range []string{keep, drop} {
				writeFixture(t, filepath.Join(dataDir, filepath.FromSlash(rel)))
				ageFixture(t, filepath.Join(dataDir, filepath.FromSlash(rel)), time.Now().Add(-2*time.Hour))
			}
			referenced = append(referenced, keep)
			orphaned = append(orphaned, drop)
		}
		result, err := SweepOrphanOriginals(context.Background(), staticPaths(referenced), dataDir, time.Hour, time.Now())
		if err != nil {
			t.Fatalf("the half-referenced sweep = %v, want the normal arm", err)
		}
		if result.Scanned != 120 || result.Removed != 60 {
			t.Errorf("the half-referenced sweep = (scanned %d, removed %d), want (120, 60)", result.Scanned, result.Removed)
		}
		for _, rel := range referenced {
			requirePresent(t, filepath.Join(dataDir, filepath.FromSlash(rel)), true)
		}
		for _, rel := range orphaned {
			requirePresent(t, filepath.Join(dataDir, filepath.FromSlash(rel)), false)
		}
	})

	t.Run("AllOrphansOverANonEmptyListing", func(t *testing.T) {
		dataDir := t.TempDir()
		for i := 0; i < 120; i++ {
			rel := filepath.ToSlash(filepath.Join("originals", "owner", fmt.Sprintf("IMG_%04d.jpg", i)))
			writeFixture(t, filepath.Join(dataDir, filepath.FromSlash(rel)))
			ageFixture(t, filepath.Join(dataDir, filepath.FromSlash(rel)), time.Now().Add(-2*time.Hour))
		}
		// The rows exist but their files are gone: the listing is not
		// empty, so the gate does not fire and the leak is reclaimed.
		result, err := SweepOrphanOriginals(context.Background(),
			staticPaths([]string{
				"originals/owner/gone-1.jpg",
				"originals/owner/gone-2.jpg",
			}), dataDir, time.Hour, time.Now())
		if err != nil {
			t.Fatalf("the all-orphan sweep over a non-empty listing = %v, want the normal arm", err)
		}
		if result.Removed != 120 {
			t.Errorf("removed = %d, want the 120 unreferenced files", result.Removed)
		}
	})
}

// staticPaths is a BlobPathLister over a fixed set.
type staticPaths []string

func (s staticPaths) ListBlobFilePaths(context.Context) ([]string, error) { return s, nil }

func writeFixture(t *testing.T, path string) {
	t.Helper()
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		t.Fatalf("create %s: %v", filepath.Dir(path), err)
	}
	if err := os.WriteFile(path, []byte("fixture bytes"), 0o644); err != nil {
		t.Fatalf("write %s: %v", path, err)
	}
}

func ageFixture(t *testing.T, path string, when time.Time) {
	t.Helper()
	if err := os.Chtimes(path, when, when); err != nil {
		t.Fatalf("age %s: %v", path, err)
	}
}

func requirePresent(t *testing.T, path string, want bool) {
	t.Helper()
	_, err := os.Stat(path)
	if want && err != nil {
		t.Fatalf("%s is missing, want it present: %v", path, err)
	}
	if !want && err == nil {
		t.Fatalf("%s exists, want it gone", path)
	}
}
