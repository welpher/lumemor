import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/core/theme_preference.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the preference starts at system and persists the web values', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final store = PreferencesThemeStore(preferences);
    final container = ProviderContainer(
      overrides: [themeStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);

    expect(container.read(themePreferenceProvider), ThemePreference.system);
    await container
        .read(themePreferenceProvider.notifier)
        .set(ThemePreference.dark);
    expect(container.read(themePreferenceProvider), ThemePreference.dark);
    expect(preferences.getString('lumemor:theme'), 'dark');

    await container
        .read(themePreferenceProvider.notifier)
        .set(ThemePreference.light);
    expect(preferences.getString('lumemor:theme'), 'light');
  });

  test('a stored value wins at startup', () async {
    SharedPreferences.setMockInitialValues({'lumemor:theme': 'dark'});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        themeStoreProvider.overrideWithValue(
          PreferencesThemeStore(preferences),
        ),
      ],
    );
    addTearDown(container.dispose);
    expect(container.read(themePreferenceProvider), ThemePreference.dark);
  });

  test('an unknown stored value falls back to system', () async {
    SharedPreferences.setMockInitialValues({'lumemor:theme': 'sepia'});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        themeStoreProvider.overrideWithValue(
          PreferencesThemeStore(preferences),
        ),
      ],
    );
    addTearDown(container.dispose);
    expect(container.read(themePreferenceProvider), ThemePreference.system);
  });
}
