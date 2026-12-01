# mobile

The Flutter app (iOS + Android, org `app.lumemor`) for one lumemor family
instance. This tree currently holds the **shell-and-timeline slice**: the app
skeleton, the shell (tabs, collapsed top bar, sheet, states) and the
timeline with long-press selection. Albums, people, me, backup, viewer,
search, places, pairing and memory playback are later slices.

## Running it

Flutter 3.50.1 stable (Dart 3.14) is the pinned toolchain. `pub get` needs
the environment proxy (see the design repo's environment notes).

```sh
flutter pub get
flutter analyze
flutter test                      # includes the 390×844 goldens
flutter test --exclude-tags golden  # the CI tier (host rendering is local)
```

### A dev session

Pairing is a later slice. Until then the only way to reach an instance is
the build-time define pair:

```sh
flutter run \
  --dart-define=LUMEMOR_BASE_URL=http://192.168.1.20:8244 \
  --dart-define=LUMEMOR_TOKEN=the-bearer-token
```

Every request goes to `<baseUrl>/api/v1` with that bearer token; thumbnails
are fetched from the same origin with the same header. There is no
telemetry, no analytics dependency and no other outbound host. Without the
defines the app shows the timeline's empty state — the real "not paired
yet" screen belongs to the pairing slice.

Widget and golden tests never touch the network: they override the
repository with `test/support/fake_timeline_repository.dart`.

## Decisions made by this slice

- **Tokens**: `lib/core/tokens.dart` is the only file that declares a
  colour (a test enforces it). It mirrors `web/src/lib/theme/theme.css`'s
  palette, semantic roles (light and dark, the same sRGB mixes), radii,
  motion and shadows, plus the shell's fixed metrics (the 14px capsule
  inset, the 2px tile seam, the scrubber's 3×26 handle). Material's
  palette is never used.
- **Fonts**: the app bundles Nunito (display) and Roboto (body), because
  the test runner would otherwise paint Ahem boxes and every host would
  pick a different face. The web's `system-ui` body stack becomes the
  bundled neutral face on mobile; the @fontsource OFL text ships beside the
  files. MaterialIcons is bundled for the same golden reason.
- **Copy**: the shared files now carry the mobile key table (32 keys,
  landed 2026-12-01: the `mobile_*` family, `nav_me`, `action_more`,
  `mobile_favorite_done`, `mobile_trash_done`). `tool/gen_i18n.dart`
  compiles `i18n/en.json` and `i18n/zh-Hans.json` into
  `lib/core/i18n_catalog.g.dart` (committed; a test fails on drift), and
  `lib/core/i18n.dart` is the tiny lookup layer with the ICU plural subset
  the files use. Every rendered string comes from a real key; this slice
  uses 12 of the 32, the rest are for later slices (listed below).
- **Appearance**: the three-way preference is stored under the web's own
  key, `lumemor:theme`, with the web's values `system | light | dark`.
- **Theme surface**: the top bar and both bottom capsules share one recipe
  (card at 94% over a 20px blur, no border); the top bar is full-width and
  not floating, its buttons are bare 44px boxes; the capsule is 14px off
  the layout with the home strip below it.
- **Icons**: Material's icon set is the app's icon language: 24px tab
  icons, 22px top-bar icons, and a custom dashed ring for the Live Photo
  badge.
- **HTTP client**: the committed Dart client at `openapi/generated/mobile`
  declares built_value `part` files that are not committed, so the package
  does not analyze (`1516` issues; the first is `uri_has_not_been_generated`)
  until someone runs `build_runner` over it, and the next `make api-gen`
  deletes those outputs. This slice therefore uses a ~100-line typed client
  over the same three contract operations (`GET /assets/timeline`,
  `GET /albums`, `POST /assets/batch`) in `lib/repository/api_client.dart`. When
  the generated client becomes buildable, that is the only file to replace.
- **Backup tier**: the top-bar entry and its four-state dot are real; the
  backup engine is a later slice, so a configured session reports `done`
  and the state is read from the repository snapshot (the fake supplies
  running/waiting/failed for tests and goldens).

## What the shell and the timeline cover

Shell: the four tabs with 24px icons and 10.5px labels; the floating
capsule (14px inset, 999 radius, 94% + 20px blur, accent pill, labels
kept, home strip); the glass top bar with bare icons (search left of the
backup entry at the far right, 44px hit boxes, full width); the large-title
collapse at 12px (30·800 → centered 16·700); the pushed-page shape (back,
centered title, at most two actions); the bottom sheet (handle, scrim,
240ms, Escape/scrim close, max 86%); safe areas; the three-way theme with
the shared key; the empty/loading/error component; 44px targets and focus
rings on tiles.

Timeline: search + backup status in the top-bar right; the 246×148
snapping memories strip; sticky month headers with counts and day
subsections; 3-column square tiles with 2px seams and the Live Photo
badge; the right-edge scrubber (2px track, 3×26 handle, press-to-jump,
drag with a readout bubble and one haptic per month, real month offsets,
no persistent labels, no tail pad); long-press at exactly 420ms with one
light haptic; the top bar swap (Cancel / N selected / Select all) and the
action capsule (Favorite / Archive / Trash / More); the selected tile
(0.9, 12 radius, 3px accent ring, filled check) and the hollow unselected
circle; auto-exit on an empty selection; the archive, favorite and trash
echoes. The fourth action opens a sheet that says the remaining actions
arrive later: the slice defines no further action, and a truthful sheet is
better than a dead control.

Known limit: the wall loads the first 200 items (the contract's maximum
page); incremental paging on scroll is not wired in this slice.

Deferred by the slice boundary: the other three tabs are placeholder pages with the shell's state face;
search and backup are pushed placeholders; a tile tap is a no-op (the
viewer is a later slice); a memory card opens an "arrives later" sheet
(playback is a later slice); the settings control for the appearance
preference is a later slice (the controller and its tests are here).

## The mobile key table

The 32 keys the mobile surfaces own are in both locales (907 keys each;
`python3 scripts/check_i18n.py` reports 907). This slice renders twelve:

| Surface | Key |
|---|---|
| 4th tab and its page title | `nav_me` |
| Select all / cancel / count | `mobile_select_all` / `mobile_select_cancel` / `mobile_select_count` |
| Backup entry name + four states | `mobile_backup_entry` + `mobile_backup_done` / `_running` / `_waiting_wifi` / `_failed` |
| Favorite echo | `mobile_favorite_done` (`{count}` plural) |
| Trash echo | `mobile_trash_done` (`{count}` plural) |
| Fourth action | `action_more` (the sheet body reuses `nav_coming_later`) |

The other twenty are for later slices: `mobile_backup_paused`,
`mobile_unnamed_entry`, `mobile_unnamed_title`, `mobile_unnamed_group`,
`mobile_pair_scanning`, `mobile_pair_scanning_hint`, `mobile_pair_found`,
`mobile_pair_found_hint`, `mobile_pair_connect`, `mobile_pair_rescan`,
`mobile_pair_qr`, `mobile_pair_manual`, `mobile_backup_scope`,
`mobile_backup_cleanup`, `mobile_backup_conflict`, `mobile_trash_days`,
`mobile_admin_web_only`, `mobile_places_list`, `mobile_albums_empty_body`,
`mobile_places_map`.

## Goldens

The visual evidence lives at 390×844 (`test/goldens/`):

- `timeline_light.png`, `timeline_dark.png`
- `shell_light.png`, `shell_dark.png` (the Albums tab)
- `timeline_selection_light.png`

Regenerate with `flutter test test/golden_test.dart --update-goldens`.
Goldens are tagged `golden`; CI runs the other tests (golden rendering is
host-specific).