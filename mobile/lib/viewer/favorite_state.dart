import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The viewer's favourite edits, per asset, for the life of the signed
/// session.
///
/// The timeline payload is the account's data, not the viewer's to
/// rewrite: a toggle there would invalidate the page's pagination for a
/// per-user flag. The viewer therefore records what the user just
/// changed, and both its seed and its swipe reseed consult this table
/// first -- walking to the next photo and back, or leaving the viewer
/// and returning, shows the change instead of the stale payload value.
/// The session boundary clears it: it belongs to the account that left.
class FavoriteOverrides extends Notifier<Map<String, bool>> {
  @override
  Map<String, bool> build() => const {};

  void set(String assetId, bool value) {
    state = {...state, assetId: value};
  }

  /// The flag one asset shows: this session's edit when there is one,
  /// the payload's value otherwise.
  bool flagOf(String assetId, bool stored) => state[assetId] ?? stored;
}

final favoriteOverridesProvider =
    NotifierProvider<FavoriteOverrides, Map<String, bool>>(
      FavoriteOverrides.new,
    );
