import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/i18n_catalog.g.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../core/theme_preference.dart';
import '../core/tokens.dart';
import '../launch/launch_overlay.dart';
import '../pairing/pairing_page.dart';
import '../shell/app_shell.dart';

/// The app: tokens for both themes, the resolved locale, the three-way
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
/// across it. The launch state (brand §5.1, mobile IA §7.21) rides here: it
/// is the root's first frame, it covers whichever world the boot lands in,
/// and it is disposed for good once it hands over -- a resume from the
/// background, a route change or a sign-in never rebuilds it.
class LumemorRoot extends ConsumerStatefulWidget {
  const LumemorRoot({super.key});

  @override
  ConsumerState<LumemorRoot> createState() => _LumemorRootState();
}

class _LumemorRootState extends ConsumerState<LumemorRoot> {
  /// The first frame the boot's own content has painted. The launch overlay
  /// listens to this and turns it into the exit (after the shortest beat).
  final ValueNotifier<bool> _contentReady = ValueNotifier<bool>(false);

  /// Whether a launch overlay was ever mounted. It is set on the first frame
  /// and never cleared: the sequence is a cold start's, and this widget
  /// outlives every navigation inside the app.
  late bool _launching = _shouldLaunch();

  @override
  void initState() {
    super.initState();
    // The content is "painted" on the first frame this root composes: the
    // overlay covers it, so the hand-over cannot show a half-built page.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _contentReady.value = true;
    });
  }

  /// Reduced motion skips the launch state outright -- straight to content,
  /// never a shortened dance. `MediaQuery.disableAnimations` is the platform
  /// switch (iOS "Reduce Motion", Android's animation scale at 0); the
  /// dispatcher property is the one readable before a MediaQuery exists.
  bool _shouldLaunch() {
    final binding = WidgetsBinding.instance;
    return !binding.platformDispatcher.accessibilityFeatures.disableAnimations;
  }

  @override
  void dispose() {
    _contentReady.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final content = session.isConfigured
        ? const LumemorShell()
        : const LumemorPairingFlow();

    // `MediaQuery.disableAnimations` is the runtime face of the platform's
    // switch: when it turns on, the launch state leaves immediately, even
    // mid-sequence. It is also consulted at mount (see `_shouldLaunch`), so
    // a phone with the switch already on never paints the overlay at all.
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final launching = _launching && !reduceMotion;

    // THE SHAPE NEVER CHANGES: the content always sits in the same place in
    // this Stack's child list, and only the overlay comes and goes. Swapping
    // between "content alone" and "content under a Stack" would remount the
    // whole app at handover -- a login face would lose its field state and
    // its one-time notice, and every tab would rebuild for nothing. A Stack
    // of one at the settled end costs nothing.
    return Stack(
      fit: StackFit.expand,
      children: [
        content,
        if (launching)
          LumemorLaunch(
            ready: _contentReady,
            onGone: () {
              if (mounted) setState(() => _launching = false);
            },
          ),
      ],
    );
  }
}
