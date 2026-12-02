import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'session_controller.dart';
import 'trust.dart';

/// An instance's address, normalized to one origin so two spellings of the
/// same instance compare equal.
///
/// The manual-entry sheet takes what a person types (`192.168.1.8`,
/// `192.168.1.8:8244`, `https://photos.example.com`); discovery reports a
/// host and a port. Both become `scheme://host[:port]` with a port only when
/// it differs from the scheme's default, which is also what the me page's
/// About row prints.
@immutable
class InstanceAddress {
  const InstanceAddress._(this.origin);

  /// The canonical origin, e.g. `http://192.168.1.8:8244`.
  final String origin;

  /// The instance's default listen port (`:8244`, the server's own default);
  /// the manual sheet's port hint says so.
  static const int defaultPort = 8244;

  bool get isSecure => origin.startsWith('https://');

  Uri get uri => Uri.parse(origin);

  /// Parses user input or a discovered host:port into a canonical origin.
  /// Returns null for anything that is not an http(s) address with a host --
  /// the field then stays empty rather than guessing.
  ///
  /// A bare host takes http: a home instance serves LAN HTTP as a first-class
  /// transport (security §2), and the manual field's own placeholder is a
  /// LAN address with the server's default port. An https instance is
  /// reached by typing the scheme.
  static InstanceAddress? parse(String raw, {int port = defaultPort}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final hasScheme = trimmed.contains('://');
    final withScheme = hasScheme ? trimmed : 'http://$trimmed';
    final uri = Uri.tryParse(withScheme);
    if (uri == null) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    if (uri.host.isEmpty) return null;
    // A typed scheme without a port takes the scheme's own default; a bare
    // host (no scheme) takes the instance's port, which is what the field's
    // hint says.
    final typedPort = uri.hasPort
        ? uri.port
        : (hasScheme ? _defaultFor(uri.scheme) : port);
    return fromParts(
      host: uri.host,
      explicitPort: typedPort,
      scheme: uri.scheme,
      port: port,
    );
  }

  /// Builds an origin from a host and an optional port, as discovery and the
  /// manual field's port input report them.
  static InstanceAddress? fromParts({
    required String host,
    int? explicitPort,
    String scheme = 'http',
    int port = defaultPort,
  }) {
    if (host.trim().isEmpty) return null;
    if (scheme != 'http' && scheme != 'https') return null;
    final resolved = explicitPort ?? port;
    final shown = resolved == _defaultFor(scheme) ? '' : ':$resolved';
    return InstanceAddress._('$scheme://${host.trim()}$shown');
  }

  static int _defaultFor(String scheme) => scheme == 'https' ? 443 : 80;

  @override
  bool operator ==(Object other) =>
      other is InstanceAddress && other.origin == origin;

  @override
  int get hashCode => origin.hashCode;

  @override
  String toString() => origin;
}

/// The paired instance and the credential this phone holds.
///
/// A session with an empty [token] is the "remembered instance" state: the
/// app knows where the family's library lives (sign-out and a 401 both land
/// there) but has no credential, so the first-run flow asks for one.
@immutable
class Session {
  const Session({
    required this.baseUrl,
    required this.token,
    this.instanceName,
    this.version,
  });

  /// No instance at all: the app has never been paired.
  const Session.none()
    : baseUrl = '',
      token = '',
      instanceName = null,
      version = null;

  /// The instance's origin, no trailing slash (`http://192.168.1.8:8244`).
  final String baseUrl;

  final String token;

  /// The friendly name discovery reported; null when the address was typed
  /// (the contract has no instance-name field to ask the server for).
  final String? instanceName;

  /// The server's build version, from `GET /server/info` or the TXT record.
  final String? version;

  bool get isConfigured => baseUrl.isNotEmpty && token.isNotEmpty;

  bool get hasInstance => baseUrl.isNotEmpty;

  bool get isSecure => baseUrl.startsWith('https://');

  /// The address as the user typed it (no trailing slashes): the me page's
  /// instance row shows this, because the contract has no instance-name
  /// field to show instead.
  String get address => baseUrl;

  /// The REST root every generated call sits under.
  String get apiRoot => '$baseUrl/api/v1';

  /// The absolute thumbnail URL for a tile (`GET /assets/{id}/thumbnail`).
  String thumbnailUrl(String assetId) =>
      '$baseUrl/api/v1/assets/$assetId/thumbnail?size=tile';

  /// The viewer's stage copy: the contract's `view` serving size (long edge
  /// capped at 1080px), not the tile crop.
  String previewUrl(String assetId) =>
      '$baseUrl/api/v1/assets/$assetId/thumbnail?size=view';

  /// The motion's playable stream (`GET /assets/{id}/play`): a standalone
  /// video's transcoded MP4, or a Live Photo's component row by its own id
  /// (the contract links the pair through `livePhotoVideoId`).
  String playUrl(String assetId) => '$baseUrl/api/v1/assets/$assetId/play';

  /// Resolves a contract-relative path (the people surface's `thumbnail`
  /// fields arrive as `/api/v1/faces/.../thumbnail`) against the instance.
  String absolute(String path) =>
      path.startsWith('http') ? path : '$baseUrl$path';

  /// The same instance with a credential: what a successful login or pairing
  /// hands the store.
  Session withToken(String token) => Session(
    baseUrl: baseUrl,
    token: token,
    instanceName: instanceName,
    version: version,
  );

  /// The same instance with the credential dropped: sign-out and a 401 both
  /// keep the address (re-typing it would be busywork) and forget the token.
  Session signedOut() => Session(
    baseUrl: baseUrl,
    token: '',
    instanceName: instanceName,
    version: version,
  );

  Map<String, Object?> toJson() => {
    'baseUrl': baseUrl,
    'token': token,
    if (instanceName != null) 'instanceName': instanceName,
    if (version != null) 'version': version,
  };

  static Session? fromJson(Object? value) {
    if (value is! Map) return null;
    final baseUrl = value['baseUrl'];
    final token = value['token'];
    if (baseUrl is! String || token is! String) return null;
    if (baseUrl.isEmpty) return null;
    final name = value['instanceName'];
    final version = value['version'];
    return Session(
      baseUrl: baseUrl,
      token: token,
      instanceName: name is String ? name : null,
      version: version is String ? version : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Session &&
      other.baseUrl == baseUrl &&
      other.token == token &&
      other.instanceName == instanceName &&
      other.version == version;

  @override
  int get hashCode => Object.hash(baseUrl, token, instanceName, version);

  @override
  String toString() =>
      'Session($baseUrl, ${token.isEmpty ? 'no token' : 'token'})';
}

const String _defineBaseUrl = String.fromEnvironment('LUMEMOR_BASE_URL');
const String _defineToken = String.fromEnvironment('LUMEMOR_TOKEN');

/// The build-time define pair, kept as a development escape hatch:
///
///   flutter run \
///     --dart-define=LUMEMOR_BASE_URL=http://192.168.1.20:8244 \
///     --dart-define=LUMEMOR_TOKEN=the-bearer-token
///
/// It SEEDS the session store on launch (a paired session wins on the next
/// run, and pairing works without it); it is no longer the only way in
/// (§7.12). Signing out in define mode is not sticky: the next launch seeds
/// the define again.
Session? devDefineSession() {
  if (_defineBaseUrl.isEmpty || _defineToken.isEmpty) return null;
  final address = InstanceAddress.parse(_defineBaseUrl);
  if (address == null) return null;
  return Session(baseUrl: address.origin, token: _defineToken);
}

/// The session the app runs with: the store's value, empty when unpaired.
final sessionProvider = Provider<Session>(
  (ref) => ref.watch(sessionControllerProvider).session,
);

/// What every authenticated HTTP client needs from the app besides the token:
/// the HTTPS pin table (security §2) and the 401 hand-back to the session
/// controller. Passed explicitly so the HTTP layer never imports Riverpod.
@immutable
class ApiHooks {
  const ApiHooks({this.onUnauthorized, this.trust});

  final void Function()? onUnauthorized;
  final CertificateTrust? trust;
}

final apiHooksProvider = Provider<ApiHooks>((ref) {
  return ApiHooks(
    onUnauthorized: () => ref.read(sessionControllerProvider.notifier).expire(),
    trust: ref.watch(certificateTrustProvider),
  );
});

/// The headers a thumbnail request needs: the same bearer token as the API,
/// on the same origin, and nothing else.
final thumbnailHeadersProvider = Provider<Map<String, String>>((ref) {
  final session = ref.watch(sessionProvider);
  if (!session.isConfigured) return const {};
  return {'Authorization': 'Bearer ${session.token}'};
});
