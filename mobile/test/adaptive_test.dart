import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/albums/album_detail_page.dart';
import 'package:lumemor/core/tokens.dart';
import 'package:lumemor/people/person_detail_page.dart';
import 'package:lumemor/places/place_page.dart';
import 'package:lumemor/shell/adaptive.dart';
import 'package:lumemor/shell/bottom_sheet.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:lumemor/shell/state_view.dart';
import 'package:lumemor/shell/tab_strip.dart';
import 'package:lumemor/shell/top_bar.dart';
import 'package:lumemor/shell/two_pane.dart';
import 'package:lumemor/timeline/photo_tile.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_albums_repository.dart';
import 'support/harness.dart';

/// The tablet frames (§7.17): 834×1194 portrait and 1194×834 landscape.
const Size _compact = compactTabletSize;
const Size _wide = wideTabletSize;

/// The columns a wall actually laid out with, read from its delegate -- the
/// number the container produced, not the number a constant promised.
int _wallColumns(WidgetTester tester) {
  final grid = tester.widget<SliverGrid>(find.byType(SliverGrid).first);
  final delegate =
      grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
  return delegate.crossAxisCount;
}

/// Presses a timeline tile past the 420ms selection threshold.
Future<void> _longPressTile(WidgetTester tester) async {
  final tile = find.byKey(const ValueKey('nov-02-b'));
  final gesture = await tester.startGesture(tester.getCenter(tile));
  await tester.pump(const Duration(milliseconds: 430));
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  group('the classes come from the width (§7.17)', () {
    test('599 is a phone, 600 compact, 1023 compact, 1024 wide', () {
      expect(LumemorLayout.ofWidth(599).sizeClass, LumemorSizeClass.phone);
      expect(LumemorLayout.ofWidth(600).sizeClass, LumemorSizeClass.compact);
      expect(LumemorLayout.ofWidth(1023).sizeClass, LumemorSizeClass.compact);
      expect(LumemorLayout.ofWidth(1024).sizeClass, LumemorSizeClass.wide);
    });

    test('the layout answers the pin questions, not the device', () {
      final phone = LumemorLayout.ofWidth(390);
      final tablet = LumemorLayout.ofWidth(834);
      final wide = LumemorLayout.ofWidth(1194);
      expect(phone.tabsOnTop, isFalse);
      expect(phone.panelsAreCards, isFalse);
      expect(tablet.tabsOnTop, isTrue);
      expect(tablet.panelsAreCards, isTrue);
      expect(tablet.isWide, isFalse);
      expect(wide.isWide, isTrue);
    });

    test('the wall counts columns from the constraints alone', () {
      expect(lumemorTileColumns(390), 3);
      expect(lumemorTileColumns(834), 5);
      expect(lumemorTileColumns(1023), 5);
      expect(lumemorTileColumns(1024), 6);
      expect(lumemorTileColumns(1194), 7);
      // A two-pane's detail column is its own container: 1194 - 340 = 854.
      expect(lumemorTileColumns(854), 5);
    });

    test('the album covers fit their minimum, never below the phone pair', () {
      expect(lumemorAlbumColumns(390), 2);
      expect(lumemorAlbumColumns(834), 3);
      expect(lumemorAlbumColumns(1194), 5);
    });
  });

  group('navigation: the capsule on the phone, the strip on a tablet', () {
    testWidgets('390 wears the bottom capsule and no strip', (tester) async {
      await pumpLumemor(tester);
      expect(find.byType(LumemorCapsule), findsOneWidget);
      expect(find.byType(LumemorTabStrip), findsNothing);
    });

    testWidgets('834 and 1194 wear the top strip and no capsule', (
      tester,
    ) async {
      await pumpLumemor(tester, size: _compact);
      expect(find.byType(LumemorTabStrip), findsOneWidget);
      expect(find.byType(LumemorCapsule), findsNothing);

      await pumpLumemor(tester, size: _wide);
      expect(find.byType(LumemorTabStrip), findsOneWidget);
      expect(find.byType(LumemorCapsule), findsNothing);
    });

    testWidgets('the four tabs keep their names and order at every width', (
      tester,
    ) async {
      await pumpLumemor(tester);
      final capsule = tester.widget<LumemorCapsule>(
        find.byType(LumemorCapsule),
      );
      final phoneLabels = [for (final tab in capsule.tabs) tab.label];

      await pumpLumemor(tester, size: _wide);
      final strip = tester.widget<LumemorTabStrip>(
        find.byType(LumemorTabStrip),
      );
      final tabletLabels = [for (final tab in strip.tabs) tab.label];

      expect(phoneLabels, ['Timeline', 'Albums', 'People', 'Me']);
      expect(tabletLabels, phoneLabels);
    });

    testWidgets('the selected tab wears the accent pill on the strip', (
      tester,
    ) async {
      await pumpLumemor(tester, size: _wide);
      await openTab(tester, 'Albums');
      final pills = tester
          .widgetList<AnimatedContainer>(
            find.descendant(
              of: find.byType(LumemorTabStrip),
              matching: find.byType(AnimatedContainer),
            ),
          )
          .toList();
      expect(
        (pills[1].decoration! as BoxDecoration).color,
        LumemorColors.light.accent,
      );
      expect(
        (pills[0].decoration! as BoxDecoration).color,
        LumemorPalette.transparent,
      );
    });

    testWidgets('a strip tab keeps a 44 tap target', (tester) async {
      await pumpLumemor(tester, size: _compact);
      for (final label in ['Timeline', 'Albums', 'People', 'Me']) {
        final tab = find.byKey(ValueKey('strip-tab-$label'));
        expect(tab, findsOneWidget);
        expect(
          tester.getSize(tab).height,
          greaterThanOrEqualTo(LumemorMetrics.tapTarget),
        );
      }
    });

    testWidgets('the timeline keeps its search and backup keys in the strip', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpLumemor(tester, size: _wide);
      expect(find.bySemanticsLabel('Backup · Backing up'), findsOneWidget);
      expect(find.byIcon(Icons.search_rounded), findsOneWidget);
      expect(
        tester.getSize(find.byType(LumemorIconButton).first),
        const Size(44, 44),
      );
      handle.dispose();
    });

    testWidgets('a landscape phone lands in the compact class and holds up', (
      tester,
    ) async {
      // §7.17 builds no separate landscape phone layout: the width decides, so
      // a 844×390 phone wears the same container a 834 tablet does. Nothing
      // overflows or crashes (§7.15's "not promised, must not break").
      await pumpLumemor(tester, size: const Size(844, 390));
      expect(find.byType(LumemorTabStrip), findsOneWidget);
      expect(tester.takeException(), isNull);
      await openTab(tester, 'Albums');
      expect(find.text('My albums'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('the selection is one state in two containers', () {
    testWidgets('the same words and the same actions at 390 and 834', (
      tester,
    ) async {
      Future<List<String>> labelsAt(Size size) async {
        await pumpLumemor(tester, size: size);
        await _longPressTile(tester);
        expect(find.text('1 selected'), findsOneWidget);
        expect(find.text('Cancel'), findsOneWidget);
        expect(find.text('Select all'), findsOneWidget);
        return [
          for (final label in ['Favorite', 'Archive', 'Trash', 'More'])
            if (find.text(label).evaluate().isNotEmpty) label,
        ];
      }

      final phone = await labelsAt(referenceSize);
      final tablet = await labelsAt(_compact);
      expect(phone, ['Favorite', 'Archive', 'Trash', 'More']);
      expect(tablet, phone);
    });

    testWidgets('a tablet swaps the strip for the selection row in place', (
      tester,
    ) async {
      await pumpLumemor(tester, size: _compact);
      expect(find.byType(LumemorTabStrip), findsOneWidget);
      await _longPressTile(tester);
      // §7.4: the tab bar and the selection bar are mutually exclusive, and
      // the tablet keeps that at the strip's own place.
      expect(find.byType(LumemorTabStrip), findsNothing);
      expect(find.text('1 selected'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(LumemorTabStrip), findsOneWidget);
    });
  });

  group('the wall', () {
    testWidgets('the timeline lays out 3 / 5 / 7 columns from the width', (
      tester,
    ) async {
      await pumpLumemor(tester);
      expect(_wallColumns(tester), 3);

      await pumpLumemor(tester, size: _compact);
      expect(_wallColumns(tester), 5);

      await pumpLumemor(tester, size: _wide);
      expect(_wallColumns(tester), 7);
    });

    testWidgets('a hovering pointer reveals the check; its tap selects', (
      tester,
    ) async {
      await pumpLumemor(tester, size: _wide);
      final tile = find.byKey(const ValueKey('nov-02-b'));
      final corner = tester.getTopLeft(tile) + const Offset(20, 20);

      // A pointer rests on the tile: the circle comes out, and its tap is the
      // second entrance to the same selection state (§7.17).
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: corner);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(corner);
      await tester.pumpAndSettle();
      await tester.tapAt(corner);
      await tester.pumpAndSettle();

      expect(find.text('1 selected'), findsOneWidget);
      expect(
        tester.widget<LumemorPhotoTile>(tile).selected,
        isTrue,
        reason: 'the hover entrance fills the same selected state',
      );

      await tester.tapAt(corner);
      await tester.pumpAndSettle();
      expect(find.text('1 selected'), findsNothing);
      expect(tester.widget<LumemorPhotoTile>(tile).selected, isFalse);
    });
  });

  group('≥1024: the two-pane keeps the route and the selection', () {
    testWidgets('albums: the list on the left, the chosen album on the right', (
      tester,
    ) async {
      await pumpLumemor(tester, size: _wide);
      await openTab(tester, 'Albums');

      // The list is the tab: nothing was pushed, and the right column is
      // blank until a row is chosen.
      expect(find.byType(LumemorAlbumDetailPage), findsNothing);
      expect(find.byType(LumemorTwoPane), findsOneWidget);
      expect(find.text('My albums'), findsOneWidget);
      expect(find.text('Shared with me'), findsOneWidget);

      await tester.tap(find.text('Spring Festival 2026'));
      await tester.pumpAndSettle();

      // Both panes live at once: the list never leaves, so "back" has nothing
      // to push away (§7.17).
      expect(find.text('Spring Festival 2026'), findsWidgets);
      // The list row and the detail's permission line both carry the count.
      expect(find.text('24 photos'), findsNWidgets(2));
      expect(find.byType(LumemorAlbumDetailPage), findsOneWidget);
      expect(find.text('Mom\'s garden'), findsOneWidget);
      // No back key in a pane: the list it belongs to is still beside it.
      expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
      // The wall inside the pane counts its own column (854 wide -> five).
      expect(_wallColumns(tester), 5);
    });

    testWidgets(
      'the phone pushes the same detail as a route, with a back key',
      (tester) async {
        await pumpLumemor(tester);
        await openTab(tester, 'Albums');
        await tester.tap(find.text('Spring Festival 2026'));
        await tester.pumpAndSettle();

        expect(find.byType(LumemorAlbumDetailPage), findsOneWidget);
        expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
        expect(find.byType(LumemorCapsule), findsNothing);
        expect(find.text('24 photos'), findsOneWidget);
      },
    );

    testWidgets('the two-pane keeps its selection across a tab switch', (
      tester,
    ) async {
      await pumpLumemor(tester, size: _wide);
      await openTab(tester, 'Albums');
      await tester.tap(find.text('Sanya'));
      await tester.pumpAndSettle();
      expect(find.text('86 photos'), findsOneWidget);

      await openTab(tester, 'Me');
      await openTab(tester, 'Albums');

      // The album that was open is still open.
      expect(find.text('86 photos'), findsOneWidget);
      expect(find.byType(LumemorAlbumDetailPage), findsOneWidget);
    });

    testWidgets('people: the names on the left, the person on the right', (
      tester,
    ) async {
      await pumpLumemor(tester, size: _wide);
      await openTab(tester, 'People');

      expect(find.text('4 more people to name'), findsOneWidget);
      for (final name in ['Ada', 'Grace', 'Mom']) {
        expect(find.text(name), findsOneWidget);
      }
      expect(find.byType(LumemorPersonDetailPage), findsNothing);

      await tester.tap(find.text('Ada'));
      await tester.pumpAndSettle();

      expect(find.byType(LumemorPersonDetailPage), findsOneWidget);
      expect(find.text('128 photos'), findsNWidgets(2));
      expect(find.byType(LumemorPhotoTile), findsNWidgets(4));
      // The list is still there: no route was pushed over it.
      expect(find.text('Grace'), findsOneWidget);
    });

    testWidgets('places: the city list and the city wall share the screen', (
      tester,
    ) async {
      await pumpLumemor(tester, size: _wide);
      await openTab(tester, 'Me');
      await tester.tap(find.text('Places'));
      await tester.pumpAndSettle();

      // Both faces are visible, so the map/list key is not drawn.
      expect(find.byIcon(Icons.format_list_bulleted_rounded), findsNothing);
      expect(find.byType(LumemorTwoPane), findsOneWidget);
      expect(find.text('Qingdao'), findsOneWidget);

      await tester.tap(find.text('Qingdao'));
      await tester.pumpAndSettle();
      // The places page is a pushed route (from Me), so it keeps its own
      // back key; the city pane inside it carries none.
      expect(find.byType(LumemorPlacePage), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
      // The city list is still beside the wall.
      expect(find.text('Qingdao'), findsWidgets);
    });

    testWidgets('a compact tablet keeps the pushed route', (tester) async {
      await pumpLumemor(tester, size: _compact);
      await openTab(tester, 'People');
      await tester.tap(find.text('Ada'));
      await tester.pumpAndSettle();
      expect(find.byType(LumemorPersonDetailPage), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    });
  });

  group('the viewer', () {
    testWidgets('≥1024 puts the facts in a 360 rail, not a sheet', (
      tester,
    ) async {
      await pumpLumemor(tester, size: _wide);
      await tester.tap(find.byKey(const ValueKey('nov-02-b')));
      await tester.pumpAndSettle();

      final rail = find.byKey(const ValueKey('viewer-info-rail'));
      expect(rail, findsOneWidget);
      expect(tester.getSize(rail).width, 360);
      // The facts are on screen without a tap; the info keys are gone
      // because they would open what is already visible.
      expect(find.text('Photo information'), findsOneWidget);
      expect(find.text('2 / 14'), findsOneWidget);
      expect(find.byIcon(Icons.info_outline_rounded), findsNothing);
    });

    testWidgets('below 1024 the same facts stay a sheet', (tester) async {
      await pumpLumemor(tester, size: _compact);
      await tester.tap(find.byKey(const ValueKey('nov-02-b')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('viewer-info-rail')), findsNothing);
      await tester.tap(find.byIcon(Icons.info_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Photo information'), findsOneWidget);
    });

    testWidgets('the same path opens the same photo on both widths', (
      tester,
    ) async {
      // The same path -- timeline, second tile, viewer -- at both widths.
      // The viewer is closed between the two so each width walks the path
      // from the tab itself.
      Future<void> walk(Size size) async {
        await pumpLumemor(tester, size: size);
        await tester.tap(find.byKey(const ValueKey('nov-02-b')));
        await tester.pumpAndSettle();
        expect(find.text('2 / 14'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pumpAndSettle();
      }

      await walk(referenceSize);
      await walk(_wide);
    });
  });

  group('panels become cards, reading surfaces cap', () {
    testWidgets('834 draws a 480 centred card where the phone draws a sheet', (
      tester,
    ) async {
      await pumpLumemor(tester, size: _compact);
      await openTab(tester, 'Me');
      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();

      final card = find.byType(LumemorPanelCard);
      expect(card, findsOneWidget);
      final rect = tester.getRect(card);
      expect(rect.width, 480);
      expect(rect.center.dx, _compact.width / 2);
    });

    testWidgets('390 keeps the bottom sheet', (tester) async {
      await pumpLumemor(tester);
      await openTab(tester, 'Me');
      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();

      expect(find.byType(LumemorPanelCard), findsNothing);
      expect(find.text('System'), findsOneWidget);
      expect(tester.getRect(find.text('System')).top, greaterThan(400));
    });

    testWidgets('the backup page reads at 640 on a tablet', (tester) async {
      await pumpLumemor(tester, size: _compact);
      await tester.tap(find.byIcon(Icons.cloud_upload_outlined));
      await tester.pumpAndSettle();
      final list = find.descendant(
        of: find.byType(LumemorReadingPane),
        matching: find.byType(ListView),
      );
      expect(tester.getSize(list).width, 640);
    });

    testWidgets('the me page reads at 640 too', (tester) async {
      await pumpLumemor(tester, size: _compact);
      await openTab(tester, 'Me');
      final list = find.descendant(
        of: find.byType(LumemorReadingPane),
        matching: find.byType(ListView),
      );
      expect(tester.getSize(list).width, 640);
    });
  });

  group('the state block', () {
    testWidgets('grows its circle on a tablet, centred, at 34ch', (
      tester,
    ) async {
      await pumpLumemor(tester, size: _compact, albums: FakeAlbumsRepository());
      await openTab(tester, 'Albums');
      final circle = find.byKey(const ValueKey('state-circle'));
      expect(tester.getSize(circle), const Size(88, 88));
      expect(tester.getCenter(circle).dx, _compact.width / 2);

      final view = tester.widget<LumemorStateView>(
        find.byType(LumemorStateView),
      );
      final body = find.text(view.body);
      expect(body, findsOneWidget);
      expect(tester.getSize(body).width, lessThanOrEqualTo(255));
    });

    testWidgets('keeps the phone circle below 600', (tester) async {
      await pumpLumemor(tester, albums: FakeAlbumsRepository());
      await openTab(tester, 'Albums');
      expect(
        tester.getSize(find.byKey(const ValueKey('state-circle'))),
        const Size(72, 72),
      );
    });
  });

  group('the containers never fork the surfaces', () {
    testWidgets('the album wall shows the same facts on both widths', (
      tester,
    ) async {
      Future<List<String>> sharedLinesAt(Size size) async {
        await pumpLumemor(tester, size: size);
        await openTab(tester, 'Albums');
        await tester.tap(find.text("Mom's garden"));
        await tester.pumpAndSettle();
        return [
          for (final text in tester.widgetList<Text>(find.byType(Text)))
            if ((text.data ?? '').contains('Shared by Mom')) text.data!,
        ];
      }

      // The tablet first: nothing is pushed there, so the same test can walk
      // the phone's pushed route afterwards.
      final tablet = await sharedLinesAt(_wide);
      final phone = await sharedLinesAt(referenceSize);
      expect(phone, isNotEmpty);
      expect(tablet, containsAll(phone));
    });

    testWidgets('no device-only action appears at 1194 (read-only stays)', (
      tester,
    ) async {
      await pumpLumemor(tester, size: _wide);
      await openTab(tester, 'Albums');
      await tester.tap(find.text('Spring Festival 2026'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.add), findsNothing);
      expect(find.byIcon(Icons.more_horiz), findsNothing);
      expect(find.byIcon(Icons.more_horiz_rounded), findsNothing);

      await openTab(tester, 'People');
      await tester.tap(find.text('Ada'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.more_horiz), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
    });
  });

  group('the container never duplicates a system inset', () {
    // The pane sits under the tab strip, which already consumed the status
    // bar; the phone's selection bar adds that inset itself, so the pane must
    // use the row alone. Double-counting showed as a 24px band on a device
    // with a notch/status bar.
    testWidgets('the pane selection row sits at the pane top, not 24 lower', (
      tester,
    ) async {
      tester.view.viewPadding = const FakeViewPadding(top: 24);
      addTearDown(tester.view.resetViewPadding);
      await pumpLumemor(tester, size: _wide);

      await openTab(tester, 'Albums');
      // This album carries members, so the detail pane has tiles to select.
      await tester.tap(find.text('Spring Festival 2026'));
      await tester.pumpAndSettle();
      expect(find.byType(LumemorPhotoTile), findsWidgets);

      // Select one photo inside the detail pane.
      final tile = find
          .descendant(
            of: find.byType(LumemorAlbumDetailPage),
            matching: find.byType(LumemorPhotoTile),
          )
          .first;
      final gesture = await tester.startGesture(tester.getCenter(tile));
      await tester.pump(const Duration(milliseconds: 430));
      await gesture.up();
      await tester.pumpAndSettle();

      final row = tester.getRect(find.byType(LumemorSelectionRow));
      final pane = tester.getRect(find.byType(LumemorAlbumDetailPage));
      expect(
        row.top,
        moreOrLessEquals(pane.top, epsilon: .5),
        reason: 'the pane must not add the status bar inset twice',
      );
    });
  });

  group('the system back means the same thing at both widths', () {
    // §7.17: the back behaviour does not change with the container. A wide
    // pane's back hands the detail back to the list (the phone pops to the
    // same place) instead of leaving the app.
    for (final (label, tab, row, detail) in [
      ('albums', 'Albums', 'Sanya', LumemorAlbumDetailPage),
      ('people', 'People', 'Ada', LumemorPersonDetailPage),
    ]) {
      testWidgets('$label: wide back clears the pane, a second one leaves', (
        tester,
      ) async {
        await pumpLumemor(tester, size: _wide);
        await openTab(tester, tab);
        await tester.tap(find.text(row));
        await tester.pumpAndSettle();
        expect(find.byType(detail), findsOneWidget);

        // The system back: nothing was pushed, so the page handles it.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(find.byType(detail), findsNothing, reason: 'the pane closed');
        expect(find.text(row), findsOneWidget, reason: 'the list is back');
        // The app is still on the same tab: it did not leave.
        expect(find.byType(LumemorTabStrip), findsOneWidget);
      });
    }
  });
}
