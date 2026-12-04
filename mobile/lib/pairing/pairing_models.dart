import 'package:flutter/foundation.dart';

import '../core/session.dart';

/// One instance a discovery pass (or the manual sheet) found (§7.12's card:
/// name / version / address).
///
/// Discovery reports a friendly name from the service's TXT record; an
/// address the user typed has no name to report -- the contract has no
/// instance-name field, so the card falls back to the address, exactly as
/// the me page's About row does.
@immutable
class DiscoveredInstance {
  const DiscoveredInstance({required this.address, this.name, this.version});

  final InstanceAddress address;
  final String? name;
  final String? version;

  /// What the card prints above the version/address line: the discovered
  /// name when there is one, the address otherwise.
  String get title => (name == null || name!.isEmpty) ? address.origin : name!;

  /// The card's second line: `lumemor v1.0.0 · 192.168.1.8`, with each half
  /// dropped when the instance did not say.
  String get detail {
    final parts = <String>[
      if (version != null && version!.isNotEmpty) 'v${version!}',
      address.origin,
    ];
    return parts.join(' · ');
  }

  DiscoveredInstance withVersion(String? version) =>
      DiscoveredInstance(address: address, name: name, version: version);

  @override
  bool operator ==(Object other) =>
      other is DiscoveredInstance &&
      other.address == address &&
      other.name == name &&
      other.version == version;

  @override
  int get hashCode => Object.hash(address, name, version);
}

/// What `GET /server/info` answers: the instance's build version and whether
/// it has an administrator yet. The phone reads it before login so the
/// instance card can print a version the mDNS record did not carry, and so a
/// family that has not finished the web wizard is not asked for a password
/// that cannot exist yet.
@immutable
class InstanceInfo {
  const InstanceInfo({
    required this.version,
    required this.initialized,
    required this.pairingEnabled,
  });

  final String version;
  final bool initialized;

  /// `features.pairing`: the instance may switch the QR path off. Absent
  /// means on (the contract's unknown keys are ignored).
  final bool pairingEnabled;
}

/// What `POST /auth/pairing/token` answers: the one-time secret a new device
/// scans, and the moment the server stops accepting it.
///
/// The token is a credential for one sign-in (security §2): it lives in this
/// object in memory and nowhere else -- not in a store, not in a log line, not
/// in a rendered string. Only [PairingCode.payload] may carry it, inside the
/// QR image it is drawn into.
@immutable
class PairingInvite {
  const PairingInvite({required this.token, required this.expiresAt});

  final String token;

  /// The server's own expiry (`expiresAt`, RFC 3339 UTC). The countdown is
  /// derived from this every tick; the client never assumes five minutes.
  final DateTime expiresAt;

  /// Whether the server would still accept the code at [now].
  bool isLiveAt(DateTime now) => now.isBefore(expiresAt);

  /// The code the scanning device redeems, built from the instance the token
  /// was minted for.
  PairingCode codeFor(InstanceAddress address) =>
      PairingCode(address: address, token: token);
}

/// The QR payload (§2: "服务器地址 + 一次性配对 token").
///
/// The payload shape is not pinned by the contract -- the web page that would
/// render the code does not exist yet -- so the app accepts one documented
/// shape and rejects everything else rather than guessing:
///
///     lumemor://pair?url=http%3A%2F%2F192.168.1.8%3A8244&token=<token>
///
/// `address` is accepted as an alias of `url` so a renderer that names the
/// parameter that way still works.
@immutable
class PairingCode {
  const PairingCode({required this.address, required this.token});

  final InstanceAddress address;
  final String token;

  static const String scheme = 'lumemor';
  static const String host = 'pair';

  /// The payload a renderer puts in a QR code: the exact shape [parse] reads,
  /// built from this code's two facts.
  ///
  /// One constructor for both directions (§7.12, 2026-12-03 pin): the code the
  /// signed-in phone SHOWS is the code the first-run flow already ACCEPTS, so
  /// there is no second payload shape to drift.
  String get payload => Uri(
    scheme: scheme,
    host: host,
    queryParameters: {'url': address.origin, 'token': token},
  ).toString();

  static PairingCode? parse(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme != scheme) return null;
    final token = uri.queryParameters['token'];
    final address = InstanceAddress.parse(
      uri.queryParameters['url'] ?? uri.queryParameters['address'] ?? '',
    );
    if (token == null || token.isEmpty || address == null) return null;
    return PairingCode(address: address, token: token);
  }
}
