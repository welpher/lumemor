import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/browse/browse_page.dart';
import 'package:lumemor/core/i18n.dart';
import 'package:lumemor/core/session.dart';
import 'package:lumemor/core/theme.dart';
import 'package:lumemor/repository/browse_models.dart';
import 'package:lumemor/repository/browse_repository.dart';
import 'package:lumemor/shell/capsule_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'support/fake_browse_repository.dart';
import 'support/harness.dart';

Future<void> _openBrowse(WidgetTester tester, String label) async {
  await openTab(tester, 'Me');
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Future<void> _select(WidgetTester tester, String id) async {
  await tester.longPress(find.byKey(ValueKey(id)));
  await tester.pumpAndSettle();
}

/// The loading/error faces need a frame before the list answers, so the page
/// is pumped directly (the full-app harness settles the future away).
Future<void> _pumpBrowsePage(
  WidgetTester tester, {
  required BrowseRepository repository,
  BrowseKind kind = BrowseKind.favorites,
}) async {
  await prepareTestEnvironment();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        browseRepositoryProvider.overrideWithValue(repository),
        thumbnailHeadersProvider.overrideWithValue(const {}),
        sessionProvider.overrideWithValue(testSession),
      ],
      child: LumemorI18nScope(
        i18n: LumemorI18n('en'),
        child: MaterialApp(
          theme: LumemorTheme.light(),
          home: LumemorBrowsePage(kind: kind),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('the me rows push the real favorites wall', (tester) async {
    await pumpLumemor(tester);
    await _openBrowse(tester, 'Favorites');

    expect(
      find.text('6 photos · the ones you starred, newest first'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('fav-01')), findsOneWidget);

    // Back returns to the me tab, not to a later sheet.
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Browse'), findsOneWidget);
  });

  testWidgets('favorites: unfavorite calls the contract and leaves the wall', (
    tester,
  ) async {
    final repository = FakeBrowseRepository();
    await pumpLumemor(tester, browse: repository);
    await _openBrowse(tester, 'Favorites');

    await _select(tester, 'fav-01');
    expect(find.text('1 selected'), findsOneWidget);
    await tester.tap(find.text('Unfavorite'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['unfavorite:fav-01']);
    expect(find.text('Removed 1 from favorites.'), findsOneWidget);
    expect(find.byKey(const ValueKey('fav-01')), findsNothing);
    expect(
      find.text('5 photos · the ones you starred, newest first'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('favorites: archive calls the batch and drops the row', (
    tester,
  ) async {
    final repository = FakeBrowseRepository();
    await pumpLumemor(tester, browse: repository);
    await _openBrowse(tester, 'Favorites');

    await _select(tester, 'fav-02');
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['archive:fav-02']);
    expect(find.text('Archived 1 photo.'), findsOneWidget);
    expect(find.byKey(const ValueKey('fav-02')), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('favorites: trash calls the batch and drops the row', (
    tester,
  ) async {
    final repository = FakeBrowseRepository();
    await pumpLumemor(tester, browse: repository);
    await _openBrowse(tester, 'Favorites');

    await _select(tester, 'fav-03');
    await tester.tap(find.text('Trash'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['trash:fav-03']);
    expect(find.text('Moved 1 photo to the trash.'), findsOneWidget);
    expect(find.byKey(const ValueKey('fav-03')), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('archive offers unarchive only, and it calls unhide', (
    tester,
  ) async {
    final repository = FakeBrowseRepository();
    await pumpLumemor(tester, browse: repository);
    await _openBrowse(tester, 'Archive');
    expect(
      find.text('6 photos · out of the timeline, out of everyone\'s sight'),
      findsOneWidget,
    );

    await _select(tester, 'arc-01');

    final capsule = find.byType(LumemorActionCapsule);
    expect(
      find.descendant(of: capsule, matching: find.text('Unarchive')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: capsule, matching: find.text('Restore')),
      findsNothing,
    );
    expect(
      find.descendant(of: capsule, matching: find.text('Delete forever')),
      findsNothing,
    );

    await tester.tap(find.text('Unarchive'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['unarchive:arc-01']);
    expect(find.text('Unarchived 1 photo.'), findsOneWidget);
    expect(find.byKey(const ValueKey('arc-01')), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('trash: the subtitle and the badge share the retention window', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openBrowse(tester, 'Trash');

    expect(
      find.text('9 photos · cleared automatically in 30 days'),
      findsOneWidget,
    );
    expect(find.text('29 days left'), findsOneWidget);
    expect(find.text('1 days left'), findsOneWidget);
  });

  testWidgets('trash: restore calls /trash/batch and leaves the row', (
    tester,
  ) async {
    final repository = FakeBrowseRepository();
    await pumpLumemor(tester, browse: repository);
    await _openBrowse(tester, 'Trash');

    await _select(tester, 'trash-01');
    final capsule = find.byType(LumemorActionCapsule);
    expect(
      find.descendant(of: capsule, matching: find.text('Restore')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: capsule, matching: find.text('Delete forever')),
      findsOneWidget,
    );

    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['restore:trash-01']);
    expect(find.text('Restored 1.'), findsOneWidget);
    expect(find.byKey(const ValueKey('trash-01')), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('permanent delete: cancel makes zero calls', (tester) async {
    final repository = FakeBrowseRepository();
    await pumpLumemor(tester, browse: repository);
    await _openBrowse(tester, 'Trash');

    await _select(tester, 'trash-02');
    await tester.tap(find.text('Delete forever'));
    await tester.pumpAndSettle();

    expect(find.text('Delete permanently?'), findsOneWidget);
    expect(
      find.text(
        'This permanently deletes the 1 selected photos and their files. '
        'This cannot be undone.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(TextButton, 'Cancel').last);
    await tester.pumpAndSettle();

    expect(repository.calls, isEmpty);
    expect(find.byKey(const ValueKey('trash-02')), findsOneWidget);
  });

  testWidgets('permanent delete: confirm calls /trash/batch delete', (
    tester,
  ) async {
    final repository = FakeBrowseRepository();
    await pumpLumemor(tester, browse: repository);
    await _openBrowse(tester, 'Trash');

    await _select(tester, 'trash-02');
    await tester.tap(find.text('Delete forever'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Delete forever'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['delete:trash-02']);
    expect(find.text('Deleted 1 permanently.'), findsOneWidget);
    expect(find.byKey(const ValueKey('trash-02')), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  test('the trash countdown is whole days, counted up, floored at one', () {
    final now = DateTime(2026, 12, 2, 12);

    // Trashed moments ago: the full window.
    expect(trashDaysLeft(deletedAt: now, retentionDays: 30, now: now), 30);
    // Half a day in: still 30 whole days left (rounded up).
    expect(
      trashDaysLeft(
        deletedAt: now.subtract(const Duration(hours: 12)),
        retentionDays: 30,
        now: now,
      ),
      30,
    );
    // Exactly one day in: 29.
    expect(
      trashDaysLeft(
        deletedAt: now.subtract(const Duration(days: 1)),
        retentionDays: 30,
        now: now,
      ),
      29,
    );
    // Half a day from expiry: the pin never renders a 0.
    expect(
      trashDaysLeft(
        deletedAt: now.subtract(const Duration(days: 29, hours: 12)),
        retentionDays: 30,
        now: now,
      ),
      1,
    );
    // Past the window: still the floor of one while the row waits for the job.
    expect(
      trashDaysLeft(
        deletedAt: now.subtract(const Duration(days: 40)),
        retentionDays: 30,
        now: now,
      ),
      1,
    );
  });

  testWidgets('favorites empty state uses the desktop keys', (tester) async {
    final repository = FakeBrowseRepository(
      favorites: const BrowseData(items: []),
    );
    await pumpLumemor(tester, browse: repository);
    await _openBrowse(tester, 'Favorites');

    expect(
      find.text('0 photos · the ones you starred, newest first'),
      findsOneWidget,
    );
    expect(find.text('No favorites yet'), findsOneWidget);
    expect(find.text('Star a photo and it lands here.'), findsOneWidget);
  });

  testWidgets('archive empty state uses the desktop keys', (tester) async {
    final repository = FakeBrowseRepository(
      archived: const BrowseData(items: []),
    );
    await pumpLumemor(tester, browse: repository);
    await _openBrowse(tester, 'Archive');

    expect(find.text('Nothing archived'), findsOneWidget);
  });

  testWidgets('trash empty state uses the desktop keys', (tester) async {
    final repository = FakeBrowseRepository(
      trash: const BrowseData(items: [], retentionDays: 30),
    );
    await pumpLumemor(tester, browse: repository);
    await _openBrowse(tester, 'Trash');

    expect(find.text('The trash is empty'), findsOneWidget);
    expect(
      find.text('Deleted photos stay here until their retention runs out.'),
      findsOneWidget,
    );
  });

  testWidgets('loading shows the wall loading line', (tester) async {
    final hold = Completer<void>();
    final repository = FakeBrowseRepository(hold: hold);
    await _pumpBrowsePage(tester, repository: repository);

    await tester.pump();
    expect(find.text('Loading your favorites…'), findsOneWidget);

    hold.complete();
    await tester.pumpAndSettle();
    expect(
      find.text('6 photos · the ones you starred, newest first'),
      findsOneWidget,
    );
  });

  testWidgets('an error offers a retry that re-reads the wall', (tester) async {
    final repository = FakeBrowseRepository(error: StateError('offline'));
    await _pumpBrowsePage(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);

    repository.error = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('fav-01')), findsOneWidget);
  });
}
