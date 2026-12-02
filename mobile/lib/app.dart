import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/i18n.dart';
import 'core/i18n_catalog.g.dart';
import 'core/session.dart';
import 'core/theme.dart';
import 'core/theme_preference.dart';
import 'core/tokens.dart';
import 'pairing/pairing_page.dart';
import 'shell/app_shell.dart';

/// The app: tokens for both themes, the resolved locale, and the three-way
/// appearance preference under the web's `lumemor:theme` key.
class LumemorApp extends ConsumerWidget {
  const LumemorApp({super.key, required this.locale});

  final String locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final i18n = LumemorI18n(locale);
    final preference = ref.watch(themePreferenceProvider);

    return LumemorI18nScope(
      i18n: i18n,
      child: MaterialApp(
        title: i18n.t('app_name'),
        debugShowCheckedModeBanner: false,
        theme: LumemorTheme.light(),
        darkTheme: LumemorTheme.dark(),
        themeMode: preference.mode,
        locale: LumemorI18n.toLocale(locale),
        supportedLocales: [
          for (final supported in kLumemorLocales)
            LumemorI18n.toLocale(supported),
        ],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) {
          final brightness = Theme.of(context).brightness;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(
              statusBarColor: LumemorPalette.transparent,
              statusBarIconBrightness: brightness == Brightness.dark
                  ? Brightness.light
                  : Brightness.dark,
              statusBarBrightness: brightness,
              systemNavigationBarColor: brightness == Brightness.dark
                  ? LumemorPalette.night
                  : LumemorPalette.paper,
              systemNavigationBarIconBrightness: brightness == Brightness.dark
                  ? Brightness.light
                  : Brightness.dark,
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const LumemorRoot(),
      ),
    );
  }
}

/// The app's two worlds: the first-run path while the phone holds no
/// credential (§7.12), the four-tab shell once it does.
///
/// Signing in, signing out and a 401 all move this boundary; no route pushes
/// across it.
class LumemorRoot extends ConsumerWidget {
  const LumemorRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    return session.isConfigured
        ? const LumemorShell()
        : const LumemorPairingFlow();
  }
}
