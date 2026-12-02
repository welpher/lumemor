import '../core/session.dart';
import 'api_client.dart';
import 'viewer_models.dart';
import 'viewer_repository.dart';

/// The viewer over the HTTP client: the asset detail and the one-id favorite
/// toggle (the batch endpoint's own actions).
class ApiViewerRepository implements ViewerRepository {
  ApiViewerRepository({
    required Session session,
    ApiHooks hooks = const ApiHooks(),
  }) : _client = LumemorApiClient(session, hooks: hooks);

  final LumemorApiClient _client;

  @override
  Future<AssetDetailData> detail(AssetDetailRequest request) =>
      _client.fetchAssetDetail(request.assetId, locale: request.locale);

  @override
  Future<void> setFavorite(String assetId, {required bool favorite}) => _client
      .batch(action: favorite ? 'favorite' : 'unfavorite', ids: [assetId]);
}
