import '../core/session.dart';
import 'albums_models.dart';
import 'albums_repository.dart';
import 'api_client.dart';

/// The album surfaces over the generated HTTP client: the wall and one album's
/// first member page.
class ApiAlbumsRepository implements AlbumsRepository {
  ApiAlbumsRepository({
    required Session session,
    ApiHooks hooks = const ApiHooks(),
  }) : _client = LumemorApiClient(session, hooks: hooks);

  final LumemorApiClient _client;

  @override
  Future<List<AlbumSummaryData>> albums() => _client.fetchAlbums();

  @override
  Future<AlbumDetailData> album(String albumId, {String? cursor}) =>
      _client.fetchAlbum(albumId, cursor: cursor);
}
