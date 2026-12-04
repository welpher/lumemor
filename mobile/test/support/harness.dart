import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lumemor/app.dart';
import 'package:lumemor/core/session.dart';
import 'package:lumemor/core/session_controller.dart';
import 'package:lumemor/core/session_store.dart';
import 'package:lumemor/core/theme_preference.dart';
import 'package:lumemor/core/trust.dart';
import 'package:lumemor/pairing/discovery.dart';
import 'package:lumemor/pairing/pair_invite.dart';
import 'package:lumemor/pairing/pairing_repository.dart';
import 'package:lumemor/pairing/qr_scanner_view.dart';
import 'package:lumemor/places/map_tiles.dart';
import 'package:lumemor/repository/albums_repository.dart';
import 'package:lumemor/repository/browse_repository.dart';
import 'package:lumemor/repository/me_repository.dart';
import 'package:lumemor/repository/people_repository.dart';
import 'package:lumemor/repository/places_repository.dart';
import 'package:lumemor/repository/search_repository.dart';
import 'package:lumemor/repository/timeline_models.dart';
import 'package:lumemor/repository/timeline_repository.dart';
import 'package:lumemor/repository/viewer_repository.dart';
import 'package:lumemor/search/recent_searches.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:lumemor/shell/tab_strip.dart';
import 'package:lumemor/viewer/live_video.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_albums_repository.dart';
import 'fake_browse_repository.dart';
import 'fake_discovery.dart';
import 'fake_live_video.dart';
import 'fake_me_repository.dart';
import 'fake_pairing_repository.dart';
import 'fake_people_repository.dart';
import 'fake_places_repository.dart';
import 'fake_search_repository.dart';
import 'fake_timeline_repository.dart';
import 'fake_viewer_repository.dart';

/// The golden surface: the reference phone, 1.0 device pixel ratio.
const Size referenceSize = Size(390, 844);

/// The two tablet frames the sample draws (§7.17): 834×1194 portrait and
/// 1194×834 landscape.
const Size compactTabletSize = Size(834, 1194);
const Size wideTabletSize = Size(1194, 834);

/// Taps a tab in whichever navigation the container gave the shell: the
/// phone's floating capsule or the tablet's top strip. The four labels are
/// the same in both, which is the point.
Future<void> openTab(WidgetTester tester, String label) async {
  final inCapsule = find.descendant(
    of: find.byType(LumemorCapsule),
    matching: find.text(label),
  );
  final inStrip = find.descendant(
    of: find.byType(LumemorTabStrip),
    matching: find.text(label),
  );
  final target = inCapsule.evaluate().isNotEmpty ? inCapsule : inStrip;
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// The session every widget test runs under unless it says otherwise: a
/// paired phone, so the shell is the root (the first-run flow is reached by
/// passing [Session.none] or a tokenless session).
const Session testSession = Session(
  baseUrl: 'http://192.168.1.20:8244',
  token: 'test-token',
);

bool _fontsLoaded = false;
bool _dateFormatsReady = false;

Future<void> prepareTestEnvironment() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The naming dialog's field is focused on entry; a blinking caret would
  // schedule frames forever and make pumpAndSettle time out (and paint two
  // different goldens). The deterministic caret is static.
  EditableText.debugDeterministicCursor = true;
  if (!_dateFormatsReady) {
    await initializeDateFormatting();
    _dateFormatsReady = true;
  }
  if (_fontsLoaded) return;
  final nunito = FontLoader('Nunito');
  for (final weight in [400, 600, 700, 800]) {
    nunito.addFont(rootBundle.load('assets/fonts/Nunito-$weight.ttf'));
  }
  await nunito.load();
  final roboto = FontLoader('Roboto');
  for (final weight in [400, 500]) {
    roboto.addFont(rootBundle.load('assets/fonts/Roboto-$weight.ttf'));
  }
  await roboto.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('assets/fonts/MaterialIcons-Regular.otf'));
  await icons.load();
  _fontsLoaded = true;
}

/// Pumps the real app over the fake repository at 390×844, or at [size] for
/// the tablet frames (§7.17's 834 / 1194 walk).
Future<TimelineRepository> pumpLumemor(
  WidgetTester tester, {
  Size size = referenceSize,
  TimelineData? data,
  TimelineRepository? repository,
  PeopleRepository? people,
  AlbumsRepository? albums,
  BrowseRepository? browse,
  MeRepository? me,
  SearchRepository? search,
  PlacesRepository? places,
  ViewerRepository? viewer,
  LiveVideoBuilder? liveVideo,
  List<String> recents = const [],
  MapTilesState mapTiles = MapTilesState.silent,
  String theme = 'light',
  String locale = 'en',
  // First-run pairing (§7.12): the default is a paired phone, so every
  // pre-existing surface keeps the shell as its root.
  Session? session,
  PairingRepository? pairing,
  InstanceDiscovery? discovery,
  QrScannerViewBuilder? qrScanner,
  MemorySessionStore? sessionStore,
  TrustStore? trustStore,

  /// The pair sheet's countdown reads this instead of the wall clock, so a
  /// test can expire a code on a known tick.
  DateTime Function()? clock,

  /// Whether the launch state (brand §5.1) should still be on screen when
  /// this helper returns. The default runs it out -- the 900ms beat, the
  /// 250ms fade and the removal -- so every pre-existing test keeps seeing
  /// the settled app. `test/launch_test.dart` passes false and pumps the
  /// sequence itself.
  bool skipLaunch = true,
}) async {
  await prepareTestEnvironment();
  // Loading a font makes the engine announce a system-fonts change; let the
  // message land and the relayout frame run before the widget tree exists.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 10)),
  );
  await tester.pumpAndSettle();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final resolved =
      repository ?? FakeTimelineRepository(data ?? sampleTimeline());
  final peopleRepository = people ?? samplePeopleRepository();
  final albumsRepository = albums ?? sampleAlbumsRepository();
  final meRepository = me ?? FakeMeRepository();
  final paired = session ?? testSession;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        timelineRepositoryProvider.overrideWithValue(resolved),
        peopleRepositoryProvider.overrideWithValue(peopleRepository),
        albumsRepositoryProvider.overrideWithValue(albumsRepository),
        browseRepositoryProvider.overrideWithValue(
          browse ?? FakeBrowseRepository(),
        ),
        meRepositoryProvider.overrideWithValue(meRepository),
        searchRepositoryProvider.overrideWithValue(
          search ?? sampleSearchRepository(),
        ),
        placesRepositoryProvider.overrideWithValue(
          places ?? samplePlacesRepository(),
        ),
        viewerRepositoryProvider.overrideWithValue(
          viewer ?? FakeViewerRepository(),
        ),
        liveVideoBuilderProvider.overrideWithValue(
          liveVideo ?? fakeLiveVideoBuilder,
        ),
        recentSearchesProvider.overrideWith(() => RecentSearches(recents)),
        mapTilesProvider.overrideWithValue(mapTiles),
        themeStoreProvider.overrideWithValue(MemoryThemeStore(theme)),
        // The session layer: memory stores, a fixed device id, and the
        // scripted pairing seams.
        sessionStoreProvider.overrideWithValue(
          sessionStore ?? MemorySessionStore(),
        ),
        deviceIdProvider.overrideWithValue('test-device'),
        trustStoreProvider.overrideWithValue(trustStore ?? MemoryTrustStore()),
        initialSessionProvider.overrideWithValue(paired),
        sessionRevokerProvider.overrideWithValue((session) async {}),
        pairingRepositoryProvider.overrideWithValue(
          pairing ?? FakePairingRepository(),
        ),
        discoveryProvider.overrideWithValue(
          discovery ?? FakeDiscovery(never: true),
        ),
        qrScannerViewProvider.overrideWithValue(qrScanner ?? fakeQrScannerView),
        if (clock != null) pairingClockProvider.overrideWithValue(clock),
      ],
      child: LumemorApp(locale: locale),
    ),
  );
  // The launch state is part of every boot, so the harness runs it out
  // unless a test means to watch it: the 900ms beat, the 250ms fade, then
  // the removal. `pumpAndSettle` alone would leave the overlay mounted
  // forever -- its clock is timers, not frames -- so the settle below is
  // what removes it. A test that watches the sequence gets one frame only,
  // because settling would run the whole thing past it.
  if (skipLaunch) {
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return resolved;
}
