import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/i18n.dart';
import 'core/session.dart';
import 'core/session_controller.dart';
import 'core/session_store.dart';
import 'core/theme_preference.dart';
import 'core/trust.dart';
import 'repository/api_client.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final preferences = await SharedPreferences.getInstance();
  final locale = LumemorI18n.resolve(
    WidgetsBinding.instance.platformDispatcher.locale,
  );

  // The paired instance + credential from the last run, or the build-time
  // define pair as the development escape hatch (§7.12 replaced the define as
  // the only way in; it still seeds a session).
  final sessionStore = SecureSessionStore();
  final stored = await sessionStore.read();
  final storedDeviceId = await sessionStore.readDeviceId();
  final deviceId = storedDeviceId ?? randomDeviceId();
  if (storedDeviceId == null) {
    await sessionStore.writeDeviceId(deviceId);
  }

  final trustStore = PreferencesTrustStore(preferences);
  final trust = CertificateTrust(
    pins: trustStore.read(),
    onChanged: trustStore.write,
  );

  runApp(
    ProviderScope(
      overrides: [
        themeStoreProvider.overrideWithValue(
          PreferencesThemeStore(preferences),
        ),
        sessionStoreProvider.overrideWithValue(sessionStore),
        deviceIdProvider.overrideWithValue(deviceId),
        trustStoreProvider.overrideWithValue(trustStore),
        certificateTrustProvider.overrideWithValue(trust),
        initialSessionProvider.overrideWithValue(
          stored ?? devDefineSession() ?? const Session.none(),
        ),
        // Sign-out revokes the session on the server with the credential it is
        // about to drop, over the same pinned transport.
        sessionRevokerProvider.overrideWithValue(
          (session) =>
              LumemorApiClient(session, hooks: ApiHooks(trust: trust)).logout(),
        ),
      ],
      child: LumemorApp(locale: locale),
    ),
  );
}
