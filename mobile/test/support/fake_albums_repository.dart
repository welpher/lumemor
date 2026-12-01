import 'package:lumemor/repository/albums_models.dart';
import 'package:lumemor/repository/albums_repository.dart';
import 'package:lumemor/repository/timeline_models.dart';

/// The album surfaces' data seam in widget/golden tests: a fixed wall that
/// exercises every card face (own, shared with an owner, read-only, out of
/// the timeline) and one album's member page.
class FakeAlbumsRepository implements AlbumsRepository {
  FakeAlbumsRepository({
    List<AlbumSummaryData>? wall,
    Map<String, AlbumDetailData>? details,
  }) : wall = [...?wall],
       details = {...?details};

  final List<AlbumSummaryData> wall;
  final Map<String, AlbumDetailData> details;

  @override
  Future<List<AlbumSummaryData>> albums() async => List.unmodifiable(wall);

  @override
  Future<AlbumDetailData> album(String albumId, {String? cursor}) async =>
      details[albumId] ??
      const AlbumDetailData(id: '', itemCount: 0, photoCount: 0, items: []);
}

/// The albums fixture: the sync card, two memories, one excluded directory
/// album, and two shared cards (one read-only).
FakeAlbumsRepository sampleAlbumsRepository() {
  PhotoAsset asset(String id, DateTime takenAt) =>
      PhotoAsset(id: id, takenAt: takenAt);

  return FakeAlbumsRepository(
    wall: [
      AlbumSummaryData(
        id: 'album-sync',
        title: 'Sync',
        kind: AlbumKind.sync,
        role: AlbumRole.owner,
        isShared: false,
        coverAssetIds: const [],
        itemCount: 1284,
        photoCount: 1284,
        updatedAt: DateTime.utc(2026, 11, 30, 9),
      ),
      AlbumSummaryData(
        id: 'album-spring',
        title: 'Spring Festival 2026',
        kind: AlbumKind.memory,
        role: AlbumRole.owner,
        isShared: true,
        coverAssetIds: const [],
        itemCount: 24,
        photoCount: 24,
        updatedAt: DateTime.utc(2026, 11, 20, 9),
      ),
      AlbumSummaryData(
        id: 'album-sanya',
        title: 'Sanya',
        kind: AlbumKind.memory,
        role: AlbumRole.owner,
        isShared: false,
        coverAssetIds: const [],
        itemCount: 86,
        photoCount: 86,
        updatedAt: DateTime.utc(2026, 11, 19, 9),
      ),
      AlbumSummaryData(
        id: 'album-grandma',
        title: "Grandma's house",
        kind: AlbumKind.directory,
        role: AlbumRole.owner,
        isShared: false,
        coverAssetIds: const [],
        itemCount: 41,
        photoCount: 41,
        updatedAt: DateTime.utc(2026, 11, 18, 9),
        inTimeline: false,
      ),
      AlbumSummaryData(
        id: 'album-garden',
        title: "Mom's garden",
        kind: AlbumKind.memory,
        role: AlbumRole.viewer,
        isShared: true,
        coverAssetIds: const [],
        itemCount: 64,
        photoCount: 64,
        updatedAt: DateTime.utc(2026, 11, 17, 9),
        ownerName: 'Mom',
      ),
      AlbumSummaryData(
        id: 'album-school',
        title: 'First day of school',
        kind: AlbumKind.memory,
        role: AlbumRole.viewer,
        isShared: true,
        coverAssetIds: const [],
        itemCount: 12,
        photoCount: 12,
        updatedAt: DateTime.utc(2026, 11, 16, 9),
        ownerName: 'Grace',
      ),
    ],
    details: {
      'album-spring': AlbumDetailData(
        id: 'album-spring',
        itemCount: 24,
        photoCount: 24,
        items: [
          for (var index = 0; index < 18; index++)
            asset(
              'spring-$index',
              DateTime(2026, 2, 18 - index ~/ 3, 10, index),
            ),
        ],
      ),
      'album-garden': AlbumDetailData(
        id: 'album-garden',
        itemCount: 64,
        photoCount: 64,
        items: [
          for (var index = 0; index < 12; index++)
            asset('garden-$index', DateTime(2026, 5, 2, 9, index)),
        ],
      ),
    },
  );
}
