import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/i18n.dart';
import 'core/theme_preference.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final preferences = await SharedPreferences.getInstance();
  final locale = LumemorI18n.resolve(
    WidgetsBinding.instance.platformDispatcher.locale,
  );

  runApp(
    ProviderScope(
      overrides: [
        themeStoreProvider.overrideWithValue(
          PreferencesThemeStore(preferences),
        ),
      ],
      child: LumemorApp(locale: locale),
    ),
  );
}
