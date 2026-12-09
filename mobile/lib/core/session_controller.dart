import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'account_reset.dart';
import 'session.dart';
import 'session_store.dart';

/// The app's session as the widget tree reads it: the record plus the one
/// fact a record cannot carry -- whether the last authenticated call was
/// refused with a 401 (§7.12: that lands on the login screen with the
/// expired notice, not on a generic error).
@immutable
class SessionState {
  const SessionState({required this.session, this.expired = false});

  final Session session;
  final bool expired;
}

/// Seeded in `main`: the store's record, or the build-time define pair when
/// the store is empty (the development escape hatch).
final initialSessionProvider = Provider<Session>((ref) => const Session.none());

/// The one call that revokes the credential on the server (`POST
/// /auth/logout`). A provider so the controller never imports the HTTP layer
/// and tests can watch what sign-out said.
final sessionRevokerProvider = Provider<Future<void> Function(Session)>(
  (ref) =>
      throw UnimplementedError('sessionRevokerProvider must be overridden'),
);

/// The session store's owner: signing in, a 401 and a deliberate sign-out all
/// end here, and the root widget follows this state.
class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() =>
      SessionState(session: ref.read(initialSessionProvider));

  /// A login or a consumed pairing code succeeded: hold the credential and
  /// persist it, so the next launch starts on the timeline.
  Future<void> signedIn(Session session) async {
    state = SessionState(session: session);
    await ref.read(sessionStoreProvider).write(session);
  }

  /// An authenticated call answered 401: the credential is dead (revoked
  /// elsewhere, or every session was dropped by a password change). Keep the
  /// address, forget the token, and let the login screen say why.
  Future<void> expire() async {
    if (!state.session.isConfigured || state.expired) return;
    final signedOut = state.session.signedOut();
    state = SessionState(session: signedOut, expired: true);
    await ref.read(sessionStoreProvider).write(signedOut);
    resetAccountState(ref);
  }

  /// The me page's sign-out: revoke the session on the server, then drop the
  /// credential locally. The local drop happens first and is not conditional:
  /// a failed revoke must not leave a "signed out" screen holding a live
  /// token, and the server row can still be revoked from the web's device
  /// list.
  Future<void> signOut() async {
    final current = state.session;
    if (!current.isConfigured) return;
    final signedOut = current.signedOut();
    state = SessionState(session: signedOut);
    await ref.read(sessionStoreProvider).write(signedOut);
    resetAccountState(ref);
    try {
      await ref.read(sessionRevokerProvider)(current);
    } catch (_) {
      // See the doc comment: the credential is already gone from this phone.
    }
  }

  /// Clears the remembered instance too (the login screen's "use another
  /// address" path): the first-run flow starts from discovery again.
  Future<void> forgetInstance() async {
    state = const SessionState(session: Session.none());
    await ref.read(sessionStoreProvider).clear();
  }
}

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);

/// True when the last authenticated call was refused with a 401.
final sessionExpiredProvider = Provider<bool>(
  (ref) => ref.watch(sessionControllerProvider).expired,
);
