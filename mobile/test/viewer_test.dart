import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:lumemor/viewer/viewer_page.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_live_video.dart';
import 'support/fake_viewer_repository.dart';
import 'support/harness.dart';

Future<void> _openViewer(
  WidgetTester tester, {
  String tile = 'nov-02-b',
}) async {
  await tester.tap(find.byKey(ValueKey(tile)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a tile opens the viewer: no tab bar, no filename, a counter', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openViewer(tester);

    expect(find.byType(LumemorViewerPage), findsOneWidget);
    expect(find.byType(LumemorCapsule), findsNothing);
    expect(find.text('2 / 14'), findsOneWidget);
    // The filename never renders (§7.9 / web §7.56).
    expect(find.textContaining('IMG_'), findsNothing);
  });

  testWidgets(
    'a drag past 48px changes the photo; a shorter one springs back',
    (tester) async {
      await pumpLumemor(tester);
      await _openViewer(tester);

      var gesture = await tester.startGesture(const Offset(300, 420));
      await gesture.moveBy(const Offset(-30, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('2 / 14'), findsOneWidget);

      gesture = await tester.startGesture(const Offset(300, 420));
      await gesture.moveBy(const Offset(-60, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('3 / 14'), findsOneWidget);

      gesture = await tester.startGesture(const Offset(80, 420));
      await gesture.moveBy(const Offset(60, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('2 / 14'), findsOneWidget);
    },
  );

  testWidgets('holding the photo plays the motion; releasing stops it', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openViewer(tester);
    expect(find.byType(FakeLiveVideo), findsNothing);

    final gesture = await tester.startGesture(const Offset(195, 420));
    await tester.pump(const Duration(milliseconds: 430));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(FakeLiveVideo), findsOneWidget);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.byType(FakeLiveVideo), findsNothing);
  });

  testWidgets('the top-bar play key runs one pass and stops at the end', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openViewer(tester);

    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(FakeLiveVideo), findsOneWidget);

    // One full pass: the fake reports a tick every 60ms, so a second of fake
    // time runs it to the end, where the key stops (no loop).
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byType(FakeLiveVideo), findsNothing);
  });

  testWidgets('the info sheet carries the facts and the people chips', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openViewer(tester);

    await tester.tap(find.byIcon(Icons.info_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Qingdao'), findsOneWidget);
    expect(find.text('iPhone 15 Pro'), findsOneWidget);
    expect(find.text('4032 × 3024 · 4.6 MB'), findsOneWidget);
    expect(find.text('Live Photo'), findsOneWidget);
    expect(find.text('Ada'), findsOneWidget);
    expect(find.textContaining('+08:00'), findsOneWidget);
  });

  testWidgets('the sheet says so when the asset has no recognized people', (
    tester,
  ) async {
    final viewer = FakeViewerRepository(
      details: {'nov-02-b': sampleDetail('nov-02-b', people: const [])},
    );
    await pumpLumemor(tester, viewer: viewer);
    await _openViewer(tester);
    await tester.tap(find.byIcon(Icons.info_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.text('No people recognized in this photo.'), findsOneWidget);
  });

  testWidgets('the favorite key writes once and flips the heart', (
    tester,
  ) async {
    final viewer = FakeViewerRepository();
    await pumpLumemor(tester, viewer: viewer);
    await _openViewer(tester);

    await tester.tap(find.byIcon(Icons.favorite_border_rounded));
    await tester.pump();
    expect(viewer.calls, ['favorite:nov-02-b:true']);
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_rounded));
    await tester.pump();
    expect(viewer.calls.last, 'favorite:nov-02-b:false');
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
  });

  testWidgets('the favorite survives a swipe away and back', (tester) async {
    final viewer = FakeViewerRepository();
    await pumpLumemor(tester, viewer: viewer);
    await _openViewer(tester);

    await tester.tap(find.byIcon(Icons.favorite_border_rounded));
    await tester.pump();
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

    // Next photo, then back. The timeline payload still says
    // unfavorited (the favourite write is silent), so only the
    // session's own record can keep the heart filled.
    var gesture = await tester.startGesture(const Offset(300, 420));
    await gesture.moveBy(const Offset(-60, 0));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('3 / 14'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);

    gesture = await tester.startGesture(const Offset(80, 420));
    await gesture.moveBy(const Offset(60, 0));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('2 / 14'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
  });

  testWidgets('a failed favorite write reverts the heart', (tester) async {
    final viewer = FakeViewerRepository()..writeError = Exception('offline');
    await pumpLumemor(tester, viewer: viewer);
    await _openViewer(tester);

    await tester.tap(find.byIcon(Icons.favorite_border_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
  });
}
