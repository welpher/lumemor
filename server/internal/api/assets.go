// Asset handlers of the upload endpoint: the multipart upload
// with its idempotent three-state semantics, the Live Photo pairing,
// and the device idempotency lookup.
package api

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log/slog"
	"mime/multipart"
	"net/http"
	"path/filepath"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"

	apigen "github.com/welpher/lumemor/server/internal/api/gen"
	"github.com/welpher/lumemor/server/internal/db"
	dbgen "github.com/welpher/lumemor/server/internal/db/gen"
	"github.com/welpher/lumemor/server/internal/storage"
)

const (
	// The multipart part names of the upload contract. The text fields
	// precede the file parts: the handler streams file parts to disk
	// and must know every field before the first file byte is
	// accepted, so the part order is part of the contract.
	uploadFieldDeviceAssetID   = "deviceAssetId"
	uploadFieldFileName        = "fileName"
	uploadFieldDeviceCreatedAt = "deviceCreatedAt"
	uploadFieldDeviceTimeZone  = "deviceTimeZone"
	uploadPartPhoto            = "photo"
	uploadPartLiveVideo        = "liveVideo"

	// maxUploadFieldBytes caps each text field of the multipart body:
	// the fields are small strings, and an unbounded "field" must
	// never become a streaming sink.
	maxUploadFieldBytes = 1 << 10

	// Value bounds of the upload fields, pinned by the contract.
	maxDeviceAssetIDRunes = 256
	maxFileNameRunes      = 512
	maxDeviceTimeZoneRuns = 64
)

// uploadUniquenessConstraints are the unique indexes whose violation
// IS the upload idempotency: the blob domain's total owner+checksum
// index (live and trashed rows alike -- a directory album's position
// rows are outside it by storage kind) and the owner+device identity.
// A violation of any of them routes the request into the three-state
// lookup instead of the error path.
var uploadUniquenessConstraints = map[string]bool{
	"assets_owner_checksum_blob_uq":        true,
	"assets_owner_device_asset_id_live_uq": true,
}

// uploadForm is the normalized form of the upload's text fields.
type uploadForm struct {
	deviceAssetID      string
	fileName           string
	deviceCreatedAtRaw string
	deviceCreatedAt    time.Time
	deviceTimeZone     string
}

// sealedUpload is one file part that streamed and validated: the
// receiver holding its sealed staged file, plus everything the path
// render and the database row need. Nothing is placed yet -- the
// placement renders from the checksum, the header and the asset
// identity, which exist only after the whole request validated, and
// the bytes reach originals/ only after the rows commit.
type sealedUpload struct {
	// assetID is the row this part becomes, allocated before the
	// bytes streamed: it names the staged file and is the row's id.
	assetID uuid.UUID
	// partName is the file part's own file name; the component video
	// row keeps it as its original filename.
	partName string
	// ext is the canonical (lowercase, dotless) extension the part
	// carried; the whitelist validated it and the placement
	// normalizes it (jpeg to jpg, tif to tiff).
	ext string
	// header is the EXIF capture context parsed from the sealed file:
	// the taken-at fallback chain's first link and the camera
	// variables of the path render.
	header storage.MediaHeader
	// receiver holds the sealed staged file until the row commits and
	// the move lands it in the originals tree.
	receiver *storage.Receiver
	// checksum is the sha256 hex digest of the payload.
	checksum string
	// size is the streamed byte count.
	size int64
	// format is the whitelisted format the extension mapped to.
	format storage.UploadFormat
	// relPath is the FINAL storage path relative to the data root,
	// the portable form stored in file_path (claimed by the resolve,
	// before the move). It is never a staging path.
	relPath string
}

// UploadAsset implements POST /api/v1/assets: the multipart backup
// upload with idempotent three-state semantics.
//
// The body streams through in one pass: text fields are read as they
// arrive (they precede the file parts per contract), every file part
// is handed to a fresh Receiver that stages, validates and seals it
// -- the EXIF capture context of the sealed file is parsed for the
// path render -- and the owner+checksum dedup runs BEFORE any
// placement: a true duplicate answers through the three-state lookup
// with nothing placed at all. A fresh upload then renders the
// instance's storage template per part and RESERVES each part's final
// path (collision-suffixed), commits the database rows -- one row for
// the photo, plus a linked component row for the Live Photo video --
// and only then moves the staged bytes to those paths. The insert
// decides the outcome through the unique indexes: a clean insert
// answers 200 created; a violation routes into the lookup that
// answers 200 duplicate (the identical asset is live) or 200 trashed
// (it sits in the trash), discarding the staged files the loser never
// got to reference. The handler validates the fields before the first
// Receiver exists, so a request that fails validation reaches its
// terminal state without staging anything; a request rejected only
// after a file part legitimately sealed discards its staged files and
// leaves no residue at all.
//
// THE ROW COMMITS BEFORE ITS FILE MOVES, so originals/ never holds an
// uncommitted file: the one crash window is a row whose bytes are
// still in staging, and the boot recovery moves them in. A read
// between the commit and the move answers not-ready, never a wrong
// file -- and the response itself waits for the move, so a client
// never observes the gap unless the process died inside it.
//
// A Live Photo's motion bytes are decided before they are placed: the
// same bytes held by a live blob row are ABSORBED (that row becomes
// the pair's motion, nothing is stored twice, and the response's
// notices say so), while bytes held only by a trashed row answer 409
// ASSET_COMPONENT_CONFLICT. Neither outcome is a duplicate -- a
// duplicate answer would name the video row and lose the still.
func (s *server) UploadAsset(w http.ResponseWriter, r *http.Request) {
	requester, ok := authFrom(r.Context())
	if !ok {
		s.rejectUnauthenticated(w)
		return
	}

	reader, err := r.MultipartReader()
	if err != nil {
		s.writeValidationIssues(w, "request body must be multipart/form-data",
			issueMalformedBody("request body must be multipart/form-data"))
		return
	}

	fields := make(map[string]string)
	var photo, liveVideo *sealedUpload

	for {
		part, err := reader.NextPart()
		if errors.Is(err, io.EOF) {
			break
		}
		if err != nil {
			s.writeValidationIssues(w, "malformed multipart body",
				issueMalformedBody("malformed multipart body"))
			return
		}
		name := part.FormName()

		if uploadFilePartName(name) {
			// Every field must be known and valid before the first
			// file byte is staged: this is the structural gate the
			// receiver's contract rides on.
			if _, issues := normalizeUploadForm(fields); len(issues) > 0 {
				s.rejectUploadIssues(w, photo, liveVideo, "invalid upload fields", issues...)
				return
			}
			if part.FileName() == "" {
				s.rejectUploadIssues(w, photo, liveVideo, "file parts must carry a file name",
					issueRequired(name, "file parts must carry a file name"))
				return
			}
			target := &photo
			if name == uploadPartLiveVideo {
				if photo == nil {
					// The pairing video follows its photo: streaming
					// cannot hold the video until a later photo part
					// arrives, so an early liveVideo is refused before
					// anything is staged.
					s.rejectUploadIssues(w, photo, liveVideo, "liveVideo must follow the photo part",
						issueInvalidValue(uploadPartLiveVideo, "liveVideo must follow the photo part"))
					return
				}
				target = &liveVideo
			}
			if *target != nil {
				s.rejectUploadIssues(w, photo, liveVideo, "duplicate file part",
					issueInvalidValue(name, "duplicate file part"))
				return
			}
			// The row's id is allocated before its bytes stream: the
			// staged file is named after it, and the {{assetId}}
			// template family renders from it.
			assetID, err := uuid.NewV7()
			if err != nil {
				s.rejectUpload(w, photo, liveVideo, "cannot allocate the asset identity", nil)
				return
			}
			sealed, handled := s.receiveFilePart(w, r, part, assetID)
			if !handled {
				return
			}
			*target = &sealed
			continue
		}

		if uploadTextFieldName(name) {
			if photo != nil || liveVideo != nil {
				s.rejectUploadIssues(w, photo, liveVideo, "multipart fields must precede file parts",
					issueInvalidValue(name, "multipart fields must precede file parts"))
				return
			}
			if _, seen := fields[name]; seen {
				s.writeValidationIssues(w, "duplicate multipart field",
					issueInvalidValue(name, "duplicate multipart field"))
				return
			}
			value, err := readUploadField(part)
			if err != nil {
				s.writeValidationIssues(w, "multipart field is malformed or exceeds its size bound",
					issueInvalidValue(name, "multipart field is malformed or exceeds its size bound"))
				return
			}
			fields[name] = value
			continue
		}

		s.rejectUploadIssues(w, photo, liveVideo, "unknown multipart part",
			issueInvalidValue(name, "unknown multipart part"))
		return
	}

	// The form validates the same way at end of body: a request of
	// fields only (no photo part) fails here without having staged
	// anything.
	form, issues := normalizeUploadForm(fields)
	if len(issues) > 0 {
		s.writeValidationIssues(w, "invalid upload fields", issues...)
		return
	}
	if photo == nil {
		s.writeValidationIssues(w, "photo part is required",
			issueRequired(uploadPartPhoto, "photo part is required"))
		return
	}
	// A Live Photo whose video is the photo's own bytes is client
	// nonsense: the two rows would collide inside one transaction,
	// so the pair is refused -- nothing was placed yet, the sealed
	// files are simply discarded.
	if liveVideo != nil && liveVideo.checksum == photo.checksum {
		discardUpload(photo, liveVideo)
		s.writeValidationIssues(w, "the Live Photo video must differ from the photo",
			issueInvalidValue(uploadPartLiveVideo, "the Live Photo video must differ from the photo"))
		return
	}
	// THE PAIRING VIDEO MUST BE A VIDEO. The pair's component row is
	// only ever the motion: an image-family part would create a
	// component no transcode can make playable and no motion can use,
	// so the request is refused outright -- the same loud refusal the
	// link's own checks give (exists, is a video, same owner) rather
	// than a silently dropped part. Nothing was placed yet.
	if liveVideo != nil && !liveVideo.format.Video {
		discardUpload(photo, liveVideo)
		s.writeValidationIssues(w, "the Live Photo motion must be a video",
			issueInvalidValue(uploadPartLiveVideo, "the Live Photo motion must be a video"))
		return
	}

	// The (owner+checksum) dedup runs FIRST, before any placement: a
	// re-upload of content the owner already holds -- live or trashed
	// -- answers through the same three-state lookup the insert's
	// conflict path uses, with the sealed files discarded and nothing
	// placed, so a true duplicate never reaches the collision loop.
	row, state, found, err := s.lookupExistingUpload(r, requester.userID, form, photo)
	if err != nil {
		discardUpload(photo, liveVideo)
		s.internalError(w, r, "lookup existing upload", err)
		return
	}
	if found {
		discardUpload(photo, liveVideo)
		s.logger.Info("upload matched an existing asset",
			"owner_id", requester.userID, "state", state,
			"checksum", photo.checksum, "asset_id", uuid.UUID(row.ID.Bytes))
		s.writeJSON(w, http.StatusOK, existingUploadResponse(row, state))
		return
	}

	asset, state, absorbedMotion, err := s.insertUpload(r, requester.userID, form, photo, liveVideo)
	if err != nil {
		if errors.Is(err, errAssetComponentConflict) {
			// The Live Photo's motion bytes sit in the trash: nothing
			// was stored (the transaction rolled back and the placed
			// files went), and the answer asks for a decision instead
			// of a silent reuse or a silent duplicate.
			s.writeError(w, http.StatusConflict, apigen.ASSETCOMPONENTCONFLICT,
				"the live photo motion bytes are in the trash", nil)
			return
		}
		s.internalError(w, r, "insert upload", err)
		return
	}
	if state == apigen.Created {
		// The transaction committed: the asset's rows are durable and
		// visible, so the pipeline may start. Enqueueing earlier (inside
		// the transaction) would race the job's reads against the
		// commit; enqueueing never at all leaves the asset honestly
		// not-ready, so a failure here is logged, not failed -- the
		// upload itself succeeded, and failing the response would not
		// undo the commit.
		s.enqueueAssetJobs(r, asset, liveVideo, absorbedMotion)
		s.publishAssetUploaded(asset)
		if absorbedMotion != nil {
			// The reuse is invisible in the asset fields -- a
			// standalone video just stopped listing -- so the response
			// carries the notice the client must surface.
			s.logger.Info("upload absorbed an existing video as the live photo motion",
				"owner_id", requester.userID, "asset_id", uuid.UUID(asset.ID.Bytes),
				"motion_id", uuid.UUID(absorbedMotion.ID.Bytes))
			s.writeJSON(w, http.StatusOK, assetResponseWithNotices(asset, state,
				[]apigen.AssetNotice{motionAbsorbedNotice(*absorbedMotion)}))
			return
		}
		s.writeJSON(w, http.StatusOK, assetResponseFrom(asset, state))
		return
	}
	s.logger.Info("upload matched an existing asset",
		"owner_id", requester.userID, "state", state,
		"checksum", photo.checksum, "asset_id", uuid.UUID(asset.ID.Bytes))
	s.writeJSON(w, http.StatusOK, existingUploadResponse(asset, state))
}

// GetAssetByDeviceId implements GET /api/v1/assets/by-device-id/{id}:
// the backup idempotency probe, owner-scoped, answering the asset
// with the state a re-upload of its content would produce.
func (s *server) GetAssetByDeviceId(w http.ResponseWriter, r *http.Request, deviceAssetId string) {
	requester, ok := authFrom(r.Context())
	if !ok {
		s.rejectUnauthenticated(w)
		return
	}

	deviceAssetID := strings.TrimSpace(deviceAssetId)
	if deviceAssetID == "" {
		s.writeValidationIssues(w, "invalid deviceAssetId",
			issueRequired("deviceAssetId", "invalid deviceAssetId"))
		return
	}
	if utf8.RuneCountInString(deviceAssetID) > maxDeviceAssetIDRunes {
		s.writeValidationIssues(w, "invalid deviceAssetId",
			issueTooLong("deviceAssetId", maxDeviceAssetIDRunes, "invalid deviceAssetId"))
		return
	}

	row, err := s.queries.GetAssetByDeviceId(r.Context(), dbgen.GetAssetByDeviceIdParams{
		OwnerID:       pgUUID(requester.userID),
		DeviceAssetID: pgtype.Text{String: deviceAssetID, Valid: true},
	})
	if errors.Is(err, pgx.ErrNoRows) {
		s.writeError(w, http.StatusNotFound, apigen.ASSETNOTFOUND,
			"no asset with this device identifier", nil)
		return
	}
	if err != nil {
		s.internalError(w, r, "lookup asset by device id", err)
		return
	}

	s.writeJSON(w, http.StatusOK, assetResponseFrom(row, uploadStateOf(row)))
}

// receiveFilePart streams one file part through a fresh Receiver:
// staged, sniffed, hashed and sealed, with the EXIF capture context
// of the sealed file parsed for the path render. The asset id the
// part will become is allocated by the caller BEFORE the bytes
// stream -- it names the staged file, which is how the boot recovery
// maps a crash's residue back to the row that owns its bytes -- and
// is carried on the sealed upload. No placement happens here: the
// destination renders from values (the checksum, the header, the
// asset id) that exist only once the whole request validated, and the
// bytes reach originals/ only after the rows commit. It reports
// whether the request was answered (a rejection writes the response
// itself), and the sealed upload on success. The part's own file name
// carries the extension; a payload inconsistent with it, or a file
// over the per-file limit, aborts with the file part named in the
// details.
func (s *server) receiveFilePart(w http.ResponseWriter, r *http.Request, part *multipart.Part, assetID uuid.UUID) (sealedUpload, bool) {
	ext := normalizeExtension(part.FileName())
	receiver, err := storage.NewReceiver(storage.StagingDir(s.dataDir), assetID, s.uploadLimit, part)
	if err != nil {
		s.internalError(w, r, "stage upload", err)
		return sealedUpload{}, false
	}
	if err := receiver.Seal(ext); err != nil {
		var rejected *storage.ErrRejected
		field := part.FormName()
		details := map[string]interface{}{"fields": []interface{}{field}}
		switch {
		case errors.Is(err, storage.ErrTooLarge):
			s.writeError(w, http.StatusRequestEntityTooLarge, apigen.ASSETTOOLARGE,
				"uploaded file exceeds the instance upload limit", &details)
		case errors.As(err, &rejected):
			s.writeValidationIssues(w, "uploaded file rejected: "+rejected.Reason,
				issueFileRejected(field, "uploaded file rejected: "+rejected.Reason))
		default:
			s.internalError(w, r, "seal upload", err)
		}
		return sealedUpload{}, false
	}

	format, ok := storage.LookupUploadFormat(ext)
	if !ok {
		// Seal has already validated the extension against the
		// whitelist, so this cannot happen; the guard keeps the
		// invariant explicit rather than trusting a faraway table.
		s.internalError(w, r, "resolve upload format",
			fmt.Errorf("extension %q left the whitelist", ext))
		return sealedUpload{}, false
	}

	return sealedUpload{
		assetID:  assetID,
		partName: part.FileName(),
		ext:      ext,
		header:   receiver.Header(),
		receiver: receiver,
		checksum: receiver.Checksum(),
		size:     receiver.Size(),
		format:   format,
	}, true
}

// lookupExistingUpload answers the upload idempotency BEFORE any
// placement: the owner+checksum lookup of the PHOTO over the FULL
// content domain (live and trashed rows of every storage kind), then
// the device identity. A hit means the upload is a duplicate or a
// trashed re-upload -- the caller discards the sealed files and answers
// through the same three-state mapping the insert's conflict path
// produces, so the early answer and the race answer agree -- with one
// exception the position model added: a directory source's ORPHAN
// MARK (the file vanished, the row is dead and no trash copy exists)
// is not content the owner holds any more, so the upload REPLACES it
// -- the dead row goes and the fresh blob row lands in its place,
// carrying the same content back into the library. The device
// identity is the remaining collision the pre-check can see: a fresh
// content under a known deviceAssetId resolves to the existing row
// exactly as the insert's unique violation would.
//
// A hit on a LIVE COMPONENT row means the uploaded bytes already play
// as some Live Photo's motion (the standalone video that was absorbed,
// or the pair's own component resolved by its device identity). The
// answer stays duplicate -- the content exists -- and the caller's
// response adds the notice saying where it went (see
// existingUploadResponse); a trashed component answers trashed with no
// notice.
//
// The PAIRING VIDEO is deliberately not a lookup here. Its bytes are
// either absent (the ordinary upload) or ALREADY the motion of a live
// row, which is a reuse decision insertUpload takes by itself; a
// checksum hit on the video therefore never means "this upload is a
// duplicate" -- it would report the video's row as the answer to a
// photo upload and strand the still. The pre-check walks the photo
// alone, and the video's two real outcomes (absorb a live row, or the
// 409 of trashed motion bytes) are decided against the blob domain in
// insertUpload.
func (s *server) lookupExistingUpload(r *http.Request, owner uuid.UUID, form uploadForm, photo *sealedUpload) (dbgen.Asset, apigen.AssetResponseState, bool, error) {
	created, found, err := s.resolveContentLookups(r, owner, photo)
	if err != nil || found {
		return created, uploadStateOf(created), found, err
	}

	row, err := s.queries.GetAssetByDeviceId(r.Context(), dbgen.GetAssetByDeviceIdParams{
		OwnerID:       pgUUID(owner),
		DeviceAssetID: pgtype.Text{String: form.deviceAssetID, Valid: true},
	})
	if err == nil {
		return row, uploadStateOf(row), true, nil
	}
	if !errors.Is(err, pgx.ErrNoRows) {
		return dbgen.Asset{}, "", false, err
	}
	return dbgen.Asset{}, "", false, nil
}

// resolveContentLookups walks the PHOTO's content lookup and answers
// the row that still claims the content. A live row (of whichever
// storage kind) and a trashed row whose bytes the server holds (a blob
// in place, a source file moved into the trash area) both claim it: the
// caller answers duplicate or trashed through the same three-state
// mapping the race path uses. An orphan-marked source row does not
// claim it: the file it referenced is gone from its folder, the row is
// dead, and nothing can restore it -- so the upload removes the dead
// row here and answers "no existing content", letting the placement and
// the fresh insert run. The removal is guarded in the statement itself
// (only an orphan mark of this owner matches), so a concurrent upload
// that already replaced it leaves this one to the insert's own conflict
// resolution.
//
// THE PAIRING VIDEO'S CHECKSUM IS NOT WALKED. A video-checksum hit is
// always a row of somebody else's upload -- if the same Live Photo had
// been uploaded before, the PHOTO's checksum would have hit first --
// so treating the hit as the upload's content would answer the video
// row as this upload's result and never store the still. The motion
// bytes have their own semantics instead: a live blob row is REUSED as
// the pair's motion (absorbed, with a notice), and a trashed one is a
// 409 conflict. insertUpload owns both decisions.
func (s *server) resolveContentLookups(r *http.Request, owner uuid.UUID, photo *sealedUpload) (dbgen.Asset, bool, error) {
	lookup := dbgen.GetAssetByOwnerChecksumParams{
		OwnerID:  pgUUID(owner),
		Checksum: photo.checksum,
	}
	row, err := s.queries.GetAssetByOwnerChecksum(r.Context(), lookup)
	if errors.Is(err, pgx.ErrNoRows) {
		return dbgen.Asset{}, false, nil
	}
	if err != nil {
		return dbgen.Asset{}, false, err
	}
	if row.Status == dbgen.AssetStatusMissing {
		// The purge path's own transaction: the row's faces re-home or
		// dissolve before the cascade takes them, and its derivatives
		// go with the id. The missing state is the discriminator: only
		// the rescan's vanish arm writes it, so a row the USER trashed
		// (same deletion mark, no trash copy -- the record-only
		// semantics) is not this arm's to purge; it keeps answering
		// the trashed state to the upload. trashedOnly is true: the
		// delete proves the row is still dead (a state that cannot be
		// restored through the endpoints, so the guard is defense in
		// depth, and a zero-row answer simply leaves the insert to the
		// conflict resolution).
		removed, err := s.purgeAssetRow(r, row, true)
		if err != nil {
			return dbgen.Asset{}, false, err
		}
		if removed {
			s.logger.Info("upload replaced a vanished source row",
				"owner_id", owner, "checksum", lookup.Checksum,
				"asset_id", uuid.UUID(row.ID.Bytes))
		}
		return dbgen.Asset{}, false, nil
	}
	return row, true, nil
}

// discardUpload cleans the sealed files of a request that will never
// place them (the pre-check's duplicate, a post-stream validation
// failure), or the placed files of one whose rows never committed
// (the insert's conflict path): the receiver's Discard removes
// whichever artifact its state holds.
func discardUpload(photo, video *sealedUpload) {
	if photo != nil {
		photo.receiver.Discard()
	}
	if video != nil {
		video.receiver.Discard()
	}
}

// rejectUpload answers a validation failure of the multipart walk and
// cleans whatever the request sealed so far: a rejection after a file
// part sealed discards the staged files -- nothing was placed, so
// nothing else can reference them -- leaving no residue at all.
func (s *server) rejectUpload(w http.ResponseWriter, photo, liveVideo *sealedUpload, message string, fields []string) {
	discardUpload(photo, liveVideo)
	s.writeValidationError(w, message, fields)
}

// rejectUploadIssues is rejectUpload for the structured path: the
// staged files are discarded and the precise issues are answered.
func (s *server) rejectUploadIssues(w http.ResponseWriter, photo, liveVideo *sealedUpload, message string, issues ...apigen.ValidationIssue) {
	discardUpload(photo, liveVideo)
	s.writeValidationIssues(w, message, issues...)
}

// resolveSealedPart renders one part's path segment from the instance
// template and reserves the final path --
// originals/<ownerID>/<rendered>.<ext> -- without touching a byte: the
// reservation normalizes the extension and appends the collision
// suffix when the name is taken, by an in-flight placement OR by a
// committed row. The row arm is the durable one: a row whose bytes are
// still staged (a failed move, a crash before the move) still owns its
// name, so a later upload must never resolve onto it. The bytes move
// there only after the rows commit (MoveIntoPlace).
func (s *server) resolveSealedPart(ctx context.Context, receiver *storage.Receiver, template *storage.Template, owner uuid.UUID, vars storage.RenderVars) (string, error) {
	rendered, err := template.Render(vars)
	if err != nil {
		return "", fmt.Errorf("render storage template: %w", err)
	}
	return receiver.ResolveTarget(ctx, owner.String(), rendered, vars.Ext, func(ctx context.Context, relPath string) (bool, error) {
		return s.queries.AssetPathTaken(ctx, relPath)
	})
}

// uploadTemplate loads the instance's storage template, compiled
// strictly. A setting that fails to load or to compile falls back to
// the default with a log line: the admin surface validates a template
// (compile, sample render, structure) before it saves, so a bad row
// is a corruption to point at, not an upload to fail.
func (s *server) uploadTemplate(ctx context.Context) *storage.Template {
	text, err := db.StorageTemplate(ctx, s.queries)
	if err != nil {
		s.logger.Error("read the storage template setting; using the default", "error", err)
	}
	compiled, err := storage.CompileTemplate(text)
	if err == nil {
		return compiled
	}
	s.logger.Error("compile the storage template setting; using the default", "error", err)
	compiled, err = storage.CompileTemplate(storage.DefaultTemplate)
	if err != nil {
		// The default is a compile-time constant of this package's
		// own grammar; failing to compile it is unreachable.
		panic(fmt.Sprintf("api: the default storage template does not compile: %v", err))
	}
	return compiled
}

// ingestTakenAt resolves the capture instant the PATH renders from,
// per the fallback chain: the EXIF wall clock with its own offset
// (the OffsetTime tag, else the per-tag OffsetTimeOriginal), else the
// same wall clock read in the device-declared zone, else the
// device-reported time, else the upload time. The chain mirrors the
// metadata job's resolveExifTime -- including its refusal to guess a
// zone for a bare wall clock -- so the folder the path lands in
// agrees with the taken_at the job later refines. The date tokens
// render the instant's own zone, so the folder says the wall-clock
// day the capture happened.
func ingestTakenAt(header storage.MediaHeader, form uploadForm) time.Time {
	if instant, ok := header.CaptureInstant(); ok {
		return instant
	}
	if wall, ok := header.CaptureWallClock(); ok && form.deviceTimeZone != "" {
		if loc, err := time.LoadLocation(form.deviceTimeZone); err == nil {
			return storage.WallInZone(wall, loc)
		}
	}
	if !form.deviceCreatedAt.IsZero() {
		return form.deviceCreatedAt
	}
	return time.Now()
}

// insertUpload persists the upload in two halves: first the paths are
// resolved -- the storage template renders, collision suffixes settle,
// and each part's FINAL path is reserved, with no file touched -- then
// the Live Photo video component row, the photo row referencing it,
// and the EXIF placeholders land in one transaction -- all rows or
// none -- and only after the commit do the staged bytes MOVE into the
// originals tree. The taken-at value the ROWS carry is the
// device-reported capture time or, absent one, the upload time; the
// metadata pipeline refines it later. The PATH's taken-at is the
// ingest chain (ingestTakenAt), which mirrors the metadata job's
// resolution so the folder agrees with the refined value.
//
// THE ORDER IS ROW-FIRST, FILE-SECOND. file_path carries the final
// path from the moment the row commits, and the bytes reach it only
// afterwards, so the one crash window leaves a row whose file has not
// arrived -- a state the boot recovery completes by moving the staged
// file. The reverse state, an uncommitted file sitting in originals/
// under its final name, is what this order eliminates: nothing enters
// the tree but a committed upload's bytes.
//
// A unique index violation is not a failure but the idempotency at
// work: the transaction rolls back, the staged files the loser never
// got to reference are discarded, and the conflict resolves through
// the lookup into the duplicate or trashed state, carried as a normal
// outcome.
//
// A COMMIT error is the one outcome that does NOT discard: the commit
// may have landed while its acknowledgement was lost. The staged
// bytes therefore stay, and the boot recovery decides by the row's
// existence -- move them when the row committed, delete them when it
// did not. Every earlier failure -- validation, an insert, the album
// wiring -- is a certain rollback, and those paths discard.
//
// THE MOTION BYTES ARE DECIDED BEFORE THEY ARE PLACED. A Live Photo's
// video part is content the library may already hold: when a LIVE blob
// row of the same owner carries the same checksum, that row IS the
// motion (the reuse semantics the motion extraction and the identifier
// pairing already established), so the part is never resolved or
// moved, no second row is inserted, the existing row is marked as a
// component inside the transaction, and the response carries a notice
// -- a standalone video that silently stops listing would be a lost
// asset to its owner. A trashed row with those bytes is not reusable
// (an invisible motion cannot be the pair's) and must not be
// duplicated either: the insert then collides with the blob unique
// index and the caller answers 409 ASSET_COMPONENT_CONFLICT. An
// EXTERNAL row never participates -- the lookup is the blob domain's,
// because marking a family's own source file as a derived component
// would put it under the pair's delete.
//
// The return value's third element is the ABSORBED row (nil when the
// motion was this upload's own): the caller skips that row's pipeline
// jobs -- it already ran them -- and builds the response notice.
func (s *server) insertUpload(r *http.Request, owner uuid.UUID, form uploadForm, photo, video *sealedUpload) (dbgen.Asset, apigen.AssetResponseState, *dbgen.Asset, error) {
	ctx := r.Context()

	// The template the paths render from: the instance setting,
	// compiled strictly. A setting that fails to load or compile
	// falls back to the default (logged) -- the admin surface
	// validates before saving, so a bad row is a corruption to log,
	// not an upload to fail.
	template := s.uploadTemplate(ctx)

	// The asset ids arrived with the receive: the staged files are
	// named after them, the {{assetId}} family renders from them, and
	// the rows below reuse them.
	photoID := photo.assetID
	var videoID pgtype.UUID
	var absorbedMotion *dbgen.Asset
	if video != nil {
		absorbed, err := s.absorbableMotion(ctx, owner, video.checksum)
		if err != nil {
			discardUpload(photo, video)
			return dbgen.Asset{}, "", nil, err
		}
		if absorbed != nil {
			// The motion already exists as a live standalone video:
			// this upload reuses it, so the part is never resolved or
			// moved and its sealed file goes now -- before any row
			// work, so no failure path can forget it.
			absorbedMotion = absorbed
			videoID = absorbed.ID
			video.receiver.Discard()
		} else {
			videoID = pgUUID(video.assetID)
		}
	}

	// The still's capture context drives BOTH parts' renders: the
	// taken-at fallback chain over the photo's EXIF header, and the
	// camera identity of the photo part. The Live Photo's motion
	// video renders with the still's taken-at (the pair shares its
	// folder) and its own file name, extension and asset id; its
	// camera variables come from its own header, which videos do not
	// carry.
	takenAt := ingestTakenAt(photo.header, form)

	// Render and RESERVE each part's final path. The album variables
	// render empty: a direct upload joins only the system sync stream,
	// which is not a naming source; membership joined later never
	// re-paths (the contract documents this). No byte moves here: the
	// reservation names the path the committed row will carry.
	photoVars := storage.RenderVars{
		Filename:  form.fileName,
		Ext:       photo.ext,
		Video:     photo.format.Video,
		TakenAt:   takenAt,
		Make:      photo.header.Make,
		Model:     photo.header.Model,
		LensModel: photo.header.LensModel,
		AssetID:   photoID.String(),
	}
	relPath, err := s.resolveSealedPart(ctx, photo.receiver, template, owner, photoVars)
	if err != nil {
		discardUpload(photo, video)
		return dbgen.Asset{}, "", nil, fmt.Errorf("resolve photo path: %w", err)
	}
	photo.relPath = relPath
	if video != nil && absorbedMotion == nil {
		videoVars := storage.RenderVars{
			Filename: video.partName,
			Ext:      video.ext,
			Video:    video.format.Video,
			TakenAt:  takenAt,
			AssetID:  uuid.UUID(videoID.Bytes).String(),
		}
		relPath, err := s.resolveSealedPart(ctx, video.receiver, template, owner, videoVars)
		if err != nil {
			discardUpload(photo, video)
			return dbgen.Asset{}, "", nil, fmt.Errorf("resolve live photo video path: %w", err)
		}
		video.relPath = relPath
	}

	// The rows' taken-at, unchanged from the pre-template flow: the
	// device-reported time or the upload time; the metadata job
	// refines it from the file's full EXIF.
	rowTakenAt := form.deviceCreatedAt
	if rowTakenAt.IsZero() {
		rowTakenAt = time.Now()
	}

	tx, err := s.pool.Begin(ctx)
	if err != nil {
		discardUpload(photo, video)
		return dbgen.Asset{}, "", nil, err
	}
	// The rollback is a no-op after a successful commit; the context
	// is captured while the request is still live.
	defer func() { _ = tx.Rollback(ctx) }()
	queries := dbgen.New(tx)

	// The Live Photo video is a component row: no device identity of
	// its own, never in the timeline, linked from the photo row. An
	// ABSORBED motion skips the insert (its row exists) and the EXIF
	// placeholder (its sidecar was refined long ago): only the hide
	// write runs, the same mark the extraction reuse applies. Its
	// pipeline must not be re-enqueued, so the caller only starts the
	// photo's jobs.
	if video != nil {
		if absorbedMotion != nil {
			if err := queries.MarkAssetAsComponent(ctx, absorbedMotion.ID); err != nil {
				discardUpload(photo, video)
				return dbgen.Asset{}, "", nil, fmt.Errorf("mark the reused motion as a component: %w", err)
			}
		} else {
			videoRow, err := queries.CreateAsset(ctx, assetInsertParams(uuid.UUID(videoID.Bytes), owner, form, *video, rowTakenAt, pgtype.UUID{}, true))
			if err != nil {
				// Release the transaction's connection before the
				// error path answers; the deferred rollback afterwards
				// is a no-op.
				_ = tx.Rollback(ctx)
				// The rows never commit: the bytes stay staged and the
				// claims go with the discard -- nothing reached
				// originals/.
				discardUpload(photo, video)
				return s.resolveMotionInsertConflict(owner, err)
			}
			videoID = videoRow.ID
			if err := queries.CreateExifPlaceholder(ctx, dbgen.CreateExifPlaceholderParams{
				AssetID: videoRow.ID,
				Exif:    uploadExifPlaceholder(form),
			}); err != nil {
				discardUpload(photo, video)
				return dbgen.Asset{}, "", nil, err
			}
		}
	}

	photoRow, err := queries.CreateAsset(ctx, assetInsertParams(photoID, owner, form, *photo, rowTakenAt, videoID, false))
	if err != nil {
		// Same as above: the lookup needs a pool connection.
		_ = tx.Rollback(ctx)
		discardUpload(photo, video)
		row, state, err := s.resolveUploadConflict(r, owner, form, photo, err)
		return row, state, nil, err
	}
	if err := queries.CreateExifPlaceholder(ctx, dbgen.CreateExifPlaceholderParams{
		AssetID: photoRow.ID,
		Exif:    uploadExifPlaceholder(form),
	}); err != nil {
		discardUpload(photo, video)
		return dbgen.Asset{}, "", nil, err
	}

	// The photo lands in the owner's sync album -- the core stream the
	// timeline aggregates. The insert rides the upload transaction, so
	// the asset and its album membership commit atomically: an upload
	// that committed but stayed album-less would be invisible to every
	// timeline. The component video row lands in the album TOO: the
	// caller-visible union reads membership, so the
	// component stays reachable BY ITS ID through the detail, the
	// original download and the play stream exactly like the contract
	// documents -- while the membership stays invisible to every
	// listing surface, which all filter component rows (the row is
	// dead weight for the timeline alone). The ensure (rather than a
	// plain insert) is the recovery path for an account whose rows
	// predate this wiring; its upsert arm keeps a concurrent recovery
	// from failing this upload.
	syncAlbumID, err := uuid.NewV7()
	if err != nil {
		discardUpload(photo, video)
		return dbgen.Asset{}, "", nil, err
	}
	albumID, err := queries.EnsureSyncAlbum(ctx, dbgen.EnsureSyncAlbumParams{
		ID:      pgUUID(syncAlbumID),
		OwnerID: pgUUID(owner),
	})
	if err != nil {
		discardUpload(photo, video)
		return dbgen.Asset{}, "", nil, err
	}
	if err := queries.AddAssetToAlbum(ctx, dbgen.AddAssetToAlbumParams{
		AlbumID: albumID,
		AssetID: photoRow.ID,
		AddedBy: pgUUID(owner),
	}); err != nil {
		discardUpload(photo, video)
		return dbgen.Asset{}, "", nil, err
	}
	if videoID.Valid {
		// An absorbed motion already holds this membership: the insert
		// is the set union (ON CONFLICT DO NOTHING), so the reuse adds
		// nothing and changes nothing there.
		if err := queries.AddAssetToAlbum(ctx, dbgen.AddAssetToAlbumParams{
			AlbumID: albumID,
			AssetID: videoID,
			AddedBy: pgUUID(owner),
		}); err != nil {
			discardUpload(photo, video)
			return dbgen.Asset{}, "", nil, err
		}
	}

	if err := tx.Commit(ctx); err != nil {
		// A COMMIT ERROR IS NOT PROOF THE ROWS DID NOT LAND. The commit
		// can be durable server-side while the client sees an error --
		// the connection reset, a proxy cut the reply, the context was
		// cancelled, the database restarted inside the reply window.
		// The staged bytes therefore STAY: a durable commit turns them
		// into the boot recovery's to move, while a rolled-back commit
		// turns them into its to delete -- and neither outcome can
		// lose a file the way deleting here would. The probe only
		// decides what to ANSWER, and what (if anything) to move now.
		row, state, err := s.settleAmbiguousCommit(ctx, owner, photo, video, err)
		// The absorbed motion, when there was one, committed in the same
		// transaction: a durable commit carried it too, so the notice
		// still applies to the created answer.
		return row, state, absorbedMotion, err
	}

	// The rows are durable: the paths they carry are now the truth,
	// and the bytes must reach them. Photo first, video second -- the
	// two renames cannot be atomic, and the still is the asset the
	// family sees; a motion landing without its still would be the
	// unusable half. A failure here leaves that part's bytes staged
	// for the boot recovery, logs, and still answers the upload as
	// created: the row is committed, and failing the response would
	// invite a re-upload that the idempotency would answer as a
	// duplicate -- with the bytes never moved.
	movePlacedUpload(s.logger, "photo", photo)
	if video != nil && absorbedMotion == nil {
		movePlacedUpload(s.logger, "live photo video", video)
	}
	return photoRow, apigen.Created, absorbedMotion, nil
}

// movePlacedUpload lands one part's staged bytes at the final path its
// committed row names, logging (never failing the request) on error:
// the row is durable, so the boot recovery owns the retry.
func movePlacedUpload(logger *slog.Logger, part string, up *sealedUpload) {
	if err := up.receiver.MoveIntoPlace(); err != nil {
		logger.Error("the committed upload's bytes did not reach their final path; the boot recovery will move them",
			"part", part, "asset_id", up.assetID,
			"file_path", up.relPath, "error", err)
	}
}

// commitProbeTimeout bounds the read-only probe that answers an
// ambiguous commit. It is short because it only decides the response;
// a probe that cannot finish answers the original commit error.
const commitProbeTimeout = 5 * time.Second

// settleAmbiguousCommit answers a failed transaction commit without
// touching the staged bytes. The only question it settles is what the
// response says: a read-only probe over the owner+checksum, on a
// DETACHED context (the request's cancellation is exactly one of the
// ways a commit fails, so the probe cannot ride it; WithoutCancel keeps
// the values and sheds the cancellation, and a short timeout bounds
// it), finds the row when the commit was durable. Present -> the upload
// DID land: answer the row as created, and move the staged bytes the
// rows now name. Absent or a probe error -> the original commit error
// stands and the bytes stay staged: the boot recovery decides by the
// row's existence, because the transaction may land after the probe
// looked.
//
// THE PROBE NEVER AUTHORIZES DELETION. There is a window between the
// probe and the commit's own outcome in which the transaction lands
// after the probe found nothing, so "not found" says nothing about
// the bytes; they stay staged for the boot recovery either way.
// Moving on a HIT is the same rule from the other side: the row is
// visibly durable, so the bytes belong at the path it names.
func (s *server) settleAmbiguousCommit(ctx context.Context, owner uuid.UUID, photo, video *sealedUpload, commitErr error) (dbgen.Asset, apigen.AssetResponseState, error) {
	probeCtx, cancel := context.WithTimeout(context.WithoutCancel(ctx), commitProbeTimeout)
	defer cancel()

	row, err := s.queries.GetAssetByOwnerChecksum(probeCtx, dbgen.GetAssetByOwnerChecksumParams{
		OwnerID:  pgUUID(owner),
		Checksum: photo.checksum,
	})
	if err == nil {
		s.logger.Warn("the upload commit reported an error but landed; answering created",
			"owner_id", owner, "checksum", photo.checksum,
			"asset_id", uuid.UUID(row.ID.Bytes), "error", commitErr)
		// The rows are durable after all: the move this request skipped
		// is due now, photo first, exactly as the clean-commit path. The
		// motion moves only when the committed row links THIS upload's
		// video part -- an absorbed motion's bytes were never staged
		// under this request.
		movePlacedUpload(s.logger, "photo", photo)
		if video != nil && video.receiver != nil && row.LivePhotoVideoID.Valid &&
			uuid.UUID(row.LivePhotoVideoID.Bytes) == video.assetID {
			movePlacedUpload(s.logger, "live photo video", video)
		}
		return row, apigen.Created, nil
	}
	return dbgen.Asset{}, "", commitErr
}

// resolveUploadConflict turns a failed PHOTO-row CreateAsset into the
// upload idempotency outcome. A violation of one of the upload
// uniqueness indexes is resolved through the lookup -- outside the
// rolled-back transaction, straight from the pool, where the row the
// insert collided with is committed and visible: the loser of a
// concurrent insert waits on the winner's index entry, so it observes
// the winner committed or not at all. The lookup walks the photo's
// checksum, then the device identity; the first hit decides duplicate
// (the row is live) or trashed (it is not). Any other insert error
// stays an internal error.
//
// The PAIRING VIDEO's collisions never reach this function:
// insertUpload decides the motion bytes before placing them (a live
// row is absorbed, a trashed one is the 409 conflict), so a video-row
// insert violation is its own answer, not a copy of the photo's.
func (s *server) resolveUploadConflict(r *http.Request, owner uuid.UUID, form uploadForm, photo *sealedUpload, insertErr error) (dbgen.Asset, apigen.AssetResponseState, error) {
	pgErr, ok := uploadUniqueViolation(insertErr)
	if !ok {
		return dbgen.Asset{}, "", insertErr
	}

	row, err := s.queries.GetAssetByOwnerChecksum(r.Context(), dbgen.GetAssetByOwnerChecksumParams{
		OwnerID:  pgUUID(owner),
		Checksum: photo.checksum,
	})
	if err == nil {
		return row, uploadStateOf(row), nil
	}
	if !errors.Is(err, pgx.ErrNoRows) {
		return dbgen.Asset{}, "", err
	}

	// The device identity is the remaining key that can have collided
	// (same deviceAssetId, drifted content).
	row, err = s.queries.GetAssetByDeviceId(r.Context(), dbgen.GetAssetByDeviceIdParams{
		OwnerID:       pgUUID(owner),
		DeviceAssetID: pgtype.Text{String: form.deviceAssetID, Valid: true},
	})
	if err == nil {
		return row, uploadStateOf(row), nil
	}
	if !errors.Is(err, pgx.ErrNoRows) {
		return dbgen.Asset{}, "", err
	}

	// A violation whose row cannot be found is a state the schema
	// cannot produce; treat it as an internal error rather than
	// guessing a response.
	return dbgen.Asset{}, "", fmt.Errorf(
		"unique violation on %s resolved to no row (owner %s, checksum %s)",
		pgErr.ConstraintName, owner, photo.checksum)
}

// errAssetComponentConflict marks the upload whose Live Photo motion
// bytes exist only in the trash: the pair cannot reuse an invisible
// motion and must not silently duplicate its bytes, so the caller
// answers 409 ASSET_COMPONENT_CONFLICT and leaves the decision to the
// user (restore or remove the trashed video, then upload again).
var errAssetComponentConflict = errors.New("the live photo motion bytes are in the trash")

// uploadUniqueViolation reports whether err is a unique-index violation
// of one of the upload idempotency constraints, answering the driver's
// error for the constraint name the resolution reports.
func uploadUniqueViolation(err error) (*pgconn.PgError, bool) {
	var pgErr *pgconn.PgError
	if !errors.As(err, &pgErr) || pgErr.Code != uniqueViolation ||
		!uploadUniquenessConstraints[pgErr.ConstraintName] {
		return nil, false
	}
	return pgErr, true
}

// resolveMotionInsertConflict answers a failed Live Photo component-row
// insert. The motion bytes were placed and inserted because no ABSORBED
// row was available at the decision point; a unique violation therefore
// means the bytes are held by a row this upload must not reuse -- the
// trashed row the lookup looked past (or that appeared in the window) --
// so the answer is the explicit 409, never the photo's
// duplicate/trashed resolution and never a silent second copy. A
// non-uniqueness error stays an internal failure.
//
// The one case the answer names imperfectly: a LIVE row that appeared
// between the decision and the insert (two concurrent uploads of the
// same bytes). The bytes are not free for this transaction either way,
// so the conflict is still the honest shape -- and the retry the client
// makes resolves it, because the pre-insert lookup then sees the live
// row and absorbs it. Distinguishing the two would need a second
// attempt at the whole row transaction for a race this instance cannot
// meaningfully hit.
func (s *server) resolveMotionInsertConflict(owner uuid.UUID, insertErr error) (dbgen.Asset, apigen.AssetResponseState, *dbgen.Asset, error) {
	pgErr, ok := uploadUniqueViolation(insertErr)
	if !ok {
		return dbgen.Asset{}, "", nil, insertErr
	}
	return dbgen.Asset{}, "", nil, fmt.Errorf("%w: %s (owner %s)", errAssetComponentConflict, pgErr.ConstraintName, owner)
}

// absorbableMotion answers the LIVE blob row that already holds the
// Live Photo's motion bytes, or nil when the part must be placed and
// inserted as a fresh row. Only the blob domain participates: an
// EXTERNAL row of the same checksum is the family's own source file,
// and marking it as a pair's component would put it under the pair's
// delete (the motion extraction's reuse pins the same narrowing). A
// TRASHED row answers nil too: the caller then collides with the unique
// index and answers the conflict, which is the only honest outcome for
// bytes the user cannot see.
func (s *server) absorbableMotion(ctx context.Context, owner uuid.UUID, checksum string) (*dbgen.Asset, error) {
	row, err := s.queries.GetBlobAssetByOwnerChecksum(ctx, dbgen.GetBlobAssetByOwnerChecksumParams{
		OwnerID:  pgUUID(owner),
		Checksum: checksum,
	})
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, nil
	}
	if err != nil {
		return nil, fmt.Errorf("look up the live photo motion bytes: %w", err)
	}
	if row.DeletedAt.Valid {
		// The bytes sit in the trash: not reusable, and the insert's
		// unique index turns the attempt into the conflict answer.
		return nil, nil
	}
	return &row, nil
}

// motionAbsorbedNotice builds the response notice of an absorbed
// motion: the reused row and the original filename the message names.
func motionAbsorbedNotice(row dbgen.Asset) apigen.AssetNotice {
	return apigen.AssetNotice{
		Code:    apigen.AssetNoticeCodeLivePhotoMotionAbsorbed,
		AssetId: uuid.UUID(row.ID.Bytes),
		Name:    row.OriginalFilename,
	}
}

// uploadStateOf maps a looked-up row onto its response state.
func uploadStateOf(row dbgen.Asset) apigen.AssetResponseState {
	if row.DeletedAt.Valid {
		return apigen.Trashed
	}
	return apigen.Duplicate
}

// motionAlreadyStoredNotice builds the reverse direction's notice: the
// uploaded video's bytes already play as a Live Photo's motion, so the
// duplicate answer names that hidden component and its filename.
func motionAlreadyStoredNotice(row dbgen.Asset) apigen.AssetNotice {
	return apigen.AssetNotice{
		Code:    apigen.AssetNoticeCodeLivePhotoMotionAlreadyStored,
		AssetId: uuid.UUID(row.ID.Bytes),
		Name:    row.OriginalFilename,
	}
}

// existingUploadResponse maps the row an upload hit onto its 200
// answer. A live COMPONENT row is a Live Photo's motion: the content
// genuinely exists -- the state stays duplicate, a conflict would send
// the user to fix what is not broken -- but the row no longer lists on
// its own, so the answer carries the notice that says where the
// upload's bytes already play. A trashed component keeps the plain
// trashed answer (the client's restore/save-as dialog already explains
// it, and an invisible row has no listing to lose), and a plain live
// row is the ordinary duplicate with no notice.
//
// Both lookup paths land here -- the content checksum and the device
// identity -- because the answer is the handler's shared exit.
func existingUploadResponse(row dbgen.Asset, state apigen.AssetResponseState) apigen.AssetResponse {
	if row.IsComponent && !row.DeletedAt.Valid {
		return assetResponseWithNotices(row, state,
			[]apigen.AssetNotice{motionAlreadyStoredNotice(row)})
	}
	return assetResponseFrom(row, state)
}

// assetInsertParams builds the insert parameters of one upload row.
// The component row keeps its own file part name as the original
// filename and carries no device identity; the photo row records the
// client-declared fileName and the device identity.
func assetInsertParams(id, owner uuid.UUID, form uploadForm, up sealedUpload, takenAt time.Time, videoID pgtype.UUID, isComponent bool) dbgen.CreateAssetParams {
	kind := dbgen.MediaKindImage
	if up.format.Video {
		kind = dbgen.MediaKindVideo
	}
	originalFilename := up.partName
	deviceAssetID := pgtype.Text{}
	// The pipeline count the uploader enqueues. A photo row counts
	// its metadata and thumbnail jobs (the main asset gets a
	// thumbnail whatever its kind -- an image's three AVIF sizes, a
	// video's poster frame), plus the transcode job when the photo
	// row itself is a video (a standalone video upload: three jobs).
	// A component video row counts ONE job: the transcode that
	// derives its playable stream -- HEVC Live Photo components need
	// a web-safe copy for browser playback, and the pair's motion
	// plays through the component's own id. The metadata job still
	// runs for it (both rows carry sidecars to refine), but its
	// completion never consumes the transcode's count. A component
	// whose part is image-family counts none: no job of any kind can
	// run for it, so a counted transcode would strand the counter.
	pendingJobs := int32(2)
	if isComponent {
		pendingJobs = 0
		if kind == dbgen.MediaKindVideo {
			pendingJobs = 1
		}
	} else {
		originalFilename = form.fileName
		deviceAssetID = pgtype.Text{String: form.deviceAssetID, Valid: true}
		if kind == dbgen.MediaKindVideo {
			pendingJobs = 3
		}
	}
	return dbgen.CreateAssetParams{
		ID:               pgUUID(id),
		OwnerID:          pgUUID(owner),
		FilePath:         up.relPath,
		Checksum:         up.checksum,
		OriginalFilename: originalFilename,
		FileSize:         up.size,
		MimeType:         up.format.MIMEType,
		MediaKind:        kind,
		LivePhotoVideoID: videoID,
		IsComponent:      isComponent,
		DeviceAssetID:    deviceAssetID,
		TakenAt:          pgtype.Timestamptz{Time: takenAt, Valid: true},
		PendingJobs:      pendingJobs,
	}
}

// uploadExifPlaceholder builds the metadata sidecar jsonb of a fresh
// asset: the raw device-side fields the metadata job refines into
// extracted EXIF, captured before the client's exact strings are
// normalized away. Both rows of a Live Photo carry the same device
// fields -- they describe the one device asset.
func uploadExifPlaceholder(form uploadForm) []byte {
	payload := make(map[string]string, 2)
	if form.deviceCreatedAtRaw != "" {
		payload["deviceCreatedAt"] = form.deviceCreatedAtRaw
	}
	if form.deviceTimeZone != "" {
		payload["deviceTimeZone"] = form.deviceTimeZone
	}
	data, err := json.Marshal(payload)
	if err != nil {
		// A map of two strings always marshals.
		return []byte("{}")
	}
	return data
}

// normalizeUploadForm validates the collected text fields against the
// contract and returns the normalized form together with the
// offending field names (empty when the form is valid). It runs
// before the first Receiver exists -- structurally, on every path
// that reaches a file part -- and again at end of body.
func normalizeUploadForm(fields map[string]string) (uploadForm, []apigen.ValidationIssue) {
	var form uploadForm
	var invalid []apigen.ValidationIssue

	deviceAssetID := strings.TrimSpace(fields[uploadFieldDeviceAssetID])
	if deviceAssetID == "" {
		invalid = append(invalid, issueRequired(uploadFieldDeviceAssetID, "deviceAssetId is required"))
	} else if utf8.RuneCountInString(deviceAssetID) > maxDeviceAssetIDRunes {
		invalid = append(invalid, issueTooLong(uploadFieldDeviceAssetID, maxDeviceAssetIDRunes, "deviceAssetId is too long"))
	} else {
		form.deviceAssetID = deviceAssetID
	}

	fileName := strings.TrimSpace(fields[uploadFieldFileName])
	if fileName == "" {
		invalid = append(invalid, issueRequired(uploadFieldFileName, "fileName is required"))
	} else if utf8.RuneCountInString(fileName) > maxFileNameRunes {
		invalid = append(invalid, issueTooLong(uploadFieldFileName, maxFileNameRunes, "fileName is too long"))
	} else {
		form.fileName = fileName
	}

	if raw, ok := fields[uploadFieldDeviceCreatedAt]; ok && strings.TrimSpace(raw) != "" {
		raw = strings.TrimSpace(raw)
		takenAt, err := time.Parse(time.RFC3339, raw)
		if err != nil {
			invalid = append(invalid, issueInvalidFormat(uploadFieldDeviceCreatedAt,
				apigen.ValidationIssueFormatTime, "deviceCreatedAt must be an RFC 3339 timestamp"))
		} else {
			form.deviceCreatedAtRaw = raw
			form.deviceCreatedAt = takenAt
		}
	}

	if raw, ok := fields[uploadFieldDeviceTimeZone]; ok {
		timeZone := strings.TrimSpace(raw)
		if utf8.RuneCountInString(timeZone) > maxDeviceTimeZoneRuns {
			invalid = append(invalid, issueTooLong(uploadFieldDeviceTimeZone, maxDeviceTimeZoneRuns, "deviceTimeZone is too long"))
		} else {
			form.deviceTimeZone = timeZone
		}
	}

	return form, invalid
}

// readUploadField reads one text field, bounded: a field over the
// cap fails instead of streaming into memory.
func readUploadField(part *multipart.Part) (string, error) {
	data, err := io.ReadAll(io.LimitReader(part, maxUploadFieldBytes+1))
	if err != nil {
		return "", err
	}
	if len(data) > maxUploadFieldBytes {
		return "", fmt.Errorf("field %q exceeds %d bytes", part.FormName(), maxUploadFieldBytes)
	}
	return string(data), nil
}

// uploadTextFieldName reports whether name is a text field of the
// upload contract.
func uploadTextFieldName(name string) bool {
	switch name {
	case uploadFieldDeviceAssetID, uploadFieldFileName,
		uploadFieldDeviceCreatedAt, uploadFieldDeviceTimeZone:
		return true
	default:
		return false
	}
}

// uploadFilePartName reports whether name is a file part of the
// upload contract.
func uploadFilePartName(name string) bool {
	return name == uploadPartPhoto || name == uploadPartLiveVideo
}

// normalizeExtension derives the canonical (lowercase, dotless)
// extension of a file name; the whitelist decides the rest.
func normalizeExtension(name string) string {
	return strings.ToLower(strings.TrimPrefix(filepath.Ext(name), "."))
}

// writeValidationError is the compatibility wrapper for the legacy
// call sites: each named field becomes an `invalid_value` issue, and
// `details.fields` mirrors the list exactly as before. New code
// should build the precise issue (or issues) and call
// writeValidationIssues directly.
func (s *server) writeValidationError(w http.ResponseWriter, message string, fields []string) {
	if fields == nil {
		s.writeError(w, http.StatusBadRequest, apigen.VALIDATIONFAILED, message, nil)
		return
	}
	issues := make([]apigen.ValidationIssue, len(fields))
	for i, field := range fields {
		issues[i] = issueInvalidValue(field, message)
	}
	s.writeValidationIssues(w, message, issues...)
}

// enqueueAssetJobs starts the pipeline of a committed upload: one
// metadata job for the photo row and one for the Live Photo's
// component video row (both carry exif sidecars the job refines; only
// the photo's pipeline announces readiness), plus one thumbnail job
// for the photo row itself -- image or video kind alike: an image gets
// its three AVIF sizes, a video its poster frame -- and, when the
// photo row itself is a video (a standalone video upload), the
// transcode job that derives its playable web-safe MP4 (three jobs
// total; the pending_jobs counter was initialized to match). The
// component video gets no thumbnail, but it gets the transcode
// when its own part is video-family: its playable stream is what the
// pair's motion plays through -- HEVC components re-encode to the
// web-safe H.264/AAC pair every browser plays. The component's
// counter counts exactly that one job; the metadata job the component
// also receives never consumes the count, and the component's
// transcode completion never announces (the photo row owns the pair's
// asset.ready). An image-family component part receives no transcode:
// the job would be a permanent no-op against a counter left stranded
// -- the enqueue therefore stays symmetric with the pending_jobs
// initialization in assetInsertParams.
//
// AN ABSORBED MOTION GETS NOTHING. The reused row is a standalone
// video that already ran its whole pipeline (its readiness, its
// transcode, its sidecar); re-enqueueing its metadata or transcode
// would spend work on an answered question and, worse, could re-run a
// completion path over a row this upload never created. The photo's
// own jobs are the upload's whole queue, so absorbedMotion (non-nil
// exactly when a row was reused) gates every component enqueue.
//
// The enqueue runs after the upload transaction committed, so its
// context must not die with the client connection: a disconnect in
// the commit-to-enqueue window would fail the enqueue and strand the
// asset's pipeline counter not-ready forever, with no API path to
// requeue it. WithoutCancel keeps the request's deadline and values
// while shedding its cancellation. A failed enqueue logs and moves
// on: the upload is committed and its idempotent re-upload resolves
// as duplicate without re-enqueueing, so recovery from a lost job
// belongs to the requeue sweep, not to the response of this request.
func (s *server) enqueueAssetJobs(r *http.Request, asset dbgen.Asset, liveVideo *sealedUpload, absorbedMotion *dbgen.Asset) {
	if s.jobs == nil {
		return
	}
	ctx := context.WithoutCancel(r.Context())
	assetID := uuid.UUID(asset.ID.Bytes)
	assetIDs := []uuid.UUID{assetID}
	if asset.LivePhotoVideoID.Valid && absorbedMotion == nil {
		assetIDs = append(assetIDs, uuid.UUID(asset.LivePhotoVideoID.Bytes))
	}
	for _, id := range assetIDs {
		if err := s.jobs.EnqueueMetadata(ctx, id); err != nil {
			s.logger.Error("enqueue metadata job", "error", err, "asset_id", id)
		}
	}
	if err := s.jobs.EnqueueThumbnail(ctx, assetID); err != nil {
		s.logger.Error("enqueue thumbnail job", "error", err, "asset_id", assetID)
	}
	if asset.MediaKind == dbgen.MediaKindVideo {
		if err := s.jobs.EnqueueTranscode(ctx, assetID); err != nil {
			s.logger.Error("enqueue transcode job", "error", err, "asset_id", assetID)
		}
	}
	// The Live Photo component's own transcode, when its part belongs
	// to the video family (the format the row's media kind derived
	// from -- the same gate assetInsertParams applied to the
	// component's pending_jobs) and this upload created the row.
	if liveVideo != nil && liveVideo.format.Video && asset.LivePhotoVideoID.Valid && absorbedMotion == nil {
		componentID := uuid.UUID(asset.LivePhotoVideoID.Bytes)
		if err := s.jobs.EnqueueTranscode(ctx, componentID); err != nil {
			s.logger.Error("enqueue transcode job", "error", err, "asset_id", componentID)
		}
	}
}

// publishAssetUploaded reports the upload onto the activity stream:
// the resource id and its media kind, nothing more -- the event
// audience discipline.
func (s *server) publishAssetUploaded(row dbgen.Asset) {
	if s.events == nil {
		return
	}
	s.events.Publish("asset.uploaded", map[string]string{
		"assetId": uuid.UUID(row.ID.Bytes).String(),
		"kind":    string(row.MediaKind),
	})
}

// assetResponseFrom maps an asset row onto the API shape. The state
// is the caller's determination -- created for a fresh insert,
// duplicate or trashed from the idempotency lookup -- because the row
// alone does not know how the request reached it. Notices are absent
// (the field is omitted): the answers that carry them go through
// assetResponseWithNotices (the absorbed motion) or
// existingUploadResponse (the duplicate that names a Live Photo's
// motion).
func assetResponseFrom(row dbgen.Asset, state apigen.AssetResponseState) apigen.AssetResponse {
	return apigen.AssetResponse{
		Id:               uuid.UUID(row.ID.Bytes),
		OwnerId:          uuid.UUID(row.OwnerID.Bytes),
		Kind:             apigen.AssetResponseKind(row.MediaKind),
		OriginalFilename: row.OriginalFilename,
		FileSize:         row.FileSize,
		MimeType:         row.MimeType,
		Checksum:         row.Checksum,
		State:            state,
		CreatedAt:        row.CreatedAt.Time.UTC(),
		TakenAt:          row.TakenAt.Time.UTC(),
		IsTrashed:        row.DeletedAt.Valid,
	}
}

// assetResponseWithNotices is assetResponseFrom plus the things the
// client must tell the user about this upload (the contract's notices
// array): the asset fields alone cannot say that a standalone video
// became this pair's motion. An empty slice leaves the field absent,
// the same shape as the plain mapper.
func assetResponseWithNotices(row dbgen.Asset, state apigen.AssetResponseState, notices []apigen.AssetNotice) apigen.AssetResponse {
	response := assetResponseFrom(row, state)
	if len(notices) > 0 {
		response.Notices = &notices
	}
	return response
}
