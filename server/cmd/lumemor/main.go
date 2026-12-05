// Command lumemor runs the lumemor server.
package main

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"path/filepath"
	"syscall"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/welpher/lumemor/server/internal/api"
	"github.com/welpher/lumemor/server/internal/buildinfo"
	"github.com/welpher/lumemor/server/internal/config"
	"github.com/welpher/lumemor/server/internal/db"
	dbgen "github.com/welpher/lumemor/server/internal/db/gen"
	"github.com/welpher/lumemor/server/internal/events"
	"github.com/welpher/lumemor/server/internal/geodata"
	"github.com/welpher/lumemor/server/internal/jobs"
	"github.com/welpher/lumemor/server/internal/lan"
	"github.com/welpher/lumemor/server/internal/maintenance"
	"github.com/welpher/lumemor/server/internal/media"
	"github.com/welpher/lumemor/server/internal/ml"
	"github.com/welpher/lumemor/server/internal/storage"
	"github.com/welpher/lumemor/server/internal/trash"
	"github.com/welpher/lumemor/server/internal/updatecheck"
)

const (
	// shutdownTimeout bounds how long in-flight requests may finish after a
	// termination signal before the server exits anyway.
	shutdownTimeout = 10 * time.Second

	// dbConnectWait bounds how long startup waits for the database to
	// become reachable, tolerating the race against a freshly launched
	// database container.
	dbConnectWait = 60 * time.Second

	// eventRetention is the activity ring window pinned by the API
	// contract: GET /api/v1/events replays this much history on
	// reconnect.
	eventRetention = 5 * time.Minute

	// queueStopTimeout bounds the job queue's graceful drain after the
	// HTTP server stopped. It sits above the queue's internal soft stop
	// timeout (which itself sits above the pipeline's largest job
	// envelope, the thumbnail job's 90s) so a healthy job always
	// finishes; anything wedged beyond it is dropped back to the queue
	// and retried on the next start.
	queueStopTimeout = 110 * time.Second

	// envModelsHfMirror overrides the HF domain mirror the model
	// download rewrites huggingface.co hostnames to (restricted
	// networks; e.g. "hf-mirror.com"). Empty or unset = direct
	// connections; the admin settings' mirror base, when configured,
	// wins over this deployment-level fallback.
	envModelsHfMirror = "LUMEMOR_MODELS_HF_MIRROR"

	// envModelsBundle points the boot at an offline model bundle
	// (models-<version>.tar with its checksums.txt), the no-network
	// first deployment's path into the same registry the online
	// download writes. Empty or unset = no import.
	envModelsBundle = "LUMEMOR_MODELS_BUNDLE"
)

// adoptDispatch adapts the running queue to the adoption's dispatch
// seam: the same fan-out the upload handler performs after its
// transaction commits -- metadata for the asset, thumbnail for the
// asset, and transcode when the asset itself is a video. An adopted
// row is never a Live Photo component (adoption cannot reconstruct the
// pair), so the component arms have nothing to add.
//
// The two enqueues are sequential on purpose: a first failure skips the
// rest and returns, because the row's pending_jobs already counts the
// jobs it meant to enqueue and the requeue sweep is the recovery for
// whatever did not arrive.
func adoptDispatch(queue *jobs.Queue) maintenance.AdoptDispatchFunc {
	return func(ctx context.Context, assetID uuid.UUID, kind dbgen.MediaKind) error {
		if err := queue.EnqueueMetadata(ctx, assetID); err != nil {
			return err
		}
		if err := queue.EnqueueThumbnail(ctx, assetID); err != nil {
			return err
		}
		if kind == dbgen.MediaKindVideo {
			return queue.EnqueueTranscode(ctx, assetID)
		}
		return nil
	}
}

// uploadLookup adapts the asset row read to the upload recovery's
// seam: a staged file's name is the id of the row that owns its
// bytes, and the row's file_path and checksum are what the move needs.
// A missing row is the ordinary "the transaction never committed".
func uploadLookup(pool *pgxpool.Pool) storage.UploadLookup {
	queries := dbgen.New(pool)
	return func(ctx context.Context, assetID uuid.UUID) (storage.UploadRow, bool, error) {
		row, err := queries.GetAssetByID(ctx, pgtype.UUID{Bytes: assetID, Valid: true})
		if errors.Is(err, pgx.ErrNoRows) {
			return storage.UploadRow{}, false, nil
		}
		if err != nil {
			return storage.UploadRow{}, false, err
		}
		return storage.UploadRow{FilePath: row.FilePath, Checksum: row.Checksum}, true, nil
	}
}

func main() {
	logger := slog.New(slog.NewJSONHandler(os.Stdout, nil))
	slog.SetDefault(logger)

	if err := run(logger); err != nil {
		logger.Error("server exited with error", "error", err)
		os.Exit(1)
	}
}

// newHTTPServer builds the HTTP server around the router with the
// transport timeouts this deployment pins. The bounds are deliberate:
//
//   - ReadHeaderTimeout catches a client that opens a connection and
//     dribbles its headers;
//   - IdleTimeout reclaims keep-alive connections nobody is using;
//   - ReadTimeout is generous (2h) because it also covers the request
//     body, and a 2 GiB upload on a slow link is legitimate;
//   - WriteTimeout is deliberately UNSET: it would cut a large media
//     download mid-stream, and the read bound plus the client's own
//     connection lifetime already keep an abandoned request finite.
//
// The multipart upload route sits outside the per-request JSON
// handler timeout; its only bound is this read timeout plus the
// receiver's per-file size cap.
func newHTTPServer(addr string, handler http.Handler) *http.Server {
	return &http.Server{
		Addr:              addr,
		Handler:           handler,
		ReadHeaderTimeout: 10 * time.Second,
		ReadTimeout:       2 * time.Hour,
		IdleTimeout:       120 * time.Second,
	}
}

// run executes the server lifecycle: load config, prepare the storage
// layout, connect to the database and apply migrations, start the HTTP
// server, then shut down gracefully on SIGINT/SIGTERM.
func run(logger *slog.Logger) error {
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	cfg, err := config.Load()
	if err != nil {
		return err
	}

	// Fail fast on unusable storage mounts: the layout must exist and
	// upload staging must share a filesystem with the originals
	// directory so uploads can finalize with an atomic rename.
	if err := storage.EnsureLayout(cfg.DataDir, cfg.ConfigDir); err != nil {
		return err
	}
	logger.Info("storage layout verified", "data_dir", cfg.DataDir, "config_dir", cfg.ConfigDir)

	// libvips starts before anything can use it (the thumbnail job's
	// workers) and shuts down after the job queue has drained: the
	// deferred Shutdown therefore runs last, behind the queue's
	// explicit Stop at the end of run. Startup is one-shot per
	// process -- govips cannot restart it afterwards. The media
	// package owns the libvips seam so this file carries no direct
	// CGO import.
	if err := media.Startup(); err != nil {
		return fmt.Errorf("start libvips: %w", err)
	}
	defer media.Shutdown()
	logger.Info("libvips started", "version", media.LibvipsVersion())

	// Boot-time repair of the upload staging directory: the upload
	// order commits the row first and moves the bytes in afterwards,
	// so a process that died between the two leaves a committed row
	// whose file is still staged. The recovery (below, once the
	// database is reachable) walks data/upload/ -- before the HTTP
	// server listens, so the first request sees the settled state --
	// and settles every file against its row: move it into place when
	// the row exists, delete it when none does. It also empties the
	// retired tmp/ staging directory of deployments upgraded past
	// that flow.

	pool, err := db.Connect(ctx, cfg.DatabaseURL, dbConnectWait)
	if err != nil {
		return err
	}
	defer pool.Close()

	if err := db.Migrate(ctx, pool); err != nil {
		return err
	}
	logger.Info("schema migrations applied")

	// The upload recovery: after the schema exists (it reads asset
	// rows) and before the originals adoption below -- a completed
	// recovery leaves the tree exactly as a clean upload would have,
	// so the adoption then sees only the genuinely unreferenced
	// files.
	uploads, err := storage.RecoverUploads(ctx, cfg.DataDir, uploadLookup(pool), logger)
	if err != nil {
		// A recovery that could not finish leaves its files staged and
		// its rows intact -- the next boot resumes -- and failing the
		// boot over it would trade a delayed repair for an outage. The
		// counts ride along even on the aborted run.
		logger.Error("upload recovery stopped early -- the next boot resumes", "error", err,
			"scanned", uploads.Scanned, "moved", uploads.Moved,
			"deleted", uploads.Deleted, "kept", uploads.Kept, "failed", uploads.Failed)
	} else {
		logger.Info("upload staging recovered",
			"scanned", uploads.Scanned, "moved", uploads.Moved,
			"deleted", uploads.Deleted, "kept", uploads.Kept, "failed", uploads.Failed)
	}

	// The first-run predicate mirrors how NewRouter builds its internal
	// server struct: the sqlc queries over the pool. It derives from the
	// users table, so a restarted server routes the same way; an
	// unreachable database falls back to the wizard, whose own endpoints
	// surface the real errors.
	queries := dbgen.New(pool)

	// The event bus is the SSE activity stream's backbone and the
	// plugin seam: handlers publish domain events (the session
	// lifecycle) and every connected stream follows them.
	bus := events.NewBus(eventRetention, time.Now)

	// The place reference plane: the baked GeoNames data loads
	// and imports here, idempotently -- the data-version marker skips
	// the import on an unchanged dataset, so the normal reboot only
	// reads the rows back. The in-memory grid the metadata job's GPS
	// step and the places rerun resolve against builds from the
	// database's rows, so the resolver can only answer ids the places
	// table actually carries. An empty LUMEMOR_GEODATA_DIR (the
	// local-development default) keeps the feature honestly absent;
	// a configured but unreadable directory is a deployment error the
	// boot surfaces.
	placeIndex, geoImported, err := geodata.Prepare(ctx, pool, cfg.GeodataDir)
	if err != nil {
		return fmt.Errorf("prepare the place reference data: %w", err)
	}
	if placeIndex != nil {
		logger.Info("place reference data ready",
			"places", placeIndex.Len(), "imported", geoImported, "geodata_dir", cfg.GeodataDir)
	}

	// The model store: the ML models live under the instance
	// configuration root, each model in its own directory. The registry
	// over it is the instance's SHARED registry -- the job queue's
	// download job registers and activates through it, and the later
	// admin surface consumes the same instance.
	modelsDir := filepath.Join(cfg.ConfigDir, "models")
	if err := os.MkdirAll(modelsDir, 0o755); err != nil {
		return fmt.Errorf("prepare the models dir: %w", err)
	}
	registry := ml.NewRegistry(pool, queries, modelsDir)

	// The offline bundle import (the no-network first deployment's
	// path): a configured bundle path is unpacked, digest-verified
	// and registered here, before the queue starts -- so a boot
	// carrying a bundle lands its models the same way an online
	// download would, and the slots it filled are simply active. A
	// failed import does not fail the boot: the instance comes up
	// with the honest unfilled slots, the same state a network-less
	// boot without a bundle produces.
	if bundle := os.Getenv(envModelsBundle); bundle != "" {
		report, err := ml.ImportBundle(ctx, bundle, modelsDir, registry, queries)
		if err != nil {
			logger.Error("offline model bundle import failed", "error", err, "bundle", bundle)
		} else {
			logger.Info("offline model bundle imported",
				"bundle", bundle, "members", report.Members, "models", report.ModelsDone)
		}
	}

	// The job queue starts only after the schema exists: River applies
	// its own table migrations here (river_job and friends live outside
	// the goose schema by design), then the workers begin consuming.
	// Its lifecycle is owned by the explicit Stop below, not by this
	// context -- a cancelled context would be a hard stop.
	queue, err := jobs.Start(ctx, jobs.Config{
		Pool:           pool,
		Bus:            bus,
		DataDir:        cfg.DataDir,
		Logger:         logger,
		ModelsDir:      modelsDir,
		ModelsHfMirror: os.Getenv(envModelsHfMirror),
		Registry:       registry,
		// The place grid the metadata job's GPS step and the places
		// rerun resolve against (nil without the baked place data).
		Places: placeIndex,
		// The folder live sync's cadence: the deployment's own window
		// (60s unless configured), the e2e harness's shortened one, or
		// the disabled marker.
		FolderSyncInterval: cfg.FolderSyncInterval,
		// The filesystem-watcher accelerator, on unless the deployment
		// turned it off (LUMEMOR_FOLDER_WATCH=0/off).
		FolderWatch: cfg.FolderWatch,
	})
	if err != nil {
		return err
	}
	logger.Info("job queue started", "models_dir", modelsDir, "models_hf_mirror", os.Getenv(envModelsHfMirror))

	// The boot adoption of unreferenced originals: every file in
	// originals/ that no blob row names gets its row rebuilt from the
	// bytes. The premise is the upload path's own -- a placed file
	// becomes unreferenced only when "the link landed, the row insert
	// failed", and the code keeps that file deliberately (a commit
	// error is not proof the rows did not land) -- so a LARGE
	// population of such files means the catalog lost its rows: a
	// recreated volume, a mistaken deletion, a machine move that
	// carried the photos but not the database. The answer is to
	// rebuild, never to delete and never to stop at a threshold.
	//
	// It runs before the HTTP server starts (and after the queue, so
	// the pipeline it dispatches starts at once), so the first client
	// request already sees the restored library instead of an empty
	// wall that is about to repopulate. The run is batched and
	// idempotent: a 30k-file library reports progress per batch, a
	// cancelled boot abandons at most one batch -- the committed rows
	// stay, the next boot continues from them, no duplicates -- and
	// its failure does not fail the boot.
	//
	// dims is media.ImageDimensions, the pipeline's own decoder, so an
	// image this build cannot decode is skipped rather than adopted
	// into a thumbnail job that could never finish. dispatch is the
	// upload handler's job fan-out; the requeue sweep below follows it
	// and is the second chance for any adopted row whose enqueue
	// failed.
	adopted, adoptErr := maintenance.AdoptOrphanOriginals(ctx, pool, cfg.DataDir,
		media.ImageDimensions, adoptDispatch(queue), logger)
	// The run's counts plus the skip breakdown: a total says something
	// was left alone, and the reasons tell an operator whether that is
	// the ordinary noise (.DS_Store) or an account whose rows are gone.
	fields := append([]any{
		"scanned", adopted.Scanned, "adopted", adopted.Adopted,
		"referenced", adopted.Referenced, "skipped", adopted.Skipped.Total(),
		"batches", adopted.Batches,
	}, adopted.Skipped.LogArgs()...)
	if adoptErr != nil {
		logger.Error("the boot originals adoption stopped early -- the next boot resumes",
			append(fields, "error", adoptErr)...)
	} else {
		logger.Info("orphan originals adopted", fields...)
	}

	// The boot requeue sweep: the recovery of the pipeline assets stuck
	// by a previous run (an enqueue insert failure, or a crash in the
	// commit-to-enqueue window). It runs after the queue started -- the
	// re-enqueued jobs are picked up immediately -- and before the HTTP
	// server begins listening, so the first client request already sees
	// the recovered state; the cost on a healthy database is one SELECT
	// plus the re-inserts of the rare genuinely stuck row. Its failure
	// does not fail the boot: the sweep is a recovery mechanism, the
	// server is fully usable without it, and the hourly periodic sweep
	// retries.
	sweepCounts, err := jobs.RunRequeueSweep(ctx, pool, queue)
	if err != nil {
		// The counts ride along even on the aborted run (partial on a
		// mid-sweep enqueue failure; zero when the listing itself
		// failed), mirroring the worker's failure line.
		logger.Error("requeue sweep failed", "error", err,
			"stuck", sweepCounts.Stuck, "enqueued", sweepCounts.Enqueued)
	} else {
		// The run's single log line; per-asset logs are deliberately
		// absent.
		logger.Info("requeue sweep complete",
			"stuck", sweepCounts.Stuck, "enqueued", sweepCounts.Enqueued)
	}

	// The boot trash expiry, the same pattern as the sweep: rows whose
	// retention closed while the process was down leave with the boot
	// instead of waiting for the first hourly periodic run. It is
	// bounded (the run caps its own batch) and idempotent, its failure
	// does not fail the boot, and the hourly periodic job retries.
	expiryCounts, err := trash.RunExpiry(ctx, pool, cfg.DataDir, bus)
	if err != nil {
		logger.Error("trash expiry failed", "error", err,
			"expired", expiryCounts.Expired, "files", expiryCounts.FilesRemoved)
	} else {
		logger.Info("trash expiry complete",
			"expired", expiryCounts.Expired, "files", expiryCounts.FilesRemoved)
	}

	// The release check: the instance's one scheduled outbound probe.
	// It starts with the server and follows the same signal context,
	// so a shutdown cancels a probe in flight; the answer it already
	// persisted survives. A deployment that must stay off the network
	// turns it off through the environment, independently of the
	// admin settings switch.
	releaseChecker := updatecheck.New(updatecheck.Options{
		Queries:  queries,
		Logger:   logger,
		Version:  buildinfo.Version,
		Disabled: cfg.UpdateCheckDisabled,
	})
	go releaseChecker.Run(ctx)
	logger.Info("release check started", "disabled", cfg.UpdateCheckDisabled, "version", buildinfo.Version)

	// The LAN announcement (E46): the mobile app's pairing main path.
	// Its one truth is the instance settings row, read here at boot
	// and by the admin save afterwards -- no environment variable
	// opens or closes it. The dial target derives from the
	// deployment's public URL when declared, the listen address
	// otherwise; a derivation failure leaves the announcement silent
	// (the stated reason, not a failed boot), because the manual
	// address and the QR code still pair devices.
	lanTarget, err := lan.TargetOf(cfg.PublicURL, cfg.Listen)
	if err != nil {
		logger.Warn("LAN discovery cannot derive the address to announce; it stays silent", "error", err)
	}
	announcer := lan.New(lan.Options{
		Version:    buildinfo.Version,
		Port:       lanTarget.Port,
		HTTPS:      lanTarget.HTTPS,
		Listen:     cfg.Listen,
		Interfaces: lan.Interfaces(),
		Logger:     logger,
	})
	lanEnabled, err := db.LanDiscoveryOf(ctx, queries)
	if err != nil {
		logger.Error("read the LAN discovery setting; answering the default", "error", err)
	}
	announcer.SetEnabled(lanEnabled)
	// Run owns the announcement for the process lifetime: the signal
	// context's cancellation withdraws it, and the deferred Close
	// makes the exit path idempotent.
	go announcer.Run(ctx)
	defer announcer.Close()

	srv := newHTTPServer(cfg.Listen, api.NewRouter(&api.Deps{
		Pool:    pool,
		Logger:  logger,
		Version: buildinfo.Version,
		Events:  bus,
		// The upload endpoint stages and finalizes files under the
		// data root and honors the configured per-file size limit.
		DataDir:          cfg.DataDir,
		UploadLimitBytes: cfg.UploadLimitBytes,
		// The upload handler enqueues the metadata job of every
		// committed asset through the queue.
		Jobs: queue,
		// The download endpoint enqueues the default model group's
		// download through the same queue.
		ModelDownloads: queue,
		// The model management endpoints share the registry and
		// its models dir with the job queue, and the rerun
		// endpoint enqueues through the same queue.
		Models:    registry,
		ModelsDir: modelsDir,
		MlReruns:  queue,
		// The source pipeline's host check reads the same
		// allowed-hosts list the downloader's transport gate
		// reads: one settings document owns both.
		ProbeHosts: func() []string {
			settings, err := db.ModelSettingsOf(context.Background(), queries)
			if err != nil {
				logger.Warn("read the model download sources; answering the defaults", "error", err)
			}
			return settings.AllowedHosts
		},
		// The places re-resolution endpoint enqueues through the
		// same queue.
		PlacesReruns: queue,
		// The manual location edit resolves its place against the
		// same in-memory grid the metadata job's GPS step uses.
		Places: placeIndex,
		// The derivative rebuild endpoint enqueues through the
		// same queue.
		DerivativesRebuilds: queue,
		// The album rescan endpoint enqueues through the same
		// queue.
		AlbumRescans: queue,
		// The instance-wide rescan sweep's endpoint enqueues
		// through the same queue.
		AlbumRescanAlls: queue,
		// The originals verification endpoint enqueues through the
		// same queue.
		OriginalsVerifications: queue,
		// The release check face reads and runs the checker the
		// schedule above drives.
		UpdateChecks: releaseChecker,
		// The LAN discovery save applies its switch to the running
		// announcement, so a change needs no restart.
		LanAnnounce: announcer,
		// The deployment's transport facts: the public origin and
		// the trusted-proxy prefixes decide the Secure cookie,
		// HSTS, the CSRF host set and the client address. Both
		// empty is the direct/LAN deployment, unchanged.
		PublicURL:      cfg.PublicURL,
		TrustedProxies: cfg.TrustedProxies,
		Initialized: func(ctx context.Context) bool {
			admins, err := queries.CountAdmins(ctx)
			if err != nil {
				logger.Error("count admins for root routing", "error", err)
				return false
			}
			return admins > 0
		},
	}))

	serveErr := make(chan error, 1)
	go func() {
		logger.Info("server listening", "addr", cfg.Listen)
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			serveErr <- err
		}
	}()

	select {
	case err := <-serveErr:
		return err
	case <-ctx.Done():
	}

	shutdownCtx, cancel := context.WithTimeout(context.Background(), shutdownTimeout)
	defer cancel()
	if err := srv.Shutdown(shutdownCtx); err != nil {
		return err
	}
	logger.Info("server stopped")

	// Drain the job queue after the HTTP surface went quiet: no new
	// enqueues can arrive, in-flight jobs finish, and the bounded wait
	// keeps a wedged job from stalling the shutdown forever (the queue
	// cancels stragglers itself after its soft stop timeout).
	queueCtx, queueCancel := context.WithTimeout(context.Background(), queueStopTimeout)
	defer queueCancel()
	if err := queue.Stop(queueCtx); err != nil {
		logger.Error("drain job queue", "error", err)
	}
	logger.Info("job queue stopped")
	return nil
}
