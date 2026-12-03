import 'package:built_collection/built_collection.dart';
import 'package:dio/dio.dart';
import 'package:lumemor_api/lumemor_api.dart' as api;

import '../core/session.dart';
import 'albums_models.dart';
import 'browse_models.dart';
import 'me_models.dart';
import 'people_models.dart';
import 'places_models.dart';
import 'search_models.dart';
import 'timeline_models.dart';
import 'transport.dart';
import 'viewer_models.dart';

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
  /// [dio] is the transport seam: production leaves it null and the one
  /// configured Dio is built here; a test injects its own adapter so the
  /// status-code mappings (the 404 that becomes `AlbumGoneException`) are
  /// exercised without a network.
  LumemorApiClient(
    Session session, {
    ApiHooks hooks = const ApiHooks(),
    Dio? dio,
  }) : _session = session,
       _api = api.LumemorApi(
         dio:
             dio ??
             buildLumemorDio(
               baseUrl: session.apiRoot,
               trust: hooks.trust,
               onUnauthorized: hooks.onUnauthorized,
             ),
       ) {
    if (session.token.isNotEmpty) {
      _api.setBearerAuth('bearerAuth', session.token);
    }
  }

  final Session _session;
  final api.LumemorApi _api;

  api.AuthApi get _auth => _api.getAuthApi();

  api.AssetsApi get _assets => _api.getAssetsApi();

  api.AlbumsApi get _albums => _api.getAlbumsApi();

  api.PeopleApi get _people => _api.getPeopleApi();

  api.PlacesApi get _places => _api.getPlacesApi();

  api.SearchApi get _search => _api.getSearchApi();

  api.TagsApi get _tags => _api.getTagsApi();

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

  /// `POST /auth/logout`: revoke the session this client rides. The me page's
  /// sign-out runs it before the phone drops the credential.
  Future<void> logout() => _auth.logout();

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
          isFavorite: item.isFavorite,
          isVideo: item.kind == api.TimelineItemKindEnum.video,
          liveVideoId: item.livePhotoVideoId,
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
      'unfavorite' => api.BatchRequestActionEnum.unfavorite,
      'hide' => api.BatchRequestActionEnum.hide_,
      'unhide' => api.BatchRequestActionEnum.unhide,
      'trash' => api.BatchRequestActionEnum.trash,
      'restore' => api.BatchRequestActionEnum.restore,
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

  /// `POST /trash/batch`: the trash view's two actions. `delete` is the
  /// permanent arm; the page confirms before calling this.
  Future<void> batchTrash({
    required String action,
    required Iterable<String> ids,
  }) async {
    final list = ids.toList();
    if (list.isEmpty) return;
    final generatedAction = switch (action) {
      'restore' => api.TrashBatchRequestActionEnum.restore,
      'delete' => api.TrashBatchRequestActionEnum.delete,
      _ => throw ArgumentError.value(action, 'action'),
    };
    await _assets.batchTrash(
      trashBatchRequest: api.TrashBatchRequest(
        (builder) => builder
          ..action = generatedAction
          ..ids = BuiltList<String>(list).toBuilder(),
      ),
    );
  }

  /// `GET /assets/favorites`: every page of the caller's favorites, in the
  /// endpoint's own order. The wall shows a count, so the walk must reach the
  /// last page; a repeated cursor stops it (the contract promises opaque
  /// cursors, not a shape a malformed page cannot repeat).
  Future<BrowseData> fetchFavorites() => _walkBrowsePages(
    (cursor) => _assets.getFavorites(cursor: cursor, limit: 200),
  );

  /// `GET /assets/archived`: the same walk over the archive.
  Future<BrowseData> fetchArchived() => _walkBrowsePages(
    (cursor) => _assets.getArchived(cursor: cursor, limit: 200),
  );

  Future<BrowseData> _walkBrowsePages(
    Future<Response<api.TimelineResponse>> Function(String? cursor) fetch,
  ) async {
    final assets = <PhotoAsset>[];
    final seen = <String>{};
    String? cursor;
    while (true) {
      final response = await fetch(cursor);
      final data = response.data;
      if (data == null) {
        throw const FormatException('the browse list answered no body');
      }
      assets.addAll([for (final item in data.items) _timelineAsset(item)]);
      final next = data.nextCursor;
      if (next == null || next.isEmpty || !seen.add(next)) break;
      cursor = next;
    }
    return BrowseData(
      items: [for (final asset in assets) BrowseItem(asset: asset)],
    );
  }

  /// `GET /trash`: the bounded list is one response (no pagination), and it
  /// carries both day counts the page renders -- the instance retention for
  /// the subtitle and each row's server-computed `remainingDays` for its
  /// badge. Neither is re-derived here.
  Future<TrashSnapshot> fetchTrash() async {
    final response = await _assets.getTrash();
    final data = response.data;
    if (data == null) {
      throw const FormatException('the trash list answered no body');
    }
    return TrashSnapshot(
      retentionDays: data.retentionDays,
      records: [
        for (final item in data.items)
          TrashRecord(
            asset: PhotoAsset(
              id: item.id,
              takenAt: item.takenAt,
              isLivePhoto: item.livePhotoVideoId != null,
              isVideo: item.kind == api.TrashItemKindEnum.video,
              liveVideoId: item.livePhotoVideoId,
              thumbnailUrl: _session.thumbnailUrl(item.id),
            ),
            remainingDays: item.remainingDays,
          ),
      ],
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
    return [for (final item in items) _timelineAsset(item)];
  }

  /// `GET /search`: one page of the unified search (the text and semantic
  /// paths merged by the server) narrowed to the kind chip. An empty query is
  /// the pure filter browse -- the recent wall the empty state shows.
  Future<SearchPageData> search(
    SearchRequest request, {
    String? cursor,
    int limit = 100,
  }) async {
    final query = request.query.trim();
    final kinds = switch (request.kind) {
      SearchKind.all => null,
      SearchKind.photos => BuiltList<api.MediaKind>([api.MediaKind.image]),
      SearchKind.videos => BuiltList<api.MediaKind>([api.MediaKind.video]),
    };
    final response = await _search.searchAssets(
      query: query.isEmpty ? null : query,
      kinds: kinds,
      locale: request.locale,
      cursor: cursor,
      limit: limit,
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('the search answered no body');
    }
    return SearchPageData(
      items: [for (final item in data.items) _timelineAsset(item)],
      nextCursor: data.nextCursor,
    );
  }

  /// `GET /tags`: the caller's own vocabulary, name-ordered by the server.
  /// The search page's empty state offers each name as a chip, so the words
  /// on screen are the family's, never a sample's example phrasing.
  Future<List<String>> fetchSearchSuggestions() async {
    final response = await _tags.listTags();
    final tags = response.data;
    if (tags == null) return const [];
    return [for (final tag in tags) tag.name];
  }

  /// `GET /places`: the caller's cities, most recently photographed first.
  Future<List<PlaceCity>> fetchPlaceCities({required String locale}) async {
    final response = await _places.listPlaces(locale: locale);
    final places = response.data;
    if (places == null) {
      throw const FormatException('the places list answered no body');
    }
    return [
      for (final place in places)
        PlaceCity(
          placeId: place.placeId,
          name: place.name,
          country: place.country,
          assetCount: place.assetCount,
          latitude: place.latitude,
          longitude: place.longitude,
          takenAtFrom: place.takenAtFrom,
          takenAtTo: place.takenAtTo,
          coverUrls: [
            for (final id in place.representativeCoverAssetIds)
              _session.thumbnailUrl(id),
          ],
        ),
    ];
  }

  /// One city's wall: the search endpoint's `placeIds` filter, no text, first
  /// page (the contract's own place operation for "this city's photos").
  Future<List<PhotoAsset>> fetchPlaceWall(
    int placeId, {
    required String locale,
  }) async {
    final response = await _search.searchAssets(
      placeIds: BuiltList<int>([placeId]),
      locale: locale,
      limit: 200,
    );
    final data = response.data;
    if (data == null) return const [];
    return [for (final item in data.items) _timelineAsset(item)];
  }

  /// `GET /assets/{id}`: the viewer's detail -- the EXIF hot fields, the
  /// dimensions and weight, the locale-joined city, the faces with their
  /// boxes and the caller's labels, and the motion's id.
  Future<AssetDetailData> fetchAssetDetail(
    String assetId, {
    required String locale,
  }) async {
    final response = await _assets.getAsset(id: assetId, locale: locale);
    final data = response.data;
    if (data == null) {
      throw const FormatException('the asset detail answered no body');
    }
    final width = data.width ?? 0;
    final height = data.height ?? 0;
    final faces = <FaceBox>[];
    final people = <String, ViewerPerson>{};
    for (final face in data.faces) {
      final box = face.bbox;
      final label = face.label?.name;
      if (label != null && face.clusterId != null) {
        people[face.clusterId!] = ViewerPerson(
          clusterId: face.clusterId!,
          name: label,
        );
      }
      // A box needs the sensor dimensions to normalize against; a row the
      // metadata job has not refined yet (0) has no honest rectangle to draw.
      if (width <= 0 || height <= 0) continue;
      faces.add(
        FaceBox(
          x: box.x / width,
          y: box.y / height,
          width: box.w / width,
          height: box.h / height,
          label: label,
          clusterId: face.clusterId,
          thumbnailUrl: _absolute(face.thumbnail),
        ),
      );
    }
    final isVideo = data.kind == api.AssetDetailKindEnum.video;
    final liveVideoId = data.livePhotoVideoId;
    return AssetDetailData(
      id: data.id,
      takenAt: data.takenAt,
      takenAtZone: data.takenAtZone,
      width: data.width,
      height: data.height,
      fileSize: data.fileSize,
      cameraMake: data.exif.cameraMake,
      cameraModel: data.exif.cameraModel,
      placeName: data.place?.name,
      latitude: data.location?.lat,
      longitude: data.location?.lon,
      isLivePhoto: liveVideoId != null,
      durationMs: data.durationMs,
      motionAssetId: liveVideoId ?? (isVideo ? data.id : null),
      faces: List.unmodifiable(faces),
      people: List.unmodifiable(people.values),
    );
  }

  /// One timeline item as the wall's tile reads it.
  PhotoAsset _timelineAsset(api.TimelineItem item) => PhotoAsset(
    id: item.id,
    takenAt: item.takenAt,
    isLivePhoto: item.livePhotoVideoId != null,
    isFavorite: item.isFavorite,
    isVideo: item.kind == api.TimelineItemKindEnum.video,
    liveVideoId: item.livePhotoVideoId,
    thumbnailUrl: _session.thumbnailUrl(item.id),
  );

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
  ///
  /// A 404 (unknown id, deleted album, withdrawn share) becomes
  /// [AlbumGoneException]: the memory player's "cannot open" face needs the
  /// distinction, and the album surfaces keep their generic failure line.
  Future<AlbumDetailData> fetchAlbum(
    String albumId, {
    String? cursor,
    int limit = 60,
  }) async {
    try {
      final response = await _albums.getAlbum(
        albumId: albumId,
        cursor: cursor,
        limit: limit,
      );
      final data = response.data;
      if (data == null) {
        throw const FormatException('the album detail answered no body');
      }
      return _albumDetail(data);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        throw AlbumGoneException(albumId);
      }
      rethrow;
    }
  }

  AlbumDetailData _albumDetail(api.AlbumDetail data) => AlbumDetailData(
    id: data.id,
    itemCount: data.itemCount,
    photoCount: data.photoCount,
    nextCursor: data.nextCursor,
    items: [
      for (final item in data.items)
        PhotoAsset(
          id: item.assetId,
          takenAt: item.asset.takenAt,
          isVideo: item.asset.kind == api.AlbumItemAssetKindEnum.video,
          thumbnailUrl: _absolute(item.asset.thumbnail),
        ),
    ],
  );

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
