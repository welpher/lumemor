import 'package:dio/dio.dart';

import '../core/session.dart';
import 'timeline_models.dart';

/// The app's HTTP surface for this slice.
///
/// WHY THIS IS HAND-WRITTEN: the committed Dart client under
/// openapi/generated/mobile declares built_value `part` files that are not
/// committed, so the package does not analyze or compile until someone runs
/// build_runner over it — and its next regeneration deletes those outputs.
/// The contract is still the authority; this client reads the same three
/// operations the timeline needs (`GET /assets/timeline`, `GET /albums`,
/// `POST /assets/batch`) and nothing else. When the generated client becomes
/// buildable, this file is the only one that changes.
///
/// Every request goes to `<baseUrl>/api/v1` with the bearer token. No
/// telemetry, no third-party host.
class LumemorApiClient {
  LumemorApiClient(DevSession session)
    : _session = session,
      _dio = Dio(
        BaseOptions(
          baseUrl: session.apiRoot,
          headers: {'Authorization': 'Bearer ${session.token}'},
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

  final DevSession _session;
  final Dio _dio;

  Future<TimelineData> fetchTimeline() async {
    final timeline = await _dio.get<Map<String, dynamic>>(
      '/assets/timeline',
      queryParameters: {'limit': 200},
    );
    final albums = await _dio.get<Map<String, dynamic>>('/albums');

    final items = (timeline.data?['items'] as List<dynamic>? ?? const []);
    final assets = [
      for (final raw in items)
        if (raw is Map<String, dynamic>)
          PhotoAsset(
            id: raw['id'] as String,
            takenAt: DateTime.parse(raw['takenAt'] as String),
            isLivePhoto: raw['livePhotoVideoId'] != null,
            thumbnailUrl: _session.thumbnailUrl(raw['id'] as String),
          ),
    ];

    final wall = (albums.data?['albums'] as List<dynamic>? ?? const []);
    final memories = [
      for (final raw in wall)
        if (raw is Map<String, dynamic> && raw['type'] == 'memory')
          MemorySummary(
            id: raw['id'] as String,
            title: raw['title'] as String,
            photoCount: raw['photoCount'] as int? ?? 0,
            thumbnailUrl: switch (raw['coverAssetIds']) {
              final List<dynamic> covers when covers.isNotEmpty =>
                _session.thumbnailUrl(covers.first as String),
              _ => null,
            },
          ),
    ];

    return TimelineData(
      assets: assets,
      memories: memories,
      // The backup engine is a later slice; the entry reports done until it
      // exists. This is the only locally-owned state in this response.
      backup: const BackupSnapshot(),
    );
  }

  Future<void> batch({
    required String action,
    required Iterable<String> ids,
  }) async {
    final list = ids.toList();
    if (list.isEmpty) return;
    await _dio.post<void>(
      '/assets/batch',
      data: {'action': action, 'ids': list},
    );
  }
}
