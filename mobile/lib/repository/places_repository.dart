import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/session.dart';
import 'api_places_repository.dart';
import 'places_models.dart';
import 'timeline_models.dart';

/// The places surface's data seam (§7.11): the city listing (name, count,
/// years, cover candidates) and one city's photo wall.
///
/// The city wall is the contract's `GET /search` narrowed to `placeIds` --
/// the search endpoint's own place filter is the only operation the contract
/// carries for "this city's photos", so no second path is invented.
abstract interface class PlacesRepository {
  Future<List<PlaceCity>> cities({required String locale});

  Future<List<PhotoAsset>> cityWall(int placeId, {required String locale});
}

/// The no-session answer: no cities, no walls.
class EmptyPlacesRepository implements PlacesRepository {
  const EmptyPlacesRepository();

  @override
  Future<List<PlaceCity>> cities({required String locale}) async => const [];

  @override
  Future<List<PhotoAsset>> cityWall(
    int placeId, {
    required String locale,
  }) async => const [];
}

final placesRepositoryProvider = Provider<PlacesRepository>((ref) {
  final session = ref.watch(sessionProvider);
  if (!session.isConfigured) return const EmptyPlacesRepository();
  return ApiPlacesRepository(
    session: session,
    hooks: ref.watch(apiHooksProvider),
  );
});

/// The caller's cities, keyed by display locale (the contract joins the name
/// at the request's locale).
final placeCitiesProvider = FutureProvider.family<List<PlaceCity>, String>(
  (ref, locale) => ref.watch(placesRepositoryProvider).cities(locale: locale),
);

/// One city's wall, keyed by the place and the name locale.
final cityWallProvider =
    FutureProvider.family<List<PhotoAsset>, CityWallRequest>(
      (ref, request) => ref
          .watch(placesRepositoryProvider)
          .cityWall(request.placeId, locale: request.locale),
    );
