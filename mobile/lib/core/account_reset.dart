import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../search/recent_searches.dart';
import '../timeline/selection.dart';
import '../viewer/favorite_state.dart';

/// The session boundary's reset: every module-level store that belongs
/// to the account that just left.
///
/// The session controller calls it from both exits -- the deliberate
/// sign-out and the 401 expiry -- so the next account on this phone
/// opens on its own state: no selection set to act on, no previous
/// account's search words, no leftover favourite edits. Invalidation
/// rebuilds each notifier, which is its own empty state; repeated
/// calls (a 401 storm) are harmless.
void resetAccountState(Ref ref) {
  ref.invalidate(selectionProvider);
  ref.invalidate(recentSearchesProvider);
  ref.invalidate(favoriteOverridesProvider);
}
