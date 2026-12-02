import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/session.dart';
import 'albums_models.dart';
import 'api_albums_repository.dart';
import 'timeline_models.dart';

/// The album surfaces' data seam: the API implementation for a configured dev
/// session, the empty one otherwise, and a fake in widget/golden tests.
///
/// READ-ONLY BY DESIGN (§7.5): the phone lists albums and one album's photos;
/// creating, editing, covering, sharing and removing members all live in the
/// web app and the admin panel.
abstract interface class AlbumsRepository {
  Future<List<AlbumSummaryData>> albums();

  Future<AlbumDetailData> album(String albumId, {String? cursor});
}

/// The no-session answer: the wall is empty, exactly as before pairing.
class EmptyAlbumsRepository implements AlbumsRepository {
  const EmptyAlbumsRepository();

  @override
  Future<List<AlbumSummaryData>> albums() async => const [];

  @override
  Future<AlbumDetailData> album(String albumId, {String? cursor}) async =>
      const AlbumDetailData(id: '', itemCount: 0, photoCount: 0, items: []);
}

final albumsRepositoryProvider = Provider<AlbumsRepository>((ref) {
  final session = ref.watch(sessionProvider);
  if (!session.isConfigured) return const EmptyAlbumsRepository();
  return ApiAlbumsRepository(
    session: session,
    hooks: ref.watch(apiHooksProvider),
  );
});

/// The caller's album wall, own group then shared group.
final albumsProvider = FutureProvider<List<AlbumSummaryData>>(
  (ref) => ref.watch(albumsRepositoryProvider).albums(),
);

/// One album's first member page.
final albumProvider = FutureProvider.family<AlbumDetailData, String>(
  (ref, albumId) => ref.watch(albumsRepositoryProvider).album(albumId),
);

/// One memory's EVERY photo.
///
/// A memory IS an album of type `memory`, and the timeline card's id is the
/// album id (`TimelineData.memories` is built from the same `AlbumSummary`
/// rows), so the player reads the album detail operation the album surfaces
/// already wrap -- no second endpoint. It follows the keyset pages to the last
/// one, because the player's counter and its segment per photo must agree with
/// the memory's total: a second page is a second reel, not a truncation.
final memoryProvider = FutureProvider.family<AlbumDetailData, String>((
  ref,
  memoryId,
) async {
  final repository = ref.watch(albumsRepositoryProvider);
  final items = <PhotoAsset>[];
  // The cursor walk is bounded: an empty cursor means "no more pages"
  // (the server treats "" as absent), and a cursor seen before ends the
  // walk instead of re-requesting the same page forever -- a malformed
  // or misordered page must not hang the player on its loading face.
  final seen = <String>{};
  String? cursor;
  var firstPage = true;
  var itemCount = 0;
  var photoCount = 0;
  do {
    final page = await repository.album(memoryId, cursor: cursor);
    if (firstPage) {
      itemCount = page.itemCount;
      photoCount = page.photoCount;
      firstPage = false;
    }
    items.addAll(page.items);
    final next = page.nextCursor;
    cursor = (next == null || next.isEmpty || !seen.add(next)) ? null : next;
  } while (cursor != null);
  return AlbumDetailData(
    id: memoryId,
    itemCount: itemCount,
    photoCount: photoCount,
    items: List.unmodifiable(items),
  );
});
