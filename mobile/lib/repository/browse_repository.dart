import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/session.dart';
import 'api_browse_repository.dart';
import 'browse_models.dart';

/// The browse walls' data seam (§7.20): the three list operations, and the
/// batch actions each wall offers. Selection itself lives in the page, so
/// this interface stays a set of calls -- a fake records them in tests.
abstract interface class BrowseRepository {
  Future<BrowseData> favorites();

  Future<BrowseData> archived();

  Future<BrowseData> trash();

  /// `POST /assets/batch`, the `unfavorite` arm.
  Future<void> unfavorite(Iterable<String> ids);

  /// `POST /assets/batch`, the `hide` arm (the contract's archive verb).
  Future<void> archive(Iterable<String> ids);

  /// `POST /assets/batch`, the `unhide` arm (the contract's unarchive verb).
  Future<void> unarchive(Iterable<String> ids);

  /// `POST /assets/batch`, the `trash` arm.
  Future<void> trashAssets(Iterable<String> ids);

  /// `POST /trash/batch`, the `restore` arm.
  Future<void> restore(Iterable<String> ids);

  /// `POST /trash/batch`, the `delete` arm: permanent, and the caller
  /// confirms before it runs.
  Future<void> deletePermanently(Iterable<String> ids);
}

/// The no-session answer: the walls are empty, and the actions are no-ops
/// (a pushed page cannot be reached before pairing anyway).
class EmptyBrowseRepository implements BrowseRepository {
  const EmptyBrowseRepository();

  @override
  Future<BrowseData> favorites() async => const BrowseData(items: []);

  @override
  Future<BrowseData> archived() async => const BrowseData(items: []);

  @override
  Future<BrowseData> trash() async =>
      const BrowseData(items: [], retentionDays: 30);

  @override
  Future<void> unfavorite(Iterable<String> ids) async {}

  @override
  Future<void> archive(Iterable<String> ids) async {}

  @override
  Future<void> unarchive(Iterable<String> ids) async {}

  @override
  Future<void> trashAssets(Iterable<String> ids) async {}

  @override
  Future<void> restore(Iterable<String> ids) async {}

  @override
  Future<void> deletePermanently(Iterable<String> ids) async {}
}

final browseRepositoryProvider = Provider<BrowseRepository>((ref) {
  final session = ref.watch(sessionProvider);
  if (!session.isConfigured) return const EmptyBrowseRepository();
  return ApiBrowseRepository(
    session: session,
    hooks: ref.watch(apiHooksProvider),
  );
});

/// One wall's page, keyed by which wall. The page invalidates its own family
/// entry after a batch action, which re-reads the server.
final browseProvider = FutureProvider.family<BrowseData, BrowseKind>((
  ref,
  kind,
) {
  final repository = ref.watch(browseRepositoryProvider);
  return switch (kind) {
    BrowseKind.favorites => repository.favorites(),
    BrowseKind.archived => repository.archived(),
    BrowseKind.trash => repository.trash(),
  };
});
