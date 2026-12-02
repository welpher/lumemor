import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/memory/memory_page.dart';
import 'package:lumemor/repository/albums_models.dart';
import 'package:lumemor/repository/timeline_models.dart';
import 'package:lumemor/shell/photo_wall.dart';
import 'package:lumemor/viewer/viewer_page.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_albums_repository.dart';
import 'support/fake_timeline_repository.dart';
import 'support/harness.dart';

/// The player's one memory: the card the timeline shows and the album row the
/// read answers are the same id, exactly as the contract has them.
const _memoryId = 'memory-qingdao';
const _memoryTitle = '2023 · Qingdao';

TimelineData _timeline({String id = _memoryId, String title = _memoryTitle}) {
  final base = sampleTimeline();
  return TimelineData(
    assets: base.assets,
    memories: [MemorySummary(id: id, title: title, photoCount: 18)],
    backup: base.backup,
  );
}

AlbumDetailData _detail(
  String id, {
  int photos = 18,
  String? nextCursor,
  int first = 0,
}) => AlbumDetailData(
  id: id,
  itemCount: photos,
  photoCount: photos,
  nextCursor: nextCursor,
  items: [
    for (var index = first; index < first + photos; index++)
      PhotoAsset(id: '$id-$index', takenAt: DateTime(2023, 8, 20, 9, index)),
  ],
);

/// Pumps the timeline and opens its single memory card. The pumps are
/// explicit: the reel is a running clock, so `pumpAndSettle` would fast
/// forward through the whole memory.
Future<void> _open(
  WidgetTester tester, {
  String theme = 'light',
  AlbumDetailData? detail,
  Set<String>? gone,
  List<AlbumDetailData>? pages,
  String title = _memoryTitle,
  String id = _memoryId,
}) async {
  await pumpLumemor(
    tester,
    data: _timeline(id: id, title: title),
    theme: theme,
    albums: FakeAlbumsRepository(
      wall: sampleAlbumsRepository().wall,
      details: {id: detail ?? _detail(id)},
      pages: pages == null ? null : {id: pages},
      gone: gone,
    ),
  );
  await tester.tap(find.text(title));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pump();
  await tester.pump();
}

String _counter(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('memory-counter'))).data!;

Finder _inPlayer(Finder matching) =>
    find.descendant(of: find.byType(LumemorMemoryPage), matching: matching);

void main() {
  testWidgets('the memory card opens the player, playing at once', (
    tester,
  ) async {
    await _open(tester);

    expect(find.byType(LumemorMemoryPage), findsOneWidget);
    // The retired sheet's line is gone: the card is a player now.
    expect(
      find.text('The remaining sections arrive in a later update.'),
      findsNothing,
    );
    expect(_inPlayer(find.text(_memoryTitle)), findsOneWidget);
    expect(_counter(tester), '1 / 18');
    expect(find.widgetWithText(TextButton, 'Pause'), findsOneWidget);
    // One segment per photo.
    expect(find.byKey(const ValueKey('memory-segment-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('memory-segment-17')), findsOneWidget);
    expect(find.byKey(const ValueKey('memory-segment-18')), findsNothing);
  });

  testWidgets('one photo every four seconds', (tester) async {
    await _open(tester);
    expect(_counter(tester), '1 / 18');

    await tester.pump(const Duration(seconds: 4));
    expect(_counter(tester), '2 / 18');

    await tester.pump(const Duration(seconds: 4));
    expect(_counter(tester), '3 / 18');

    // The finished segments are full, the ones ahead are empty.
    double fill(String key) => tester
        .widget<FractionallySizedBox>(
          find.descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(FractionallySizedBox),
          ),
        )
        .widthFactor!;
    expect(fill('memory-segment-0'), 1);
    expect(fill('memory-segment-1'), 1);
    expect(fill('memory-segment-17'), 0);
  });

  testWidgets('a side tap steps one photo and stops the reel', (tester) async {
    await _open(tester);

    await tester.tap(find.byKey(const ValueKey('memory-next')));
    await tester.pump();
    expect(_counter(tester), '2 / 18');
    expect(find.widgetWithText(TextButton, 'Play'), findsOneWidget);

    // Manual means stop: waiting does not advance it.
    await tester.pump(const Duration(seconds: 8));
    expect(_counter(tester), '2 / 18');

    await tester.tap(find.byKey(const ValueKey('memory-next')));
    await tester.pump();
    expect(_counter(tester), '3 / 18');

    await tester.tap(find.byKey(const ValueKey('memory-prev')));
    await tester.pump();
    expect(_counter(tester), '2 / 18');
    expect(find.widgetWithText(TextButton, 'Play'), findsOneWidget);
  });

  testWidgets('the end rests on the last photo and Play starts over', (
    tester,
  ) async {
    await _open(tester, detail: _detail(_memoryId, photos: 3));

    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 4));
    expect(_counter(tester), '3 / 3');

    // It stops there: the segment stays full and the button becomes Play.
    await tester.pump(const Duration(seconds: 4));
    expect(_counter(tester), '3 / 3');
    expect(find.widgetWithText(TextButton, 'Play'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('memory-toggle')));
    await tester.pump();
    expect(_counter(tester), '1 / 3');
    expect(find.widgetWithText(TextButton, 'Pause'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    expect(_counter(tester), '2 / 3');
  });

  testWidgets('a tap in the middle pauses, and nothing silently resumes', (
    tester,
  ) async {
    await _open(tester);

    await tester.tap(find.byKey(const ValueKey('memory-middle')));
    await tester.pump();
    expect(find.widgetWithText(TextButton, 'Play'), findsOneWidget);

    await tester.pump(const Duration(seconds: 8));
    expect(_counter(tester), '1 / 18');

    await tester.tap(find.byKey(const ValueKey('memory-middle')));
    await tester.pump();
    expect(find.widgetWithText(TextButton, 'Pause'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    expect(_counter(tester), '2 / 18');
  });

  testWidgets('backgrounding stops the reel where it is', (tester) async {
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    await _open(tester);
    await tester.pump(const Duration(seconds: 4));
    expect(_counter(tester), '2 / 18');

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.widgetWithText(TextButton, 'Play'), findsOneWidget);

    await tester.pump(const Duration(seconds: 8));
    expect(_counter(tester), '2 / 18');

    // Coming back does not resume it on its own.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(_counter(tester), '2 / 18');
    expect(find.widgetWithText(TextButton, 'Play'), findsOneWidget);
  });

  testWidgets('all photos is a read-only grid whose tile opens the viewer', (
    tester,
  ) async {
    await _open(tester);

    await tester.tap(find.byKey(const ValueKey('memory-grid')));
    await tester.pump();
    expect(find.byType(LumemorWallTile), findsNWidgets(18));
    expect(_inPlayer(find.text(_memoryTitle)), findsOneWidget);
    // No management: the memory's members are curated in the web app.
    expect(find.text('Select all'), findsNothing);
    expect(find.text('Move to trash'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('memory-qingdao-3')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(LumemorViewerPage), findsOneWidget);

    // Back from the viewer lands on the grid face again.
    await tester.tap(find.byIcon(Icons.arrow_back_rounded).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(LumemorViewerPage), findsNothing);
    expect(find.byType(LumemorWallTile), findsNWidgets(18));
  });

  testWidgets('the grid back returns to playback, which resumes', (
    tester,
  ) async {
    await _open(tester);

    await tester.tap(find.byKey(const ValueKey('memory-grid')));
    await tester.pump();
    expect(find.byType(LumemorWallTile), findsNWidgets(18));

    await tester.tap(find.byKey(const ValueKey('memory-back')));
    await tester.pump();
    expect(find.byType(LumemorWallTile), findsNothing);
    expect(find.widgetWithText(TextButton, 'Pause'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    expect(_counter(tester), '2 / 18');
  });

  testWidgets('an empty memory says so, with a way back', (tester) async {
    await _open(tester, detail: _detail(_memoryId, photos: 0));

    expect(find.text('This memory has no photos yet'), findsOneWidget);
    // It exists, but an empty memory still has no name on the stage (§7.16
    // gives it one sentence, not a title block).
    expect(_inPlayer(find.text('Pause')), findsNothing);

    await tester.tap(find.text('Back to the timeline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(LumemorMemoryPage), findsNothing);
  });

  testWidgets('a memory that cannot open never shows its name', (tester) async {
    await _open(tester, gone: {_memoryId}, detail: _detail(_memoryId));

    expect(find.text('This page will not open'), findsOneWidget);
    expect(
      find.text('It may have been deleted, or you may not have access to it.'),
      findsOneWidget,
    );
    expect(_inPlayer(find.text(_memoryTitle)), findsNothing);

    await tester.tap(find.text('Back to the timeline'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(LumemorMemoryPage), findsNothing);
  });

  testWidgets('a memory longer than one page plays every photo', (
    tester,
  ) async {
    final first = _detail(_memoryId, photos: 1, first: 0, nextCursor: '1');
    final second = _detail(_memoryId, photos: 1, first: 1);
    await _open(tester, pages: [first, second]);

    expect(_counter(tester), '1 / 2');
    await tester.pump(const Duration(seconds: 4));
    expect(_counter(tester), '2 / 2');
  });

  testWidgets('a downward swipe closes; a short drag does not', (tester) async {
    await _open(tester);

    await tester.drag(
      find.byKey(const ValueKey('memory-middle')),
      const Offset(0, 40),
    );
    await tester.pump();
    expect(find.byType(LumemorMemoryPage), findsOneWidget);

    await tester.drag(
      find.byKey(const ValueKey('memory-middle')),
      const Offset(0, 140),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(LumemorMemoryPage), findsNothing);
  });

  // The page walk is bounded: a cursor that repeats must end the walk, not
  // re-request the same page forever. A malformed or misordered page would
  // otherwise leave the player on its loading face and burn the radio.
  testWidgets('a repeating cursor ends the walk instead of hanging', (
    tester,
  ) async {
    await _open(
      tester,
      pages: [
        _detail(_memoryId, photos: 2, nextCursor: '1', first: 0),
        _detail(_memoryId, photos: 1, nextCursor: '1', first: 2),
      ],
    );

    // Both pages landed, the repeat stopped the walk, and the reel counts
    // the photos it actually holds.
    expect(_counter(tester), '1 / 3');
    expect(find.byKey(const ValueKey('memory-segment-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('memory-segment-3')), findsNothing);
  });

  testWidgets('an empty cursor is the last page, not another request', (
    tester,
  ) async {
    await _open(
      tester,
      pages: [_detail(_memoryId, photos: 2, nextCursor: '', first: 0)],
    );

    expect(_counter(tester), '1 / 2');
  });
}
