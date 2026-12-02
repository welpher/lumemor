import 'package:lumemor/repository/search_models.dart';
import 'package:lumemor/repository/search_repository.dart';
import 'package:lumemor/repository/timeline_models.dart';

/// The search surface's data seam in widget/golden tests: a fixed recent wall
/// and one result set per query, plus a record of the requests.
class FakeSearchRepository implements SearchRepository {
  FakeSearchRepository({
    List<PhotoAsset>? recent,
    Map<String, List<PhotoAsset>>? results,
    List<String>? vocabulary,
    this.error,
  }) : recent = [...?recent],
       results = {...?results},
       vocabulary = [...?vocabulary];

  final List<PhotoAsset> recent;
  final Map<String, List<PhotoAsset>> results;

  /// The empty query's one-tap words: the fixture's tag vocabulary.
  final List<String> vocabulary;

  /// When set, every search throws it -- the page's error face.
  Object? error;

  /// Every request, in order.
  final List<SearchRequest> calls = [];

  @override
  Future<SearchPageData> search(SearchRequest request, {String? cursor}) async {
    calls.add(request);
    final failure = error;
    if (failure != null) throw failure;
    if (request.isBrowse) {
      return SearchPageData(items: List.unmodifiable(recent));
    }
    final items = results[request.query.trim()] ?? const <PhotoAsset>[];
    return SearchPageData(items: List.unmodifiable(items));
  }

  @override
  Future<List<String>> suggestions() async {
    final failure = error;
    if (failure != null) throw failure;
    return List.unmodifiable(vocabulary);
  }
}

/// The search fixture: a recent wall of six photos (one Live Photo, one video)
/// and two queries -- one with results, one without.
FakeSearchRepository sampleSearchRepository() {
  PhotoAsset asset(
    String id,
    int day, {
    bool live = false,
    bool video = false,
  }) => PhotoAsset(
    id: id,
    takenAt: DateTime(2026, 11, day, 9, 41),
    isLivePhoto: live,
    isVideo: video,
  );

  final recent = [
    asset('near-1', 9),
    asset('near-2', 8, live: true),
    asset('near-3', 7),
    asset('near-4', 6, video: true),
    asset('near-5', 5),
    asset('near-6', 4),
  ];

  return FakeSearchRepository(
    recent: recent,
    results: {'beach': recent, '海边': recent.take(3).toList()},
    vocabulary: const ['grandma', 'beach', 'Qingdao'],
  );
}
