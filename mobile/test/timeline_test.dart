import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/repository/timeline_models.dart';
import 'package:lumemor/repository/timeline_repository.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:lumemor/timeline/date_scrubber.dart';
import 'package:lumemor/shell/top_bar.dart';
import 'package:lumemor/timeline/month_section.dart';
import 'package:lumemor/timeline/photo_tile.dart';
import 'package:lumemor/timeline/timeline_page.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_timeline_repository.dart';
import 'support/harness.dart';

class _FailingRepository implements TimelineRepository {
  @override
  Future<TimelineData> load() async => throw Exception('offline');

  @override
  Future<void> favorite(Iterable<String> ids) async {}

  @override
  Future<void> archive(Iterable<String> ids) async {}

  @override
  Future<void> trash(Iterable<String> ids) async {}
}

Future<TestGesture> _pressTile(
  WidgetTester tester,
  String id, {
  Duration hold = const Duration(milliseconds: 430),
}) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.byKey(ValueKey(id))),
  );
  await tester.pump(hold);
  return gesture;
}

void main() {
  testWidgets('long press enters selection after 420ms, not before', (
    tester,
  ) async {
    await pumpLumemor(tester);

    final gesture = await _pressTile(
      tester,
      'nov-02-a',
      hold: const Duration(milliseconds: 419),
    );
    await tester.pump();
    expect(find.text('Cancel'), findsNothing);

    await tester.pump(const Duration(milliseconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('1 selected'), findsOneWidget);
    expect(find.text('Select all'), findsOneWidget);
    expect(find.byType(LumemorCapsule), findsNothing);
    expect(find.text('Favorite'), findsOneWidget);
    expect(find.text('Archive'), findsOneWidget);
    expect(find.text('Trash'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);

    final tile = tester.widget<LumemorPhotoTile>(
      find.byKey(const ValueKey('nov-02-a')),
    );
    expect(tile.selected, isTrue);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('nov-02-a')),
        matching: find.byIcon(Icons.check_rounded),
      ),
      findsOneWidget,
    );

    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('1 selected'), findsOneWidget);
  });

  testWidgets('a scroll that starts on a tile does not enter selection', (
    tester,
  ) async {
    await pumpLumemor(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('nov-02-a'))),
    );
    await gesture.moveBy(const Offset(0, -30));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Cancel'), findsNothing);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('tapping toggles and the empty selection exits', (tester) async {
    await pumpLumemor(tester);
    final gesture = await _pressTile(tester, 'nov-02-a');
    await gesture.up();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nov-02-b')));
    await tester.pumpAndSettle();
    expect(find.text('2 selected'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nov-02-a')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nov-02-b')));
    await tester.pumpAndSettle();

    expect(find.text('Cancel'), findsNothing);
    expect(find.byType(LumemorCapsule), findsOneWidget);
  });

  testWidgets('select all selects every loaded asset, cancel exits', (
    tester,
  ) async {
    await pumpLumemor(tester);
    final gesture = await _pressTile(tester, 'nov-02-a');
    await gesture.up();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Select all'));
    await tester.pumpAndSettle();
    expect(find.text('14 selected'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(LumemorCapsule), findsOneWidget);
  });

  testWidgets('archive calls the batch, echoes, exits and drops the row', (
    tester,
  ) async {
    final repository = FakeTimelineRepository(sampleTimeline());
    await pumpLumemor(tester, repository: repository);
    final gesture = await _pressTile(tester, 'nov-02-a');
    await gesture.up();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();

    expect(repository.calls, contains('archive:nov-02-a'));
    expect(find.text('Archived 1 photo.'), findsOneWidget);
    expect(find.text('Cancel'), findsNothing);
    expect(find.byKey(const ValueKey('nov-02-a')), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('trash echoes the existing sentence and exits', (tester) async {
    final repository = FakeTimelineRepository(sampleTimeline());
    await pumpLumemor(tester, repository: repository);
    final gesture = await _pressTile(tester, 'nov-02-b');
    await gesture.up();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Trash'));
    await tester.pumpAndSettle();

    expect(repository.calls, contains('trash:nov-02-b'));
    expect(find.text('Moved 1 photo to the trash.'), findsOneWidget);
    expect(find.text('Cancel'), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('favorite echoes the new counted sentence and keeps the row', (
    tester,
  ) async {
    final repository = FakeTimelineRepository(sampleTimeline());
    await pumpLumemor(tester, repository: repository);
    final gesture = await _pressTile(tester, 'nov-02-a');
    await gesture.up();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favorite'));
    await tester.pumpAndSettle();

    expect(repository.calls, contains('favorite:nov-02-a'));
    expect(find.text('Favorited 1 photo.'), findsOneWidget);
    expect(find.text('Cancel'), findsNothing);
    expect(find.byKey(const ValueKey('nov-02-a')), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('the fourth action opens the honest later sheet', (tester) async {
    await pumpLumemor(tester);
    final gesture = await _pressTile(tester, 'nov-02-a');
    await gesture.up();
    await tester.pumpAndSettle();

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('More'), findsNWidgets(2));
    expect(
      find.text('The remaining sections arrive in a later update.'),
      findsOneWidget,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(
      find.text('The remaining sections arrive in a later update.'),
      findsNothing,
    );
  });

  testWidgets('the scrubber jumps on press, drags, and fades its readout', (
    tester,
  ) async {
    await pumpLumemor(tester);
    final scrubber = find.byType(LumemorDateScrubber);
    expect(scrubber, findsOneWidget);

    final scrollView = tester
        .widgetList<CustomScrollView>(find.byType(CustomScrollView))
        .firstWhere((view) => view.controller != null);
    final controller = scrollView.controller!;
    expect(controller.offset, 0);

    final rect = tester.getRect(scrubber);
    final gesture = await tester.startGesture(
      Offset(rect.center.dx, rect.top + 20),
    );
    await tester.pump();
    expect(controller.offset, greaterThan(0));

    await gesture.moveTo(Offset(rect.center.dx, rect.bottom - 20));
    await tester.pump();

    final bubble = tester.widget<Text>(
      find.descendant(of: scrubber, matching: find.byType(Text)),
    );
    expect(bubble.data, isNotEmpty);

    await gesture.up();
    await tester.pump(const Duration(seconds: 2));
    final opacity = tester.widget<AnimatedOpacity>(
      find.descendant(of: scrubber, matching: find.byType(AnimatedOpacity)),
    );
    expect(opacity.opacity, 0);
  });

  testWidgets('the compact title follows the 12px collapse threshold', (
    tester,
  ) async {
    await pumpLumemor(tester);
    final scrollView = tester
        .widgetList<CustomScrollView>(find.byType(CustomScrollView))
        .firstWhere((view) => view.controller != null);
    final compact = find.descendant(
      of: find.byType(LumemorTopBar),
      matching: find.text('Timeline'),
    );
    AnimatedOpacity opacity() => tester.widget<AnimatedOpacity>(
      find.ancestor(of: compact, matching: find.byType(AnimatedOpacity)).first,
    );

    expect(opacity().opacity, 0);
    scrollView.controller!.jumpTo(12);
    await tester.pump();
    expect(opacity().opacity, 0);
    scrollView.controller!.jumpTo(13);
    await tester.pumpAndSettle();
    expect(opacity().opacity, 1);
  });

  testWidgets('month headers pin under the top bar', (tester) async {
    await pumpLumemor(tester);
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();

    final header = find.byType(LumemorMonthHeader).first;
    expect(tester.getTopLeft(header).dy, closeTo(44, 1));
  });

  testWidgets('the memories strip uses 246-wide snapping cards', (
    tester,
  ) async {
    await pumpLumemor(tester);
    expect(find.text('2023 · Qingdao'), findsOneWidget);
    expect(find.text('18 photos'), findsOneWidget);
    final carousel = tester
        .widgetList<ListView>(find.byType(ListView))
        .firstWhere((view) => view.itemExtent != null);
    expect(carousel.itemExtent, 256);
  });

  testWidgets('the empty timeline shows the empty state', (tester) async {
    await pumpLumemor(
      tester,
      data: const TimelineData(
        assets: [],
        memories: [],
        backup: BackupSnapshot(),
      ),
    );
    expect(find.text('No photos yet'), findsOneWidget);
    expect(
      find.text(
        'Upload your first photo, or wait for your devices to back up.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a failed load shows the error state with retry', (tester) async {
    await pumpLumemor(tester, repository: _FailingRepository());
    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('the timeline page is the first tab', (tester) async {
    await pumpLumemor(tester);
    expect(find.byType(LumemorTimelinePage), findsOneWidget);
    expect(find.text('Timeline'), findsWidgets);
  });
}
