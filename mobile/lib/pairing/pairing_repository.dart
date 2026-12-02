import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/session.dart';
import '../core/session_store.dart';
import '../core/trust.dart';
import 'api_pairing_repository.dart';
import 'pairing_models.dart';

/// The first-run flow's data seam: the instance probe, the password login and
/// the QR code redemption. A fake drives the widget and golden tests; the API
/// implementation is the only place that talks HTTP (§7.12).
abstract interface class PairingRepository {
  /// `GET /server/info` before login: the version to print on the instance
  /// card, and whether the instance finished its web wizard.
  Future<InstanceInfo> probe(InstanceAddress address);

  /// `POST /auth/login`, then the contract's own mobile-credential exchange
  /// (see [ApiPairingRepository.signIn]).
  Future<Session> signIn({
    required InstanceAddress address,
    required String email,
    required String password,
  });

  /// `POST /auth/pairing/consume`: a scanned code for a bearer session.
  Future<Session> redeem({
    required InstanceAddress address,
    required PairingCode code,
  });
}

/// Why a pairing attempt failed, in the terms the screen can say out loud.
/// Each maps to a catalog key (README: the mapping, and the one message the
/// catalog does not carry yet).
sealed class PairingFailure implements Exception {
  const PairingFailure();
}

/// The credentials do not match an account (the server's byte-identical 401,
/// which also covers an unknown address and a disabled account).
class InvalidCredentials extends PairingFailure {
  const InvalidCredentials();
}

/// The server's login lockout. [retryAfter] is the `Retry-After` header.
class RateLimited extends PairingFailure {
  const RateLimited(this.retryAfter);

  final Duration retryAfter;
}

/// The pairing token is unknown, expired or already consumed -- and, to the
/// client, indistinguishable from a code that was never valid.
class PairingCodeRejected extends PairingFailure {
  const PairingCodeRejected();
}

/// Nothing answered at that address (wrong host, wrong port, instance down).
class UnreachableInstance extends PairingFailure {
  const UnreachableInstance();
}

/// The HTTPS certificate is not the pinned one (security §2): refuse, always.
class ChangedCertificate extends PairingFailure {
  const ChangedCertificate();
}

/// Anything else (a 5xx, a malformed answer).
class UnexpectedFailure extends PairingFailure {
  const UnexpectedFailure();
}

final pairingRepositoryProvider = Provider<PairingRepository>((ref) {
  return ApiPairingRepository(
    trust: ref.watch(certificateTrustProvider),
    deviceId: ref.watch(deviceIdProvider),
    // The contract's session list labels the phone; Flutter reports the
    // platform, not the model, so the label is that fact rather than an
    // invented name (README: a device-info plugin would improve it).
    deviceName: Platform.operatingSystem,
  );
});
