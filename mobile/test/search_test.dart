import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/search/search_page.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:lumemor/shell/photo_wall.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_search_repository.dart';
import 'support/harness.dart';

Future<void> _openSearch(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.search_rounded));
  await tester.pumpAndSettle();
}

Future<void> _submit(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(TextField), query);
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the entry is a pushed page with a focused field, no tab bar', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openSearch(tester);

    expect(find.byType(LumemorSearchPage), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.testTextInput.isVisible, isTrue);
    expect(find.byType(LumemorCapsule), findsNothing);
  });

  testWidgets('an empty query is the recent wall with the line that says so', (
    tester,
  ) async {
    final search = sampleSearchRepository();
    await pumpLumemor(tester, search: search);
    await _openSearch(tester);

    expect(
      find.text('Without a keyword, these are the most recent photos.'),
      findsOneWidget,
    );
    expect(find.byType(LumemorWallTile), findsNWidgets(6));
    expect(search.calls.single.isBrowse, isTrue);
  });

  testWidgets('typing and submitting shows the count and the wall', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openSearch(tester);
    await _submit(tester, 'beach');

    expect(find.text('6 matches'), findsOneWidget);
    expect(find.byType(LumemorWallTile), findsNWidgets(6));
  });

  testWidgets('no matches uses the empty sentence', (tester) async {
    await pumpLumemor(tester);
    await _openSearch(tester);
    await _submit(tester, 'nothing-here');

    expect(find.text('No matching photos'), findsOneWidget);
    expect(
      find.text('Try a different keyword, or drop a filter.'),
      findsOneWidget,
    );
    expect(find.byType(LumemorWallTile), findsNothing);
  });

  testWidgets('a result tile opens the viewer', (tester) async {
    await pumpLumemor(tester);
    await _openSearch(tester);
    await _submit(tester, 'beach');

    await tester.tap(find.byType(LumemorWallTile).first);
    await tester.pumpAndSettle();
    expect(find.text('1 / 6'), findsOneWidget);
  });

  testWidgets('a failed search offers the retry face', (tester) async {
    final search = sampleSearchRepository()..error = Exception('offline');
    await pumpLumemor(tester, search: search);
    await _openSearch(tester);

    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
    search.error = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(LumemorWallTile), findsNWidgets(6));
  });

  testWidgets('an empty library says so instead of promising recent photos', (
    tester,
  ) async {
    final search = FakeSearchRepository();
    await pumpLumemor(tester, search: search);
    await _openSearch(tester);

    expect(find.text('No photos yet'), findsOneWidget);
    expect(
      find.text('Without a keyword, these are the most recent photos.'),
      findsNothing,
    );
  });
}
