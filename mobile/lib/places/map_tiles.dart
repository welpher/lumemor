import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The map's optional base layer (§6/§7.11).
///
/// The heat is drawn from the caller's own data and is the map's subject; the
/// tiles are a base layer an engine paints under it. The design asks the
/// surface to say so when the base layer cannot be drawn -- and only then:
/// the sentence promises the heat is still there, which is true either way,
/// and never that anything on the map can be tapped (nothing can).
enum MapTilesState {
  /// Nothing to report: no engine in this build draws tiles, so the map makes
  /// no claim about them. When the engine lands it reports through this same
  /// seam and its failures show the line.
  silent,

  /// The base layer cannot be drawn: the surface shows the degradation line
  /// and keeps the heat exactly as it was.
  unavailable,
}

/// The build-time switch until the engine reports for real:
/// `--dart-define=LUMEMOR_MAP_TILES=unavailable` forces the degradation line
/// (how a build or a golden walk-through exercises it), `available` forces it
/// off, and unset is the `silent` default.
final mapTilesProvider = Provider<MapTilesState>((ref) {
  const override = String.fromEnvironment('LUMEMOR_MAP_TILES');
  return override == 'unavailable'
      ? MapTilesState.unavailable
      : MapTilesState.silent;
});
