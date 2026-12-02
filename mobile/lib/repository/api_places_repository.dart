import '../core/session.dart';
import 'api_client.dart';
import 'places_models.dart';
import 'places_repository.dart';
import 'timeline_models.dart';

/// The places surface over the HTTP client: the city listing and each city's
/// wall (the search endpoint's place filter).
class ApiPlacesRepository implements PlacesRepository {
  ApiPlacesRepository({
    required Session session,
    ApiHooks hooks = const ApiHooks(),
  }) : _client = LumemorApiClient(session, hooks: hooks);

  final LumemorApiClient _client;

  @override
  Future<List<PlaceCity>> cities({required String locale}) =>
      _client.fetchPlaceCities(locale: locale);

  @override
  Future<List<PhotoAsset>> cityWall(int placeId, {required String locale}) =>
      _client.fetchPlaceWall(placeId, locale: locale);
}
