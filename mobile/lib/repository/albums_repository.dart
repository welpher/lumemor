import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/session.dart';
import 'albums_models.dart';
import 'api_albums_repository.dart';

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
