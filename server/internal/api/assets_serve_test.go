// Serving tests of the asset detail and media endpoints: the detail
// mapping (including its null-before-ready semantics), the
// anti-enumeration 404 shared by every endpoint, the derived-file
// serving mechanics (headers, conditional requests, the poster of a
// video), the original download with its escaped file name, and
// ranges. The video play stream's serving mechanics are pinned the
// same way. The full pipeline that PRODUCES the derived files runs in
// the jobs package (its env wires the queue); these tests drive the
// handler layer directly and write the derived bytes the pipeline
// would have left behind.
package api

import (
	"archive/zip"
	"bytes"
	"context"
	"encoding/json"
	"image/color"
	"io"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"sort"
	"strconv"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"

	apigen "github.com/welpher/lumemor/server/internal/api/gen"
	"github.com/welpher/lumemor/server/internal/media"
	"github.com/welpher/lumemor/server/internal/storage"
)

// serveGet fires a GET request against the environment's router with
// the given session cookie and extra headers (nil cookie sends it
// unauthenticated).
func (e *assetEnv) serveGet(t *testing.T, target string, cookie *http.Cookie, headers map[string]string) *httptest.ResponseRecorder {
	t.Helper()
	req := httptest.NewRequest(http.MethodGet, target, nil)
	if cookie != nil {
		req.AddCookie(cookie)
	}
	for name, value := range headers {
		req.Header.Set(name, value)
	}
	rec := httptest.NewRecorder()
	e.router.ServeHTTP(rec, req)
	return rec
}

// writeDerivedFile stores the bytes of a derived media file at the
// storage path the serving handler resolves -- standing in for the
// thumbnail job's output (covered in the jobs package with the real
// pipeline).
func (e *assetEnv) writeDerivedFile(t *testing.T, path string, content []byte) {
	t.Helper()
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		t.Fatalf("create derived directory of %s: %v", path, err)
	}
	if err := os.WriteFile(path, content, 0o644); err != nil {
		t.Fatalf("write derived file %s: %v", path, err)
	}
}

// TestGetAssetDetail walks the detail mapping: the response before the
// pipeline ran (the pipeline-dependent fields null, isReady false) and
// after it completed (the refinements the jobs wrote surfaced through
// the joined row). The row updates mirror what the metadata and
// thumbnail jobs write; their behavior is pinned in the jobs package.
// TestUniqueEntryNameStripsPathParts pins the archive member's name:
// the upload's display name is client-supplied, and a member carrying
// "../" or an absolute path is a zip-slip for whoever extracts the
// download. Only the base name survives; emptiness falls back to
// "asset".
func TestUniqueEntryNameStripsPathParts(t *testing.T) {
	cases := map[string]string{
		"../../.ssh/authorized_keys": "authorized_keys",
		"/etc/passwd":                "passwd",
		"..\\..\\windows\\evil.exe":  "evil.exe",
		"..":                         "asset",
		"":                           "asset",
		"IMG_0001.jpg":               "IMG_0001.jpg",
	}
	for name, want := range cases {
		used := map[string]bool{}
		if got := uniqueEntryName(name, used); got != want {
			t.Errorf("uniqueEntryName(%q) = %q, want %q", name, got, want)
		}
	}
}

func TestGetAssetDetail(t *testing.T) {
	env := newAssetEnv(t, testUploadLimit)
	payload := jpegFixture(t)
	deviceCreatedAt := "2026-01-02T15:04:05.123456+08:00"
	wantTakenAt, err := time.Parse(time.RFC3339, deviceCreatedAt)
	if err != nil {
		t.Fatalf("parse deviceCreatedAt fixture: %v", err)
	}

	created := decodeAsset(t, env.postUpload(t, map[string]string{
		"deviceAssetId":   "device-detail-1",
		"fileName":        "IMG_1234.jpg",
		"deviceCreatedAt": deviceCreatedAt,
	}, []assetUploadFile{{field: "photo", name: "IMG_1234.jpg", content: payload}}))
	if created.State != apigen.Created {
		t.Fatalf("upload state = %q, want %q", created.State, apigen.Created)
	}

	// Before the pipeline: nothing refined, nothing ready.
	rec := env.serveGet(t, "/api/v1/assets/"+created.Id.String(), env.cookie, nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("detail status = %d, want %d (body %q)", rec.Code, http.StatusOK, rec.Body.String())
	}
	var fresh apigen.AssetDetail
	if err := json.Unmarshal(rec.Body.Bytes(), &fresh); err != nil {
		t.Fatalf("decode fresh detail %q: %v", rec.Body.String(), err)
	}
	if fresh.IsReady {
		t.Error("isReady = true before the pipeline ran, want false")
	}
	if fresh.Width != nil || fresh.Height != nil {
		t.Errorf("dimensions = %v/%v, want null before the metadata job", fresh.Width, fresh.Height)
	}
	if fresh.Blurhash != nil {
		t.Errorf("blurhash = %v, want null before the thumbnail job", *fresh.Blurhash)
	}
	if fresh.DurationMs != nil {
		t.Errorf("durationMs = %v, want null for an image", *fresh.DurationMs)
	}
	if fresh.LivePhotoVideoId != nil {
		t.Error("livePhotoVideoId set, want null for a plain photo")
	}
	if fresh.ContentCopies != 0 {
		t.Errorf("contentCopies = %d, want 0 (the only copy of its content)", fresh.ContentCopies)
	}
	if fresh.TakenAtSource != apigen.AssetDetailTakenAtSourceImport {
		t.Errorf("takenAtSource = %q, want %q", fresh.TakenAtSource, apigen.AssetDetailTakenAtSourceImport)
	}
	if !fresh.TakenAt.Truncate(time.Microsecond).Equal(wantTakenAt) {
		t.Errorf("fresh takenAt = %v, want the device-reported %v", fresh.TakenAt, wantTakenAt)
	}
	if fresh.Exif.CameraMake != nil || fresh.Exif.Iso != nil || fresh.Exif.Lat != nil {
		t.Errorf("exif hot fields = %v/%v/%v, want null before the metadata job",
			fresh.Exif.CameraMake, fresh.Exif.Iso, fresh.Exif.Lat)
	}

	// The pipeline-completed state the jobs produce: dimensions,
	// blurhash, ready_at, the exif extraction, and the EXIF-resolved
	// capture time with its source.
	takenAtExif := time.Date(2023, 7, 14, 4, 45, 30, 0, time.UTC).Truncate(time.Microsecond)
	env.exec(t, `UPDATE assets SET
		width = 64, height = 64, blurhash = 'UHL6aAof00WB00WB00WB00',
		taken_at = $2, taken_at_source = 'exif', ready_at = now(), updated_at = now()
		WHERE id = $1`, created.Id, takenAtExif)
	env.exec(t, `UPDATE exif SET
		camera_make = 'Lumemor', camera_model = 'Golden Camera',
		lens = 'Golden 35mm f/2.8', iso = 200, aperture = 2.8,
		shutter = '1/250', focal = 35, lat = 48.8584, lon = 2.2945,
		alt = 35, tz_offset = '+05:30', updated_at = now()
		WHERE asset_id = $1`, created.Id)

	rec = env.serveGet(t, "/api/v1/assets/"+created.Id.String(), env.cookie, nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("refined detail status = %d, want %d (body %q)", rec.Code, http.StatusOK, rec.Body.String())
	}
	var detail apigen.AssetDetail
	if err := json.Unmarshal(rec.Body.Bytes(), &detail); err != nil {
		t.Fatalf("decode refined detail %q: %v", rec.Body.String(), err)
	}

	if detail.Id != created.Id {
		t.Errorf("id = %s, want the uploaded asset %s", detail.Id, created.Id)
	}
	if detail.OwnerId != env.sessionUserID(t) {
		t.Errorf("ownerId = %s, want the session owner %s", detail.OwnerId, env.sessionUserID(t))
	}
	if detail.Kind != apigen.AssetDetailKindImage {
		t.Errorf("kind = %q, want %q", detail.Kind, apigen.AssetDetailKindImage)
	}
	if detail.OriginalFilename != "IMG_1234.jpg" {
		t.Errorf("originalFilename = %q, want IMG_1234.jpg", detail.OriginalFilename)
	}
	if detail.FileSize != int64(len(payload)) {
		t.Errorf("fileSize = %d, want %d", detail.FileSize, len(payload))
	}
	if detail.MimeType != "image/jpeg" {
		t.Errorf("mimeType = %q, want image/jpeg", detail.MimeType)
	}
	if detail.Checksum != sha256Hex(payload) {
		t.Errorf("checksum = %q, want %q", detail.Checksum, sha256Hex(payload))
	}
	if detail.IsTrashed {
		t.Error("isTrashed = true, want false")
	}
	if !detail.IsReady {
		t.Error("isReady = false after the pipeline completed, want true")
	}
	if detail.CreatedAt.IsZero() {
		t.Error("createdAt = zero, want the row's creation stamp")
	}
	if !detail.TakenAt.Truncate(time.Microsecond).Equal(takenAtExif) {
		t.Errorf("takenAt = %v, want the EXIF-refined %v", detail.TakenAt, takenAtExif)
	}
	if detail.TakenAtSource != apigen.AssetDetailTakenAtSourceExif {
		t.Errorf("takenAtSource = %q, want %q", detail.TakenAtSource, apigen.AssetDetailTakenAtSourceExif)
	}
	if detail.Width == nil || *detail.Width != 64 {
		t.Errorf("width = %v, want 64", detail.Width)
	}
	if detail.Height == nil || *detail.Height != 64 {
		t.Errorf("height = %v, want 64", detail.Height)
	}
	if detail.Blurhash == nil || *detail.Blurhash != "UHL6aAof00WB00WB00WB00" {
		t.Errorf("blurhash = %v, want the stored hash", detail.Blurhash)
	}
	if detail.DurationMs != nil {
		t.Errorf("durationMs = %v, want null for an image", *detail.DurationMs)
	}
	if detail.LivePhotoVideoId != nil {
		t.Error("livePhotoVideoId set, want null for a plain photo")
	}

	exif := detail.Exif
	if exif.CameraMake == nil || *exif.CameraMake != "Lumemor" {
		t.Errorf("exif.cameraMake = %v, want Lumemor", exif.CameraMake)
	}
	if exif.CameraModel == nil || *exif.CameraModel != "Golden Camera" {
		t.Errorf("exif.cameraModel = %v, want Golden Camera", exif.CameraModel)
	}
	if exif.Lens == nil || *exif.Lens != "Golden 35mm f/2.8" {
		t.Errorf("exif.lens = %v, want Golden 35mm f/2.8", exif.Lens)
	}
	if exif.Iso == nil || *exif.Iso != 200 {
		t.Errorf("exif.iso = %v, want 200", exif.Iso)
	}
	if exif.Aperture == nil || *exif.Aperture != 2.8 {
		t.Errorf("exif.aperture = %v, want 2.8", exif.Aperture)
	}
	if exif.Shutter == nil || *exif.Shutter != "1/250" {
		t.Errorf("exif.shutter = %v, want 1/250", exif.Shutter)
	}
	if exif.Focal == nil || *exif.Focal != 35 {
		t.Errorf("exif.focal = %v, want 35", exif.Focal)
	}
	if exif.Lat == nil || *exif.Lat != 48.8584 {
		t.Errorf("exif.lat = %v, want 48.8584", exif.Lat)
	}
	if exif.Lon == nil || *exif.Lon != 2.2945 {
		t.Errorf("exif.lon = %v, want 2.2945", exif.Lon)
	}
	if exif.Alt == nil || *exif.Alt != 35 {
		t.Errorf("exif.alt = %v, want 35", exif.Alt)
	}
	if exif.TzOffset == nil || *exif.TzOffset != "+05:30" {
		t.Errorf("exif.tzOffset = %v, want +05:30", exif.TzOffset)
	}

	// The twin count: one more live row of the same content (a
	// directory album's mirror of the same photo) makes the delete
	// toast's note speak, and dead rows never count.
	env.exec(t, `INSERT INTO assets (
			id, owner_id, storage_kind, file_path, checksum, original_filename,
			file_size, mime_type, media_kind, width, height, taken_at,
			taken_at_source, pending_jobs
		) VALUES ($1, $2, 'external', $3, $4, 'IMG_1234.jpg', $5, 'image/jpeg',
			'image', 0, 0, now(), 'file', 0)`,
		pgUUID(uuid.Must(uuid.NewV7())), pgUUID(env.sessionUserID(t)),
		"/mnt/source/IMG_1234.jpg", sha256Hex(payload), int64(len(payload)))
	rec = env.serveGet(t, "/api/v1/assets/"+created.Id.String(), env.cookie, nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("twinned detail status = %d, want %d (body %q)", rec.Code, http.StatusOK, rec.Body.String())
	}
	var twinned apigen.AssetDetail
	if err := json.Unmarshal(rec.Body.Bytes(), &twinned); err != nil {
		t.Fatalf("decode twinned detail %q: %v", rec.Body.String(), err)
	}
	if twinned.ContentCopies != 1 {
		t.Errorf("contentCopies = %d, want 1 (the source's live mirror)", twinned.ContentCopies)
	}

	// The trashed state stays readable, flagged.
	env.exec(t, "UPDATE assets SET deleted_at = now(), status = 'trashed' WHERE id = $1", created.Id)
	rec = env.serveGet(t, "/api/v1/assets/"+created.Id.String(), env.cookie, nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("trashed detail status = %d, want %d", rec.Code, http.StatusOK)
	}
	var trashed apigen.AssetDetail
	if err := json.Unmarshal(rec.Body.Bytes(), &trashed); err != nil {
		t.Fatalf("decode trashed detail %q: %v", rec.Body.String(), err)
	}
	if !trashed.IsTrashed {
		t.Error("isTrashed = false for a trashed asset, want true")
	}
}

// TestGetAssetDetailFaces pins the detail's faces array:
// the caller-scoped label state (another account's label on the
// same global cluster never shows here), the score ordering with the
// face id as the tiebreak, the pre-clustering face (clusterId and
// label both null), the empty array of a faceless asset, and the PATCH
// response carrying the same faces (the shared serializer's shape
// promise -- the PATCH answer is the detail the GET serves).
func TestGetAssetDetailFaces(t *testing.T) {
	env := newAssetEnv(t, testUploadLimit)
	withFaces := decodeAsset(t, env.postUpload(t, map[string]string{
		"deviceAssetId": "device-faces-1",
		"fileName":      "IMG_faces.jpg",
	}, []assetUploadFile{{field: "photo", name: "IMG_faces.jpg", content: jpegFixture(t)}}))
	// A distinct color: a distinct checksum, a second content-addressed
	// blob -- not a duplicate of the first upload.
	faceless := decodeAsset(t, env.postUpload(t, map[string]string{
		"deviceAssetId": "device-faces-2",
		"fileName":      "IMG_none.jpg",
	}, []assetUploadFile{{
		field:   "photo",
		name:    "IMG_none.jpg",
		content: jpegColorFixture(t, color.RGBA{R: 0x11, G: 0x22, B: 0x33, A: 0xff}),
	}}))
	env.insertPeopleModel(t)

	adminID := env.sessionUserID(t)
	graceID, _ := env.createSecondUser(t, "faces-grace@example.com")

	// Four faces on one asset: a strong one on the labeled cluster, a
	// score tie pair (the face id breaks the tie), and one the
	// clustering has not grouped yet.
	fStrong := fixturePeopleFaceID("11")  // 0.95, cluster 1 (labeled)
	fTieLow := fixturePeopleFaceID("12")  // 0.90, cluster 1
	fTieHigh := fixturePeopleFaceID("13") // 0.90, unnamed cluster 2
	fLoose := fixturePeopleFaceID("14")   // 0.80, no cluster yet
	cluster1 := fixturePeopleClusterID("11")
	cluster2 := fixturePeopleClusterID("12")
	env.insertFace(t, fStrong, withFaces.Id, 0.95)
	env.insertFace(t, fTieLow, withFaces.Id, 0.90)
	env.insertFace(t, fTieHigh, withFaces.Id, 0.90)
	env.insertFace(t, fLoose, withFaces.Id, 0.80)
	env.seedPersonCluster(t, cluster1, fStrong, fTieLow)
	env.seedPersonCluster(t, cluster2, fTieHigh)
	// fLoose stays clusterless: the recognition run has not assigned it.
	env.labelPersonCluster(t, adminID, cluster1, "Ada")
	// Grace's own label of the same global cluster: private to her
	// -- the admin's detail must keep showing the admin's label.
	env.labelPersonCluster(t, graceID, cluster1, "Grace Ada")

	t.Run("FacesAreCallerScopedAndOrdered", func(t *testing.T) {
		rec := env.serveGet(t, "/api/v1/assets/"+withFaces.Id.String(), env.cookie, nil)
		if rec.Code != http.StatusOK {
			t.Fatalf("detail status = %d, want %d (body %q)", rec.Code, http.StatusOK, rec.Body.String())
		}
		var detail apigen.AssetDetail
		if err := json.Unmarshal(rec.Body.Bytes(), &detail); err != nil {
			t.Fatalf("decode detail %q: %v", rec.Body.String(), err)
		}
		// The fixed shape: the array is always present, empty when the
		// asset carries no faces -- never null, never absent.
		if detail.Faces == nil {
			t.Fatal("faces = null, want an array (the fixed-shape contract)")
		}
		wantOrder := []uuid.UUID{fStrong, fTieLow, fTieHigh, fLoose}
		if len(detail.Faces) != len(wantOrder) {
			t.Fatalf("faces = %d entries, want %d", len(detail.Faces), len(wantOrder))
		}
		for i, want := range wantOrder {
			if uuid.UUID(detail.Faces[i].Id) != want {
				t.Errorf("faces[%d].id = %s, want %s (score DESC, id tiebreak)", i, detail.Faces[i].Id, want)
			}
		}

		strong := detail.Faces[0]
		if strong.Score != 0.95 {
			t.Errorf("faces[0].score = %v, want 0.95", strong.Score)
		}
		if strong.ClusterId == nil || uuid.UUID(*strong.ClusterId) != cluster1 {
			t.Errorf("faces[0].clusterId = %v, want the labeled cluster %s", strong.ClusterId, cluster1)
		}
		if strong.Label == nil || strong.Label.Name != "Ada" {
			t.Errorf("faces[0].label = %+v, want the CALLER's name Ada (Grace's label never shows)",
				strong.Label)
		}
		if want := "/api/v1/faces/" + fStrong.String() + "/thumbnail"; strong.Thumbnail != want {
			t.Errorf("faces[0].thumbnail = %q, want %q", strong.Thumbnail, want)
		}

		// The 0.90 tie pair: the lower face id first, both carrying
		// their cluster's caller label state.
		tieLow, tieHigh := detail.Faces[1], detail.Faces[2]
		if uuid.UUID(tieLow.Id) != fTieLow || uuid.UUID(tieHigh.Id) != fTieHigh {
			t.Fatalf("tie pair order = %s, %s, want %s, %s",
				tieLow.Id, tieHigh.Id, fTieLow, fTieHigh)
		}
		if tieLow.Label == nil || tieLow.Label.Name != "Ada" {
			t.Errorf("faces[1].label = %+v, want {Ada} -- the same cluster's caller label", tieLow.Label)
		}
		if tieHigh.ClusterId == nil || uuid.UUID(*tieHigh.ClusterId) != cluster2 {
			t.Errorf("faces[2].clusterId = %v, want the unnamed cluster %s", tieHigh.ClusterId, cluster2)
		}
		if tieHigh.Label != nil {
			t.Errorf("faces[2].label = %+v, want null (the unnamed state for the caller)", tieHigh.Label)
		}

		// The pre-clustering face: no cluster, no label -- the honest
		// state the assign flow surfaces as "not grouped yet".
		loose := detail.Faces[3]
		if loose.ClusterId != nil {
			t.Errorf("faces[3].clusterId = %v, want null before the clustering assigns one", loose.ClusterId)
		}
		if loose.Label != nil {
			t.Errorf("faces[3].label = %+v, want null (no cluster means no label)", loose.Label)
		}
	})

	t.Run("FacelessAssetAnswersEmptyArray", func(t *testing.T) {
		rec := env.serveGet(t, "/api/v1/assets/"+faceless.Id.String(), env.cookie, nil)
		if rec.Code != http.StatusOK {
			t.Fatalf("faceless detail status = %d, want %d (body %q)", rec.Code, http.StatusOK, rec.Body.String())
		}
		var detail apigen.AssetDetail
		if err := json.Unmarshal(rec.Body.Bytes(), &detail); err != nil {
			t.Fatalf("decode faceless detail %q: %v", rec.Body.String(), err)
		}
		if detail.Faces == nil || len(detail.Faces) != 0 {
			t.Errorf("faces = %v, want the empty array (never null)", detail.Faces)
		}
	})

	t.Run("PatchResponseCarriesFaces", func(t *testing.T) {
		detail := env.patchAsset(t, env.cookie, withFaces.Id, map[string]any{"description": "captioned"})
		if len(detail.Faces) != 4 {
			t.Fatalf("patched detail faces = %d, want 4 (the same serializer as the GET)", len(detail.Faces))
		}
		strong := detail.Faces[0]
		if uuid.UUID(strong.Id) != fStrong || strong.Label == nil || strong.Label.Name != "Ada" {
			t.Errorf("patched faces[0] = %+v, want the strong face carrying the caller's label", strong)
		}
		loose := detail.Faces[3]
		if loose.ClusterId != nil || loose.Label != nil {
			t.Errorf("patched faces[3] = %+v, want the clusterless face's null state", loose)
		}
	})
}

// TestAssetEndpointsOwnerScope pins the anti-enumeration discipline of
// every asset endpoint: a foreign id and an unknown id answer the same
// 404, byte for byte, and unauthenticated requests answer 401. The
// byte-identical comparison runs over the whole body, not just the
// code -- the login discipline carried into the asset domain.
func TestAssetEndpointsOwnerScope(t *testing.T) {
	env := newAssetEnv(t, testUploadLimit)
	payload := jpegFixture(t)
	created := decodeAsset(t, env.postUpload(t, map[string]string{
		"deviceAssetId": "device-scope-1",
		"fileName":      "IMG_1234.jpg",
	}, []assetUploadFile{{field: "photo", name: "IMG_1234.jpg", content: payload}}))

	random, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("generate random id: %v", err)
	}
	_, other := env.createSecondUser(t, "grace@example.com")

	targets := []string{
		"/api/v1/assets/" + created.Id.String(),
		"/api/v1/assets/" + created.Id.String() + "/thumbnail?size=tile",
		"/api/v1/assets/" + created.Id.String() + "/original",
		"/api/v1/assets/" + created.Id.String() + "/play",
	}
	for _, target := range targets {
		// The foreign id: the second account asks for the owner's
		// asset. The unknown id: the same account asks for a random
		// uuid. The two responses must be indistinguishable.
		unknownTarget := strings.Replace(target, created.Id.String(), random.String(), 1)

		foreign := env.serveGet(t, target, other, nil)
		if foreign.Code != http.StatusNotFound {
			t.Fatalf("foreign GET %s status = %d, want %d (body %q)",
				target, foreign.Code, http.StatusNotFound, foreign.Body.String())
		}
		unknown := env.serveGet(t, unknownTarget, other, nil)
		if unknown.Code != http.StatusNotFound {
			t.Fatalf("unknown GET %s status = %d, want %d (body %q)",
				unknownTarget, unknown.Code, http.StatusNotFound, unknown.Body.String())
		}
		if foreign.Body.String() != unknown.Body.String() {
			t.Errorf("404 bodies differ between the foreign and the unknown id of %s:\nforeign: %s\nunknown: %s",
				target, foreign.Body.String(), unknown.Body.String())
		}
		apiErr, _ := decodeError(t, foreign)
		if apiErr.Code != apigen.ASSETNOTFOUND {
			t.Errorf("code = %q, want %q", apiErr.Code, apigen.ASSETNOTFOUND)
		}

		// The session gate precedes everything: an unauthenticated
		// request never learns whether the id exists.
		unauthenticated := env.serveGet(t, target, nil, nil)
		if unauthenticated.Code != http.StatusUnauthorized {
			t.Fatalf("unauthenticated GET %s status = %d, want %d",
				target, unauthenticated.Code, http.StatusUnauthorized)
		}
	}
}

// TestAssetDetailInfoPanelFaces pins the info panel's two deep-link
// faces of the detail read: the `albums` array (the caller-visible
// albums holding the asset -- the owner's own albums of every type
// with the sync card leading, a sharee seeing only the album shared
// to them and never the owner's sync stream) and the `place` face
// (the locale-joined city row, null when nothing resolved, the
// PATCH response carrying it exactly like the GET).
func TestAssetDetailInfoPanelFaces(t *testing.T) {
	env := newAssetEnv(t, testUploadLimit)
	adminID := env.sessionUserID(t)
	graceID, graceCookie := env.createSecondUser(t, "info-panel-grace@example.com")
	env.insertPlacesFixture(t)

	asset := fixtureWallAssetID("b1")
	env.insertOwnedAsset(t, asset, adminID, time.Date(2026, 8, 9, 12, 0, 0, 0, time.UTC), timelineAssetOpts{})

	// The asset also sits in an own directory album and an own
	// memory album; the memory one is shared to grace (the share
	// makes the asset visible to her through the caller-visible
	// union).
	directory := fixtureWallAlbumID("b1")
	env.insertWallAlbum(t, directory, adminID, "directory", "Archive", wallAlbumOpts{})
	memory := fixtureWallAlbumID("b2")
	env.insertWallAlbum(t, memory, adminID, "memory", "Picks", wallAlbumOpts{})
	env.addTimelineItem(t, directory, asset, adminID)
	env.addTimelineItem(t, memory, asset, adminID)
	env.shareWallAlbum(t, memory, graceID, adminID, time.Date(2026, 11, 9, 9, 0, 0, 0, time.UTC))

	detailOf := func(t *testing.T, cookie *http.Cookie, query string) apigen.AssetDetail {
		t.Helper()
		target := "/api/v1/assets/" + asset.String()
		if query != "" {
			target += "?" + query
		}
		rec := env.serveGet(t, target, cookie, nil)
		if rec.Code != http.StatusOK {
			t.Fatalf("detail status = %d, want %d (body %q)", rec.Code, http.StatusOK, rec.Body.String())
		}
		var detail apigen.AssetDetail
		if err := json.Unmarshal(rec.Body.Bytes(), &detail); err != nil {
			t.Fatalf("decode detail %q: %v", rec.Body.String(), err)
		}
		return detail
	}

	t.Run("OwnerSeesTheirArmsSyncFirst", func(t *testing.T) {
		detail := detailOf(t, env.cookie, "")
		// The three arms the owner can see: the sync stream's
		// materialized membership, the directory album, the memory
		// album. The sync card leads; the rest order by title
		// case-insensitively ("Archive" before "Picks").
		if len(detail.Albums) != 3 {
			t.Fatalf("albums = %v, want the three own arms", detail.Albums)
		}
		if detail.Albums[0].Type != apigen.AssetAlbumRefTypeSync ||
			detail.Albums[0].CallerRole != apigen.AssetAlbumRefCallerRoleOwner {
			t.Errorf("albums[0] = {%s %s %s}, want the own sync card first",
				detail.Albums[0].Type, detail.Albums[0].Title, detail.Albums[0].CallerRole)
		}
		if detail.Albums[1].Type != apigen.AssetAlbumRefTypeDirectory ||
			detail.Albums[1].Title != "Archive" {
			t.Errorf("albums[1] = {%s %s}, want the directory album (title order)", detail.Albums[1].Type, detail.Albums[1].Title)
		}
		if detail.Albums[2].Type != apigen.AssetAlbumRefTypeMemory ||
			detail.Albums[2].Title != "Picks" {
			t.Errorf("albums[2] = {%s %s}, want the memory album", detail.Albums[2].Type, detail.Albums[2].Title)
		}
		// No place resolved yet: the face is null, never absent.
		if detail.Place != nil {
			t.Errorf("place = %+v, want null (nothing resolved)", detail.Place)
		}
	})

	// The membership's delete answer is the album detail's own rule,
	// attached to the row: the sync arm by construction, the directory
	// arm's two stored facts, and nothing on a memory arm or a
	// viewer's entry. The viewer re-derives nothing.
	t.Run("MembershipsCarryTheAlbumDetailDeleteAnswer", func(t *testing.T) {
		env.exec(t, `UPDATE albums SET root_path = '/srv/archive', source_writable = true,
			allow_app_deletion = true WHERE id = $1`, directory)

		owner := detailOf(t, env.cookie, "")
		for _, entry := range owner.Albums {
			switch entry.Type {
			case apigen.AssetAlbumRefTypeSync:
				if entry.Deletable == nil || !*entry.Deletable {
					t.Errorf("sync entry deletable = %v, want true (built in)", entry.Deletable)
				}
			case apigen.AssetAlbumRefTypeDirectory:
				if entry.Deletable == nil || !*entry.Deletable {
					t.Errorf("directory entry deletable = %v, want true (writable, switch on)", entry.Deletable)
				}
			case apigen.AssetAlbumRefTypeMemory:
				if entry.Deletable != nil {
					t.Errorf("memory entry deletable = %v, want absent (mixed sources)", *entry.Deletable)
				}
			}
		}

		// The switch off answers false on the same arm, without any
		// runtime probing.
		env.exec(t, `UPDATE albums SET allow_app_deletion = false WHERE id = $1`, directory)
		off := detailOf(t, env.cookie, "")
		for _, entry := range off.Albums {
			if entry.Type == apigen.AssetAlbumRefTypeDirectory {
				if entry.Deletable == nil || *entry.Deletable {
					t.Errorf("directory entry deletable = %v, want false (switch off)", entry.Deletable)
				}
			}
		}

		// A sharee's entry carries no delete at all.
		viewer := detailOf(t, graceCookie, "")
		if len(viewer.Albums) == 0 {
			t.Fatalf("viewer albums = %v, want the shared memory membership", viewer.Albums)
		}
		for _, entry := range viewer.Albums {
			if entry.CallerRole != apigen.AssetAlbumRefCallerRoleViewer {
				t.Errorf("viewer entry callerRole = %q, want viewer", entry.CallerRole)
			}
			if entry.Deletable != nil {
				t.Errorf("viewer entry deletable = %v, want absent", *entry.Deletable)
			}
		}
	})

	t.Run("PlaceResolvesThroughTheLocaleJoin", func(t *testing.T) {
		env.exec(t, `UPDATE assets SET place_id = $2 WHERE id = $1`, asset, placeParisID)

		en := detailOf(t, env.cookie, "")
		if en.Place == nil || en.Place.PlaceId != placeParisID || en.Place.Name != "Paris" {
			t.Errorf("place (en) = %+v, want {2988507 Paris} (the canonical name when the locale carries none)", en.Place)
		}
		zh := detailOf(t, env.cookie, "locale=zh-Hans")
		if zh.Place == nil || zh.Place.Name != "巴黎" {
			t.Errorf("place (zh-Hans) = %+v, want the locale row's name", zh.Place)
		}

		// The locale parameter is the places face's own shape: an
		// out-of-set value is a client bug the 400 names.
		rec := env.serveGet(t, "/api/v1/assets/"+asset.String()+"?locale=fr", env.cookie, nil)
		if rec.Code != http.StatusBadRequest {
			t.Fatalf("detail with locale=fr status = %d, want %d (body %q)",
				rec.Code, http.StatusBadRequest, rec.Body.String())
		}

		// The PATCH response serves the same face at its own locale:
		// the same-shape discipline, place join included.
		patchBody, err := json.Marshal(map[string]any{"description": "City shot"})
		if err != nil {
			t.Fatalf("marshal patch body: %v", err)
		}
		req := httptest.NewRequest(http.MethodPatch,
			"/api/v1/assets/"+asset.String()+"?locale=zh-Hans", bytes.NewReader(patchBody))
		req.Header.Set("Content-Type", "application/json")
		req.AddCookie(env.cookie)
		patchRec := httptest.NewRecorder()
		env.router.ServeHTTP(patchRec, req)
		if patchRec.Code != http.StatusOK {
			t.Fatalf("PATCH with locale status = %d, want %d (body %q)",
				patchRec.Code, http.StatusOK, patchRec.Body.String())
		}
		var patched apigen.AssetDetail
		if err := json.Unmarshal(patchRec.Body.Bytes(), &patched); err != nil {
			t.Fatalf("decode patched detail %q: %v", patchRec.Body.String(), err)
		}
		if patched.Place == nil || patched.Place.Name != "巴黎" {
			t.Errorf("patched place = %+v, want the zh-Hans row's name (the PATCH carries the face like the GET)", patched.Place)
		}
		if len(patched.Albums) != 3 {
			t.Errorf("patched albums = %d entries, want the same array the GET serves", len(patched.Albums))
		}
	})

	t.Run("ShareeSeesOnlyTheSharedAlbum", func(t *testing.T) {
		detail := detailOf(t, graceCookie, "")
		// The share on the memory album is what makes the asset
		// visible to grace -- and exactly that album surfaces: the
		// owner's sync stream and their own directory album are
		// invisible to her, whatever their membership rows say.
		if len(detail.Albums) != 1 {
			t.Fatalf("the sharee albums = %v, want the one shared album", detail.Albums)
		}
		if detail.Albums[0].Title != "Picks" ||
			detail.Albums[0].CallerRole != apigen.AssetAlbumRefCallerRoleViewer {
			t.Errorf("albums[0] = {%s %s}, want Picks as viewer",
				detail.Albums[0].Title, detail.Albums[0].CallerRole)
		}
		// The place face is the asset's own fact: it rides the
		// sharee's view too.
		if detail.Place == nil || detail.Place.PlaceId != placeParisID {
			t.Errorf("the sharee place = %+v, want the resolved place", detail.Place)
		}
	})
}

// TestGetAssetThumbnailNotReady pins the derived-file-miss state: the
// asset exists (the upload answered 200 created) but the thumbnail job has not
// produced its file -- the environment wires no queue, so nothing ever
// runs. The answer is 404 ASSET_NOT_READY, not ASSET_NOT_FOUND: the
// client keeps the asset and waits for asset.ready. The original, by
// contrast, is the uploaded file itself and serves immediately.
func TestGetAssetThumbnailNotReady(t *testing.T) {
	env := newAssetEnv(t, testUploadLimit)
	payload := jpegFixture(t)
	created := decodeAsset(t, env.postUpload(t, map[string]string{
		"deviceAssetId": "device-notready-1",
		"fileName":      "IMG_1234.jpg",
	}, []assetUploadFile{{field: "photo", name: "IMG_1234.jpg", content: payload}}))
	if created.State != apigen.Created {
		t.Fatalf("upload state = %q, want %q", created.State, apigen.Created)
	}
	row := env.assetByChecksum(t, sha256Hex(payload))
	if row.PendingJobs == 0 || row.ReadyAt.Valid {
		t.Fatalf("fixture row pending_jobs = %d ready_at = %v, want a pending pipeline", row.PendingJobs, row.ReadyAt)
	}

	rec := env.serveGet(t, "/api/v1/assets/"+created.Id.String()+"/thumbnail?size=tile", env.cookie, nil)
	if rec.Code != http.StatusNotFound {
		t.Fatalf("not-ready thumbnail status = %d, want %d (body %q)", rec.Code, http.StatusNotFound, rec.Body.String())
	}
	apiErr, _ := decodeError(t, rec)
	if apiErr.Code != apigen.ASSETNOTREADY {
		t.Errorf("code = %q, want %q", apiErr.Code, apigen.ASSETNOTREADY)
	}

	// The original is not pipeline-gated.
	original := env.serveGet(t, "/api/v1/assets/"+created.Id.String()+"/original", env.cookie, nil)
	if original.Code != http.StatusOK {
		t.Fatalf("original of a not-ready asset status = %d, want %d", original.Code, http.StatusOK)
	}
}

// TestGetAssetThumbnailServing walks the serving mechanics of the
// thumbnail endpoint with the derived files the pipeline would leave
// behind: the headers of the static-asset contract (content type,
// strong checksum-prefix ETag, immutable private caching), the file
// of each requested size, the poster of a video asset for every size,
// the conditional 304 (strong, weak, and star If-None-Match), and the
// size validation.
func TestGetAssetThumbnailServing(t *testing.T) {
	env := newAssetEnv(t, testUploadLimit)
	payload := jpegFixture(t)
	created := decodeAsset(t, env.postUpload(t, map[string]string{
		"deviceAssetId": "device-thumb-1",
		"fileName":      "IMG_1234.jpg",
	}, []assetUploadFile{{field: "photo", name: "IMG_1234.jpg", content: payload}}))
	checksum := sha256Hex(payload)
	assetID := created.Id.String()

	// The derived file set of the image asset, one distinct payload
	// per size (the real AVIF bytes and their dimensions are pinned by
	// the jobs package's pipeline tests).
	derived := map[string][]byte{
		"tile":     []byte("tile-avif-bytes"),
		"view":     []byte("view-avif-bytes"),
		"original": []byte("original-avif-bytes"),
	}
	for size, content := range derived {
		env.writeDerivedFile(t, storage.ThumbPath(assetID, size, media.FormatAvif), content)
	}
	wantETag := `"` + checksum[:16] + `"`

	t.Run("ServesEachSize", func(t *testing.T) {
		for size, content := range derived {
			rec := env.serveGet(t, "/api/v1/assets/"+assetID+"/thumbnail?size="+size, env.cookie, nil)
			if rec.Code != http.StatusOK {
				t.Fatalf("size %s status = %d, want %d (body %q)", size, rec.Code, http.StatusOK, rec.Body.String())
			}
			if got := rec.Header().Get("Content-Type"); got != "image/avif" {
				t.Errorf("size %s content-type = %q, want image/avif", size, got)
			}
			if got := rec.Header().Get("ETag"); got != wantETag {
				t.Errorf("size %s etag = %q, want %q", size, got, wantETag)
			}
			if got := rec.Header().Get("Cache-Control"); got != "private, max-age=31536000, immutable" {
				t.Errorf("size %s cache-control = %q, want the immutable private policy", size, got)
			}
			if !bytes.Equal(rec.Body.Bytes(), content) {
				t.Errorf("size %s served %q, want the derived file bytes", size, rec.Body.String())
			}
		}
	})

	t.Run("ConditionalRequests", func(t *testing.T) {
		cases := []struct {
			name        string
			ifNoneMatch string
			wantStatus  int
		}{
			{"StrongMatch", wantETag, http.StatusNotModified},
			{"WeakMatch", `W/` + wantETag, http.StatusNotModified},
			{"Star", "*", http.StatusNotModified},
			{"ListWithMatch", `"<other>", ` + wantETag, http.StatusNotModified},
			{"Mismatch", `"0000000000000000"`, http.StatusOK},
		}
		for _, testCase := range cases {
			rec := env.serveGet(t, "/api/v1/assets/"+assetID+"/thumbnail?size=tile", env.cookie,
				map[string]string{"If-None-Match": testCase.ifNoneMatch})
			if rec.Code != testCase.wantStatus {
				t.Fatalf("%s status = %d, want %d", testCase.name, rec.Code, testCase.wantStatus)
			}
			if got := rec.Header().Get("ETag"); got != wantETag {
				t.Errorf("%s etag = %q, want %q also on the 304", testCase.name, got, wantETag)
			}
			if testCase.wantStatus == http.StatusNotModified && rec.Body.Len() != 0 {
				t.Errorf("%s body = %q, want no body on a 304", testCase.name, rec.Body.String())
			}
		}
	})

	t.Run("VideoServesPosterForEverySize", func(t *testing.T) {
		video := movFixture()
		uploaded := decodeAsset(t, env.postUpload(t, map[string]string{
			"deviceAssetId": "device-thumb-video",
			"fileName":      "VID_0001.mov",
		}, []assetUploadFile{{field: "photo", name: "VID_0001.mov", content: video}}))
		if uploaded.Kind != apigen.AssetResponseKindVideo {
			t.Fatalf("video upload kind = %q, want video", uploaded.Kind)
		}
		poster := []byte("poster-jpeg-bytes")
		env.writeDerivedFile(t, storage.PosterPath(uploaded.Id.String()), poster)

		for _, size := range []string{"tile", "view", "original"} {
			rec := env.serveGet(t, "/api/v1/assets/"+uploaded.Id.String()+"/thumbnail?size="+size, env.cookie, nil)
			if rec.Code != http.StatusOK {
				t.Fatalf("video size %s status = %d, want %d", size, rec.Code, http.StatusOK)
			}
			if got := rec.Header().Get("Content-Type"); got != "image/jpeg" {
				t.Errorf("video size %s content-type = %q, want image/jpeg (the poster)", size, got)
			}
			if got := rec.Header().Get("ETag"); got != `"`+sha256Hex(video)[:16]+`"` {
				t.Errorf("video size %s etag = %q, want the checksum prefix", size, got)
			}
			if !bytes.Equal(rec.Body.Bytes(), poster) {
				t.Errorf("video size %s served %q, want the poster bytes", size, rec.Body.String())
			}
		}
	})

	t.Run("InvalidSize", func(t *testing.T) {
		for _, target := range []string{
			"/api/v1/assets/" + assetID + "/thumbnail?size=large",
			"/api/v1/assets/" + assetID + "/thumbnail",
		} {
			rec := env.serveGet(t, target, env.cookie, nil)
			if rec.Code != http.StatusBadRequest {
				t.Fatalf("GET %s status = %d, want %d (body %q)", target, rec.Code, http.StatusBadRequest, rec.Body.String())
			}
			apiErr, fields := decodeError(t, rec)
			if apiErr.Code != apigen.VALIDATIONFAILED {
				t.Errorf("GET %s code = %q, want %q", target, apiErr.Code, apigen.VALIDATIONFAILED)
			}
			if !contains(fields, "size") {
				t.Errorf("GET %s details.fields = %v, want it to contain size", target, fields)
			}
		}
	})
}

// TestGetAssetOriginalDownload pins the original download: the stored
// bytes verbatim, the stored mime type, the cache validators, and the
// RFC 5987 escaped Content-Disposition of a non-ASCII file name -- the
// expected header value is spelled out literally, so any drift in the
// escaping fails the assertion instead of echoing the implementation.
func TestGetAssetOriginalDownload(t *testing.T) {
	env := newAssetEnv(t, testUploadLimit)
	payload := jpegFixture(t)
	created := decodeAsset(t, env.postUpload(t, map[string]string{
		"deviceAssetId": "device-original-1",
		"fileName":      "照片 IMG_1234.jpg",
	}, []assetUploadFile{{field: "photo", name: "照片 IMG_1234.jpg", content: payload}}))
	checksum := sha256Hex(payload)

	rec := env.serveGet(t, "/api/v1/assets/"+created.Id.String()+"/original", env.cookie, nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("original status = %d, want %d (body %q)", rec.Code, http.StatusOK, rec.Body.String())
	}
	if got := rec.Header().Get("Content-Type"); got != "image/jpeg" {
		t.Errorf("content-type = %q, want the stored image/jpeg", got)
	}
	if got := rec.Header().Get("ETag"); got != `"`+checksum[:16]+`"` {
		t.Errorf("etag = %q, want the quoted checksum prefix", got)
	}
	if got := rec.Header().Get("Cache-Control"); got != "private, max-age=31536000, immutable" {
		t.Errorf("cache-control = %q, want the immutable private policy", got)
	}
	// 照 = E7 85 A7, 片 = E7 89 87, space percent-encoded: every byte
	// outside the RFC 5987 attribute set is %XX, none raw.
	wantDisposition := "attachment; filename*=UTF-8''%E7%85%A7%E7%89%87%20IMG_1234.jpg"
	if got := rec.Header().Get("Content-Disposition"); got != wantDisposition {
		t.Errorf("content-disposition = %q, want %q", got, wantDisposition)
	}
	if !bytes.Equal(rec.Body.Bytes(), payload) {
		t.Errorf("original body = %d bytes, want the %d uploaded bytes verbatim", rec.Body.Len(), len(payload))
	}

	// A conditional download answers 304 like any static asset.
	conditional := env.serveGet(t, "/api/v1/assets/"+created.Id.String()+"/original", env.cookie,
		map[string]string{"If-None-Match": `"` + checksum[:16] + `"`})
	if conditional.Code != http.StatusNotModified {
		t.Fatalf("conditional original status = %d, want %d", conditional.Code, http.StatusNotModified)
	}
}

// TestGetAssetOriginalMissingBytesAnswerNotReady pins the upload's
// commit-to-move gap at the download face: a committed row whose bytes
// have not arrived yet answers 404 ASSET_NOT_READY -- the asset exists,
// the client waits -- and never a 500 or somebody else's file.
func TestGetAssetOriginalMissingBytesAnswerNotReady(t *testing.T) {
	env := newAssetEnv(t, testUploadLimit)
	payload := jpegFixture(t)
	created := decodeAsset(t, env.postUpload(t, map[string]string{
		"deviceAssetId": "device-gap-1",
		"fileName":      "IMG_GAP.jpg",
	}, []assetUploadFile{{field: "photo", name: "IMG_GAP.jpg", content: payload}}))

	// The gap: the row is committed, its bytes are back in staging.
	row := env.assetByChecksum(t, sha256Hex(payload))
	from := filepath.Join(env.dataDir, filepath.FromSlash(row.FilePath))
	to := filepath.Join(storage.StagingDir(env.dataDir), uuid.UUID(row.ID.Bytes).String())
	if err := os.Rename(from, to); err != nil {
		t.Fatalf("recreate the commit-to-move gap: %v", err)
	}

	rec := env.serveGet(t, "/api/v1/assets/"+created.Id.String()+"/original", env.cookie, nil)
	if rec.Code != http.StatusNotFound {
		t.Fatalf("gap download status = %d, want %d (body %q)", rec.Code, http.StatusNotFound, rec.Body.String())
	}
	apiErr, _ := decodeError(t, rec)
	if apiErr.Code != apigen.ASSETNOTREADY {
		t.Errorf("gap download code = %q, want %q", apiErr.Code, apigen.ASSETNOTREADY)
	}

	// The boot recovery closes the gap, and the same request serves the
	// bytes.
	counts, err := storage.RecoverUploads(context.Background(), env.dataDir,
		maintenanceUploadLookup(env), quietTestLogger())
	if err != nil {
		t.Fatalf("recover uploads: %v", err)
	}
	if counts.Moved != 1 {
		t.Fatalf("recovery counts = %+v, want the one committed file moved", counts)
	}
	after := env.serveGet(t, "/api/v1/assets/"+created.Id.String()+"/original", env.cookie, nil)
	if after.Code != http.StatusOK {
		t.Fatalf("post-recovery download status = %d, want %d (body %q)", after.Code, http.StatusOK, after.Body.String())
	}
	if !bytes.Equal(after.Body.Bytes(), payload) {
		t.Errorf("post-recovery body = %d bytes, want the %d uploaded bytes", after.Body.Len(), len(payload))
	}
}

// TestGetAssetOriginalRange pins the range semantics through a real
// uploaded video: a satisfiable single range answers 206 with the
// exact slice and Content-Range, an unsatisfiable range answers 416
// with the total size (the Go ServeContent semantics the contract
// documents).
func TestGetAssetOriginalRange(t *testing.T) {
	env := newAssetEnv(t, testUploadLimit)
	video, err := os.ReadFile(filepath.Join("..", "media", "testdata", "tiny.mp4"))
	if err != nil {
		t.Fatalf("read video fixture: %v", err)
	}
	created := decodeAsset(t, env.postUpload(t, map[string]string{
		"deviceAssetId": "device-range-1",
		"fileName":      "VID_0002.mp4",
	}, []assetUploadFile{{field: "photo", name: "VID_0002.mp4", content: video}}))
	if created.Kind != apigen.AssetResponseKindVideo {
		t.Fatalf("upload kind = %q, want video", created.Kind)
	}

	target := "/api/v1/assets/" + created.Id.String() + "/original"

	partial := env.serveGet(t, target, env.cookie, map[string]string{"Range": "bytes=0-99"})
	if partial.Code != http.StatusPartialContent {
		t.Fatalf("range status = %d, want %d (body %q)", partial.Code, http.StatusPartialContent, partial.Body.String())
	}
	if got := partial.Header().Get("Content-Range"); got != "bytes 0-99/101796" {
		t.Errorf("content-range = %q, want bytes 0-99/101796", got)
	}
	if !bytes.Equal(partial.Body.Bytes(), video[0:100]) {
		t.Errorf("range body = %d bytes, want the first 100 bytes of the file", partial.Body.Len())
	}

	mid := env.serveGet(t, target, env.cookie, map[string]string{"Range": "bytes=1000-1099"})
	if mid.Code != http.StatusPartialContent {
		t.Fatalf("mid range status = %d, want %d", mid.Code, http.StatusPartialContent)
	}
	if !bytes.Equal(mid.Body.Bytes(), video[1000:1100]) {
		t.Errorf("mid range body = %d bytes, want the 1000-1099 slice", mid.Body.Len())
	}

	unsatisfiable := env.serveGet(t, target, env.cookie, map[string]string{"Range": "bytes=999999999-"})
	if unsatisfiable.Code != http.StatusRequestedRangeNotSatisfiable {
		t.Fatalf("unsatisfiable range status = %d, want %d", unsatisfiable.Code, http.StatusRequestedRangeNotSatisfiable)
	}
	if got := unsatisfiable.Header().Get("Content-Range"); got != "bytes */101796" {
		t.Errorf("unsatisfiable content-range = %q, want bytes */101796", got)
	}
}

// TestGetAssetPlayServing walks the serving mechanics of the play
// endpoint with the derived file the transcode job would leave
// behind: the 404 ASSET_NOT_READY of a video whose play.mp4 has not
// been produced, the inline video/mp4 stream with the static-asset
// validators and NO Content-Disposition (playback, not a download --
// the original download stays on /original), the byte ranges, the
// conditional 304, and the no-playable-stream 404 of an image asset.
// A Live Photo's component video row plays like any video (the
// component gate was reversed): not-ready before its transcode,
// the transcoded stream afterwards.
func TestGetAssetPlayServing(t *testing.T) {
	env := newAssetEnv(t, testUploadLimit)
	video, err := os.ReadFile(filepath.Join("..", "media", "testdata", "tiny.mp4"))
	if err != nil {
		t.Fatalf("read video fixture: %v", err)
	}
	created := decodeAsset(t, env.postUpload(t, map[string]string{
		"deviceAssetId": "device-play-1",
		"fileName":      "VID_0003.mp4",
	}, []assetUploadFile{{field: "photo", name: "VID_0003.mp4", content: video}}))
	if created.Kind != apigen.AssetResponseKindVideo {
		t.Fatalf("play upload kind = %q, want video", created.Kind)
	}
	assetID := created.Id.String()
	target := "/api/v1/assets/" + assetID + "/play"

	// The environment wires no queue, so the transcode never runs:
	// the video exists but its playable copy does not.
	notReady := env.serveGet(t, target, env.cookie, nil)
	if notReady.Code != http.StatusNotFound {
		t.Fatalf("not-ready play status = %d, want %d (body %q)", notReady.Code, http.StatusNotFound, notReady.Body.String())
	}
	apiErr, _ := decodeError(t, notReady)
	if apiErr.Code != apigen.ASSETNOTREADY {
		t.Errorf("not-ready play code = %q, want %q", apiErr.Code, apigen.ASSETNOTREADY)
	}

	// The derived play.mp4 the transcode job would have left behind.
	// The bytes are arbitrary here: the handler serves whatever the
	// file holds (the real transcode output is pinned end to end in
	// the jobs package).
	play := bytes.Repeat([]byte("playable-mp4-bytes."), 32)
	env.writeDerivedFile(t, storage.EncodedPath(assetID), play)
	wantETag := `"` + sha256Hex(video)[:16] + `"`

	rec := env.serveGet(t, target, env.cookie, nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("play status = %d, want %d (body %q)", rec.Code, http.StatusOK, rec.Body.String())
	}
	if got := rec.Header().Get("Content-Type"); got != "video/mp4" {
		t.Errorf("play content-type = %q, want video/mp4", got)
	}
	if got := rec.Header().Get("ETag"); got != wantETag {
		t.Errorf("play etag = %q, want %q", got, wantETag)
	}
	if got := rec.Header().Get("Cache-Control"); got != "private, max-age=31536000, immutable" {
		t.Errorf("play cache-control = %q, want the immutable private policy", got)
	}
	if got := rec.Header().Get("Content-Disposition"); got != "" {
		t.Errorf("play content-disposition = %q, want none (inline playback; the original download stays on /original)", got)
	}
	if !bytes.Equal(rec.Body.Bytes(), play) {
		t.Errorf("play body = %d bytes, want the %d derived file bytes", rec.Body.Len(), len(play))
	}

	// A satisfiable single range answers 206 with the exact slice.
	partial := env.serveGet(t, target, env.cookie, map[string]string{"Range": "bytes=0-99"})
	if partial.Code != http.StatusPartialContent {
		t.Fatalf("play range status = %d, want %d", partial.Code, http.StatusPartialContent)
	}
	if got := partial.Header().Get("Content-Range"); got != "bytes 0-99/"+strconv.Itoa(len(play)) {
		t.Errorf("play content-range = %q, want bytes 0-99/%d", got, len(play))
	}
	if !bytes.Equal(partial.Body.Bytes(), play[0:100]) {
		t.Errorf("play range body = %d bytes, want the first 100 bytes of the file", partial.Body.Len())
	}

	// An unsatisfiable range answers 416 with the total size.
	unsatisfiable := env.serveGet(t, target, env.cookie, map[string]string{"Range": "bytes=999999999-"})
	if unsatisfiable.Code != http.StatusRequestedRangeNotSatisfiable {
		t.Fatalf("play unsatisfiable range status = %d, want %d", unsatisfiable.Code, http.StatusRequestedRangeNotSatisfiable)
	}
	if got := unsatisfiable.Header().Get("Content-Range"); got != "bytes */"+strconv.Itoa(len(play)) {
		t.Errorf("play unsatisfiable content-range = %q, want bytes */%d", got, len(play))
	}

	// A matching If-None-Match turns the request into a 304.
	conditional := env.serveGet(t, target, env.cookie, map[string]string{"If-None-Match": wantETag})
	if conditional.Code != http.StatusNotModified {
		t.Fatalf("conditional play status = %d, want %d", conditional.Code, http.StatusNotModified)
	}
	if conditional.Body.Len() != 0 {
		t.Errorf("conditional play body = %q, want no body on a 304", conditional.Body.String())
	}

	// An image asset has no playable stream: the asset's own
	// anti-enumeration 404, indistinguishable from an unknown id.
	image := decodeAsset(t, env.postUpload(t, map[string]string{
		"deviceAssetId": "device-play-image",
		"fileName":      "IMG_1234.jpg",
	}, []assetUploadFile{{field: "photo", name: "IMG_1234.jpg", content: jpegFixture(t)}}))
	random, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("generate random id: %v", err)
	}
	imagePlay := env.serveGet(t, "/api/v1/assets/"+image.Id.String()+"/play", env.cookie, nil)
	if imagePlay.Code != http.StatusNotFound {
		t.Fatalf("image play status = %d, want %d (body %q)", imagePlay.Code, http.StatusNotFound, imagePlay.Body.String())
	}
	unknownPlay := env.serveGet(t, "/api/v1/assets/"+random.String()+"/play", env.cookie, nil)
	if imagePlay.Body.String() != unknownPlay.Body.String() {
		t.Errorf("image play 404 body %q differs from the unknown id's %q, want byte-identical", imagePlay.Body.String(), unknownPlay.Body.String())
	}
	apiErr, _ = decodeError(t, imagePlay)
	if apiErr.Code != apigen.ASSETNOTFOUND {
		t.Errorf("image play code = %q, want %q", apiErr.Code, apigen.ASSETNOTFOUND)
	}

	// A Live Photo's component video row is video-kind and
	// owner-visible, and counts a transcode job of its own: the
	// play endpoint serves its transcoded stream exactly like a
	// standalone video's. Before the transcode produced the file the
	// answer is the not-ready state of every derived medium -- 404
	// ASSET_NOT_READY, a DIFFERENT envelope from the unknown id's --
	// the client keeps the pair's still photo and retries, rather
	// than treating the asset as gone.
	liveVideoBytes := movFixture()
	live := decodeAsset(t, env.postUpload(t, map[string]string{
		"deviceAssetId": "device-play-live",
		"fileName":      "IMG_live.jpg",
	}, []assetUploadFile{
		// A distinct pixel color from the image upload above: the
		// owner+checksum idempotency would otherwise resolve this as
		// a duplicate of that asset and never create the pair.
		{field: "photo", name: "IMG_live.jpg", content: jpegColorFixture(t, color.RGBA{R: 0x11, G: 0x22, B: 0x33, A: 0xff})},
		{field: "liveVideo", name: "live.mov", content: liveVideoBytes},
	}))
	detailRec := env.serveGet(t, "/api/v1/assets/"+live.Id.String(), env.cookie, nil)
	if detailRec.Code != http.StatusOK {
		t.Fatalf("live photo detail status = %d, want %d (body %q)", detailRec.Code, http.StatusOK, detailRec.Body.String())
	}
	var detail apigen.AssetDetail
	if err := json.Unmarshal(detailRec.Body.Bytes(), &detail); err != nil {
		t.Fatalf("decode live photo detail %q: %v", detailRec.Body.String(), err)
	}
	if detail.LivePhotoVideoId == nil {
		t.Fatal("live photo detail carries no livePhotoVideoId")
	}
	componentTarget := "/api/v1/assets/" + detail.LivePhotoVideoId.String() + "/play"
	notReadyPlay := env.serveGet(t, componentTarget, env.cookie, nil)
	if notReadyPlay.Code != http.StatusNotFound {
		t.Fatalf("component play before the transcode status = %d, want %d (body %q)",
			notReadyPlay.Code, http.StatusNotFound, notReadyPlay.Body.String())
	}
	apiErr, _ = decodeError(t, notReadyPlay)
	if apiErr.Code != apigen.ASSETNOTREADY {
		t.Errorf("not-ready component play code = %q, want %q", apiErr.Code, apigen.ASSETNOTREADY)
	}
	unknownPlayNotReady := env.serveGet(t, "/api/v1/assets/"+random.String()+"/play", env.cookie, nil)
	if notReadyPlay.Body.String() == unknownPlayNotReady.Body.String() {
		t.Error("not-ready component play body equals the unknown id's 404, want the distinct ASSET_NOT_READY envelope")
	}

	// The derived play.mp4 the component's transcode job would have
	// left behind, served with the full video play contract: inline
	// video/mp4, the checksum-prefix ETag of the component's own
	// bytes, and byte ranges for seeking.
	componentPlayBytes := bytes.Repeat([]byte("component-play-mp4."), 24)
	env.writeDerivedFile(t, storage.EncodedPath(detail.LivePhotoVideoId.String()), componentPlayBytes)
	componentVideoChecksum := sha256Hex(liveVideoBytes)
	componentPlay := env.serveGet(t, componentTarget, env.cookie, nil)
	if componentPlay.Code != http.StatusOK {
		t.Fatalf("component play status = %d, want %d (body %q)", componentPlay.Code, http.StatusOK, componentPlay.Body.String())
	}
	if got := componentPlay.Header().Get("Content-Type"); got != "video/mp4" {
		t.Errorf("component play content-type = %q, want video/mp4", got)
	}
	if got := componentPlay.Header().Get("ETag"); got != `"`+componentVideoChecksum[:16]+`"` {
		t.Errorf("component play etag = %q, want the component checksum prefix", got)
	}
	if !bytes.Equal(componentPlay.Body.Bytes(), componentPlayBytes) {
		t.Errorf("component play body = %d bytes, want the %d derived file bytes",
			componentPlay.Body.Len(), len(componentPlayBytes))
	}
	componentRange := env.serveGet(t, componentTarget, env.cookie, map[string]string{"Range": "bytes=0-99"})
	if componentRange.Code != http.StatusPartialContent {
		t.Fatalf("component play range status = %d, want %d", componentRange.Code, http.StatusPartialContent)
	}
	if got := componentRange.Header().Get("Content-Range"); got != "bytes 0-99/"+strconv.Itoa(len(componentPlayBytes)) {
		t.Errorf("component play content-range = %q, want bytes 0-99/%d", got, len(componentPlayBytes))
	}

	// The component's ORIGINAL also stays servable by its id: the
	// pair's motion is downloadable as well as playable.
	componentOriginal := env.serveGet(t, "/api/v1/assets/"+detail.LivePhotoVideoId.String()+"/original", env.cookie, nil)
	if componentOriginal.Code != http.StatusOK {
		t.Fatalf("component original status = %d, want %d (body %q)", componentOriginal.Code, http.StatusOK, componentOriginal.Body.String())
	}
}

// TestLivePhotoDownloadAnswersOneArchive pins the Live Photo download's
// packaging: the still alone is not the asset the family kept, so the
// response is one ZIP of the pair. The motion that arrived as its own
// file (the paired-upload shape) always rides along; a motion the
// server carved out of the still's own bytes rides only when the
// account's embedded-motion preference asks for it, and a motion whose
// file went missing degrades the download to the still alone instead of
// failing it.
func TestLivePhotoDownloadAnswersOneArchive(t *testing.T) {
	env := newAssetEnv(t, 8<<20)

	stillBytes := jpegColorFixture(t, color.RGBA{R: 0x40, G: 0x50, B: 0x60, A: 0xff})
	motionBytes := movFixture()
	asset := decodeAsset(t, env.postUpload(t, map[string]string{
		"deviceAssetId": "device-live-download",
		"fileName":      "IMG_9001.jpg",
	}, []assetUploadFile{
		{field: "photo", name: "IMG_9001.jpg", content: stillBytes},
		{field: "liveVideo", name: "IMG_9001.mov", content: motionBytes},
	}))
	target := "/api/v1/assets/" + asset.Id.String() + "/original"

	// The paired motion is a file of its own: it rides along with no
	// preference involved.
	rec := env.serveGet(t, target, env.cookie, nil)
	if rec.Code != http.StatusOK {
		t.Fatalf("live download status = %d, want %d (body %q)", rec.Code, http.StatusOK, rec.Body.String())
	}
	if got := rec.Header().Get("Content-Type"); got != "application/zip" {
		t.Errorf("content-type = %q, want application/zip", got)
	}
	if got := rec.Header().Get("Content-Disposition"); got != "attachment; filename*=UTF-8''IMG_9001.zip" {
		t.Errorf("content-disposition = %q, want the still's stem with the zip extension", got)
	}
	paired := unzipEntries(t, rec.Body.Bytes())
	if len(paired) != 2 {
		t.Fatalf("archive entries = %d, want the still and its motion", len(paired))
	}
	if !bytes.Equal(paired["IMG_9001.jpg"], stillBytes) {
		t.Errorf("still entry = %d bytes, want the uploaded %d bytes", len(paired["IMG_9001.jpg"]), len(stillBytes))
	}
	if !bytes.Equal(paired["IMG_9001.mov"], motionBytes) {
		t.Errorf("motion entry = %d bytes, want the uploaded %d bytes", len(paired["IMG_9001.mov"]), len(motionBytes))
	}

	// An EXTRACTED motion (carved out of the still's own bytes) is the
	// duplicate the switch exists for: absent by default ...
	var componentID uuid.UUID
	if err := env.pool.QueryRow(t.Context(),
		`SELECT live_photo_video_id FROM assets WHERE id = $1`, pgUUID(asset.Id)).Scan(&componentID); err != nil {
		t.Fatalf("read the pair's component id: %v", err)
	}
	if _, err := env.pool.Exec(t.Context(),
		`UPDATE assets SET motion_extracted = true WHERE id = $1`, pgUUID(componentID)); err != nil {
		t.Fatalf("mark the motion extracted: %v", err)
	}
	extracted := unzipEntries(t, env.serveGet(t, target, env.cookie, nil).Body.Bytes())
	if len(extracted) != 1 || !bytes.Equal(extracted["IMG_9001.jpg"], stillBytes) {
		t.Errorf("archive with the embedded motion off = %v, want the still alone", entryNames(extracted))
	}

	// ... and present once the account asks for it.
	patch := httptest.NewRequest(http.MethodPatch, "/api/v1/users/me",
		bytes.NewBufferString(`{"downloadIncludeEmbeddedVideos":true}`))
	patch.Header.Set("Content-Type", "application/json")
	patch.AddCookie(env.cookie)
	patchRec := httptest.NewRecorder()
	env.router.ServeHTTP(patchRec, patch)
	if patchRec.Code != http.StatusOK {
		t.Fatalf("preference PATCH status = %d, want %d (body %q)", patchRec.Code, http.StatusOK, patchRec.Body.String())
	}
	asked := unzipEntries(t, env.serveGet(t, target, env.cookie, nil).Body.Bytes())
	if len(asked) != 2 {
		t.Errorf("archive with the embedded motion on = %v, want both files again", entryNames(asked))
	}

	// A motion whose bytes vanished degrades the download to the still
	// alone: the family still gets the photo, and the sweep owns the
	// broken pair.
	var motionPath string
	if err := env.pool.QueryRow(t.Context(),
		`SELECT file_path FROM assets WHERE id = $1`, pgUUID(componentID)).Scan(&motionPath); err != nil {
		t.Fatalf("read the motion's stored path: %v", err)
	}
	absolute, err := storage.ResolveStoredPath(env.dataDir, motionPath)
	if err != nil {
		t.Fatalf("resolve the motion file: %v", err)
	}
	if err := os.Remove(absolute); err != nil {
		t.Fatalf("remove the motion file: %v", err)
	}
	degraded := env.serveGet(t, target, env.cookie, nil)
	if degraded.Code != http.StatusOK {
		t.Fatalf("download with the motion gone status = %d, want %d", degraded.Code, http.StatusOK)
	}
	if names := entryNames(unzipEntries(t, degraded.Body.Bytes())); len(names) != 1 {
		t.Errorf("archive entries = %v, want the still alone", names)
	}

	// A plain photo stays the plain original: the archive is the
	// Live Photo's shape, not every download's.
	plain := decodeAsset(t, env.postUpload(t, map[string]string{
		"deviceAssetId": "device-plain-download",
		"fileName":      "IMG_9002.jpg",
	}, []assetUploadFile{
		{field: "photo", name: "IMG_9002.jpg", content: jpegColorFixture(t, color.RGBA{R: 0x70, G: 0x80, B: 0x90, A: 0xff})},
	}))
	plainRec := env.serveGet(t, "/api/v1/assets/"+plain.Id.String()+"/original", env.cookie, nil)
	if got := plainRec.Header().Get("Content-Type"); got != "image/jpeg" {
		t.Errorf("plain download content-type = %q, want the stored image/jpeg", got)
	}
}

// unzipEntries reads one archive body into a name-to-bytes map.
func unzipEntries(t *testing.T, body []byte) map[string][]byte {
	t.Helper()
	reader, err := zip.NewReader(bytes.NewReader(body), int64(len(body)))
	if err != nil {
		t.Fatalf("read the archive: %v", err)
	}
	entries := make(map[string][]byte, len(reader.File))
	for _, file := range reader.File {
		opened, err := file.Open()
		if err != nil {
			t.Fatalf("open archive entry %q: %v", file.Name, err)
		}
		content, err := io.ReadAll(opened)
		_ = opened.Close()
		if err != nil {
			t.Fatalf("read archive entry %q: %v", file.Name, err)
		}
		entries[file.Name] = content
	}
	return entries
}

// entryNames answers an archive's entry names in a stable order.
func entryNames(entries map[string][]byte) []string {
	names := make([]string, 0, len(entries))
	for name := range entries {
		names = append(names, name)
	}
	sort.Strings(names)
	return names
}
