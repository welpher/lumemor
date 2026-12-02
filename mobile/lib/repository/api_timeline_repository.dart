import '../core/session.dart';
import 'api_client.dart';
import 'timeline_models.dart';
import 'timeline_repository.dart';

/// The timeline over the HTTP client: the wall, the memories carousel, and
/// the selection batch actions.
///
/// The backup snapshot is the only locally-owned reading: this slice has no
/// backup engine (a later slice owns it), so a session reports `done` until
/// that slice lands. The four-tier entry itself is real UI.
class ApiTimelineRepository implements TimelineRepository {
  ApiTimelineRepository({
    required Session session,
    ApiHooks hooks = const ApiHooks(),
  }) : _client = LumemorApiClient(session, hooks: hooks);

  final LumemorApiClient _client;

  @override
  Future<TimelineData> load() => _client.fetchTimeline();

  @override
  Future<void> favorite(Iterable<String> ids) =>
      _client.batch(action: 'favorite', ids: ids);

  @override
  Future<void> archive(Iterable<String> ids) =>
      _client.batch(action: 'hide', ids: ids);

  @override
  Future<void> trash(Iterable<String> ids) =>
      _client.batch(action: 'trash', ids: ids);
}
