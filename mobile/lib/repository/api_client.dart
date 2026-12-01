import 'package:built_collection/built_collection.dart';
import 'package:dio/dio.dart';
import 'package:lumemor_api/lumemor_api.dart' as api;

import '../core/session.dart';
import 'albums_models.dart';
import 'me_models.dart';
import 'people_models.dart';
import 'timeline_models.dart';

/// The app's HTTP surface, now over the contract's GENERATED Dart client
/// (`openapi/generated/mobile`, package `lumemor_api`).
///
/// The generated package carries every operation, model and serializer the
/// contract declares; this file only picks the operations the shipped surfaces
/// read and maps the generated built_value shapes onto the app's small plain
/// models. The client has been buildable since the codegen leg landed
/// (PR #89), so the hand-written stopgap is gone -- do not add another one.
///
/// Every request goes to `<baseUrl>/api/v1` with the bearer token. No
/// telemetry, no third-party host.
class LumemorApiClient {
  LumemorApiClient(DevSession session)
    : _session = session,
      _api = api.LumemorApi(
        dio: Dio(
          BaseOptions(
            baseUrl: session.apiRoot,
            connectTimeout: const Duration(seconds: 5),
            receiveTimeout: const Duration(seconds: 10),
          ),
        ),
      ) {
    _api.setBearerAuth('bearerAuth', session.token);
  }

  final DevSession _session;
  final api.LumemorApi _api;

  api.AssetsApi get _assets => _api.getAssetsApi();

  api.AlbumsApi get _albums => _api.getAlbumsApi();

  api.PeopleApi get _people => _api.getPeopleApi();

  api.ServerApi get _server => _api.getServerApi();

  /// The instance's own build version (`GET /server/info`, unauthenticated).
  /// The me page's About group shows it; an unreachable instance answers
  /// null rather than an error, because the row can honestly say nothing.
  Future<String?> fetchServerVersion() async {
    try {
      final info = await _server.getServerInfo();
      return info.data?.version;
    } catch (_) {
      return null;
    }
  }

  api.UsersApi get _users => _api.getUsersApi();

  Future<TimelineData> fetchTimeline() async {
    final timeline = await _assets.getTimeline(limit: 200);
    final wall = await _albums.listAlbums();

    final items = timeline.data?.items;
    final albums = wall.data?.albums;
    if (items == null || albums == null) {
      throw const FormatException('the timeline answered no body');
    }

    final assets = [
      for (final item in items)
        PhotoAsset(
          id: item.id,
          takenAt: item.takenAt,
          isLivePhoto: item.livePhotoVideoId != null,
          thumbnailUrl: _session.thumbnailUrl(item.id),
        ),
    ];

    final memories = [
      for (final album in albums)
        if (album.type == api.AlbumSummaryTypeEnum.memory)
          MemorySummary(
            id: album.id,
            title: album.title,
            photoCount: album.photoCount,
            thumbnailUrl: switch (album.coverAssetIds) {
              final covers when covers.isNotEmpty => _session.thumbnailUrl(
                covers.first,
              ),
              _ => null,
            },
          ),
    ];

    return TimelineData(
      assets: assets,
      memories: memories,
      backup: _backupSnapshot(assets.length),
    );
  }

  Future<void> batch({
    required String action,
    required Iterable<String> ids,
  }) async {
    final list = ids.toList();
    if (list.isEmpty) return;
    final generatedAction = switch (action) {
      'favorite' => api.BatchRequestActionEnum.favorite,
      'hide' => api.BatchRequestActionEnum.hide_,
      'trash' => api.BatchRequestActionEnum.trash,
      _ => throw ArgumentError.value(action, 'action'),
    };
    await _assets.batchAssets(
      batchRequest: api.BatchRequest(
        (builder) => builder
          ..action = generatedAction
          ..ids = BuiltList<String>(list).toBuilder(),
      ),
    );
  }

  /// `GET /people`: the caller's named people, name-sorted by the server.
  Future<List<NamedPerson>> fetchNamedPeople() async {
    final response = await _people.listPeople();
    final people = response.data;
    if (people == null) return const [];
    return [
      for (final person in people)
        NamedPerson(
          clusterId: person.clusterId,
          name: person.name,
          photoCount: person.photoCount,
          thumbnailUrl: _absolute(person.thumbnail),
        ),
    ];
  }

  /// `GET /people/unnamed`: one keyset page of the caller's unnamed region.
  Future<UnnamedPage> fetchUnnamedPeople({
    String? cursor,
    int limit = 60,
  }) async {
    final response = await _people.listUnnamedPeople(
      cursor: cursor,
      limit: limit,
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('the unnamed list answered no body');
    }
    return UnnamedPage(
      items: [
        for (final cluster in data.items)
          UnnamedCluster(
            clusterId: cluster.clusterId,
            faceCount: cluster.faceCount,
            thumbnailUrl: _absolute(cluster.thumbnail),
          ),
      ],
      totalCount: data.totalCount,
      nextCursor: data.nextCursor,
    );
  }

  /// `GET /people/{clusterId}`: one cluster as the caller sees it. The 404 is
  /// the people surface's anti-enumeration pair (unknown id, or no visible
  /// face): both mean this group is not there for this caller.
  Future<ClusterDetail> fetchClusterDetail(String clusterId) async {
    try {
      final response = await _people.getPersonCluster(clusterId: clusterId);
      final data = response.data;
      if (data == null) {
        throw const FormatException('the cluster detail answered no body');
      }
      return ClusterDetail(
        clusterId: data.clusterId,
        label: data.label?.name,
        photoCount: data.photoCount,
        faces: [
          for (final face in data.faces)
            ClusterFace(
              id: face.id,
              takenAt: face.asset.takenAt,
              thumbnailUrl: _absolute(face.thumbnail),
            ),
        ],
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
      await _people.labelPerson(
        clusterId: clusterId,
        labelPersonRequest: api.LabelPersonRequest(
          (builder) => builder..name = name,
        ),
      );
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
      await _people.mergePeople(
        mergePeopleRequest: api.MergePeopleRequest(
          (builder) => builder
            ..sourceClusterIds = BuiltList<String>([sourceClusterId])
                .toBuilder()
            ..targetClusterId = targetClusterId,
        ),
      );
    } on DioException catch (error) {
      throw _peopleFailure(error, sourceClusterId);
    }
  }

  /// `GET /assets/timeline?clusterId=`: one person's photo wall (the timeline's
  /// page shape, narrowed to the cluster's distinct visible assets).
  Future<List<PhotoAsset>> fetchPersonWall(String clusterId) async {
    final response = await _assets.getTimeline(
      clusterId: clusterId,
      limit: 200,
    );
    final items = response.data?.items;
    if (items == null) return const [];
    return [
      for (final item in items)
        PhotoAsset(
          id: item.id,
          takenAt: item.takenAt,
          isLivePhoto: item.livePhotoVideoId != null,
          thumbnailUrl: _session.thumbnailUrl(item.id),
        ),
    ];
  }

  /// `GET /albums`: the caller's wall, own group then shared group.
  Future<List<AlbumSummaryData>> fetchAlbums() async {
    final response = await _albums.listAlbums();
    final albums = response.data?.albums;
    if (albums == null) {
      throw const FormatException('the album wall answered no body');
    }
    return [for (final album in albums) _albumSummary(album)];
  }

  /// `GET /albums/{id}`: one keyset page of the album's members.
  Future<AlbumDetailData> fetchAlbum(
    String albumId, {
    String? cursor,
    int limit = 60,
  }) async {
    final response = await _albums.getAlbum(
      albumId: albumId,
      cursor: cursor,
      limit: limit,
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('the album detail answered no body');
    }
    return AlbumDetailData(
      id: data.id,
      itemCount: data.itemCount,
      photoCount: data.photoCount,
      nextCursor: data.nextCursor,
      items: [
        for (final item in data.items)
          PhotoAsset(
            id: item.assetId,
            takenAt: item.asset.takenAt,
            thumbnailUrl: _absolute(item.asset.thumbnail),
          ),
      ],
    );
  }

  /// `GET /users/me`: the caller's own account.
  Future<MeProfile> fetchProfile() async {
    final response = await _users.getUserSelf();
    final data = response.data;
    if (data == null) {
      throw const FormatException('the account answered no body');
    }
    return MeProfile(
      id: data.id,
      name: data.name,
      email: data.email,
      isAdmin: data.role == api.UserRole.admin,
    );
  }

  /// `GET /users/me/sessions`: the caller's signed-in devices.
  Future<List<MeDevice>> fetchDevices() async {
    final response = await _users.listUserDevices();
    final devices = response.data;
    if (devices == null) return const [];
    return [
      for (final device in devices)
        MeDevice(
          id: device.id,
          name: device.deviceName ?? '',
          lastSeenAt: device.lastSeenAt,
          isCurrent: device.isCurrent,
          isWeb: device.kind == api.DeviceSessionKindEnum.web,
        ),
    ];
  }

  /// `DELETE /users/me/sessions/{id}`: sign one other device out.
  Future<void> revokeDevice(String id) => _users.revokeUserDevice(id: id);

  AlbumSummaryData _albumSummary(api.AlbumSummary album) => AlbumSummaryData(
    id: album.id,
    title: album.title,
    kind: switch (album.type) {
      api.AlbumSummaryTypeEnum.memory => AlbumKind.memory,
      api.AlbumSummaryTypeEnum.directory => AlbumKind.directory,
      _ => AlbumKind.sync,
    },
    role: album.callerRole == api.AlbumSummaryCallerRoleEnum.owner
        ? AlbumRole.owner
        : AlbumRole.viewer,
    isShared: album.isShared,
    coverAssetIds: album.coverAssetIds.toList(growable: false),
    coverUrl: album.coverAssetIds.isEmpty
        ? null
        : _session.thumbnailUrl(album.coverAssetIds.first),
    itemCount: album.itemCount,
    photoCount: album.photoCount,
    updatedAt: album.updatedAt,
    ownerName: album.owner?.name,
    ownerEmail: album.owner?.email,
    inTimeline: album.inTimeline,
  );

  String? _absolute(String? path) =>
      path == null || path.isEmpty ? null : _session.absolute(path);

  /// The backup snapshot is LOCAL until the backup engine lands: the timeline
  /// repository owns it (the same dev-session seam the timeline reads), and
  /// `LUMEMOR_BACKUP_STATE` flips the five-state card for a device walk-through.
  /// The counts are the visible wall's, not a library total -- the README says
  /// so; a backup endpoint replaces this method, not the card.
  BackupSnapshot _backupSnapshot(int visibleAssets) {
    const override = String.fromEnvironment('LUMEMOR_BACKUP_STATE');
    final phase = switch (override) {
      'running' => BackupPhase.running,
      'waiting_wifi' => BackupPhase.waitingWifi,
      'failed' => BackupPhase.failed,
      'paused' => BackupPhase.paused,
      'done' => BackupPhase.done,
      _ => BackupPhase.done,
    };
    final finished = phase == BackupPhase.done ? visibleAssets : 0;
    return BackupSnapshot(
      phase: phase,
      failedCount: phase == BackupPhase.failed ? 3 : 0,
      backedUpCount: finished,
      totalCount: visibleAssets,
    );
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
