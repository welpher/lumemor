import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The first-contact verdict for one instance's certificate (security §2:
/// "https 走 TOFU 指纹固定").
enum TrustVerdict {
  /// No pin for this authority yet: this fingerprint becomes the pin. That
  /// is what makes a self-hosted instance's own certificate usable at all.
  firstContact,

  /// The fingerprint equals the pin.
  matches,

  /// The pin exists and the fingerprint differs: someone else answered for
  /// this address. The connection is refused.
  changed,
}

/// The TOFU pin table, keyed by authority (`host:port`).
///
/// Pure logic on purpose: the adapter below is thin, so the rule that decides
/// whether a certificate may be used is unit-testable without a socket.
class CertificateTrust {
  CertificateTrust({Map<String, String> pins = const {}, this.onChanged})
    : _pins = {...pins};

  final Map<String, String> _pins;
  final void Function(Map<String, String> pins)? onChanged;

  /// The verdict of the last executed handshake, for the surfaces that have
  /// to distinguish "the network is down" from "someone else is answering".
  TrustVerdict? lastVerdict;

  Map<String, String> get pins => Map.unmodifiable(_pins);

  TrustVerdict evaluate({
    required String authority,
    required String fingerprint,
  }) {
    final pinned = _pins[authority];
    if (pinned == null) {
      _pins[authority] = fingerprint;
      onChanged?.call(Map.unmodifiable(_pins));
      return TrustVerdict.firstContact;
    }
    return pinned == fingerprint ? TrustVerdict.matches : TrustVerdict.changed;
  }

  /// Removes one pin (a deliberate "this is genuinely a new certificate"
  /// decision; no surface ships that yet, tests use it).
  @visibleForTesting
  void forget(String authority) {
    _pins.remove(authority);
    onChanged?.call(Map.unmodifiable(_pins));
  }

  /// The Dio adapter that pins HTTPS certificates to this table.
  ///
  /// The platform verifier runs first: a certificate the OS trusts never
  /// reaches the callback. A LAN instance's self-signed certificate does, and
  /// TOFU is exactly the decision that accepts it once and refuses it when it
  /// changes. A certificate swap behind a *publicly trusted* name is not
  /// caught here (the OS accepted it before we saw anything); the same-LAN
  /// impostor this rule exists for cannot obtain such a certificate for a
  /// private address, so the pin holds where it matters.
  HttpClientAdapter adapter() => IOHttpClientAdapter(
    createHttpClient: () =>
        HttpClient()
          ..badCertificateCallback = (certificate, host, port) {
            final verdict = evaluate(
              authority: '$host:$port',
              fingerprint: fingerprintOf(certificate),
            );
            lastVerdict = verdict;
            return verdict != TrustVerdict.changed;
          },
  );

  /// The lower-case hex SHA-256 of a certificate's DER body.
  static String fingerprintOf(X509Certificate certificate) =>
      sha256.convert(certificate.der).toString();
}

/// Where the pin table lives between launches. Fingerprints are not secrets
/// (they are public halves of a public key), so plain preferences are the
/// right store; the token is the only secret and it lives in the keystore.
abstract interface class TrustStore {
  Map<String, String> read();

  Future<void> write(Map<String, String> pins);
}

class PreferencesTrustStore implements TrustStore {
  PreferencesTrustStore(this._preferences);

  final SharedPreferences _preferences;

  static const String storageKey = 'lumemor:trust';

  @override
  Map<String, String> read() {
    final raw = _preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const {};
      return {
        for (final entry in decoded.entries)
          if (entry.key is String && entry.value is String)
            entry.key as String: entry.value as String,
      };
    } on FormatException {
      return const {};
    }
  }

  @override
  Future<void> write(Map<String, String> pins) =>
      _preferences.setString(storageKey, jsonEncode(pins));
}

class MemoryTrustStore implements TrustStore {
  MemoryTrustStore([Map<String, String>? pins]) : _pins = {...?pins};

  Map<String, String> _pins;

  @override
  Map<String, String> read() => Map.unmodifiable(_pins);

  @override
  Future<void> write(Map<String, String> pins) async {
    _pins = {...pins};
  }
}

/// Overridden in `main` (preferences) and in tests (memory).
final trustStoreProvider = Provider<TrustStore>(
  (ref) => throw UnimplementedError('trustStoreProvider must be overridden'),
);

/// The one pin table the app's connections share.
final certificateTrustProvider = Provider<CertificateTrust>((ref) {
  final store = ref.watch(trustStoreProvider);
  return CertificateTrust(
    pins: store.read(),
    onChanged: (pins) => store.write(pins),
  );
});
