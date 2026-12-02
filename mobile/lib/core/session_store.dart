import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'session.dart';

/// Where the paired instance, its credential and this phone's device id live
/// between launches.
///
/// The token is a bearer credential: it is the whole session until the server
/// revokes it (security §1), so it goes to the OS keystore rather than a
/// plain preferences file. The address and the discovered name ride the same
/// record -- they are not secrets, but splitting one small record across two
/// stores would only invent a way for them to disagree.
abstract interface class SessionStore {
  Future<Session?> read();

  Future<void> write(Session session);

  Future<void> clear();

  /// The stable, client-generated device id `POST /auth/pairing/consume`
  /// asks for (it lets the server recognize the same phone across pairings).
  /// Null until the first pairing minted one.
  Future<String?> readDeviceId();

  Future<void> writeDeviceId(String id);

  /// Whether the one-time HTTP first-connection notice (§7.12 / security §2)
  /// has already been shown for [origin]. The list is not a secret, but it
  /// rides this store because that is the app's one per-instance record.
  Future<bool> hasSeenHttpNotice(String origin);

  Future<void> markHttpNoticeSeen(String origin);
}

/// The production store: iOS/macOS Keychain, Android Keystore-backed
/// encrypted storage.
class SecureSessionStore implements SessionStore {
  SecureSessionStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const String storageKey = 'lumemor.session';
  static const String deviceKey = 'lumemor.device';
  static const String httpNoticeKey = 'lumemor.http-notice';

  @override
  Future<Session?> read() async {
    final raw = await _storage.read(key: storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return Session.fromJson(jsonDecode(raw));
    } on FormatException {
      // A record this build cannot read is no session: clear it rather than
      // trap the app on a launch that can never finish.
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(Session session) =>
      _storage.write(key: storageKey, value: jsonEncode(session.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: storageKey);

  @override
  Future<String?> readDeviceId() => _storage.read(key: deviceKey);

  @override
  Future<void> writeDeviceId(String id) =>
      _storage.write(key: deviceKey, value: id);

  @override
  Future<bool> hasSeenHttpNotice(String origin) async {
    final origins = await _readHttpNoticeOrigins();
    return origins.contains(origin);
  }

  @override
  Future<void> markHttpNoticeSeen(String origin) async {
    final origins = await _readHttpNoticeOrigins();
    origins.add(origin);
    await _storage.write(
      key: httpNoticeKey,
      value: jsonEncode(origins.toList()),
    );
  }

  Future<Set<String>> _readHttpNoticeOrigins() async {
    final raw = await _storage.read(key: httpNoticeKey);
    if (raw == null || raw.isEmpty) return <String>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <String>{};
      return {
        for (final value in decoded)
          if (value is String) value,
      };
    } on FormatException {
      return <String>{};
    }
  }
}

/// The test store: the same values in memory.
class MemorySessionStore implements SessionStore {
  MemorySessionStore([this._session, this._deviceId]);

  Session? _session;
  String? _deviceId;
  final Set<String> _httpNoticeSeen = {};

  Session? get session => _session;

  String? get deviceId => _deviceId;

  @override
  Future<Session?> read() async => _session;

  @override
  Future<void> write(Session session) async {
    _session = session;
  }

  @override
  Future<void> clear() async {
    _session = null;
  }

  @override
  Future<String?> readDeviceId() async => _deviceId;

  @override
  Future<void> writeDeviceId(String id) async {
    _deviceId = id;
  }

  @override
  Future<bool> hasSeenHttpNotice(String origin) async =>
      _httpNoticeSeen.contains(origin);

  @override
  Future<void> markHttpNoticeSeen(String origin) async {
    _httpNoticeSeen.add(origin);
  }
}

/// Overridden in `main` (the secure store) and in tests (memory).
final sessionStoreProvider = Provider<SessionStore>(
  (ref) => throw UnimplementedError('sessionStoreProvider must be overridden'),
);

/// Overridden in `main` with the value the store holds (or a fresh one), and
/// in tests with a fixed id.
final deviceIdProvider = Provider<String>(
  (ref) => throw UnimplementedError('deviceIdProvider must be overridden'),
);

/// A 16-byte random id in lower-case hex, the shape the contract's device id
/// examples use. Generated once per phone and kept beside the session.
String randomDeviceId([int bytes = 16]) {
  final random = Random.secure();
  final buffer = StringBuffer();
  for (var index = 0; index < bytes; index++) {
    buffer.write(random.nextInt(256).toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}
