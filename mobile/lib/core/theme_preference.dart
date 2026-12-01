import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The three-way appearance preference, persisted under the web's key
/// (`lumemor:theme`) with the web's three values, so a dogfood pass finds
/// the same switch on both ends (§7.14).
enum ThemePreference {
  system('system'),
  light('light'),
  dark('dark');

  const ThemePreference(this.storedValue);

  final String storedValue;

  static ThemePreference fromStored(String? value) {
    for (final preference in ThemePreference.values) {
      if (preference.storedValue == value) return preference;
    }
    return ThemePreference.system;
  }

  ThemeMode get mode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };
}

/// The storage seam: production reads shared_preferences, tests read memory.
abstract interface class ThemeStore {
  String? read();

  Future<void> write(String value);
}

class MemoryThemeStore implements ThemeStore {
  MemoryThemeStore([this._value]);

  String? _value;

  @override
  String? read() => _value;

  @override
  Future<void> write(String value) async {
    _value = value;
  }
}

/// The web's storage key, verbatim.
const String themeStorageKey = 'lumemor:theme';

class PreferencesThemeStore implements ThemeStore {
  PreferencesThemeStore(this._preferences);

  final SharedPreferences _preferences;

  @override
  String? read() => _preferences.getString(themeStorageKey);

  @override
  Future<void> write(String value) =>
      _preferences.setString(themeStorageKey, value);
}

/// The store is overridden in `main` (preferences) and in tests (memory).
final themeStoreProvider = Provider<ThemeStore>(
  (ref) => throw UnimplementedError('themeStoreProvider must be overridden'),
);

class ThemeController extends Notifier<ThemePreference> {
  @override
  ThemePreference build() =>
      ThemePreference.fromStored(ref.read(themeStoreProvider).read());

  Future<void> set(ThemePreference preference) async {
    state = preference;
    await ref.read(themeStoreProvider).write(preference.storedValue);
  }
}

final themePreferenceProvider =
    NotifierProvider<ThemeController, ThemePreference>(ThemeController.new);

/// The theme-key contract, kept next to the controller for the tests.
@visibleForTesting
const List<String> themeStoredValues = ['system', 'light', 'dark'];
