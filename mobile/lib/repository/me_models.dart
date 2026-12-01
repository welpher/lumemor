import 'package:flutter/foundation.dart';

/// The "me" surface's plain models: the caller's own account and the signed-in
/// device list, mapped from `GET /users/me` and `GET /users/me/sessions`.
///
/// The account surface is read-only on the phone (§7.18): there is no password
/// change and no profile edit here; the device list keeps its one real action
/// (sign a lost device out).

@immutable
class MeProfile {
  const MeProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.isAdmin,
  });

  final String id;
  final String name;
  final String email;
  final bool isAdmin;
}

/// The instance this app talks to: its address and the server's own build
/// version, read for the me page's About group (§7.7).
///
/// The contract has no instance-NAME field, so the address is the honest
/// identity the phone can show; the version comes from the unauthenticated
/// `GET /server/info`.
@immutable
class MeInstance {
  const MeInstance({required this.address, this.version});

  /// The configured address, or an empty string when the app is not paired.
  final String address;

  /// The server's build version; null when the instance did not answer.
  final String? version;

  bool get isConfigured => address.isNotEmpty;
}

@immutable
class MeDevice {
  const MeDevice({
    required this.id,
    required this.name,
    required this.lastSeenAt,
    required this.isCurrent,
    required this.isWeb,
  });

  final String id;

  /// The session's label; the contract allows an empty one (a row that
  /// predates the label). The row falls back to the kind's key.
  final String name;
  final DateTime lastSeenAt;
  final bool isCurrent;
  final bool isWeb;

  /// The contract forbids revoking the session the request itself rides.
  bool get canRevoke => !isCurrent;
}
