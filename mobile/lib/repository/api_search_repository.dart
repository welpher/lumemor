import '../core/session.dart';
import 'api_client.dart';
import 'search_models.dart';
import 'search_repository.dart';

/// The search surface over the HTTP client: one call per request, mapped onto
/// the app's small page model.
class ApiSearchRepository implements SearchRepository {
  ApiSearchRepository({
    required Session session,
    ApiHooks hooks = const ApiHooks(),
  }) : _client = LumemorApiClient(session, hooks: hooks);

  final LumemorApiClient _client;

  @override
  Future<SearchPageData> search(SearchRequest request, {String? cursor}) =>
      _client.search(request, cursor: cursor);

  @override
  Future<List<String>> suggestions() => _client.fetchSearchSuggestions();
}
