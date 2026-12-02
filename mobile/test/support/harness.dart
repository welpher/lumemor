import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lumemor/app.dart';
import 'package:lumemor/core/theme_preference.dart';
import 'package:lumemor/places/map_tiles.dart';
import 'package:lumemor/repository/albums_repository.dart';
import 'package:lumemor/repository/me_repository.dart';
import 'package:lumemor/repository/people_repository.dart';
import 'package:lumemor/repository/places_repository.dart';
import 'package:lumemor/repository/search_repository.dart';
import 'package:lumemor/repository/timeline_models.dart';
import 'package:lumemor/repository/timeline_repository.dart';
import 'package:lumemor/repository/viewer_repository.dart';
import 'package:lumemor/search/recent_searches.dart';
import 'package:lumemor/viewer/live_video.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_albums_repository.dart';
import 'fake_live_video.dart';
import 'fake_me_repository.dart';
import 'fake_people_repository.dart';
import 'fake_places_repository.dart';
import 'fake_search_repository.dart';
import 'fake_timeline_repository.dart';
import 'fake_viewer_repository.dart';

/// The golden surface: the reference phone, 1.0 device pixel ratio.
const Size referenceSize = Size(390, 844);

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

/// Pumps the real app over the fake repository at 390×844.
Future<TimelineRepository> pumpLumemor(
  WidgetTester tester, {
  TimelineData? data,
  TimelineRepository? repository,
  PeopleRepository? people,
  AlbumsRepository? albums,
  MeRepository? me,
  SearchRepository? search,
  PlacesRepository? places,
  ViewerRepository? viewer,
  LiveVideoBuilder? liveVideo,
  List<String> recents = const [],
  MapTilesState mapTiles = MapTilesState.silent,
  String theme = 'light',
  String locale = 'en',
}) async {
  await prepareTestEnvironment();
  // Loading a font makes the engine announce a system-fonts change; let the
  // message land and the relayout frame run before the widget tree exists.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 10)),
  );
  await tester.pumpAndSettle();
  tester.view.physicalSize = referenceSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final resolved =
      repository ?? FakeTimelineRepository(data ?? sampleTimeline());
  final peopleRepository = people ?? samplePeopleRepository();
  final albumsRepository = albums ?? sampleAlbumsRepository();
  final meRepository = me ?? FakeMeRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        timelineRepositoryProvider.overrideWithValue(resolved),
        peopleRepositoryProvider.overrideWithValue(peopleRepository),
        albumsRepositoryProvider.overrideWithValue(albumsRepository),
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
      ],
      child: LumemorApp(locale: locale),
    ),
  );
  await tester.pumpAndSettle();
  return resolved;
}
