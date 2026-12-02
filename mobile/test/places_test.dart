import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/places/heat_map.dart';
import 'package:lumemor/places/map_tiles.dart';
import 'package:lumemor/places/place_page.dart';
import 'package:lumemor/places/places_page.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:lumemor/shell/photo_wall.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_places_repository.dart';
import 'support/harness.dart';

Future<void> _openPlaces(WidgetTester tester) async {
  await tester.tap(
    find.descendant(of: find.byType(LumemorCapsule), matching: find.text('Me')),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Places'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the me row opens the places surface with the heat and cities', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openPlaces(tester);

    expect(find.byType(LumemorPlacesPage), findsOneWidget);
    expect(find.byType(LumemorHeatMap), findsOneWidget);
    expect(find.text('Qingdao'), findsOneWidget);
    expect(find.text('CN · 2019–2026 · 93 photos'), findsOneWidget);
    expect(find.text('3 cities · 146 photos · 2 countries'), findsOneWidget);
  });

  testWidgets('the top-bar key flips to the city list and back', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openPlaces(tester);

    await tester.tap(find.byIcon(Icons.format_list_bulleted_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(LumemorHeatMap), findsNothing);
    expect(find.text('Qingdao'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.map_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(LumemorHeatMap), findsOneWidget);
  });

  testWidgets('a city row pushes its wall, and a tile opens the viewer', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openPlaces(tester);

    await tester.tap(find.text('Qingdao'));
    await tester.pumpAndSettle();
    expect(find.byType(LumemorPlacePage), findsOneWidget);
    expect(find.text('CN · 2019–2026 · 93 photos'), findsOneWidget);
    expect(find.byType(LumemorWallTile), findsNWidgets(5));

    await tester.tap(find.byType(LumemorWallTile).first);
    await tester.pumpAndSettle();
    expect(find.text('1 / 5'), findsOneWidget);
  });

  testWidgets('the heat map is not tappable', (tester) async {
    await pumpLumemor(tester);
    await _openPlaces(tester);

    await tester.tap(find.byType(LumemorHeatMap), warnIfMissed: false);
    await tester.pumpAndSettle();
    // Still the places page: the map opens no panel and pushes nothing.
    expect(find.byType(LumemorPlacesPage), findsOneWidget);
    expect(find.byType(LumemorPlacePage), findsNothing);
  });

  testWidgets('a silent tile seam says nothing about tiles', (tester) async {
    await pumpLumemor(tester);
    await _openPlaces(tester);

    expect(
      find.text(
        'Tiles unavailable — check the network or the configuration; '
        'the heat map is still here.',
      ),
      findsNothing,
    );
  });

  testWidgets('a missing base layer shows the degradation line and the heat', (
    tester,
  ) async {
    await pumpLumemor(tester, mapTiles: MapTilesState.unavailable);
    await _openPlaces(tester);

    expect(
      find.text(
        'Tiles unavailable — check the network or the configuration; '
        'the heat map is still here.',
      ),
      findsOneWidget,
    );
    // The heat is the caller's own data: it stays, untouched.
    expect(find.byType(LumemorHeatMap), findsOneWidget);
    expect(find.text('Qingdao'), findsOneWidget);

    // The list reading needs no tiles, so it carries no tile sentence.
    await tester.tap(find.byIcon(Icons.format_list_bulleted_rounded));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tiles unavailable'), findsNothing);
  });

  testWidgets('an empty listing uses the places empty sentence', (
    tester,
  ) async {
    await pumpLumemor(tester, places: FakePlacesRepository());
    await _openPlaces(tester);

    expect(find.text('No places yet'), findsOneWidget);
    expect(
      find.text('Photos land here by city once their location resolves.'),
      findsOneWidget,
    );
  });
}
