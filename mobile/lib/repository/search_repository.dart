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
}

/// The no-session answer: no matches, and the empty state's own words.
class EmptySearchRepository implements SearchRepository {
  const EmptySearchRepository();

  @override
  Future<SearchPageData> search(
    SearchRequest request, {
    String? cursor,
  }) async => const SearchPageData(items: []);
}

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  final session = ref.watch(devSessionProvider);
  if (!session.isConfigured) return const EmptySearchRepository();
  return ApiSearchRepository(session: session);
});

/// One page of results per request value. The search page reads the page for
/// its current query; paging is keyed by the same request plus a cursor in a
/// later block (the contract carries the cursor, this slice shows the first
/// page -- the timeline's own known limit).
final searchResultsProvider =
    FutureProvider.family<SearchPageData, SearchRequest>(
      (ref, request) => ref.watch(searchRepositoryProvider).search(request),
    );
