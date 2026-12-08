# lumemor_api.api.AssetsApi

## Load the API package
```dart
import 'package:lumemor_api/api.dart';
```

All URIs are relative to */api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**batchAssets**](AssetsApi.md#batchassets) | **POST** /assets/batch | Apply one set action to a batch of assets.
[**batchTrash**](AssetsApi.md#batchtrash) | **POST** /trash/batch | Apply one restore or delete action over a list of ids in the caller&#39;s trash.
[**deleteAsset**](AssetsApi.md#deleteasset) | **DELETE** /assets/{id} | Permanently delete one asset, files and all.
[**emptyTrash**](AssetsApi.md#emptytrash) | **POST** /trash/empty | Permanently delete everything in the caller&#39;s trash.
[**getArchived**](AssetsApi.md#getarchived) | **GET** /assets/archived | The caller&#39;s archived assets, one keyset page at a time.
[**getAsset**](AssetsApi.md#getasset) | **GET** /assets/{id} | Fetch the detail of one owned asset.
[**getAssetByDeviceId**](AssetsApi.md#getassetbydeviceid) | **GET** /assets/by-device-id/{deviceAssetId} | Look up an uploaded asset by its device identifier.
[**getAssetOriginal**](AssetsApi.md#getassetoriginal) | **GET** /assets/{id}/original | Download the original file of one owned asset.
[**getAssetThumbnail**](AssetsApi.md#getassetthumbnail) | **GET** /assets/{id}/thumbnail | Serve a derived thumbnail, or a video&#39;s poster frame.
[**getFavorites**](AssetsApi.md#getfavorites) | **GET** /assets/favorites | The caller&#39;s favorites, one keyset page at a time.
[**getTimeline**](AssetsApi.md#gettimeline) | **GET** /assets/timeline | The aggregated timeline, one keyset page at a time.
[**getTrash**](AssetsApi.md#gettrash) | **GET** /trash | List the caller&#39;s trashed assets with their retention countdown.
[**patchAsset**](AssetsApi.md#patchasset) | **PATCH** /assets/{id} | Edit the owner-level attributes of one asset.
[**playAsset**](AssetsApi.md#playasset) | **GET** /assets/{id}/play | Stream the transcoded playable copy of one owned video.
[**restoreAllTrash**](AssetsApi.md#restorealltrash) | **POST** /trash/restore-all | Restore every trashed asset of the caller.
[**restoreAsset**](AssetsApi.md#restoreasset) | **POST** /trash/{id}/restore | Restore one trashed asset.
[**uploadAsset**](AssetsApi.md#uploadasset) | **POST** /assets | Upload one photo, optionally with its Live Photo video.


# **batchAssets**
> BatchResponse batchAssets(batchRequest)

Apply one set action to a batch of assets.

The batch surface of the curation actions: one request applies one action -- favorite, unfavorite, hide, unhide, trash or restore -- to a list of up to 1000 asset ids, in one transaction. The endpoint follows set semantics: it is a convergence operation, not a state-change counter. Every id that resolves against the action's guard is applied (an id already in the target state is the idempotent no-op and still counts as affected), and every id that does not resolve -- unknown, or one the guard does not cover, the two indistinguishable -- is ignored and reported in the response's `missing` list. The two lists partition the request's distinct ids: no individual id ever fails the request, and a repeat of a successful batch converges to the same answer.  The guards differ by action, exactly as the single-asset faces do: favorite and unfavorite resolve CALLER-VISIBLE ids -- the caller's own assets plus the assets of every album shared to them, the same union the timeline aggregates (a sharee favorites what they see) -- while hide, unhide, trash and resolve's restore arm stay OWNER-scoped: curation and the trash lifecycle are the owner's alone, so another account's asset resolves for a sharee only through the favorite arms and reports as missing through every other.  This is the deliberate trade of the list surface: the byte-identical 404 anti-enumeration of the single-asset endpoints does not apply here. The caller handed the ids over themselves, so reporting the unresolvable ones back in `missing` hides nothing -- and hands honest clients their retry list.  `ids` must carry between 1 and 1000 entries: an empty list, or one past the cap, answers 400 `VALIDATION_FAILED`, as does an `action` outside the enum or a body that is not valid JSON (an id that is not a uuid fails the body decode). Repeated ids collapse to one application.  The whole batch commits as one transaction: the action's writes land together or not at all, so a partial batch never surfaces. Failures on resolvable ids are not expected -- the per-item guards turn foreign and already-in-state ids into no-ops, not errors -- so the all-or-nothing bound is the infrastructure safety, not a client-visible case.  The actions resolve to their single-row primitives: favorite / unfavorite write or remove the caller's per-user favorites rows; hide / unhide flip the owner-level archive switch of the row the id names (an archived asset leaves every family flow -- the timeline, the favorites, the people and places walls, the map, the memories, the search -- until unarchived); trash / restore run the trash lifecycle of the trash endpoints, Live Photo pair included (trashing or restoring the photo carries its component video row along, whichever row the id names).  The trash arm splits on the row's storage kind, its two semantics: a `blob` row is soft-deleted in place (the file stays until expiry), while an `external` row's file is MOVED into the server's trash area (`data/trash/<assetId>/`) with `original_path` and `trash_path` recorded on the row -- and the move needs the operating system's permission. A file the server cannot move (an unreadable source, an unwritable directory) fails the WHOLE batch explicitly with 500 `ASSET_TRASH_MOVE_FAILED`: nothing moves, nothing is written, the rows stay live -- the batch's one transaction rolls back and every file already moved is moved back. Restoring an external row moves the file back to its recorded original location by the same discipline (a location that can no longer receive it fails the batch the same way).  Events publish AFTER the commit, one per asset whose state actually changed -- the idempotent no-op stays silent, the same discipline as the single-asset restore: `asset.trashed` and `asset.restored` for trash and restore, `asset.updated` for hide and unhide (the archive switch is owner-level state, and every viewer of the shared timeline sees it change). favorite / unfavorite publish nothing: favorites are per-user state with no cross-user visibility effect, so no other session has anything to refresh. 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();
final BatchRequest batchRequest = {"action":"trash","ids":["0192f4a1-5b6c-7d8e-9f0a-2b3c4d5e6f70","0192f4a1-5b6c-7d8e-9f0a-2b3c4d5e6f71"]}; // BatchRequest | 

try {
    final response = api.batchAssets(batchRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->batchAssets: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **batchRequest** | [**BatchRequest**](BatchRequest.md)|  | 

### Return type

[**BatchResponse**](BatchResponse.md)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **batchTrash**
> TrashBatchResponse batchTrash(trashBatchRequest)

Apply one restore or delete action over a list of ids in the caller's trash.

The trash view's multi-select surface: one request applies one action (`restore` or `delete`) to a list of ids. The id resolution mirrors the assets batch's set semantics with a TRASH-SCOPED guard: only an id that is in the caller's trash at the time of the request resolves -- unknown ids, other accounts' assets (indistinguishable, so ids cannot be enumerated), rows already restored to the live views and rows the expiry job already purged land in the response's `missing` list instead, and the batch never fails over an individual id. The resolved ids' actions run under the same semantics the single-row endpoints pin: the restore clears a Live Photo pair's marks and an external row's record as the single-row restore does (no file moves), the delete runs the permanent-delete rules row by row (the shared-blob rule for a blob, the source removal for an external row), and the rows whose state actually changed announce the same events per row (`asset.restored` / `asset.deleted`).  `delete` is the destructive arm: the caller's client confirms first (the count in the sentence), exactly like the whole-trash empty. 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();
final TrashBatchRequest trashBatchRequest = {"action":"restore","ids":["0192f4a1-5b6c-7d8e-9f0a-2b3c4d5e6f70","0192f4a1-5b6c-7d8e-9f0a-2b3c4d5e6f71"]}; // TrashBatchRequest | 

try {
    final response = api.batchTrash(trashBatchRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->batchTrash: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **trashBatchRequest** | [**TrashBatchRequest**](TrashBatchRequest.md)|  | 

### Return type

[**TrashBatchResponse**](TrashBatchResponse.md)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteAsset**
> deleteAsset(id)

Permanently delete one asset, files and all.

The explicit permanent deletion -- the destructive surface beside the trash. It removes the asset row whatever its state (live or trashed: this endpoint does not route through the trash), and with it the asset's on-disk artifacts.  The file half splits on the storage kind. A `blob` row's original is removed under the shared-blob rule: content addressing means another owner's row (or any other row) with the same checksum references the SAME physical file, so the file is removed only when no other asset row references it; otherwise the row goes and the file stays. An `external` row's file is the family's own -- a photo in a directory album's source folder -- and this endpoint REMOVES IT. That is the only way a user deletes a photo from their folder through the app, and it is deliberately the explicit one: the trash (soft delete) never touches a source file. The derived serving copies (the per-asset thumbnail directory) belong to this asset id alone and are always removed. The component video row of a Live Photo is deleted with its photo (it is never an asset of its own).  The application-layer permission gate of the two-layer delete discipline: the owner of the asset, or an administrator. An id of another user's asset answers the same 404 `ASSET_NOT_FOUND` as an id that does not exist, byte for byte, so asset ids cannot be enumerated. The file-system layer of the gate is the operating system's own: an external source outside every album root the app was given, or one the process may not remove, is REFUSED and the row survives -- the design's \"无权 → 删除明确失败\" (a refused delete is an explicit failure, never a silent skip).  THE SOURCE FILE IS REMOVED BEFORE THE ROW, on the external arm -- the reverse of the blob arm's post-commit cleanup. The blob order tolerates a file failure because it would be a leak of bytes nobody else wanted; a source file is the family's, so a refused removal must leave the record standing or they lose the last trace of a photo still on disk. The row is locked across the two steps, so a restore racing the delete waits and then finds nothing.  The ordinary client \"delete\" is the trash (soft delete through the batch endpoint); this endpoint is the explicit bypass: the client that already knows it wants the asset gone forever, and the empty-trash surface. Repeating the request after a successful deletion answers 404 -- the asset no longer exists, exactly like an unknown id. 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Identifier of the asset.

try {
    api.deleteAsset(id);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->deleteAsset: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**| Identifier of the asset. | 

### Return type

void (empty response body)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **emptyTrash**
> TrashSweepResponse emptyTrash()

Permanently delete everything in the caller's trash.

The whole-trash delete: every row of the caller's trash right now goes for good, under the same rules the single-row permanent delete pins (the shared-blob reference rule keeps a file another row still uses; an external row's SOURCE FILE is removed from the family's folder; the derived trees go with the rows; the Live Photo pair goes together). Each purged row announces one `asset.deleted` on the activity stream, so the connected surfaces converge the way they follow the expiry job's purges.  THIS IS ONE OF THE TWO PLACES THE APP DELETES A FAMILY FILE. An external row's photo leaves the disk here (the expiry job is the other path). A file the operating system refuses to remove answers 500 `ASSET_SOURCE_DELETE_FAILED` and its row survives; the sweep stops so the operator can see the refusal, and a retry after the permission is fixed finds the rest.  The endpoint is idempotent: an empty trash answers 200 with `affected` 0 -- the sweep scans what is in the caller's trash at the time of the request, so the 404 of the single-row delete never appears. The sweep never touches another account's rows: the trash is owner-scoped, an empty answers only ever concern the caller's own deletes.  The caller confirms FIRST: the permanent deletion of every trashed asset is irreversible, so the client opens its confirmation dialog (naming the count it is about to destroy) before the request may fire. 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();

try {
    final response = api.emptyTrash();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->emptyTrash: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**TrashSweepResponse**](TrashSweepResponse.md)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getArchived**
> TimelineResponse getArchived(cursor, limit)

The caller's archived assets, one keyset page at a time.

The archived view: the caller's own assets whose archive switch is on. Untrashed rows only -- a trashed asset stays in the trash view until restored or expired, and a restored one returns here still archived -- and no Live Photo component rows (the pair is represented by its photo). The same ordering and keyset pagination as the timeline: `takenAt` descending with the id as the tiebreak, `limit` absent meaning 100 and capped at 200, `nextCursor` exactly when another page follows.  Unarchiving returns an asset to every family flow (the timeline, the favorites if favorited, the people and places walls, the map, the memories, the search); an album kept it visible all along, since the album is a reference container. `isFavorite` still reports the caller's favorites state of an archived asset -- the favorite row survives the archiving, exactly like it survives the trash. 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();
final String cursor = GN4WpRPw0AABkvShW2x9jp8KKzxNXm9w; // String | The `nextCursor` of the previous page; absent on the first page. An unparseable value answers 400 `VALIDATION_FAILED` (cursors are opaque strings produced by this endpoint, never assembled by clients). 
final int limit = 100; // int | Page size: the number of timeline items one response carries at most. Defaults to 100; values over 200 are answered with 200, values below 1 answer 400. 

try {
    final response = api.getArchived(cursor, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->getArchived: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cursor** | **String**| The `nextCursor` of the previous page; absent on the first page. An unparseable value answers 400 `VALIDATION_FAILED` (cursors are opaque strings produced by this endpoint, never assembled by clients).  | [optional] 
 **limit** | **int**| Page size: the number of timeline items one response carries at most. Defaults to 100; values over 200 are answered with 200, values below 1 answer 400.  | [optional] [default to 100]

### Return type

[**TimelineResponse**](TimelineResponse.md)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAsset**
> AssetDetail getAsset(id, locale)

Fetch the detail of one owned asset.

The asset detail: the identity and storage fields of the upload response plus the refinements the pipeline produced afterwards -- dimensions, duration, blurhash, the EXIF hot fields, and readiness -- the owner-level editable attributes (`description`, `isArchived`, and the `takenAt` / `latitude` / `longitude` edits `PATCH` writes), which the asset detail view renders, the asset's faces with the caller's own label of each face's cluster (`faces`), which the detail view's people section renders and the people write endpoints maintain, and the caller's own tags on the asset (`tags`, name ascending), which the detail view's tag section renders and the tags endpoints maintain -- another account's tags on the same asset never surface here.  Access is the caller-visible gate: the asset's owner, and every member of an album the caller sees -- their own sync and directory albums plus every album shared to them (the same album union the timeline aggregates). An id none of those cover answers the same 404 `ASSET_NOT_FOUND` as an id that does not exist, byte for byte, so asset ids cannot be enumerated. The owner's reads keep their current shape: a trashed or archived asset answers 200 (`isTrashed`, `isArchived` honest) because the owner's album memberships outlive both marks; for a sharee the same holds by id -- the family flows list live rows only, so an archived or trashed shared asset surfaces only where its album keeps it (an album keeps its archived members) and stays readable at its known id until the share itself goes.  A trashed asset answers 200 with `isTrashed: true` -- the trash view reads the detail the same way. The component video row of a Live Photo is readable by its id (the detail, the original download and the transcoded play stream resolve it through `livePhotoVideoId`; it counts a transcode job of its own) but never appears in the timeline. 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Identifier of the asset.
final String locale = zh-Hans; // String | The display locale of the `place` face's name: `en` or `zh-Hans`, the instance's UI language set. Absent means `en`. A value outside the set answers 400 `VALIDATION_FAILED` (the `GET /places` parameter's own shape -- the web app owns the active locale and passes it along; the server never guesses it from headers). 

try {
    final response = api.getAsset(id, locale);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->getAsset: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**| Identifier of the asset. | 
 **locale** | **String**| The display locale of the `place` face's name: `en` or `zh-Hans`, the instance's UI language set. Absent means `en`. A value outside the set answers 400 `VALIDATION_FAILED` (the `GET /places` parameter's own shape -- the web app owns the active locale and passes it along; the server never guesses it from headers).  | [optional] [default to 'en']

### Return type

[**AssetDetail**](AssetDetail.md)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAssetByDeviceId**
> AssetResponse getAssetByDeviceId(deviceAssetId)

Look up an uploaded asset by its device identifier.

The backup idempotency probe: the app asks, before uploading a local file, whether its `deviceAssetId` already exists for this account, and skips the upload when it does.  The lookup is owner-scoped -- a `deviceAssetId` of another user's asset is invisible and answers 404. The `state` field mirrors what a re-upload of the same content would produce: `duplicate` when the asset is live, `trashed` when it sits in the trash (the client can then offer restore or save-as-new before spending bandwidth). 404 means the device has not uploaded this identifier (or only under another account). 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();
final String deviceAssetId = deviceAssetId_example; // String | The device-side identity the asset was uploaded with.

try {
    final response = api.getAssetByDeviceId(deviceAssetId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->getAssetByDeviceId: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **deviceAssetId** | **String**| The device-side identity the asset was uploaded with. | 

### Return type

[**AssetResponse**](AssetResponse.md)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAssetOriginal**
> Uint8List getAssetOriginal(id)

Download the original file of one owned asset.

Streams the stored original bytes as a download. It is available immediately after the upload: the original is the uploaded content-addressed file itself, not a pipeline product.  A LIVE PHOTO ANSWERS AS ONE ARCHIVE. The still alone is not what the family kept -- the pair is -- so this endpoint answers `application/zip` holding the still and its motion (the stored originals themselves: nothing is re-encoded). The archive is named after the still's stem (`IMG_1234.zip`), and a display name both files share is suffixed rather than overwritten.  WHICH MOTION RIDES: one that arrived as a file of its own -- the paired upload's video, or a later half matched by content identifier -- is part of the pair and always rides along. One the server extracted from the still's own bytes (a single-file \"motion photo\") already sits inside the still, so it rides only when the caller's `downloadIncludeEmbeddedVideos` preference is on (default `false`); with the switch off the archive holds the still alone. A motion deleted since the pair formed, or one whose bytes are missing, likewise leaves the still alone: a broken pair degrades to a plain photo, never to an error.  Every other asset keeps the plain original branch below.  The download is always an attachment: `Content-Disposition: attachment; filename*=UTF-8''...` with the original file name escaped per RFC 5987 -- every byte outside the attribute character set is percent-encoded, which rules out header injection and in-browser rendering alike (SVG is not in the upload whitelist, so the download-only rule covers every stored format). `Content-Type` is the asset's stored MIME type. The response carries the same `ETag` and `Cache-Control` validators as the thumbnail (the original bytes are content-addressed, hence immutable).  Byte ranges follow the Go standard library's `ServeContent` semantics: a satisfiable single range answers 206 with `Content-Range`; multiple ranges answer a `multipart/byteranges` body; an unsatisfiable range answers 416 with the total size in `Content-Range`; a malformed Range header is ignored and the full body answers 200.  The same caller-visible gate as every asset endpoint: the owner, or a member of an album the caller sees -- foreign and unknown ids answer byte-identical 404 `ASSET_NOT_FOUND`. 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Identifier of the asset.

try {
    final response = api.getAssetOriginal(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->getAssetOriginal: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**| Identifier of the asset. | 

### Return type

[**Uint8List**](Uint8List.md)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/octet-stream, application/zip, application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAssetThumbnail**
> Uint8List getAssetThumbnail(id, size)

Serve a derived thumbnail, or a video's poster frame.

The static serving copy of the asset:  - image assets: the derived thumbnail of the requested size --   `tile` (fits the 250px timeline box), `view` (long edge   capped at 1080px), `original` (the full-resolution   re-encode, written only when the instance enabled full-size   derivatives -- off by default, so `original` otherwise answers   404 `ASSET_NOT_READY` forever) -- served as `image/avif`, or   `image/webp` when the instance's derivative format is webp; - video assets: the poster frame, whatever `size` says -- the   poster (the first frame, scaled into the tile box) is the   video's thumbnail, while the playable stream is the   transcoded copy of `GET /assets/{id}/play` -- served as   `image/jpeg`.  The response is a private immutable static asset: `Cache-Control: private, max-age=31536000, immutable`, and a strong `ETag` built from the first 16 hex characters of the asset's checksum (quoted). A matching `If-None-Match` answers 304 with the same validators and no body. Conditional requests and byte ranges otherwise follow the Go standard library's `ServeContent` semantics.  The asset exists but its derived file is absent -- the thumbnail job has not run yet, or failed and is retrying -- answers 404 `ASSET_NOT_READY`: the client renders the blurhash or a placeholder and waits for the `asset.ready` event instead of treating the asset as gone. `ASSET_NOT_FOUND`, by contrast, means the id is unknown or not caller-visible: the detail endpoint's album-union gate applies here too (the owner, or a member of an album the caller sees), with byte-identical 404 bodies for foreign and unknown ids.  `size` must be one of the three values below; anything else (including a missing `size`) answers 400 `VALIDATION_FAILED`. 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Identifier of the asset.
final String size = tile; // String | The serving size: `tile` for the timeline, `view` for the inline display, `original` for the full-resolution serving copy. Video assets answer the poster frame for every value. 

try {
    final response = api.getAssetThumbnail(id, size);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->getAssetThumbnail: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**| Identifier of the asset. | 
 **size** | **String**| The serving size: `tile` for the timeline, `view` for the inline display, `original` for the full-resolution serving copy. Video assets answer the poster frame for every value.  | 

### Return type

[**Uint8List**](Uint8List.md)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: image/avif, image/webp, image/jpeg, application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getFavorites**
> TimelineResponse getFavorites(cursor, limit)

The caller's favorites, one keyset page at a time.

The favorites view: the assets the calling user favorites, filtered to the live view -- archived assets, assets in the trash and the component video rows of Live Photos never appear -- with every item carrying `isFavorite: true` by construction (the listing joins the caller's favorites rows).  The view shares the timeline's shape, ordering and pagination: `takenAt` descending with the id as the tiebreak, `limit` absent meaning 100 and capped at 200, and the opaque `cursor` handed back as `nextCursor` precisely when another page follows, so the same wall UI that walks the timeline walks the favorites.  Favorites are per-user state written by the batch endpoint's favorite action, and the view is the caller's favorites rows crossed with CALLER-VISIBLE assets: the caller's own, plus the assets of every album shared to them -- the same album union the timeline aggregates. A sharee's favorites of shared assets appear here; a revoked share removes the assets from the view (the favorite row itself survives and resurfaces if the album is shared again). Hiding (or trashing) a favorited asset removes it from this view; it returns when unarchived (or restored), the favorite row untouched -- an idempotent per-user mark, not a copy of the asset. 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();
final String cursor = GN4WpRPw0AABkvShW2x9jp8KKzxNXm9w; // String | The `nextCursor` of the previous page; absent on the first page. An unparseable value answers 400 `VALIDATION_FAILED` (cursors are opaque strings produced by this endpoint, never assembled by clients). 
final int limit = 100; // int | Page size: the number of timeline items one response carries at most. Defaults to 100; values over 200 are answered with 200, values below 1 answer 400. 

try {
    final response = api.getFavorites(cursor, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->getFavorites: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cursor** | **String**| The `nextCursor` of the previous page; absent on the first page. An unparseable value answers 400 `VALIDATION_FAILED` (cursors are opaque strings produced by this endpoint, never assembled by clients).  | [optional] 
 **limit** | **int**| Page size: the number of timeline items one response carries at most. Defaults to 100; values over 200 are answered with 200, values below 1 answer 400.  | [optional] [default to 100]

### Return type

[**TimelineResponse**](TimelineResponse.md)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getTimeline**
> TimelineResponse getTimeline(cursor, limit, clusterId, placeIds, albumId)

The aggregated timeline, one keyset page at a time.

The aggregated timeline of the caller: the union of the albums that feed it -- the caller's sync album (the core backup stream, never excludable), the caller's own directory albums, and every album shared to the caller regardless of type (memory albums included) -- minus the albums the caller turned off with the per-user \"keep out of the timeline\" preference (a missing preference row means kept in). The caller's own memory albums never feed their own timeline: in-stream curation would be pure duplication. One asset visible through several albums appears once.  Every item is live by construction: archived assets, assets in the trash, and the component video rows of Live Photos never appear.  `isFavorite` is per-user state: it reports whether the CALLING user favorites the asset (the favorites rows the batch endpoint writes), whatever the asset's owner -- the same item is a favorite for one viewer and a plain tile for another.  Pages are keyset-paginated with an opaque cursor: the response carries `nextCursor` exactly when another page exists, and the client passes it back as `cursor` to continue after the last item of the page. Cursors are stable for the ordering key (`takenAt` descending, `id` as the tiebreak); an asset uploaded with an older `takenAt` than the cursor appears only in a fresh pagination run, never in the current one. The first page omits the `cursor` parameter.  `limit` bounds the page size: absent means the default of 100, a value over 200 is answered with the maximum of 200, and a value below 1 answers 400 `VALIDATION_FAILED`.  `albumId` narrows the response to that album's own timeline instead of the aggregate: the album's items in the same ordering and filtering. The caller must be able to see the album (own album of any type, or an album shared to the caller); an album that does not exist or is not visible answers the empty list, not an error, so album ids cannot be probed for existence through this endpoint.  `clusterId` narrows the response to one face cluster's own photos -- the person detail's photo wall: the distinct live assets carrying at least one of the cluster's faces that the caller can see, in the same ordering and per-user favourite flags, deduplicated by asset (two faces of the person in one photo are one item). The narrows are mutually exclusive: a request carrying more than one answers 400 `VALIDATION_FAILED`. A cluster that does not exist or is not visible to the caller answers the empty list, not an error -- the same anti-enumeration shape as `albumId`.  `placeIds` narrows the response to the live assets resolved to one of those places (GeoNames ids) -- the place detail's photo wall, and the map panel's read for the spot a pin or a bubble stands for. Every item passes the same caller-visible live filter and carries the same per-user favourite flag as the aggregate; an id no caller-visible asset resolves to contributes nothing, so the answer is the empty list rather than an error. 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();
final String cursor = GN4WpRPw0AABkvShW2x9jp8KKzxNXm9w; // String | The `nextCursor` of the previous page; absent on the first page. An unparseable value answers 400 `VALIDATION_FAILED` (cursors are opaque strings produced by this endpoint, never assembled by clients). 
final int limit = 100; // int | Page size: the number of timeline items one response carries at most. Defaults to 100; values over 200 are answered with 200, values below 1 answer 400. 
final String clusterId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Restrict the response to one face cluster's photos (the person detail's wall). Mutually exclusive with `albumId` and `placeIds`; an unknown or invisible cluster answers the empty list. 
final BuiltList<int> placeIds = ; // BuiltList<int> | Restrict the response to assets resolved to one of these places (GeoNames ids) -- the place detail's wall and the map panel's read. Mutually exclusive with `albumId` and `clusterId`; ids no visible asset resolves to answer the empty list. 
final String albumId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Restrict the response to the timeline of this one album (an album the caller owns or that is shared to the caller) instead of the aggregate. An unknown or invisible album answers the empty list. An album is a reference container: its archived members ride the walk (the archive removes an asset from the family flows, never from the album that holds it). A memory is a family-flow surface of its own, so its archived members leave the walk exactly like they leave the aggregate -- and for a memory shared to the caller the walk honors the re-share ground: the items are the members the memory's owner currently sees, revalidated at read time (a photo whose source visibility died leaves the walk), while the memory's owner keeps the plain membership. 

try {
    final response = api.getTimeline(cursor, limit, clusterId, placeIds, albumId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->getTimeline: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cursor** | **String**| The `nextCursor` of the previous page; absent on the first page. An unparseable value answers 400 `VALIDATION_FAILED` (cursors are opaque strings produced by this endpoint, never assembled by clients).  | [optional] 
 **limit** | **int**| Page size: the number of timeline items one response carries at most. Defaults to 100; values over 200 are answered with 200, values below 1 answer 400.  | [optional] [default to 100]
 **clusterId** | **String**| Restrict the response to one face cluster's photos (the person detail's wall). Mutually exclusive with `albumId` and `placeIds`; an unknown or invisible cluster answers the empty list.  | [optional] 
 **placeIds** | [**BuiltList&lt;int&gt;**](int.md)| Restrict the response to assets resolved to one of these places (GeoNames ids) -- the place detail's wall and the map panel's read. Mutually exclusive with `albumId` and `clusterId`; ids no visible asset resolves to answer the empty list.  | [optional] 
 **albumId** | **String**| Restrict the response to the timeline of this one album (an album the caller owns or that is shared to the caller) instead of the aggregate. An unknown or invisible album answers the empty list. An album is a reference container: its archived members ride the walk (the archive removes an asset from the family flows, never from the album that holds it). A memory is a family-flow surface of its own, so its archived members leave the walk exactly like they leave the aggregate -- and for a memory shared to the caller the walk honors the re-share ground: the items are the members the memory's owner currently sees, revalidated at read time (a photo whose source visibility died leaves the walk), while the memory's owner keeps the plain membership.  | [optional] 

### Return type

[**TimelineResponse**](TimelineResponse.md)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getTrash**
> TrashResponse getTrash()

List the caller's trashed assets with their retention countdown.

The trash view of the caller: every asset the caller soft deleted, newest deletion first, each with the countdown of whole days until the expiry job removes it. Retention is the instance setting `trash_retention_days` (default 30): the expiry job runs hourly and permanently deletes rows whose `deletedAt` fell past the retention window, so an item shows `remainingDays` 0 on its way out (the row survives only until the next job run) and disappears afterwards -- restoring it then answers 404, it does not resurrect.  `remainingDays` counts the days left rounded up: an asset trashed moments ago with the default retention shows 30. The list is owner-scoped and bounded: it answers at most the 200 most recent deletions (the trash is a recovery view for recent deletes, and older items age out through expiry long before the bound could bite). The component video rows of Live Photos never appear: the pair is represented by its photo. `retentionDays` carries the instance setting the countdowns were computed against -- the note the trash page renders its number from.  Both storage kinds list here, and for an `external` row (a directory album's referenced photo) the listed file is still in the family's folder: the delete wrote the record only. A third state, `missing`, never appears -- those rows are the rescan's orphan marks, whose file left its folder on its own and which no restore can reach. 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();

try {
    final response = api.getTrash();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->getTrash: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**TrashResponse**](TrashResponse.md)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **patchAsset**
> AssetDetail patchAsset(id, assetPatch, locale)

Edit the owner-level attributes of one asset.

The partial edit of the owner-level attributes of an asset: `description`, the free text the detail panel renders, `isArchived`, the owner-level switch that keeps the asset out of every family flow until it returns, `takenAt`, the manual capture-time edit, and the `latitude` / `longitude` pair, the manual location edit. All body fields are optional but at least one must be present (a field set to JSON null counts as absent, so a body of nulls is the empty patch); a request that carries none answers 400 `VALIDATION_FAILED`. Only the fields the request carries update -- the rest keep their values -- and the response is the full asset detail after the edit, the same shape `GET /assets/{id}` serves.  The edit follows set semantics: patching a field with the value the row already carries is the idempotent no-op -- the answer stays the 200 success with the row's current state, nothing is written (not even `updated_at`), and NO `asset.updated` event fires. A patch that actually changes any field publishes exactly ONE `asset.updated` event (the asset id and kind, after the commit): every field is owner-level asset state, so the same announcement refreshes every viewer of the shared timeline and the detail panel. The description alone has no timeline effect -- it is detail-panel content -- but it is asset state the event covers all the same. The response serves the caller's tags on the asset beside the faces, both unchanged by this edit (the tags endpoints maintain them): the full detail shape `GET /assets/{id}` serves.  Access is owner-only, the attribute-editing row of the permission matrix: there is deliberately no administrator override here (unlike the permanent delete), so an id that is unknown or foreign answers the same 404 `ASSET_NOT_FOUND`, byte for byte, as every asset endpoint -- asset ids cannot be enumerated. A trashed asset is editable like it is readable (the detail answers 200 with `isTrashed: true`): the edit lands on the row and resurfaces with the restore. The archive switch this endpoint flips is the same one the batch endpoint's `hide` / `unhide` actions flip, so the two surfaces agree on the state of an asset.  `description` carries at most 10,000 Unicode characters (runes); above that the request answers 400 `VALIDATION_FAILED`. The value replaces the stored text wholesale -- an empty string is a valid patch and clears it.  `takenAt` replaces the capture time with a WRITE INTO THE ORIGINAL FILE: the image's EXIF (`DateTimeOriginal` and `OffsetTimeOriginal`) or the video's `creation_time` is rewritten atomically, and only then do the row's filesystem facts follow (the checksum, the size, the external snapshot). The timestamp MUST carry a UTC offset (RFC 3339's `Z` or `+hh:mm` designator): the offset is the capture zone the info panel displays beside the time, so a zone-less value is ambiguous and answers 400 `VALIDATION_FAILED` -- the same value decides where the photo sits on the timeline (the instant) and which offset renders beside it (the offset). The edit is a content change: the response's `checksum` and the twins' `contentCopies` reflect the new bytes, the stored `takenAtSource` becomes `exif` (the file now carries the value), and the one `asset.updated` event fires.  The write is gated by the source rule, enforced HERE rather than only in the UI: a managed original answers to its owner; a directory-source photo answers only when the caller owns the album, its source was writable at creation, and the album's `allowAppWrites` switch is on. An asset outside that rule answers 403 `ASSET_METADATA_READONLY` and nothing changes. A format with no standard capture-time field (PNG and the like) answers 409 `ASSET_METADATA_UNSUPPORTED`; an asset that changed while the edit ran answers 409 `ASSET_METADATA_WRITE_FAILED` with nothing written; a failed file write answers 500 `ASSET_METADATA_WRITE_FAILED` with the original bytes and the row untouched.  `latitude` and `longitude` are the manual location edit, and they ride together: the pair replaces the asset's location wholesale (carrying one alone answers 400 `VALIDATION_FAILED` -- half a coordinate is no location). The written pair is what the info panel renders (`location`) and what the place resolution runs on: the resolved city follows the pin (the nearest city within the resolution threshold, or no place at all when the point sits beyond one -- the honest absence). The camera-recorded GPS in `exif` keeps the file's own reading and is not touched. A deployment without the baked place data keeps the resolved place whatever it held: the coordinates still stand, the city join stays out of the edit. 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Identifier of the asset.
final AssetPatch assetPatch = {"description":"Sunset over the lake, our first evening there."}; // AssetPatch | 
final String locale = zh-Hans; // String | The display locale of the response's `place` face: the `GET /assets/{id}` parameter's own shape, riding the same-shape discipline -- the PATCH response serves the detail exactly as the GET serves it, place join included. 

try {
    final response = api.patchAsset(id, assetPatch, locale);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->patchAsset: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**| Identifier of the asset. | 
 **assetPatch** | [**AssetPatch**](AssetPatch.md)|  | 
 **locale** | **String**| The display locale of the response's `place` face: the `GET /assets/{id}` parameter's own shape, riding the same-shape discipline -- the PATCH response serves the detail exactly as the GET serves it, place join included.  | [optional] [default to 'en']

### Return type

[**AssetDetail**](AssetDetail.md)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **playAsset**
> Uint8List playAsset(id)

Stream the transcoded playable copy of one owned video.

Streams the web-safe transcoded MP4 of a video asset: the pipeline's transcode job re-encoded the original into H.264 video (yuv420p) plus AAC audio -- the pair every browser plays natively -- with the movie index relocated to the front of the container (`+faststart`), so playback begins while the file is still downloading. The stream is served inline as `video/mp4` with no `Content-Disposition`: it feeds the client's video element, while downloading the original bytes stays on `GET /assets/{id}/original` (the transcoded copy is a derivative, never the archival original).  The response is a private immutable static asset like the thumbnail: `Cache-Control: private, max-age=31536000, immutable`, and a strong `ETag` built from the first 16 hex characters of the asset's checksum (quoted) -- the transcode is a deterministic function of the immutable original bytes, so the tag is stable across re-runs of the job. A matching `If-None-Match` answers 304 with the same validators and no body.  Byte ranges follow the Go standard library's `ServeContent` semantics (video seeking needs them): a satisfiable single range answers 206 with `Content-Range`; multiple ranges answer a `multipart/byteranges` body; an unsatisfiable range answers 416 with the total size in `Content-Range`; a malformed Range header is ignored and the full body answers 200.  Only the video family has a playable stream: a standalone video and a Live Photo's component video row alike (linked through `livePhotoVideoId` -- since the component counts a transcode job of its own, its playable copy arrives exactly like any video's, and the pair's motion plays through this endpoint by the component's id). An image asset answers 404 `ASSET_NOT_FOUND` -- there is nothing to play by that id, and the answer is the asset's own not-found envelope, the same anti-enumeration shape (byte for byte) as an unknown or a foreign id. A video whose transcode has not been produced yet -- the pipeline is still running, or the transcode job failed and is retrying -- answers 404 `ASSET_NOT_READY`: the client renders the poster frame (the thumbnail endpoint serves it) and waits for the `asset.ready` event instead of treating the asset as gone; for a Live Photo component, whose readiness the pair's photo announces on its own schedule, the client keeps the still photo until the stream appears. The standalone video pipeline counts three jobs (metadata, thumbnail, transcode), so its readiness follows all three; the component's counter counts its transcode alone. 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Identifier of the asset.

try {
    final response = api.playAsset(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->playAsset: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**| Identifier of the asset. | 

### Return type

[**Uint8List**](Uint8List.md)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: video/mp4, application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **restoreAllTrash**
> TrashSweepResponse restoreAllTrash()

Restore every trashed asset of the caller.

The whole-trash restore: every row of the caller's trash right now returns to the live views, the newest deletion last. The Live Photo pair restores as one asset (its component video row rides the photo's restore), an external row's record clears like a blob's (no file ever moved, so none moves back), and the rows that actually left the trash announce one `asset.restored` each on the activity stream.  The endpoint is idempotent: an empty trash answers 200 with `affected` 0 -- there is no not-found surface, the sweep scans what is in the caller's trash at the time of the request, so the 404 of the single-row restore never appears. The sweep never touches another account's rows (the trash is owner-scoped) and never reaches rows that are already live.  The caller confirms nothing: a whole restore is reversible through the timeline's own trash flow, so unlike the empty arm no confirmation gate is specified -- the client runs it directly. 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();

try {
    final response = api.restoreAllTrash();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->restoreAllTrash: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**TrashSweepResponse**](TrashSweepResponse.md)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **restoreAsset**
> restoreAsset(id)

Restore one trashed asset.

Clears the trash mark of one asset: the row becomes live again and re-enters the timeline (its album memberships were never removed -- a trashed asset is filtered out of the live views, not evicted from its albums). The component video row of a Live Photo is restored with its photo.  The restore splits on the row's storage kind, but the two arms are now the same record clear: a `blob` row's file never moved (the mark was the whole trash), and an `external` row's file never moved either -- it is a photo in a folder the family owns, and deleting it writes the record only. So the restore clears the mark and nothing else, and the file has been exactly where it always was.  A `missing` row (the rescan marked the file gone from its folder) is not restorable: clearing its mark would claim a file the app does not have. Its return path is the next scan, which revives the row if the file reappears at its position.  The operation follows set semantics: restoring an asset that is already live succeeds (204, nothing to do) -- a client that races another restore, or asks twice, converges instead of erroring; the row is already in the desired state. Only an id that is unknown, or that belongs to another account while the caller is not its owner, answers 404 -- byte-identical for both cases, so asset ids cannot be enumerated. An asset whose row the expiry job already removed answers 404 as well: a purge is not reversible.  The retention countdown of the trash list is the only signal that a restore is still possible; after the row is gone, the content itself can only return through a re-upload (which the upload idempotency answers as a fresh asset) or, for a directory album's source file, the next rescan's add arm. 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();
final String id = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Identifier of the trashed asset.

try {
    api.restoreAsset(id);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->restoreAsset: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**| Identifier of the trashed asset. | 

### Return type

void (empty response body)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **uploadAsset**
> AssetResponse uploadAsset(deviceAssetId, fileName, photo, deviceCreatedAt, deviceTimeZone, liveVideo)

Upload one photo, optionally with its Live Photo video.

The backup upload endpoint: one photo per request, streamed into content-addressed storage while it is read, with the Live Photo pairing video riding the same request as a second file part.  The request body is `multipart/form-data` with these parts:  - `deviceAssetId` (text, required) -- the stable identity the   uploading device assigned to the file; together with the   account it scopes the device idempotency of backups. - `fileName` (text, required) -- the original client-side file   name of the photo, recorded as the asset's   `originalFilename`. - `deviceCreatedAt` (text, optional) -- the capture time the   device reports, RFC 3339 with offset. It seeds the asset's   `takenAt` until the metadata pipeline refines it from EXIF. - `deviceTimeZone` (text, optional) -- the IANA time zone name   of the capture location; it feeds the metadata pipeline's   timezone fallback chain and is not validated at upload. - `photo` (file, required) -- the photo bytes. - `liveVideo` (file, optional) -- the pairing video of a Live   Photo; present only together with `photo`.  Part order is part of the contract: all text fields precede every file part, and the `liveVideo` part follows the `photo` part. The server streams file parts to disk without buffering them, so every field must be known and validated before the first file byte is accepted -- a file part arriving before the required fields, a text field after a file part, or a `liveVideo` without a preceding `photo` answers 400 `VALIDATION_FAILED`. Each text field value is capped at 1024 bytes; `deviceAssetId`, `fileName` and `deviceTimeZone` carry the length bounds below. The storage extension and the media kind derive from the *file part's own* file name, and the payload must be consistent with it: a renamed file of another type answers 400 `VALIDATION_FAILED`.  Uploads are idempotent through the owner-scoped checksum: re-uploading identical bytes never creates a second asset. Every success answers 200; the outcome is one of three states, discriminated by the `state` field of the response body:  - `created`: no asset with this checksum existed; a new   asset was created (a Live Photo created two rows, the   response describes the photo). - `duplicate`: an identical asset of the same owner is   live; that asset is returned. - `trashed`: an identical asset of the same owner sits in   the trash; that asset is returned (with `isTrashed: true`)   so the client can offer the user restore or save-as-new.  A Live Photo's motion bytes are content, not a second copy: when the `liveVideo` part's checksum already names a LIVE video of the same owner, the server reuses that row as the pair's motion instead of storing the bytes again. The upload still answers 200 `created` for the photo, and the answer's `notices` says what happened so the client can tell the user (the client MUST surface them). Motion bytes that exist only in the trash are never reused and never duplicated: the upload answers 409 `ASSET_COMPONENT_CONFLICT`, so the user can decide about that trashed video first.  The reverse direction is answered with a notice, not a conflict: uploading a video whose bytes already play as a Live Photo's motion hits that hidden component row through the checksum or the device identity, and the answer is 200 `duplicate` -- the content genuinely exists -- carrying `LIVE_PHOTO_MOTION_ALREADY_STORED` so the client can say why the upload does not list separately. A component in the trash keeps the ordinary `trashed` answer (the client's restore / save-as dialog already explains it), and a plain live asset keeps the ordinary `duplicate` with no notice.  Each file is capped at the instance's per-file upload limit (2 GiB by default); a file over the limit aborts mid-stream with 413 `ASSET_TOO_LARGE`. This endpoint takes multipart bodies, not JSON, and is deliberately exempt from the API-wide JSON body cap; the per-file upload limit governs instead. 

### Example
```dart
import 'package:lumemor_api/api.dart';
// TODO Configure API key authorization: cookieAuth
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('cookieAuth').apiKeyPrefix = 'Bearer';

final api = LumemorApi().getAssetsApi();
final String deviceAssetId = deviceAssetId_example; // String | Stable device-side identity of the uploaded file.
final String fileName = fileName_example; // String | Original client-side file name of the photo.
final MultipartFile photo = BINARY_DATA_HERE; // MultipartFile | The photo bytes; their file part name carries the extension.
final DateTime deviceCreatedAt = 2013-10-20T19:20:30+01:00; // DateTime | Capture time reported by the device (RFC 3339 with offset). Optional; when absent the server records the upload time until the metadata pipeline refines it. 
final String deviceTimeZone = deviceTimeZone_example; // String | IANA time zone name of the capture location, for the metadata pipeline's timezone fallback chain. Not validated at upload time. 
final MultipartFile liveVideo = BINARY_DATA_HERE; // MultipartFile | The Live Photo pairing video; present only together with `photo`. The server stores it as a linked component row that never appears in the timeline, and queues its transcode so the pair's motion is playable in the browser. 

try {
    final response = api.uploadAsset(deviceAssetId, fileName, photo, deviceCreatedAt, deviceTimeZone, liveVideo);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AssetsApi->uploadAsset: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **deviceAssetId** | **String**| Stable device-side identity of the uploaded file. | 
 **fileName** | **String**| Original client-side file name of the photo. | 
 **photo** | **MultipartFile**| The photo bytes; their file part name carries the extension. | 
 **deviceCreatedAt** | **DateTime**| Capture time reported by the device (RFC 3339 with offset). Optional; when absent the server records the upload time until the metadata pipeline refines it.  | [optional] 
 **deviceTimeZone** | **String**| IANA time zone name of the capture location, for the metadata pipeline's timezone fallback chain. Not validated at upload time.  | [optional] 
 **liveVideo** | **MultipartFile**| The Live Photo pairing video; present only together with `photo`. The server stores it as a linked component row that never appears in the timeline, and queues its transcode so the pair's motion is playable in the browser.  | [optional] 

### Return type

[**AssetResponse**](AssetResponse.md)

### Authorization

[cookieAuth](../README.md#cookieAuth), [bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: multipart/form-data
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

