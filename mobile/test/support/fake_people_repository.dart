import 'dart:async';

import 'package:lumemor/repository/people_models.dart';
import 'package:lumemor/repository/people_repository.dart';
import 'package:lumemor/repository/timeline_models.dart';

/// The people surfaces' data seam in widget/golden tests: a deterministic
/// named list, four unnamed groups, their details, and a record of the writes
/// the naming dialog drives. The writes mutate the lists the way the server
/// would (a label moves a group out of the unnamed region; a merge folds its
/// photos into the target).
class FakePeopleRepository implements PeopleRepository {
  FakePeopleRepository({
    List<NamedPerson>? named,
    List<UnnamedCluster>? unnamed,
    Map<String, ClusterDetail>? details,
    List<PhotoAsset>? wall,
  }) : named = [...?named],
       unnamed = [...?unnamed],
       details = {...?details},
       wall = [...?wall];

  final List<NamedPerson> named;
  final List<UnnamedCluster> unnamed;
  final Map<String, ClusterDetail> details;
  final List<PhotoAsset> wall;

  /// Every write lands here, in order: `label:<cluster>:<name>` and
  /// `merge:<source>:<target>`.
  final List<String> calls = [];

  /// A failure the next write raises; the dialog's inline error + retry face.
  Object? writeError;

  /// When set, every write waits on it -- the dialog's saving state.
  Completer<void>? holdWrites;

  /// Cluster ids whose reads and writes answer the contract's 404 (the group
  /// someone else already handled).
  final Set<String> gone = {};

  @override
  Future<List<NamedPerson>> namedPeople() async => List.unmodifiable(named);

  @override
  Future<UnnamedPage> unnamedPeople({String? cursor}) async => UnnamedPage(
    items: List.unmodifiable(unnamed),
    totalCount: unnamed.length,
  );

  @override
  Future<ClusterDetail> clusterDetail(String clusterId) async {
    if (gone.contains(clusterId)) throw PersonGoneException(clusterId);
    final detail = details[clusterId];
    if (detail == null) throw PersonGoneException(clusterId);
    return detail;
  }

  @override
  Future<void> labelPerson(String clusterId, String name) async {
    calls.add('label:$clusterId:$name');
    await _gate();
    _guard(clusterId);
    final detail = details[clusterId];
    unnamed.removeWhere((cluster) => cluster.clusterId == clusterId);
    named.add(
      NamedPerson(
        clusterId: clusterId,
        name: name,
        photoCount: detail?.photoCount ?? 0,
      ),
    );
    named.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  @override
  Future<void> mergePeople({
    required String sourceClusterId,
    required String targetClusterId,
  }) async {
    calls.add('merge:$sourceClusterId:$targetClusterId');
    await _gate();
    _guard(sourceClusterId);
    final source = details[sourceClusterId];
    unnamed.removeWhere((cluster) => cluster.clusterId == sourceClusterId);
    final index = named.indexWhere(
      (person) => person.clusterId == targetClusterId,
    );
    if (index >= 0 && source != null) {
      final target = named[index];
      named[index] = NamedPerson(
        clusterId: target.clusterId,
        name: target.name,
        photoCount: target.photoCount + source.photoCount,
        thumbnailUrl: target.thumbnailUrl,
      );
    }
  }

  @override
  Future<List<PhotoAsset>> personWall(String clusterId) async =>
      List.unmodifiable(wall);

  void _guard(String clusterId) {
    final error = writeError;
    if (error != null) throw error;
    if (gone.contains(clusterId)) throw PersonGoneException(clusterId);
  }

  Future<void> _gate() async {
    final hold = holdWrites;
    if (hold != null) await hold.future;
  }
}

/// The people-tab fixture: six named people, four unnamed groups, a detail per
/// group (the years the sheet's rows read) and one person's wall.
FakePeopleRepository samplePeopleRepository() {
  const named = [
    NamedPerson(clusterId: 'p-ada', name: 'Ada', photoCount: 128),
    NamedPerson(clusterId: 'p-grace', name: 'Grace', photoCount: 96),
    NamedPerson(clusterId: 'p-mom', name: 'Mom', photoCount: 210),
    NamedPerson(clusterId: 'p-dad', name: 'Dad', photoCount: 180),
    NamedPerson(clusterId: 'p-uncle', name: 'Uncle', photoCount: 59),
    NamedPerson(clusterId: 'p-grandma', name: 'Grandma', photoCount: 74),
  ];

  const unnamed = [
    UnnamedCluster(clusterId: 'u-1', faceCount: 8),
    UnnamedCluster(clusterId: 'u-2', faceCount: 12),
    UnnamedCluster(clusterId: 'u-3', faceCount: 4),
    UnnamedCluster(clusterId: 'u-4', faceCount: 2),
  ];

  ClusterDetail detail(String id, int photos, List<DateTime> takenAt) =>
      ClusterDetail(
        clusterId: id,
        photoCount: photos,
        faces: [
          for (var index = 0; index < takenAt.length; index++)
            ClusterFace(id: '$id-face-$index', takenAt: takenAt[index]),
        ],
      );

  return FakePeopleRepository(
    named: named,
    unnamed: unnamed,
    details: {
      'u-1': detail('u-1', 6, [
        DateTime(2025, 5, 2),
        DateTime(2023, 8, 14),
        DateTime(2024, 12, 25),
      ]),
      'u-2': detail('u-2', 11, [DateTime(2024, 3, 1), DateTime(2024, 9, 9)]),
      'u-3': detail('u-3', 4, [DateTime(2026, 1, 3)]),
      'u-4': detail('u-4', 2, [DateTime(2022, 7, 7)]),
    },
    wall: [
      PhotoAsset(id: 'ada-1', takenAt: DateTime(2025, 12, 25, 10, 2)),
      PhotoAsset(id: 'ada-2', takenAt: DateTime(2025, 12, 25, 10, 3)),
      PhotoAsset(
        id: 'ada-3',
        takenAt: DateTime(2025, 12, 24, 9, 10),
        isLivePhoto: true,
      ),
      PhotoAsset(id: 'ada-4', takenAt: DateTime(2025, 11, 2, 9, 41)),
    ],
  );
}
