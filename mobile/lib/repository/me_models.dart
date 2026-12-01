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
