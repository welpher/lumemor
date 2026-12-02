import '../core/session.dart';
import 'api_client.dart';
import 'people_models.dart';
import 'people_repository.dart';
import 'timeline_models.dart';

/// The people surface over the HTTP client: the named list, the unnamed
/// region's pages, one cluster's detail and the two writes the naming dialog
/// owns (the label upsert and the merge), plus the person detail's wall.
class ApiPeopleRepository implements PeopleRepository {
  ApiPeopleRepository({
    required Session session,
    ApiHooks hooks = const ApiHooks(),
  }) : _client = LumemorApiClient(session, hooks: hooks);

  final LumemorApiClient _client;

  @override
  Future<List<NamedPerson>> namedPeople() => _client.fetchNamedPeople();

  @override
  Future<UnnamedPage> unnamedPeople({String? cursor}) =>
      _client.fetchUnnamedPeople(cursor: cursor);

  @override
  Future<ClusterDetail> clusterDetail(String clusterId) =>
      _client.fetchClusterDetail(clusterId);

  @override
  Future<void> labelPerson(String clusterId, String name) =>
      _client.labelPerson(clusterId, name);

  @override
  Future<void> mergePeople({
    required String sourceClusterId,
    required String targetClusterId,
  }) => _client.mergePeople(
    sourceClusterId: sourceClusterId,
    targetClusterId: targetClusterId,
  );

  @override
  Future<List<PhotoAsset>> personWall(String clusterId) =>
      _client.fetchPersonWall(clusterId);
}
