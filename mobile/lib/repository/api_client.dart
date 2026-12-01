import 'package:dio/dio.dart';

import '../core/session.dart';
import 'people_mapping.dart';
import 'people_models.dart';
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

  /// `GET /people`: the caller's named people, name-sorted by the server.
  Future<List<NamedPerson>> fetchNamedPeople() async {
    final response = await _dio.get<dynamic>('/people');
    return namedPeopleFromJson(response.data, absoluteUrl: _session.absolute);
  }

  /// `GET /people/unnamed`: one keyset page of the caller's unnamed region.
  Future<UnnamedPage> fetchUnnamedPeople({
    String? cursor,
    int limit = 60,
  }) async {
    final response = await _dio.get<dynamic>(
      '/people/unnamed',
      queryParameters: {'limit': limit, 'cursor': ?cursor},
    );
    return unnamedPageFromJson(response.data, absoluteUrl: _session.absolute);
  }

  /// `GET /people/{clusterId}`: one cluster as the caller sees it. The 404 is
  /// the people surface's anti-enumeration pair (unknown id, or no visible
  /// face): both mean this group is not there for this caller.
  Future<ClusterDetail> fetchClusterDetail(String clusterId) async {
    try {
      final response = await _dio.get<dynamic>('/people/$clusterId');
      return clusterDetailFromJson(
        response.data,
        absoluteUrl: _session.absolute,
      );
    } on DioException catch (error) {
      throw _peopleFailure(error, clusterId);
    }
  }

  /// `PUT /people/{clusterId}/label`: the caller's label upsert. A new name
  /// here IS the new person (the contract models a person as a labelled
  /// cluster); a rename lands on the same row.
  Future<void> labelPerson(String clusterId, String name) async {
    try {
      await _dio.put<void>('/people/$clusterId/label', data: {'name': name});
    } on DioException catch (error) {
      throw _peopleFailure(error, clusterId);
    }
  }

  /// `POST /people/merge`: fold one source cluster into a surviving target.
  /// The source dissolves with its label rows (the contract's honest cost).
  Future<void> mergePeople({
    required String sourceClusterId,
    required String targetClusterId,
  }) async {
    try {
      await _dio.post<void>(
        '/people/merge',
        data: {
          'sourceClusterIds': [sourceClusterId],
          'targetClusterId': targetClusterId,
        },
      );
    } on DioException catch (error) {
      throw _peopleFailure(error, sourceClusterId);
    }
  }

  /// `GET /assets?clusterId=`: one person's photo wall (the timeline's page
  /// shape, narrowed to the cluster's distinct visible assets).
  Future<List<PhotoAsset>> fetchPersonWall(String clusterId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/assets',
      queryParameters: {'clusterId': clusterId, 'limit': 200},
    );
    final items = response.data?['items'] as List<dynamic>? ?? const [];
    return [
      for (final raw in items)
        if (raw is Map<String, dynamic>)
          PhotoAsset(
            id: raw['id'] as String,
            takenAt: DateTime.parse(raw['takenAt'] as String),
            isLivePhoto: raw['livePhotoVideoId'] != null,
            thumbnailUrl: _session.thumbnailUrl(raw['id'] as String),
          ),
    ];
  }

  /// The people surface's 404 (unknown or invisible cluster) becomes the
  /// group-gone signal the naming dialog acts on; every other failure stays
  /// the generic error. The unnamed list and the person wall answer an empty
  /// list for an invisible id, so only the detail and the two writes raise it.
  Object _peopleFailure(DioException error, String clusterId) {
    if (error.response?.statusCode == 404) {
      return PersonGoneException(clusterId);
    }
    return error;
  }
}
