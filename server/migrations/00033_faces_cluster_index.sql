-- +goose Up
-- The people surface's own key: every cluster read and structural
-- write filters `WHERE cluster_id = ...` (CountClusterFaces,
-- ListClusterFacesForCaller, ListClusterFaces,
-- DissolveVacatedClustersByID), and the foreign key on the column
-- creates no index -- so each of those seq-scans faces. The table is
-- small per family today and grows with every photo, which is why the
-- index lands before the surface is exercised at library scale.
CREATE INDEX faces_cluster_id_idx ON faces (cluster_id);

-- +goose Down
DROP INDEX IF EXISTS faces_cluster_id_idx;
