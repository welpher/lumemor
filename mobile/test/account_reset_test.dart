import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/core/session.dart';
import 'package:lumemor/core/session_controller.dart';
import 'package:lumemor/core/session_store.dart';
import 'package:lumemor/search/recent_searches.dart';
import 'package:lumemor/timeline/selection.dart';
import 'package:lumemor/viewer/favorite_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('signing out clears every account-scoped store', () async {
    final container = ProviderContainer(
      overrides: [
        initialSessionProvider.overrideWithValue(
          const Session(baseUrl: 'http://10.0.0.2:2284', token: 'token'),
        ),
        sessionStoreProvider.overrideWithValue(MemorySessionStore()),
        sessionRevokerProvider.overrideWithValue((_) async {}),
      ],
    );
    addTearDown(container.dispose);

    container.read(selectionProvider.notifier).include('a1');
    container.read(recentSearchesProvider.notifier).add('beach');
    container.read(favoriteOverridesProvider.notifier).set('a1', true);

    await container.read(sessionControllerProvider.notifier).signOut();

    // The next account on this phone opens on its own state: no
    // selection to act on, no previous account's search words, no
    // leftover favourite edits.
    expect(container.read(selectionProvider), isEmpty);
    expect(container.read(recentSearchesProvider), isEmpty);
    expect(container.read(favoriteOverridesProvider), isEmpty);
  });
}
