import 'package:lumemor/repository/places_models.dart';
import 'package:lumemor/repository/places_repository.dart';
import 'package:lumemor/repository/timeline_models.dart';

/// The places surface's data seam in widget/golden tests: a fixed city listing
/// (both locales) and one wall per city.
class FakePlacesRepository implements PlacesRepository {
  FakePlacesRepository({
    List<PlaceCity>? listing,
    Map<int, List<PhotoAsset>>? walls,
    this.error,
  }) : listing = [...?listing],
       walls = {...?walls};

  final List<PlaceCity> listing;
  final Map<int, List<PhotoAsset>> walls;

  /// When set, every read throws it -- the page's error face.
  Object? error;

  /// Every read, in order: `cities:<locale>` and `wall:<placeId>:<locale>`.
  final List<String> calls = [];

  @override
  Future<List<PlaceCity>> cities({required String locale}) async {
    calls.add('cities:$locale');
    final failure = error;
    if (failure != null) throw failure;
    return List.unmodifiable(listing);
  }

  @override
  Future<List<PhotoAsset>> cityWall(
    int placeId, {
    required String locale,
  }) async {
    calls.add('wall:$placeId:$locale');
    final failure = error;
    if (failure != null) throw failure;
    return List.unmodifiable(walls[placeId] ?? const <PhotoAsset>[]);
  }
}

/// The places fixture: three cities, one of them one-year, and Qingdao's wall.
FakePlacesRepository samplePlacesRepository() {
  PlaceCity city(
    int id,
    String name,
    String country,
    int count,
    double lat,
    double lon,
    int from,
    int to,
  ) => PlaceCity(
    placeId: id,
    name: name,
    country: country,
    assetCount: count,
    latitude: lat,
    longitude: lon,
    takenAtFrom: DateTime(from, 8, 9, 18, 42),
    takenAtTo: DateTime(to, 8, 9, 18, 42),
    coverUrls: [
      'https://fixture.invalid/$id-1',
      'https://fixture.invalid/$id-2',
      'https://fixture.invalid/$id-3',
      'https://fixture.invalid/$id-4',
    ],
  );

  final cities = [
    city(1816670, 'Qingdao', 'CN', 93, 36.0671, 120.3826, 2019, 2026),
    city(1796236, 'Shanghai', 'CN', 41, 31.2222, 121.4581, 2024, 2024),
    city(2988507, 'Paris', 'FR', 12, 48.8534, 2.3488, 2023, 2025),
  ];

  PhotoAsset asset(String id, int day) =>
      PhotoAsset(id: id, takenAt: DateTime(2026, 8, day, 9, 41));

  return FakePlacesRepository(
    listing: cities,
    walls: {
      1816670: [
        asset('qd-1', 9),
        asset('qd-2', 8),
        asset('qd-3', 7),
        asset('qd-4', 6),
        asset('qd-5', 5),
      ],
    },
  );
}
