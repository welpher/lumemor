package jobs

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"io"
	"log/slog"
	"os"
	"path/filepath"
	"testing"

	"github.com/google/uuid"

	dbgen "github.com/welpher/lumemor/server/internal/db/gen"
	"github.com/welpher/lumemor/server/internal/maintenance"
	"github.com/welpher/lumemor/server/internal/media"
)

// TestAdoptedOriginalsGetThumbnails is A8 end to end through the real
// pipeline: a file in originals/ with no row is adopted by the boot
// path, the adoption dispatches the queue's own fan-out, and the
// thumbnail job then derives the serving copies from the file it
// adopted -- the proof that an adopted photo can be displayed, not just
// listed.
//
// The dispatch is the production one (the queue's enqueues), not a fake:
// this test's subject is precisely that adoption and the pipeline meet.
func TestAdoptedOriginalsGetThumbnails(t *testing.T) {
	requireThumbnails(t)
	requireExiftool(t)
	e := newEnv(t)

	// A real decodable photo placed where an upload would have left it,
	// with no row naming it.
	payload := goldenFixture(t)
	rel := "originals/" + e.ownerID.String() + "/2026/01/IMG_ADOPTED.jpg"
	abs := filepath.Join(e.dataDir, filepath.FromSlash(rel))
	if err := os.MkdirAll(filepath.Dir(abs), 0o755); err != nil {
		t.Fatalf("create the photo's directory: %v", err)
	}
	if err := os.WriteFile(abs, payload, 0o644); err != nil {
		t.Fatalf("write the photo: %v", err)
	}

	sum := sha256.Sum256(payload)
	checksum := hex.EncodeToString(sum[:])

	// The queue's own fan-out, exactly as main wires it.
	dispatch := func(ctx context.Context, assetID uuid.UUID, kind dbgen.MediaKind) error {
		if err := e.queue.EnqueueMetadata(ctx, assetID); err != nil {
			return err
		}
		if err := e.queue.EnqueueThumbnail(ctx, assetID); err != nil {
			return err
		}
		if kind == dbgen.MediaKindVideo {
			return e.queue.EnqueueTranscode(ctx, assetID)
		}
		return nil
	}

	counts, err := maintenance.AdoptOrphanOriginals(context.Background(), e.pool, e.dataDir,
		media.ImageDimensions, dispatch, slog.New(slog.NewTextHandler(io.Discard, nil)))
	if err != nil {
		t.Fatalf("adopt: %v", err)
	}
	if counts.Adopted != 1 {
		t.Fatalf("adopted = %d, want the one unrowded original", counts.Adopted)
	}

	row, err := e.queries.GetAssetByOwnerChecksum(context.Background(), dbgen.GetAssetByOwnerChecksumParams{
		OwnerID:  pgUUID(e.ownerID),
		Checksum: checksum,
	})
	if err != nil {
		t.Fatalf("load the adopted row: %v", err)
	}
	assetID := uuid.UUID(row.ID.Bytes)
	if row.FilePath != rel {
		t.Errorf("adopted file_path = %q, want the tree's %q", row.FilePath, rel)
	}

	// The pipeline the adoption dispatched runs on the real queue: the
	// row becomes ready once metadata and thumbnail complete.
	eventually(t, jobWaitTimeout, "the adopted asset's pipeline to finish", func() bool {
		return e.assetOf(t, assetID).readyAt.Valid
	})

	// The tile exists and decodes: the photo is displayable.
	requireJobThumbDimensions(t, assetID, media.SizeTile, media.FormatAvif, 64, 64)

	// The sidecar was refined: the metadata job filled the exif row the
	// adoption's empty placeholder left.
	if _, ok := e.exifOf(t, assetID); !ok {
		t.Error("exif row missing after the pipeline ran, want the metadata refinement")
	}
}
