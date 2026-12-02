import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/repository/search_models.dart';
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

  testWidgets('the empty query carries the two suggestion groups', (
    tester,
  ) async {
    final search = sampleSearchRepository();
    await pumpLumemor(tester, search: search, recents: const ['Ada', 'beach']);
    await _openSearch(tester);

    expect(find.text('Recent'), findsOneWidget);
    expect(find.text('Search by meaning'), findsOneWidget);
    // The recent searches are this session's own words ...
    expect(find.text('Ada'), findsOneWidget);
    // ... and the meaning group is the family's tag vocabulary.
    expect(find.text('grandma'), findsOneWidget);

    await tester.tap(find.text('grandma'));
    await tester.pumpAndSettle();
    expect(search.calls.last.query, 'grandma');
  });

  testWidgets('a group without words is not drawn', (tester) async {
    await pumpLumemor(tester, search: FakeSearchRepository());
    await _openSearch(tester);

    expect(find.text('Recent'), findsNothing);
    expect(find.text('Search by meaning'), findsNothing);
  });

  testWidgets('the filter chips narrow the request to one media family', (
    tester,
  ) async {
    final search = sampleSearchRepository();
    await pumpLumemor(tester, search: search);
    await _openSearch(tester);
    await _submit(tester, 'beach');

    expect(find.text('All'), findsOneWidget);
    expect(find.text('Photos'), findsOneWidget);
    expect(find.text('Video'), findsOneWidget);

    await tester.tap(find.text('Photos'));
    await tester.pumpAndSettle();
    expect(search.calls.last.kind, SearchKind.photos);
    expect(search.calls.last.query, 'beach');

    await tester.tap(find.text('Video'));
    await tester.pumpAndSettle();
    expect(search.calls.last.kind, SearchKind.videos);
  });

  testWidgets(
    'clearing the field drops the filter and keeps the search recent',
    (tester) async {
      final search = sampleSearchRepository();
      await pumpLumemor(tester, search: search);
      await _openSearch(tester);
      await _submit(tester, 'beach');
      await tester.tap(find.text('Photos'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();

      // Back to the browse face: the kind filter is gone with the query ...
      expect(find.text('Photos'), findsNothing);
      // ... and the search the session just ran is under Recent.
      expect(find.text('Recent'), findsOneWidget);
      expect(find.text('beach'), findsOneWidget);
      // The empty query's page is the one that already loaded: a cached
      // browse request is not re-fetched.
      expect(search.calls.length, 3);
      expect(
        search.calls.where((request) => request.isBrowse).single.kind,
        SearchKind.all,
      );
    },
  );

  testWidgets('a query with no matches keeps the chips over the empty face', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openSearch(tester);
    await _submit(tester, 'nothing-here');

    expect(find.text('No matching photos'), findsOneWidget);
    expect(find.text('Photos'), findsOneWidget);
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
