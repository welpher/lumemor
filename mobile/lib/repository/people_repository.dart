import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/session.dart';
import 'api_people_repository.dart';
import 'people_mapping.dart';
import 'people_models.dart';
import 'timeline_models.dart';

/// The people surface's data seam: the API implementation for a configured
/// dev session, the empty one otherwise, and a fake in widget/golden tests.
///
/// The contract's people reads and writes (mobile IA §7.6/§7.19): the named
/// list, the unnamed region's keyset pages, one cluster's detail, the
/// caller's label upsert (a new name creates a person), the structural merge
/// (a matching name or a tapped chip folds the group into an existing person)
/// and the person detail's photo wall (`GET /assets?clusterId=`).
abstract interface class PeopleRepository {
  Future<List<NamedPerson>> namedPeople();

  Future<UnnamedPage> unnamedPeople({String? cursor});

  Future<ClusterDetail> clusterDetail(String clusterId);

  Future<void> labelPerson(String clusterId, String name);

  Future<void> mergePeople({
    required String sourceClusterId,
    required String targetClusterId,
  });

  Future<List<PhotoAsset>> personWall(String clusterId);
}

/// The no-session answer: nothing to list, and every write reports the group
/// as unreachable -- the same face a phone sees before pairing.
class EmptyPeopleRepository implements PeopleRepository {
  const EmptyPeopleRepository();

  @override
  Future<List<NamedPerson>> namedPeople() async => const [];

  @override
  Future<UnnamedPage> unnamedPeople({String? cursor}) async =>
      const UnnamedPage(items: [], totalCount: 0);

  @override
  Future<ClusterDetail> clusterDetail(String clusterId) async =>
      throw PersonGoneException(clusterId);

  @override
  Future<void> labelPerson(String clusterId, String name) async =>
      throw PersonGoneException(clusterId);

  @override
  Future<void> mergePeople({
    required String sourceClusterId,
    required String targetClusterId,
  }) async => throw PersonGoneException(sourceClusterId);

  @override
  Future<List<PhotoAsset>> personWall(String clusterId) async => const [];
}

final peopleRepositoryProvider = Provider<PeopleRepository>((ref) {
  final session = ref.watch(sessionProvider);
  if (!session.isConfigured) return const EmptyPeopleRepository();
  return ApiPeopleRepository(
    session: session,
    hooks: ref.watch(apiHooksProvider),
  );
});

/// The caller's named people, server-sorted by name.
final namedPeopleProvider = FutureProvider<List<NamedPerson>>(
  (ref) => ref.watch(peopleRepositoryProvider).namedPeople(),
);

/// The caller's whole unnamed region: the pages walked once, so the entry's
/// badge (`totalCount`) and the sheet's rows read the same answer.
final unnamedPeopleProvider = FutureProvider<UnnamedPage>((ref) {
  final repository = ref.watch(peopleRepositoryProvider);
  return collectUnnamedPages(
    (cursor) => repository.unnamedPeople(cursor: cursor),
  );
});

/// One cluster's detail, shared by the unnamed sheet's row (its photo count
/// and years) and the naming dialog (its face strip) -- one request per
/// cluster, cached while the surfaces stay open.
final clusterDetailProvider = FutureProvider.family<ClusterDetail, String>(
  (ref, clusterId) =>
      ref.watch(peopleRepositoryProvider).clusterDetail(clusterId),
);

/// One person's photo wall.
final personWallProvider = FutureProvider.family<List<PhotoAsset>, String>(
  (ref, clusterId) => ref.watch(peopleRepositoryProvider).personWall(clusterId),
);
