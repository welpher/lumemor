import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/repository/albums_models.dart';
import 'package:lumemor/repository/albums_repository.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_albums_repository.dart';
import 'support/fake_timeline_repository.dart';
import 'support/harness.dart';

Future<void> _openAlbums(WidgetTester tester) async {
  await tester.tap(find.text('Albums'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the wall groups own and shared cards with their marks', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openAlbums(tester);

    expect(find.text('My albums'), findsOneWidget);
    expect(find.text('Shared with me'), findsOneWidget);
    // The sync card renders the localized display name, never "Sync".
    expect(find.text('My photos'), findsOneWidget);
    expect(find.text('Sync'), findsNothing);
    // A shared card names its owner; a viewer's card is read-only.
    expect(find.textContaining('Shared by Mom'), findsOneWidget);
    expect(find.text('Read-only'), findsNWidgets(2));
    // An excluded directory album carries the badge.
    expect(find.text('Not in timeline'), findsOneWidget);
    // The app never offers an album management action.
    expect(find.byIcon(Icons.add), findsNothing);
    expect(find.byIcon(Icons.more_horiz), findsNothing);
  });

  testWidgets('an empty wall uses the mobile empty sentence', (tester) async {
    await pumpLumemor(tester, albums: FakeAlbumsRepository());
    await _openAlbums(tester);

    expect(find.text('No albums yet'), findsOneWidget);
    expect(
      find.text(
        'Albums are created in the web app or the admin panel; once they '
        'exist, you can browse them here.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the detail writes the permission line under the title', (
    tester,
  ) async {
    await pumpLumemor(tester);
    await _openAlbums(tester);
    await tester.tap(find.text('Spring Festival 2026'));
    await tester.pumpAndSettle();

    expect(find.text('24 photos'), findsOneWidget);
    expect(find.byType(IconButton), findsOneWidget); // back only
    expect(find.byIcon(Icons.more_horiz), findsNothing);
  });

  testWidgets('a read-only shared album says so on its detail', (tester) async {
    await pumpLumemor(tester);
    await _openAlbums(tester);
    await tester.tap(find.text("Mom's garden"));
    await tester.pumpAndSettle();

    expect(find.text('64 photos · Shared by Mom · Read-only'), findsOneWidget);
  });

  testWidgets('long press selects, and favorite acts on the photos', (
    tester,
  ) async {
    final timeline = FakeTimelineRepository(sampleTimeline());
    await pumpLumemor(tester, repository: timeline);
    await _openAlbums(tester);
    await tester.tap(find.text('Spring Festival 2026'));
    await tester.pumpAndSettle();

    final tile = find.byKey(const ValueKey('spring-0'));
    final gesture = await tester.startGesture(tester.getCenter(tile));
    await tester.pump(const Duration(milliseconds: 430));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.text('1 selected'), findsOneWidget);
    await tester.tap(find.text('Favorite'));
    await tester.pumpAndSettle();

    expect(timeline.calls, contains('favorite:spring-0'));
    expect(find.text('Favorited 1 photo.'), findsOneWidget);
    expect(find.text('1 selected'), findsNothing);
  });

  testWidgets('archive and trash use the same echoes as the timeline', (
    tester,
  ) async {
    final timeline = FakeTimelineRepository(sampleTimeline());
    await pumpLumemor(tester, repository: timeline);
    await _openAlbums(tester);
    await tester.tap(find.text('Spring Festival 2026'));
    await tester.pumpAndSettle();

    Future<void> selectFirst() async {
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const ValueKey('spring-0'))),
      );
      await tester.pump(const Duration(milliseconds: 430));
      await gesture.up();
      await tester.pumpAndSettle();
    }

    await selectFirst();
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(timeline.calls, contains('archive:spring-0'));
    expect(find.text('Archived 1 photo.'), findsOneWidget);

    await selectFirst();
    await tester.tap(find.text('Trash'));
    await tester.pumpAndSettle();
    expect(timeline.calls, contains('trash:spring-0'));
    expect(find.text('Moved 1 photo to the trash.'), findsOneWidget);
  });

  testWidgets('the album wall has no retry-less error face', (tester) async {
    await pumpLumemor(tester, albums: _FailingAlbumsRepository());
    await _openAlbums(tester);

    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);
  });
}

class _FailingAlbumsRepository implements AlbumsRepository {
  @override
  Future<List<AlbumSummaryData>> albums() async => throw StateError('boom');

  @override
  Future<AlbumDetailData> album(String albumId, {String? cursor}) async =>
      throw StateError('boom');
}
