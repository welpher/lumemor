package db

import (
	"testing"

	"github.com/welpher/lumemor/server/internal/db/dbtest"
)

// TestFacesClusterIndex pins migration 00033: the people surface's
// cluster reads and structural writes filter on faces.cluster_id, and
// the column's foreign key creates no index of its own.
func TestFacesClusterIndex(t *testing.T) {
	pool := dbtest.New(t)
	if err := Migrate(t.Context(), pool); err != nil {
		t.Fatalf("apply migrations: %v", err)
	}
	var exists bool
	if err := pool.QueryRow(t.Context(), `
		SELECT EXISTS (
			SELECT 1 FROM pg_indexes
			WHERE tablename = 'faces' AND indexname = 'faces_cluster_id_idx'
		)`).Scan(&exists); err != nil {
		t.Fatalf("read pg_indexes: %v", err)
	}
	if !exists {
		t.Fatal("faces_cluster_id_idx is missing after the migrations")
	}
}
