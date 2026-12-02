# mobile

The Flutter app (iOS + Android, org `app.lumemor`) for one lumemor family
instance. This tree currently holds the **shell, timeline, people, albums,
me, backup, browse-depth, pairing, memory-playback and adaptive slice**: the
app skeleton, the shell (tabs, collapsed top bar, sheet, states), the timeline
with long-press selection, the people tab with the unnamed groups and the
naming dialog, the read-only album wall and album detail, the me tab with the
backup card, its three groups and the backup detail's five-state hero and
switch group, the full-screen viewer (swipe, held Live Photo, info sheet), the
search surface (filter chips, the empty query's two groups, the wall), the
places surface (heat map + city timeline + city wall, with the base layer's
honest degradation line), the first-run pairing path (mDNS discovery, the QR
code, manual entry, a real session store and the login face), the memory
player (the full-screen reel and its read-only grid), and the **adaptive
layer** (§7.17): the tablet's top tab strip, the constraint-driven column
counts, the ≥1024 two-pane surfaces and the viewer's info rail.

## Running it

Flutter 3.50.1 stable (Dart 3.14) is the pinned toolchain. `pub get` needs
the environment proxy (see the design repo's environment notes).

```sh
flutter pub get
flutter analyze
flutter test                      # includes the 390×844 goldens
flutter test --exclude-tags golden  # the CI tier (host rendering is local)
```

### Pairing, and the dev session

A fresh install opens the first-run screen (§7.12): it browses for
`_lumemor._tcp` for two seconds, and below that offers the QR code and the
manual address. Any path ends on the login face; the credential is kept in
the OS keystore, so the next launch starts on the timeline.

The build-time define pair still works as a development escape hatch. It
**seeds** the session on launch (a paired session wins on the next run) and
is no longer the only way in:

```sh
flutter run \
  --dart-define=LUMEMOR_BASE_URL=http://192.168.1.20:8244 \
  --dart-define=LUMEMOR_TOKEN=the-bearer-token
```

Signing out in define mode is not sticky: the next launch seeds the define
again. Every request goes to `<baseUrl>/api/v1` with the bearer token;
thumbnails are fetched from the same origin with the same header. There is
no telemetry, no analytics dependency and no other outbound host.

Widget and golden tests never touch the network, a camera or a socket: they
override the session store with memory, discovery with a scripted fake, the
pairing repository with a fake and the camera with a button that reports a
code (`test/support/`).

The backup detail has no endpoint yet (the backup engine is a later slice).
Its snapshot rides the same timeline repository seam: a configured session
reports the visible wall as backed up, and `--dart-define=LUMEMOR_BACKUP_STATE`
flips the five-state card for a device walk-through:

```sh
--dart-define=LUMEMOR_BACKUP_STATE=running   # or waiting_wifi / failed / paused / done
```

The places map's base-layer sentence is behind its own switch until a tile
engine exists:

```sh
--dart-define=LUMEMOR_MAP_TILES=unavailable   # renders the degradation line
```

`available` (or leaving it out) is the silent default; the engine, when it
lands, reports through `mapTilesProvider` and the switch goes away.

The counts a real engine will own are the test fixture's today; the README's
"Known limits" records what is deferred.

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
- **Copy**: the shared files now carry the mobile key table (69 keys,
  landed 2026-12-01 and 2026-12-02: the `mobile_*` family, `nav_me`,
  `action_more`, `action_back`, `mobile_favorite_done`, `mobile_trash_done`,
  the people family `mobile_unnamed_*` / `mobile_name_*`, and the browse-depth
  pin's five -- the search filter chips, the two empty-query group titles and
  the tile degradation line). `tool/gen_i18n.dart`
  compiles `i18n/en.json` and `i18n/zh-Hans.json` into
  `lib/core/i18n_catalog.g.dart` (committed; a test fails on drift), and
  `lib/core/i18n.dart` is the tiny lookup layer with the ICU plural subset
  the files use. Every rendered string comes from a real key; the rest of
  the table is for later slices (listed below).
- **Appearance**: the three-way preference is stored under the web's own
  key, `lumemor:theme`, with the web's values `system | light | dark`.
- **Theme surface**: the top bar and both bottom capsules share one recipe
  (card at 94% over a 20px blur, no border); the top bar is full-width and
  not floating, its buttons are bare 44px boxes; the capsule is 14px off
  the layout with the home strip below it.
- **Icons**: Material's icon set is the app's icon language: 24px tab
  icons, 22px top-bar icons, and a custom dashed ring for the Live Photo
  badge.
- **The switch**: `lib/shell/toggle_switch.dart` rebuilds the design's
  `.m-switch` (51×31 track, 27px knob, `success` when on, text at 18% when
  off) on the tokens; Material's `Switch` is not used for the same reason as
  its palette. The whole row toggles, so the label and its reason line and
  the switch cannot disagree about what a tap did.
- **HTTP client**: the app uses the contract's **generated Dart client**
  (`openapi/generated/mobile`, package `lumemor_api`, a path dependency).
  The codegen leg now runs `build_runner`, so the package analyzes and
  compiles, and `api-check` keeps it byte-identical. `lib/repository/api_client.dart`
  is a thin mapping layer over the generated `AssetsApi` / `AlbumsApi` /
  `PeopleApi` / `UsersApi` / `SearchApi` / `PlacesApi` / `TagsApi`: it picks
  the operations the shipped surfaces read and turns the built_value shapes
  into the app's small plain models. Do not add another hand-written HTTP
  client. (`TagsApi` is one read: the search page's empty-state vocabulary.)
- **One new dependency: `video_player`** (Flutter's official plugin, 2.14.0).
  The viewer's motion -- a Live Photo's component row and a standalone
  video's transcoded copy -- is an MP4 stream the contract serves at
  `GET /assets/{id}/play`; decoding it is not something to hand-roll, and a
  progress line over a still frame would misrepresent the screen. The plugin
  sits behind `liveVideoBuilderProvider`, so widget and golden tests use a
  timer-driven fake and never touch platform codecs or the network.
- **Backup tier**: the top-bar entry, the me card and the backup hero share
  one five-state snapshot (`done` / `running` / `waiting_wifi` / `failed` /
  `paused`). The backup engine is a later slice, so the timeline repository
  owns the snapshot for now: a configured session reports the visible wall,
  and the `LUMEMOR_BACKUP_STATE` define flips the state for a walk-through.
  There is no invented backup endpoint.
- **Naming = the caller's label**: the contract models a person as the
  caller's `user_face_labels` row on a global cluster, so a fresh name is a
  `PUT /people/{id}/label` and a matching name is a
  `POST /people/merge` into the person who carries it — never a second
  person with the same name (§7.19). Tapping a chip fills the field with
  that person's name, so both routes share one save path. The typed match
  is trimmed and case-insensitive; the contract allows duplicate names, so
  the first person in the server's order wins. A write's 404 means the
  group lost its last visible face (someone else handled it): the dialog
  closes with the gone toast; every other failure is the inline retry.
- **The naming dialog is a layer, not a route** (§7.19's 2026-12-01
  revision): `showNamingDialog` presents a modal bottom sheet capped at 92%
  on the phone and a 480-wide centred card from 600 up; the people page
  stays mounted and dimmed behind it, and the unnamed list hands its tapped
  group back before closing. There is no `/name` route to deep-link to --
  the design's `people.html?dialog=name` is a review-only hook.
- **The viewer's seam is the stack, not a slider**: the stage keeps the
  current photo and its two neighbours in one stack and translates them by the
  drag's live dx, so the finger carries the photo and the next one peeks in
  from the edge. A release below the 48px threshold springs back; at or above
  it, a 200ms settle finishes the page change. The held motion and the
  horizontal drag share one gesture layer: the hold arms a 420ms timer (the
  same long-press language as the timeline's selection) and a real movement
  cancels it, so "hold to play" never fights "swipe to the next photo".
- **The motion is a real stream**: a Live Photo's component row and a
  standalone video are MP4s at `GET /assets/{id}/play`, so the viewer plays
  them with Flutter's official `video_player` behind a `liveVideoBuilder`
  provider. A simulated progress line over the still would have been a lie
  about what is on screen; the provider seam is what keeps widget tests
  hermetic (no codecs, no network, a timer-driven fake). The 3px line reports
  the stream's own position and disappears when playback stops.
- **The info sheet is icon + value rows, not labelled columns**: the
  sample's 日期/地点/相机/尺寸/实况 labels have no keys in the shared catalog,
  and inventing five keys for a shape the web's own panel (§7.42) does not
  use would have been copy this slice does not own. The facts are all there
  -- date (with the capture zone), place (or the coordinates when nothing
  resolved), camera, dimensions × weight, Live Photo -- each with its icon,
  followed by the people chips. A chip opens that person's page, resolved
  against the caller's named list so the count it prints is the server's.
- **The heat map is drawn, not tiled**: §7.11 asks for the caller's own data
  in one warm ramp, and that is a `CustomPainter` -- an equirectangular fit of
  the city points over a page/blue water wash, two blurred radial layers per
  city (sun → gold → ember; never a rainbow), radius from the city's share of
  the busiest city. No tile engine is in this slice, so the map never pretends
  to be geography: there are no coastlines, no points, no labels, no legend,
  and nothing on it takes a tap. The rows below are the surface.
- **The city wall is the search endpoint's place filter**: the contract has no
  per-place asset listing, and `GET /search?placeIds=` is its own operation
  for exactly this question -- no second path is invented, and the search
  endpoint's archive exclusion applies to the city wall for free.
- **The search filter row drives the contract's `kinds`**: All / Photos /
  Videos are chips on one 44px strip pinned over the wall together with the
  count line (§7.10), so scrolling the photos keeps the context. Video is not
  a new key -- the chip reads the desktop's `asset_video_label`. A chosen
  filter belongs to a query: clearing the field drops it back to All (a filter
  with nothing to filter is a dead state), and the request that returns is the
  browse page the provider already cached, not a re-fetch.
- **The empty query's two groups are real data, not sample copy**: "Recent"
  is the searches this app session has run (newest first, six at most, with a
  longer or shorter form of the same word folded away), and "Search by
  meaning" is the caller's own tag vocabulary from `GET /tags` -- one tap runs
  the word through the same merged search. The sample's example phrases are
  sample content; inventing them here would have been copy the pin does not
  own. A group with no rows is not drawn, and a tag the session already
  searched appears once (under Recent).
- **The map's tile degradation is a seam, not a paint**: §7.11's sentence
  ("tiles unavailable -- check the network or the configuration; the heat map
  is still here") is tied to `mapTilesProvider`, and it renders under the map
  band only -- never on the list face, which needs no tiles at all. The heat
  is untouched and the map still takes no tap: the sentence promises the heat,
  not pins. This slice has no tile engine, so the state is reached with a
  build switch: `flutter run --dart-define=LUMEMOR_MAP_TILES=unavailable`
  renders the line (the places golden is taken in that state); `available` and
  an unset value are the silent default, and the engine, when it lands,
  reports through the same provider instead of the switch.
- **The session store is the keystore, not a preferences file**: the token is
  a bearer credential -- the whole session until the server revokes it
  (security §1) -- so `flutter_secure_storage` keeps it in the iOS/macOS
  Keychain and Android's Keystore-backed storage, together with the
  remembered address/name and the device id the pairing contract asks for.
  The record is one JSON value; a tokenless record is the "remembered
  instance" state that sign-out and an expired credential both land on, so
  neither makes the user retype an address.
- **A password login has to be composed from the contract's own pieces**: the
  contract says mobile devices never log in at `POST /auth/login` (that
  creates a WEB session and hands back a cookie) and pair through
  `POST /auth/pairing/consume` instead; the design pin still routes the first
  run through email and password. `ApiPairingRepository.signIn` therefore
  does login -> `POST /auth/pairing/token` under that cookie ->
  `POST /auth/pairing/consume` -> `DELETE /auth/sessions/{id}` for the
  bootstrap web session. No endpoint is invented; the app ends up holding the
  mobile bearer session the spec describes (permanent until revoked, listed as
  a phone in the device list), and the cost is three round trips plus one of
  the instance's ten-a-day pairing tokens per sign-in. The QR path is the last
  two steps only.
- **`--dart-define` seeds, it no longer gates**: the pair is the initial
  session when the store is empty (see Running it). Everything downstream
  (`sessionProvider`, the repositories, the thumbnail headers) reads the one
  session, so the define path and the paired path cannot drift.
- **401 = the credential is dead**: the app's one Dio carries an interceptor
  that calls the session controller on a 401 on any request that carried an
  `Authorization` header. The login and pairing calls carry none, so a wrong
  password stays an inline error. The controller keeps the address, drops the
  token and the login face says `login_expired_notice`.
- **HTTPS is TOFU-pinned, and a change is refused**: `CertificateTrust` keeps
  a SHA-256 fingerprint per `host:port` in preferences. The first contact
  pins (which is what makes a self-hosted certificate usable at all), a match
  proceeds, and a different fingerprint refuses the handshake on the spot.
  The platform verifier runs first, so a certificate the OS trusts never
  reaches the pin; the same-LAN impostor this rule exists for cannot obtain a
  trusted certificate for a private address. A change lands on the red
  full-screen alert (`mobile_pair_tofu_changed`, security §2) from the login
  path, the manual probe and the QR path -- the connection is refused before
  the face appears, and the alert offers only a way back.
- **Discovery is the platform's, not a hand-rolled socket**: `nsd` (MIT) wraps
  NsdManager / NSTextServiceBrowser-class APIs, which is the only way the
  Android multicast path is reliable. The service type is `_lumemor._tcp`;
  the TXT record's `version` fills the card's version line (the server
  broadcasts no friendly name, so the label falls back to the mDNS instance
  name), and an optional `scheme=https` opts an instance into TLS. The server
  announces the service (E46); the two-second window is the only thing the
  client owns.
- **The camera sits behind a builder seam**: `mobile_scanner` (BSD-3, the
  platform's own barcode engine) is reached through `qrScannerViewProvider`,
  so widget and golden tests use a fake button and the goldens never need a
  camera. When the camera cannot start the widget renders its own honest
  state with a way back -- the QR button never becomes a dead control. The
  costs of the three new plugins, named: `mobile_scanner` adds ML Kit's
  barcode model (~3 MB) to the Android APK and uses Apple's Vision framework
  on iOS; it and `nsd` both add native code and a user-visible permission
  (camera, local network); `flutter_secure_storage` has no size cost worth
  naming but is a native plugin on both platforms. All three are permissively
  licensed (BSD-3, MIT, BSD-3) and none changes the app's "no telemetry, no
  third-party host" rule.
- **The QR payload shape is this app's, and it is provisional**: the contract
  has no pairing-code shape and the web page that would render one does not
  exist yet, so the app accepts one documented form only --
  `lumemor://pair?url=<origin>&token=<token>` (with `address` as an alias) --
  and rejects everything else. A renderer built to a different shape will
  need this parser changed, deliberately.
- **The login face reuses the desktop's words**: `login_title`,
  `login_description`, `login_email`, `login_password`, `login_submit`,
  `login_expired_notice`, `login_retry_in`, plus
  `auth_invalid_credentials` / `auth_rate_limited`. The phone's sign-in says
  what the web's sign-in says; the only mobile-only sign-in sentence is
  `mobile_pair_found_hint`, which the pin already carries.
- **The adaptive layer is one table, not two apps** (§7.17). Everything the
  pin names lives in `lib/shell/adaptive.dart` -- `LumemorLayout` (the three
  classes, off the container's width) and the grid counts -- and the sizes
  live in `LumemorMetrics`. The shell asks a `LayoutBuilder` for its own
  constraints, so a split view or Stage Manager moves the app between the
  classes with the device unchanged:

  | | < 600 | 600-1023 | ≥ 1024 |
  |---|---|---|---|
  | navigation | bottom capsule | top tab strip | top tab strip |
  | wall | 3 columns | 5 columns | 6 or 7 (a 150px floor per tile) |
  | albums / people / places | pushed route | pushed route | two panes |
  | a panel (`showLumemorSheet`) | bottom sheet | 480 centred card | 480 centred card |
  | a reading surface | full width | 640 centred | 640 centred |
  | the viewer's facts | info sheet | info sheet | 360 right rail |

  Every count is derived from the extent the surface was given
  (`lumemorTileColumns`, `lumemorAlbumColumns`), never from a device query:
  the album wall inside a 1194 tablet's right pane is 854 wide and lays out
  five columns, while the timeline around it lays out seven.
- **The two-pane does not fork the detail.** At ≥1024 an albums / people /
  places row sets a selection instead of pushing a route, and the detail
  page renders in the right column (`LumemorTwoPane`). The page is the same
  widget as the pushed route; its `pane: true` only means "the list never
  left, so drop the top bar" (the content already carries the title, and
  nothing is being pushed away). The phone keeps the pushed route with its
  back key and its own top bar, unchanged. The selection lives on the tab
  page, so a tab switch and back both return to the album / person / city
  that was open -- with the list's scroll position intact.
- **The centred card is the sheet's other container, not its replacement.**
  `showLumemorSheet` keeps its signature and picks its container from the
  width: the same title and the same child become a 480-wide card from 600
  up (same 48% scrim, same Escape and scrim close, the primary action where
  the caller puts it -- at the card's bottom right in the sample). No caller
  knows which one it got; `showLumemorPanel`/`LumemorPanelCard` are the
  public seam, and the naming layer reuses the frame with its own header.
- **The check circle has two entrances and one state** (§7.17). The tile's
  long press (420ms) still enters selection; a pointer resting on a tile
  brings the same circle out (`hover`), and tapping it runs the same
  handlers -- start the selection when nothing is selected, toggle while
  selecting. The circle is only hit-testable while it is showing, so the
  phone's faces and goldens are untouched, and the pointer's 44px target is
  invisible: the tile's own `Semantics(selected:)` stays the one state.
- **The 88 circle and the 34ch sentence** are the tablet's state block
  (§7.17): the same `LumemorStateView`, with the circle grown and the body
  capped at 255px (34 characters at the 14px body size), centred in whatever
  container it was given.

**The pin now answers both adaptive ambiguities** (mobile-ia §7.17's
2026-12-02 note): the selection's action capsule keeps its phone place at
every width while the top strip becomes the selection row, and a pane's
column count follows the pane's own width (854 -> compact -> five columns).

Known limits of this slice:

- **The tablet's scroll end keeps the phone's 104px bottom space.** On a
  phone the capsule floats over it; a tablet's tabs sit at the top, so the
  gap is only generous padding, never a white band over content. Making it
  conditional needs the shell to publish "a floating bar is up" (the
  selection capsule still is), which is a follow-up rather than a guess here.
- **The sample's two sizes are not adopted**: the tablet title's 34/800 and
  the memory card's 300x180 are not container rules, and adopting them means
  a new type/size ramp; the tablet keeps the phone's sizes (the pin's table
  is the authority for both).
- **The right pane is blank until a row is chosen.** The pin gives no
  sentence for it and no sixth key exists; "select the first row on entry"
  is recorded as an open question, not decided by this slice.

**Three container-parity rules this slice had to learn** (their absence
showed as device bugs, not as test failures): a card must clear the keyboard
(the centring area gives up the inset, not just the card's height); the
naming card's header stays pinned because the frame does not wrap the child
in a second scroll view; and a pane under the tab strip uses the selection
row rather than the bar, because the strip already consumed the status bar
inset. The wide pane's system back clears the selection instead of leaving
the app -- the same result the phone's back has.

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

People: the named people as 92px circles (name 13.5/600, count 11) on a
grid whose column count comes from the container width (a 118px floor,
never a hard-coded 3); the unnamed region as ONE entry -- "N more people to
name" -- never a cell of its own, hidden at zero; the entry's sheet lists
one row per group (crop, photo count, the years it shows up in) and hands
the tapped group back, closing itself first; the naming dialog as a LAYER
over the same page, never a route (a tall sheet capped at 92% on the
phone, so the people page stays in view and dimmed behind it; a 480-wide
centred card from 600 up), with the group's faces, `{n} photos · most
often in {years}`, an autofocused name field, the existing people as chips
and the rule line; save disabled until a name is typed; a typed name that
someone already carries warns before saving and then merges instead of
creating a duplicate; the saving, failed (inline retry) and group-gone
(close + toast) states; the person detail as the person's circle and photo
wall with no avatar picker and no rename (§7.18).

Albums (§7.5): two-column 4:3 covers in My albums and Shared with me;
the sync card renders the localized "My photos"; a shared card names its
owner and carries the Read-only badge when the caller is a viewer; an own
directory album excluded from the timeline carries Not in timeline. The app
never creates, edits, covers, shares or removes an album -- there is no `+`,
no overflow and no remove-member action. The album detail writes the
permission line under the title and offers only the three photo actions
(Favorite / Archive / Trash) behind the same 420ms long-press selection as
the timeline; the album itself is never the target.

Me (§7.7): the backup card first, in one of the five states; the account row
(name / email / role) opening a read-only account sheet with no password
change; then the three groups the design pins -- **Browse** (places /
favorites / archive / trash, reusing the desktop `nav_*` keys and carrying no
counts; Places now opens the places surface), **Settings** (the three-way
appearance on the shared `lumemor:theme` key, the resolved language, the
signed-in device list with its real revoke, and the pair-a-new-device row),
and **About** (the instance's address and its own build version from
`GET /server/info`); the red sign-out row; and the footer line that says
server management lives in the web app.

Backup (§7.8): the five-state hero (completed / running / waiting for Wi-Fi /
failed / paused) with the count, size, last time, a progress bar derived
from the state and the batch line; the four-switch group (automatic backup /
Wi-Fi only / only while charging / delete originals, each with the one-line
reason the design pins, delete-originals default off and painted in the
danger role); the scope and cleanup rows; the duplicate-in-trash row with its
remaining days; and the background-limits note at the foot. The snapshot comes
from the timeline repository until a backup engine exists -- no endpoint is
invented.

Viewer (§7.9): full screen over the shell (the tab bar is behind the route),
the media contained, the face boxes drawn inside the media's own rect from
`GET /assets/{id}`'s normalized boxes; a floating top bar on a top-down scrim
(back / play / favorite / info) with no filename anywhere; a horizontal drag
that follows the finger and flips at 48px; a long press that plays the motion
and releasing stops it; the 3px progress line at the foot; `2 / 14` and an
Information handle; and the info sheet (date with zone, place or coordinates,
camera, dimensions × weight, Live Photo, people chips). The play key runs one
pass and stops at the end -- no loop. No filmstrip, no editing.

Search (§7.10): a pushed page with no tab bar, focused on entry; one field
that sends its text to the contract's merged substring + semantic path (no
mode switch in the UI); the results are the wall itself, three columns, with
the All / Photos / Videos chips and the count line pinned over it; an empty
query is the two suggestion groups (this session's recent searches, then the
family's tag vocabulary) over the recent photos, with the line that says so;
clear the field and you are back there. The archived exclusion is the
endpoint's own: there is no "include archived" switch to add.

Places (§7.11): the heat map over the city timeline; each city row a 2×2
mosaic of the place's own cover candidates, the name, `CN · 2019–2026 · 93
photos`; the whole row pushes that city's wall; the top-bar key flips to the
list reading (no map engine needed); the map itself takes no tap and opens no
panel; a missing base layer says so under the map and leaves the heat alone.

Pairing (§7.12): the first-run screen with automatic discovery as the main
path -- a two-second browse, the found state with one card per instance
(friendly name, version, address), Connect and Scan again, and an empty state
after the window that keeps the two slower paths on screen; the QR code
(camera, scan = pair, an unrecognized code says so and keeps scanning); the
manual sheet (one address field that accepts `host` or `host:port`, probing
`GET /server/info` before it closes, so a wrong address fails where it was
typed); the login face the three paths share, with the address already filled
in, the inline credential/lockout errors and the expired-credential notice.
Sign-out on the me page now really ends the session (confirm sheet, server
revocation, token dropped, address kept), and a 401 anywhere lands on the
login face with the notice.

Pushed pages now carry `action_back` as their back button's name; the
timeline's backup entry and the person detail keep their more specific
"back to the timeline" / "back to people" labels.

Memory playback (§7.16): the timeline's memory card opens a full-screen reel,
not a sheet. A memory IS an album of type `memory` and the card's id is the
album id, so the reel reads the album detail operation the album surfaces
already wrap -- `memoryProvider` follows its keyset pages to the last one, so
the counter and the one-segment-per-photo bar agree with the memory's total.
Opening plays at once, one photo every four seconds on a 40ms ticker; side
taps step and stop, the middle tap pauses or resumes, the grid stops it and so
does the app leaving the foreground (the web's "manual means stop" -- nothing
resumes silently); the last photo rests with a full segment and the button
becomes Play, which starts over from the first. The grid is the read-only wall
(no selection, no remove-member, no cover, no delete -- all web-side); a tile
opens the viewer. A 404 (unknown id, deleted album, withdrawn share) is one
face with no title and no name (§7.33); an empty memory says so in one
sentence.

Known limits of this slice:

- **The four backup switches hold local state only.** There is no backup
  endpoint in this slice, so a flip lives in the page's `State` and is gone
  when the page is gone -- nothing is written to the phone or the server. The
  values persist once the backup engine owns the settings (the same block that
  wires the real snapshot).
- The unnamed list's contract (`GET /people/unnamed`) carries the face
  count, the crop and the id -- no photo count and no years. The row's
  "N photos · most often in Y" therefore comes from one
  `GET /people/{id}` per group (cached by the provider, capped by the
  region's page walk at ten pages). A pre-joined row shape would remove
  that fan-out; the years are also derived (the span of the faces'
  `takenAt`), because the contract has no "common years" field.
- The person wall is read-only: tiles are the timeline's own, and a tap
  (viewer) and wall selection arrive with later slices, exactly as on the
  timeline today.
- The people tab's empty/loading/error faces come from the two people
  providers; there is no pull-to-refresh (§7.3's rule for the timeline).
- **The browse rows open the honest "arrives later" sheet**, and so do the
  pair-a-new-device and sign-out rows. Favorites, archive and trash have no
  mobile surface yet; pairing is its own slice (§7.12); and the app has no
  session store to sign out of -- its token is a build-time define. None of
  the three pretends to work: each says what is missing.
- **The scope and cleanup rows open the honest "arrives later" sheet**:
  listing the system album library and deleting phone originals needs the
  asset library plugin and an OS delete seam, neither of which this slice
  adds.
- **The browse counts** (places / favorites / archive / trash) are not shown:
  the contract's list responses carry no total, and walking every page to
  fake one would be dishonest. A counts field or endpoint closes this.
- **The About group's instance row shows the address, not a name**: the
  contract has no instance-name field, so the address the app was pointed at
  is the honest identity. The version row is the instance's own build version
  (`GET /server/info`, unauthenticated); a dash stands where either is
  missing rather than a placeholder value.
- The album wall loads the first member page (60); incremental paging is not
  wired in this slice. An album keeps its archived members (the contract's
  container rule), so after Archive the detail keeps the photos on screen
  and the tile's archived state is not painted (the album item shape has no
  `isArchived`).
- **Language is displayed, not switched**: the app resolves its locale at
  launch; a runtime switch is a later slice (the language sheet reports the
  resolved catalog and the installed-languages note).

Known limits of the browse-depth slice:

- **The recent-search group is session state, not a history**: there is no
  contract operation (and no local store in this slice) that keeps a search
  log, so the group empties when the app process ends. A persisted history is
  a later slice's decision, not a silent addition here.
- **The "search by meaning" group suggests the tag vocabulary**: the family's
  own words via `GET /tags`; a family with no tags has no second group. A
  curated list of example semantic phrases would be product copy (keys) the
  pin does not carry, so the vocabulary is the honest stand-in.
- **Search reads the first page (100)**: the contract carries `nextCursor` and
  the page model keeps it, but the wall does not page on scroll yet -- the
  same known limit the timeline and album walls carry.
- **Place rows print the ISO country code, not a country name**: the contract
  leaves the display name to the client's locale table, and the app has none
  (`intl` carries no region names). The web falls back to the code on a host
  without region data; the app does the same, so `CN · 2019–2026` is the
  honest label rather than an invented table.
- **The map is heat only: no base layer, and the degradation line is reached
  by a build switch**: this slice has no tile engine (`flutter-maplibre-gl`
  is the pinned stack, not added yet) and does not read the instance's tile
  source, so nothing in the app claims tiles are working. The sentence and its
  reporting seam exist and are exercised with
  `--dart-define=LUMEMOR_MAP_TILES=unavailable`; the engine replaces the
  switch, not the sentence. Until then the map shows only what it can draw,
  with no coastlines to mislead.
- **The viewer's info sheet uses icon + value rows** instead of the sample's
  labelled rows (see the decision above): the five labels have no keys.
- **A long press on a photo whose detail has not loaded yet** still plays,
  because the tile carries the component id (`livePhotoVideoId`); a
  standalone video's play key depends on the detail only for nothing -- the
  asset's own id is the stream.
- **The dark theme's heat contrast is provisional**: mobile-ia §6 leaves the
  dark density values to dogfood tuning, so the dark golden is the first
  measurement, not the final one.

Known limits of the memory player:

- **The sample's second head line is not rendered.** The sample's player head
  carries the memory's month span ("2023 年 8 月"); `AlbumSummary` and
  `AlbumDetail` carry no date field, and deriving a span from the first and
  last photo's months would print a range the memory itself never declared.
  The title is the honest head until the contract carries a span.
- **A memory over one page costs one request per page.** `memoryProvider`
  follows `nextCursor` to the last page before the reel starts (the album
  read's default page is 60 members, the contract allows up to 200), because
  the counter and the segments must agree with the memory's own total. A
  curated family memory is one page in practice; a 500-photo memory is nine
  reads before the first frame, which is the price of an honest `N / total`.
  The walk is bounded: an empty cursor or a repeated one ends it, so a
  malformed page cannot hang the player.
- **The swipe-down is threshold-only** (the sample's 80px), with no
  finger-following translation: the sample detects the gesture and closes, so
  the app does the same rather than invent a drag-to-dismiss the pin never
  asked for.
- **The empty and cannot-open faces sit on the page ground**, not the night
  stage: they are the shared state mechanism (§7.33's card on the shell's
  page), and the sample draws no such face to copy. The playing faces are
  night, like the viewer.
- **The reel has no tap-to-hide chrome, no zoom, no video playback inside a
  memory**: the pin's "not doing" list (music, sharing, looping, forced
  landscape) plus the read-only rule; a video member shows its poster and the
  viewer is the way to play it.

Known limits of the pairing slice:

- **Discovery depends on the deployment's network model.** The server
  announces `_lumemor._tcp` with TXT `version` (plus `scheme=https` on a TLS
  deployment) — no `name` key exists, the card's label falls back to the
  mDNS instance name. A bridged container (the default compose file) cannot
  carry multicast onto the LAN, so on that deployment the browse ends empty
  and the manual/QR paths are the ones that work; host networking, or a
  bare-metal install, is what makes discovery visible. The switch is the
  instance's own (**LAN discovery**, on by default) and the deployment side
  is written down in the implementation repository's `docs/deploy-docker.md`.
- **The copy gap this surface reported is closed** (the 2026-12-02 pin two,
  §④): the empty state, the one-time HTTP notice, the TOFU red alert, the
  major-version hint, the manual hint, the camera failure, the connecting
  label, the tagline, the found badge and the sign-out body now all come from
  keys. The HTTP notice is shown once per instance -- the session store keeps
  a per-origin "seen" flag beside the device id, not in the session record,
  so it survives a sign-out and a re-pair of the same address. The
  major-version hint compares the instance's leading number with the app's
  own `0.1.0`; neither the notice nor the hint blocks the connection.
- **The manual sheet takes one field, not two**: the sample draws an address
  field and a port field, but "port" is a word the catalog does not carry, and
  a second unlabelled field would be worse for a screen reader than one field
  that accepts `host:port`. The pin's hint shows `192.168.1.10:8244` (the
  instance's default port) under the field.
- **A password sign-in spends a pairing token.** The composition described
  above (login -> mint -> consume) uses one of the instance's ten-a-day
  pairing tokens per sign-in. A mobile password-login operation in the
  contract would remove the dance and the cost; until then, a family that
  signs in more than ten times a day (only a development loop would) sees the
  server's 429 as an inline error.
- **The device label is the platform's name** ("ios" / "android"): Flutter
  reports the OS, not the model, and a device-info plugin was not worth a
  fourth native dependency for a label. The session list shows that string.
- **Nothing here is device-verified yet.** No Xcode or Android SDK is on this
  machine: the camera, the Keychain/Keystore round trip, the mDNS browse, the
  local-network prompt and the TOFU handshake are covered by unit tests, fakes
  and the pure-logic seams only. A human with a phone and the dogfood stack
  must walk: pairing end to end (discovery on a network that advertises, QR
  from a rendered code, manual address), a relaunch (the session survives), a
  sign-out, a 401 (revoke the session elsewhere), and an HTTPS instance whose
  certificate is replaced.

Deferred by the slice boundary: device verification (the 360 / 390 / 430 walk
needs a phone) and the design repo's own sync for this block. A favorite /
archive / trash row and a memory card still open the honest "arrives later"
sheet; the me page's "Pair a new device" row still does, because minting a QR
for *another* phone is a rendering surface no slice has built (the phone can
consume codes, not show one).

## The mobile key table

The mobile surfaces' own family is 81 keys (`mobile_*`),
all in both locales (966 keys each; `python3 scripts/check_i18n.py` reports
966). The memory player added the five
§7.16 pins (§7.13's 2026-12-02 pin three, verbatim: all photos, play, pause,
the empty sentence and the gesture hint) -- nothing else: the pairing
follow-up added the
ten keys §7.13's 2026-12-02 pin two ratified (§④), and the albums,
me and backup surfaces still render the pin's values plus desktop keys
(`albums_own_section` / `albums_shared_section` / `albums_shared_by` /
`albums_excluded_badge` / `shared_readonly_badge` / `albums_photo_count` /
`album_all_photos`, `account_menu`, `settings_*`, `theme_*`, `nav_*`).

**The browse-depth slice added no keys; its follow-up added the pin's five**
(the catalog goes 939 → 944). §7.13's 2026-12-02 pin counts six copy slots,
not six new keys: the video chip is the desktop's `asset_video_label`, and the
five new names are the two filter chips, the two group titles and the tile
degradation line below. The viewer, search and places surfaces read those plus
34 existing keys -- the viewer family (`viewer_info_title` /
`viewer_info_section` / `viewer_info_loading` / `viewer_info_failed` /
`viewer_live_play` / `viewer_live_stop` / `viewer_faces_placeholder` /
`viewer_processing`), the action names (`asset_favorite_label` /
`action_unfavorite` / `memories_play_action` / `memories_pause_action` /
`asset_video_label`), the search family (`search_query_placeholder` /
`search_loading` / `search_match_count` / `search_match_count_so_far` /
`search_browse_count` / `search_browse_hint` / `search_empty_title` /
`search_empty_body`), the places family (`places_loading` /
`places_empty_title` / `places_empty_body` / `places_map_summary` /
`places_bar_count` / `places_card_span` / `places_photo_count` /
`places_year_range` / `mobile_places_list` / `mobile_places_map`) and the city
wall's three (`place_loading` / `place_empty_title` / `place_empty_body`).

| Surface | Key |
|---|---|
| 4th tab and its page title | `nav_me` |
| Select all / cancel / count | `mobile_select_all` / `mobile_select_cancel` / `mobile_select_count` |
| Backup entry name + five states | `mobile_backup_entry` + `mobile_backup_done` / `_running` / `_waiting_wifi` / `_failed` / `_paused` |
| Backup switches and their reasons | `mobile_backup_auto` / `_auto_note` / `_wifi_only` / `_wifi_only_note` / `_charging_only` / `_charging_only_note` / `_delete_originals` / `_delete_originals_note` |
| Backup background note | `mobile_backup_background_note` |
| Backup rows | `mobile_backup_scope` / `mobile_backup_cleanup` / `mobile_backup_conflict` / `mobile_trash_days` |
| Me group labels | `mobile_me_browse` / `mobile_me_settings` / `mobile_me_about` |
| Me rows | `mobile_me_pair_device` / `mobile_me_sign_out` / `mobile_me_instance` / `mobile_me_version` |
| Browse rows (reused desktop keys) | `nav_places` / `nav_favorites` / `nav_archived` / `nav_trash` |
| Settings rows (reused desktop keys) | `settings_appearance_title` / `settings_appearance_locale` / `settings_devices_title` |
| Generic back (pushed pages) | `action_back` |
| Favorite echo | `mobile_favorite_done` (`{count}` plural) |
| Trash echo | `mobile_trash_done` (`{count}` plural) |
| Fourth action | `action_more` (the sheet body reuses `nav_coming_later`) |
| Unnamed entry, sheet title, row counts and years, sheet note | `mobile_unnamed_entry` / `mobile_unnamed_title` / `mobile_unnamed_group` / `mobile_unnamed_hint` / `mobile_unnamed_years` / `mobile_unnamed_note` |
| Naming dialog (title, field, placeholder, rule, merge warning, meta, note, save/saving, two echoes, gone) | `mobile_name_title` / `_field` / `_placeholder` / `_hint` / `_merge` / `_meta` / `_note` / `_save` / `_saving` / `_done` / `_merged` / `_gone` |
| Albums empty body / admin footer | `mobile_albums_empty_body` / `mobile_admin_web_only` |
| Search filter chips (2026-12-02 pin) | `mobile_search_filter_all` / `mobile_search_filter_photos` (video reuses `asset_video_label`) |
| Search empty query's two groups | `mobile_search_recent` / `mobile_search_by_meaning` |
| Map tile degradation line | `mobile_map_tiles_unavailable` |
| Pairing: scanning, found, actions | `mobile_pair_scanning` / `_scanning_hint` / `mobile_pair_found` / `_found_hint` / `mobile_pair_connect` / `mobile_pair_rescan` / `mobile_pair_qr` / `mobile_pair_manual` |
| Pairing: the pin-two moments | `mobile_pair_empty` / `_http_notice` / `_tofu_changed` / `_version_newer` / `_manual_hint` / `_camera_unavailable` / `_connecting` / `_tagline` / `_found_badge` |
| Pairing: the login face | `login_title` / `login_description` / `login_email` / `login_password` / `login_submit` / `login_expired_notice` / `login_retry_in` / `auth_invalid_credentials` / `auth_rate_limited` / `pairing_token_invalid` |
| Pairing: the manual field and the sign-out sheet | `mobile_me_instance` / `common_cancel` / `action_sign_out` / `mobile_sign_out_body` |
| Memory player (2026-12-02 pin three) | `mobile_memory_all` / `mobile_memory_play` / `mobile_memory_pause` / `mobile_memory_empty` / `mobile_memory_hint` |

The pairing slice itself added no keys (its eight `mobile_pair_*` keys landed
2026-12-01); its follow-up added the ten §7.13's 2026-12-02 pin two ratified,
so every pairing moment now reads from the catalog. The one zh-Hans value
stored without the pin's markdown is `mobile_pair_manual_hint`: the address is
prose on screen, so its backticks are not part of the sentence.

**One naming note**: the pin three refers to the reused desktop keys as
`settings_appearance` / `settings_language` / `settings_devices`, but those
exact names do not exist in the catalog -- the desktop's real keys for those
three labels are `settings_appearance_title` ("Appearance"),
`settings_appearance_locale` ("Language") and `settings_devices_title`
("Signed-in devices"). The me rows read those three, i.e. the same values the
web settings page renders, so no copy was invented and no key was added; only
the pin's spelling of the key names is looser than the file.

**Second naming note**: §7.13's reuse list names `viewer_info`, which also does
not exist -- the catalog carries `viewer_info_title` ("Photo information"),
`viewer_info_open` and `viewer_info_section` ("Information"). The viewer reads
the two that exist; no key was added.

**The adaptive slice added no keys.** Its new surfaces read what the catalog
already carries and nothing else: the strip's and the panes' titles are
`nav_*`, the pane rows reuse the phone's own count and attribution keys
(`albums_photo_count` / `albums_shared_by` / `albums_excluded_badge` /
`shared_readonly_badge` / `people_photo_count` / `places_card_span` /
`places_photo_count` / `places_year_range`), the selection row is
`mobile_select_cancel` / `mobile_select_count` / `mobile_select_all`, the
viewer's rail is `viewer_info_title` with the sheet's own bodies
(`viewer_info_loading` / `viewer_info_failed` / `nav_people` /
`viewer_faces_placeholder`), and the tinier shapes reuse the panel and state
keys. The two-pane's right column before a row is chosen is **blank** on
purpose: the pin gives no sentence for it, and inventing one would be copy
the catalog does not carry.

**Third note (the memory player)**: §7.16 names five keys and no more. Its
states read existing ones: the `§7.33` card for a memory that cannot open
(`unreachable_title` / `_body` / `_action` / `_footnote` -- the same four the
web's page uses), `albums_detail_loading` for the read (a memory IS an album),
`common_close` for the X, and `memories_step_previous` / `memories_step_next`
for the two side taps (the web overlay's own accessible names). The empty
state's "back to the timeline" action reuses `unreachable_action`, whose value
is exactly that sentence: the pin gives the empty state one sentence and no
action key, and inventing a sixth key would break the five it pins.

## Goldens

The visual evidence lives at 390×844 (`test/goldens/`):

- `timeline_light.png`, `timeline_dark.png`
- `shell_light.png`, `shell_dark.png` (the Albums tab)
- `timeline_selection_light.png`
- `people_light.png` (the people tab), `person_light.png` (a person's wall)
- `naming_light.png`, `naming_dark.png` (the naming dialog)
- `albums_light.png`, `albums_dark.png` (the album wall)
- `album_detail_light.png`, `album_detail_dark.png` (one album's photos)
- `me_light.png`, `me_dark.png` (the me tab)
- `backup_light.png`, `backup_dark.png` (the backup detail)
- `viewer_light.png`, `viewer_dark.png` (the stage, a Live Photo, a face box)
- `viewer_info_light.png`, `viewer_info_dark.png` (the info sheet)
- `search_light.png`, `search_dark.png` (a query's results, with the kind chips
  and the count line pinned)
- `search_empty_light.png`, `search_empty_dark.png` (the empty query: the
  recent-search and tag-vocabulary groups over the recent photos)
- `places_light.png`, `places_dark.png` (the heat map + city timeline, with the
  forced tile-degradation line -- `MapTilesState.unavailable` in the golden's
  pump, the same state the build switch forces)
- `places_list_light.png`, `places_list_dark.png` (the list reading, no tile
  sentence: it needs no tiles)
- `pairing_scanning_light.png`, `pairing_scanning_dark.png` (the first-run
  screen while the browse runs)
- `pairing_found_light.png`, `pairing_found_dark.png` (one instance card,
  Connect, Scan again)
- `pairing_manual_light.png`, `pairing_manual_dark.png` (the manual sheet)
- `pairing_error_light.png`, `pairing_error_dark.png` (a refused pairing code)
- `pairing_empty_light.png`, `pairing_empty_dark.png` (the two-second window
  closed with nothing, and the pin's empty-state sentence)
- `pairing_camera_light.png`, `pairing_camera_dark.png` (the QR page when the
  camera cannot start)
- `pairing_tofu_light.png`, `pairing_tofu_dark.png` (the full-screen red alert
  for a changed certificate)
- `sign_out_light.png`, `sign_out_dark.png` (the sign-out confirmation sheet
  and its body sentence)
- `login_light.png`, `login_dark.png` (the login face with a remembered
  instance and the one-time HTTP notice)
- `memory_player_light.png`, `memory_player_dark.png` (the reel: segments,
  title, the counter, Pause and the hint -- the frame is anchored one second
  into the second photo, not raced against the clock)
- `memory_grid_light.png`, `memory_grid_dark.png` (All photos: the read-only
  wall inside the player, its own back key and "All photos" line)
- `memory_empty_light.png`, `memory_empty_dark.png` (a memory with no photos,
  one sentence and a way back)
- `memory_gone_light.png`, `memory_gone_dark.png` (the cannot-open face: no
  title, no name, the `§7.33` card with its footnote)

Regenerate with `flutter test test/golden_test.dart --update-goldens`.
Goldens are tagged `golden`; CI runs the other tests (golden rendering is
host-specific).

### The tablet set (§7.17)

Twenty more files, at the sample's two frames and in both themes. They are a
representative set, not a doubling of the phone's: five faces that carry the
container facts the pin changes.

| Face | 834×1194 | 1194×834 | Why it is here |
|---|---|---|---|
| timeline | `tablet_timeline_834_*.png` | `tablet_timeline_1194_*.png` | the top strip, the 5 → 7 columns, the memories strip |
| albums | `tablet_albums_834_*` | `tablet_albums_1194_*` | the cover wall at 834 and the two-pane at 1194, by the same tap |
| people | `tablet_people_834_*` | `tablet_people_1194_*` | the named grid at 834, the names-and-wall two-pane at 1194 |
| me | `tablet_me_834_*` | `tablet_me_1194_*` | the reading surface that must not stretch |
| viewer | `tablet_viewer_834_*` | `tablet_viewer_1194_*` | the media alone at 834, the 360 rail at 1194 |

The phone's 390 goldens are the same files with the same pixels: the
adaptive layer added no key and moved no small-screen face.