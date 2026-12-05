# CODEMAP

One page so you can add a feature without spelunking.

## server/ (Go)

- `internal/api/` — the HTTP layer: route handlers (one file per resource,
  e.g. `albumaudience.go`, `batch.go`), the write/validation helpers, the
  generated contract types (`gen/` — never hand-edit).
- `internal/jobs/` — the River workers: the ingest pipeline fan-out
  (metadata/thumbnail/transcode), the scan job (`album_rescan.go`), the
  originals verifier (`verify_originals.go` — the managed tree's
  periodic content check, the one thing that converges a row whose file
  was rewritten but whose commit failed), the trash expiry, the models
  download. Job progress writes `job_runs`.
- `internal/db/` — sqlc: queries (`gen/`), migrations
  (`00001_extensions.sql` …), the settings accessors.
- `internal/media/` — the media toolchain wrappers (probe, transcode,
  thumbnails).
- `internal/storage/` — the blob tree (`originals/<userId>/…`, the storage
  template engine, the `data/upload/` staging that every received file
  lands in before its committed row moves it into the tree, and the boot
  recovery that finishes a move a crash interrupted; `data/trash/`
  lifecycle).
- `internal/maintenance/` — the boot-time repairs no request owns: the
  originals adoption that gives back the catalog rows a file in
  `originals/` names but no row does (the answer to a genuinely lost
  database; the upload path no longer strands files there).
- `internal/geodata/` — the baked GeoNames loader and the in-memory
  resolution grid.
- `internal/ml/` — the onnxruntime inference layer (model registry, slots).
- `internal/updatecheck/` — the instance's outbound HTTP client (proxy
  environment, internal targets refused, redirects never followed) and
  the release check: the scheduled tag probe, its cache, and the
  verdict the admin face reads.

## web/ (SvelteKit + Svelte 5)

- `src/lib/timeline/` — **the wall family**: `Wall.svelte` (the unified
  wall: rendering + month axis + selection flow), `FlatWall.svelte` (the
  query-mode rank wall), `CuratedWall.svelte` (favorites/archived wrapper),
  `PhotoTile.svelte`, `MonthScrubber.svelte`, `BatchBar.svelte`.
- `src/lib/albums/` — the album surfaces: create/edit dialogs,
  `PathCompletion.svelte`, `AudienceField.svelte`.
- `src/lib/components/` — the primitives (`Button`, `Modal`, `Drawer`,
  `IconButton`, the `anchored` portal action).
- `src/lib/identity.ts` — the identity presentation rule shared by the
  walls, the attribution lines and the audience pickers: the display
  name first, the email as the fallback and the duplicate-name
  disambiguator.
- `src/lib/viewer/` — `Viewer.svelte` (the route-level viewer),
  `InfoDrawer.svelte` (the read-only info panel, the capture-location
  card included).
- `src/lib/map/` — the map surfaces: `MapView.svelte` (one lazily
  loaded MapLibre instance; the browser fetches the tiles, the pins are
  an HTML overlay clustered by one tested rule) and `tiles.ts` (the
  style-or-TileJSON resolution, the clustering, the pins' GeoJSON).
- `src/lib/auth/` — the session store (`session.svelte.ts`), pairing.
- `src/lib/theme/` — `theme.css` (the token single source, the `@theme`
  block), the z-ladder.
- `src/lib/i18n/` — the locale stores; `scripts/check_i18n.py` (repo root)
  enforces parity + the `NON_ERROR_KEYS` allowlist.
- `src/routes/(content)/` — the family shell: `timeline/`, `albums/`,
  `people/`, `places/`, `search/`, `favorites/`, `archived/`, `trash/`,
  `a/[id]/` (the viewer route), `settings/`.
- `src/routes/(tool)/` — the admin shell: `admin/users`, `admin/settings`,
  `admin/models`, `admin/jobs` (the full-bleed rail layout).
- `src/routes/(auth)/` — login; the first-run wizard rides `/`.
- `e2e/` — the Playwright stories (one stack lifetime per spec).

## mobile/ (Flutter)

- `lib/core/` — the cross-cutting layer: `tokens.dart` (the only place a
  colour, radius, motion or shell metric is declared; it mirrors
  `web/src/lib/theme/theme.css`), `theme.dart`, `theme_preference.dart`
  (the three-way `lumemor:theme` choice), `i18n.dart` (the lookup and
  plural layer over the generated catalog), `session.dart` (the
  `LUMEMOR_BASE_URL` / `LUMEMOR_TOKEN` dev session).
- `tool/gen_i18n.dart` — the JSON-to-Dart catalog generator; run
  `dart run tool/gen_i18n.dart` from `mobile/` after the shared i18n
  files change (`test/i18n_test.dart` fails on drift).
- `lib/shell/` — the shell: the four-tab capsule, the glass top bar and
  its compact-title collapse, the selection bar, the pushed-page shape,
  the bottom sheet, the state view and the toast.
- `lib/timeline/` — the timeline: memories strip, month/day wall, photo
  tile (long-press selection), date scrubber, selection state.
- `lib/repository/` — the repository seam (`api_client.dart` is the hand-written
  HTTP surface for this slice because the generated Dart package is not
  buildable until its build_runner output lands).
- `test/goldens/` — the 390×844 light/dark evidence.

## Root

- `openapi/lumemor.yaml` — the contract (hand-edited; the generated
  clients under `openapi/generated/` follow).
- `i18n/` — `en.json` + `zh-Hans.json`.
- `docker/server.Dockerfile` — the image build (the geodata bake, the
  model-manifest fetch machinery, the onnxruntime pin).
- `scripts/e2e-suite.sh` — the end-to-end suite runner: one fresh
  compose stack per Playwright spec, torn down after each.
- `AGENTS.md`, `docs/rules/`, `CONTRIBUTING.md` — the conventions stack.
