import '../core/session.dart';
import 'api_client.dart';
import 'me_models.dart';
import 'me_repository.dart';

/// The "me" surface over the generated HTTP client.
class ApiMeRepository implements MeRepository {
  ApiMeRepository({required Session session, ApiHooks hooks = const ApiHooks()})
    : _session = session,
      _client = LumemorApiClient(session, hooks: hooks);

  final Session _session;
  final LumemorApiClient _client;

  @override
  Future<MeProfile> profile() => _client.fetchProfile();

  @override
  Future<List<MeDevice>> devices() => _client.fetchDevices();

  @override
  Future<MeInstance> instance() async => MeInstance(
    address: _session.address,
    version: await _client.fetchServerVersion(),
  );

  @override
  Future<void> revokeDevice(String id) => _client.revokeDevice(id);
}
