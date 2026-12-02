import '../core/session.dart';
import 'api_client.dart';
import 'browse_models.dart';
import 'browse_repository.dart';

/// The browse walls over the HTTP client (§7.20): the contract's own list
/// operations and its two batch endpoints. Every verb here maps to an arm the
/// contract already declares -- the archive pair rides `hide`/`unhide`, the
/// trash batch rides `/trash/batch`.
class ApiBrowseRepository implements BrowseRepository {
  ApiBrowseRepository({
    required Session session,
    ApiHooks hooks = const ApiHooks(),
    DateTime Function()? now,
  }) : _client = LumemorApiClient(session, hooks: hooks),
       _now = now ?? DateTime.now;

  final LumemorApiClient _client;

  /// The clock the trash countdown reads. Injected only so a test can pin
  /// the arithmetic; production uses the wall clock.
  final DateTime Function() _now;

  @override
  Future<BrowseData> favorites() => _client.fetchFavorites();

  @override
  Future<BrowseData> archived() => _client.fetchArchived();

  @override
  Future<BrowseData> trash() async {
    final snapshot = await _client.fetchTrash();
    final now = _now();
    return BrowseData(
      retentionDays: snapshot.retentionDays,
      items: [
        for (final record in snapshot.records)
          BrowseItem(
            asset: record.asset,
            daysLeft: trashDaysLeft(
              deletedAt: record.deletedAt,
              retentionDays: snapshot.retentionDays,
              now: now,
            ),
          ),
      ],
    );
  }

  @override
  Future<void> unfavorite(Iterable<String> ids) =>
      _client.batch(action: 'unfavorite', ids: ids);

  @override
  Future<void> archive(Iterable<String> ids) =>
      _client.batch(action: 'hide', ids: ids);

  @override
  Future<void> unarchive(Iterable<String> ids) =>
      _client.batch(action: 'unhide', ids: ids);

  @override
  Future<void> trashAssets(Iterable<String> ids) =>
      _client.batch(action: 'trash', ids: ids);

  @override
  Future<void> restore(Iterable<String> ids) =>
      _client.batchTrash(action: 'restore', ids: ids);

  @override
  Future<void> deletePermanently(Iterable<String> ids) =>
      _client.batchTrash(action: 'delete', ids: ids);
}
