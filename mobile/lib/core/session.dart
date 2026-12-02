import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The dev session, injected at build time:
///
///   flutter run \
///     --dart-define=LUMEMOR_BASE_URL=http://192.168.1.20:8244 \
///     --dart-define=LUMEMOR_TOKEN=the-bearer-token
///
/// Pairing is a later slice (§7.12); this define pair is the only way this
/// slice reaches a real instance. There is no telemetry and no other
/// outbound call: the generated client talks to `baseUrl + /api/v1` with the
/// bearer token, and thumbnails are fetched from the same origin.
class DevSession {
  const DevSession({required this.baseUrl, required this.token});

  final String baseUrl;
  final String token;

  bool get isConfigured => baseUrl.isNotEmpty && token.isNotEmpty;

  /// The REST root every generated call sits under.
  String get apiRoot => '$address/api/v1';

  /// The instance's address as the user typed it (no trailing slashes): the
  /// me page's instance row shows this, because the contract has no
  /// instance-name field to show instead.
  String get address => _trimmedBaseUrl;

  String get _trimmedBaseUrl {
    var base = baseUrl.trim();
    while (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
    return base;
  }

  /// The absolute thumbnail URL for a tile (`GET /assets/{id}/thumbnail`).
  String thumbnailUrl(String assetId) =>
      '$_trimmedBaseUrl/api/v1/assets/$assetId/thumbnail?size=tile';

  /// The viewer's stage copy: the contract's `view` serving size (long edge
  /// capped at 1080px), not the tile crop.
  String previewUrl(String assetId) =>
      '$_trimmedBaseUrl/api/v1/assets/$assetId/thumbnail?size=view';

  /// The motion's playable stream (`GET /assets/{id}/play`): a standalone
  /// video's transcoded MP4, or a Live Photo's component row by its own id
  /// (the contract links the pair through `livePhotoVideoId`).
  String playUrl(String assetId) =>
      '$_trimmedBaseUrl/api/v1/assets/$assetId/play';

  /// Resolves a contract-relative path (the people surface's `thumbnail`
  /// fields arrive as `/api/v1/faces/.../thumbnail`) against the instance.
  String absolute(String path) =>
      path.startsWith('http') ? path : '$_trimmedBaseUrl$path';
}

const String _defineBaseUrl = String.fromEnvironment('LUMEMOR_BASE_URL');
const String _defineToken = String.fromEnvironment('LUMEMOR_TOKEN');

final devSessionProvider = Provider<DevSession>(
  (ref) => const DevSession(baseUrl: _defineBaseUrl, token: _defineToken),
);

/// The headers a thumbnail request needs: the same bearer token as the API,
/// on the same origin, and nothing else.
final thumbnailHeadersProvider = Provider<Map<String, String>>((ref) {
  final session = ref.watch(devSessionProvider);
  if (!session.isConfigured) return const {};
  return {'Authorization': 'Bearer ${session.token}'};
});
