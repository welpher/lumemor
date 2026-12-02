import 'package:flutter/foundation.dart';

/// One city of `GET /places`: the caller's own visible asset count, the
/// GeoNames point the heat map draws, the capture span the row prints and the
/// (up to) four cover candidates the row's mosaic shows.
@immutable
class PlaceCity {
  const PlaceCity({
    required this.placeId,
    required this.name,
    required this.country,
    required this.assetCount,
    required this.latitude,
    required this.longitude,
    required this.takenAtFrom,
    required this.takenAtTo,
    this.coverUrls = const [],
  });

  final int placeId;
  final String name;

  /// The ISO 3166-1 alpha-2 code. The contract leaves the display name to the
  /// client's own locale table; the app has none, so the code is the honest
  /// label (the web's own documented fallback for a host without region data).
  final String country;

  final int assetCount;
  final double latitude;
  final double longitude;
  final DateTime takenAtFrom;
  final DateTime takenAtTo;
  final List<String?> coverUrls;

  int get yearFrom => takenAtFrom.toUtc().year;
  int get yearTo => takenAtTo.toUtc().year;
}

/// The key of one city wall: the place and the locale its names join at.
@immutable
class CityWallRequest {
  const CityWallRequest({required this.placeId, required this.locale});

  final int placeId;
  final String locale;

  @override
  bool operator ==(Object other) =>
      other is CityWallRequest &&
      other.placeId == placeId &&
      other.locale == locale;

  @override
  int get hashCode => Object.hash(placeId, locale);
}

/// The places page's head line: the counts it can derive honestly from the
/// listing it just loaded (the contract carries no total of its own).
@immutable
class PlacesOverview {
  const PlacesOverview({
    required this.cities,
    required this.photos,
    required this.countries,
  });

  final int cities;
  final int photos;
  final int countries;

  factory PlacesOverview.of(Iterable<PlaceCity> cities) {
    final list = cities.toList(growable: false);
    return PlacesOverview(
      cities: list.length,
      photos: list.fold(0, (sum, city) => sum + city.assetCount),
      countries: {for (final city in list) city.country}.length,
    );
  }
}
