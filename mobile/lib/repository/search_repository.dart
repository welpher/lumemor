import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/session.dart';
import 'api_search_repository.dart';
import 'search_models.dart';

/// The search surface's data seam: the API implementation for a configured dev
/// session, the empty one otherwise, and a fake in widget/golden tests.
///
/// The contract's `GET /search` is one call for both paths: the text box
/// drives the substring and semantic paths, and a query of fewer than two
/// characters is the pure filter browse (§7.10's "empty query = recent").
abstract interface class SearchRepository {
  Future<SearchPageData> search(SearchRequest request, {String? cursor});

  /// The one-tap words the empty query offers under "search by meaning"
  /// (§7.10): the caller's own tag vocabulary. The tag names ARE the words
  /// the family uses, and a tap runs them through the same merged search --
  /// no example phrasing is invented for the empty state.
  Future<List<String>> suggestions();
}

/// The no-session answer: no matches, and the empty state's own words.
class EmptySearchRepository implements SearchRepository {
  const EmptySearchRepository();

  @override
  Future<SearchPageData> search(
    SearchRequest request, {
    String? cursor,
  }) async => const SearchPageData(items: []);

  @override
  Future<List<String>> suggestions() async => const [];
}

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  final session = ref.watch(sessionProvider);
  if (!session.isConfigured) return const EmptySearchRepository();
  return ApiSearchRepository(
    session: session,
    hooks: ref.watch(apiHooksProvider),
  );
});

/// One page of results per request value. The search page reads the page for
/// its current query; paging is keyed by the same request plus a cursor in a
/// later block (the contract carries the cursor, this slice shows the first
/// page -- the timeline's own known limit).
final searchResultsProvider =
    FutureProvider.family<SearchPageData, SearchRequest>(
      (ref, request) => ref.watch(searchRepositoryProvider).search(request),
    );

/// The empty query's suggestion words. It is one bounded document (a family's
/// tag vocabulary), so it is read while the empty query is on screen and the
/// page never blocks on it: no rows simply means no second group.
final searchSuggestionsProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(searchRepositoryProvider).suggestions(),
);
