import 'dart:async';

import 'package:lumemor/repository/browse_models.dart';
import 'package:lumemor/repository/browse_repository.dart';
import 'package:lumemor/repository/timeline_models.dart';

/// The browse walls' test seam: deterministic pages, a record of the batch
/// calls, and the same "the moved rows leave this wall" behavior the server
/// gives. [hold] keeps a list request pending so a test can see the loading
/// face; [error] makes every list request throw.
class FakeBrowseRepository implements BrowseRepository {
  FakeBrowseRepository({
    BrowseData? favorites,
    BrowseData? archived,
    BrowseData? trash,
    this.hold,
    this.error,
  }) : favoritesData = favorites ?? sampleFavorites(),
       archivedData = archived ?? sampleArchived(),
       trashData = trash ?? sampleTrash();

  BrowseData favoritesData;
  BrowseData archivedData;
  BrowseData trashData;
  Completer<void>? hold;
  Object? error;
  final List<String> calls = [];

  Future<BrowseData> _answer(BrowseData data) async {
    final gate = hold;
    if (gate != null) await gate.future;
    final failure = error;
    if (failure != null) throw failure;
    return data;
  }

  @override
  Future<BrowseData> favorites() => _answer(favoritesData);

  @override
  Future<BrowseData> archived() => _answer(archivedData);

  @override
  Future<BrowseData> trash() => _answer(trashData);

  @override
  Future<void> unfavorite(Iterable<String> ids) async {
    calls.add('unfavorite:${ids.join(',')}');
    favoritesData = _without(favoritesData, ids);
  }

  @override
  Future<void> archive(Iterable<String> ids) async {
    calls.add('archive:${ids.join(',')}');
    favoritesData = _without(favoritesData, ids);
  }

  @override
  Future<void> unarchive(Iterable<String> ids) async {
    calls.add('unarchive:${ids.join(',')}');
    archivedData = _without(archivedData, ids);
  }

  @override
  Future<void> trashAssets(Iterable<String> ids) async {
    calls.add('trash:${ids.join(',')}');
    favoritesData = _without(favoritesData, ids);
  }

  @override
  Future<void> restore(Iterable<String> ids) async {
    calls.add('restore:${ids.join(',')}');
    trashData = _without(trashData, ids);
  }

  @override
  Future<void> deletePermanently(Iterable<String> ids) async {
    calls.add('delete:${ids.join(',')}');
    trashData = _without(trashData, ids);
  }

  BrowseData _without(BrowseData data, Iterable<String> ids) {
    final removed = ids.toSet();
    return BrowseData(
      retentionDays: data.retentionDays,
      items: [
        for (final item in data.items)
          if (!removed.contains(item.asset.id)) item,
      ],
    );
  }
}

PhotoAsset _asset(String id, DateTime takenAt, {bool live = false}) =>
    PhotoAsset(
      id: id,
      takenAt: takenAt,
      isLivePhoto: live,
      liveVideoId: live ? '$id-live' : null,
      isFavorite: true,
    );

/// The favorites wall: six starred photos, newest first.
BrowseData sampleFavorites() => BrowseData(
  items: [
    for (final entry in [
      ('fav-01', DateTime(2026, 11, 20, 9, 41), true),
      ('fav-02', DateTime(2026, 11, 12, 15, 3), false),
      ('fav-03', DateTime(2026, 10, 30, 18, 22), false),
      ('fav-04', DateTime(2026, 10, 13, 12, 30), true),
      ('fav-05', DateTime(2026, 9, 2, 8, 15), false),
      ('fav-06', DateTime(2026, 8, 18, 19, 44), false),
    ])
      BrowseItem(asset: _asset(entry.$1, entry.$2, live: entry.$3)),
  ],
);

/// The archive wall: six photos out of the timeline.
BrowseData sampleArchived() => BrowseData(
  items: [
    for (final entry in [
      ('arc-01', DateTime(2026, 11, 18, 10, 2), false),
      ('arc-02', DateTime(2026, 11, 9, 16, 37), false),
      ('arc-03', DateTime(2026, 10, 26, 9, 12), true),
      ('arc-04', DateTime(2026, 10, 4, 14, 8), false),
      ('arc-05', DateTime(2026, 8, 30, 11, 50), false),
      ('arc-06', DateTime(2026, 7, 21, 17, 26), false),
    ])
      BrowseItem(asset: _asset(entry.$1, entry.$2, live: entry.$3)),
  ],
);

/// The trash wall: nine photos with their countdowns under a 30-day window.
BrowseData sampleTrash() => BrowseData(
  retentionDays: 30,
  items: [
    for (final entry in [
      ('trash-01', DateTime(2026, 11, 30, 9, 41), 29),
      ('trash-02', DateTime(2026, 11, 28, 15, 3), 27),
      ('trash-03', DateTime(2026, 11, 24, 18, 22), 23),
      ('trash-04', DateTime(2026, 11, 20, 12, 30), 19),
      ('trash-05', DateTime(2026, 11, 16, 8, 15), 15),
      ('trash-06', DateTime(2026, 11, 12, 19, 44), 11),
      ('trash-07', DateTime(2026, 11, 8, 10, 2), 7),
      ('trash-08', DateTime(2026, 11, 4, 16, 37), 3),
      ('trash-09', DateTime(2026, 11, 2, 9, 12), 1),
    ])
      BrowseItem(asset: _asset(entry.$1, entry.$2), daysLeft: entry.$3),
  ],
);
