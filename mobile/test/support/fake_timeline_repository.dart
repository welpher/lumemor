import 'package:lumemor/repository/timeline_models.dart';
import 'package:lumemor/repository/timeline_repository.dart';

/// The widget/golden tests' data seam: deterministic assets, a record of the
/// batch calls, and archive/trash removing rows the way the server would.
class FakeTimelineRepository implements TimelineRepository {
  FakeTimelineRepository(this.data);

  TimelineData data;
  final List<String> calls = [];

  @override
  Future<TimelineData> load() async => data;

  @override
  Future<void> favorite(Iterable<String> ids) async {
    calls.add('favorite:${ids.join(',')}');
  }

  @override
  Future<void> archive(Iterable<String> ids) async {
    calls.add('archive:${ids.join(',')}');
    _remove(ids);
  }

  @override
  Future<void> trash(Iterable<String> ids) async {
    calls.add('trash:${ids.join(',')}');
    _remove(ids);
  }

  void _remove(Iterable<String> ids) {
    final removed = ids.toSet();
    data = TimelineData(
      assets: [
        for (final asset in data.assets)
          if (!removed.contains(asset.id)) asset,
      ],
      memories: data.memories,
      backup: data.backup,
    );
  }
}

/// A fixed 390-wide timeline: three months, a Live Photo on each, and two
/// memories. The dates are local and never "now", so the goldens stay put.
TimelineData sampleTimeline({BackupSnapshot? backup}) {
  PhotoAsset asset(String id, DateTime takenAt, {bool live = false}) =>
      PhotoAsset(
        id: id,
        takenAt: takenAt,
        isLivePhoto: live,
        liveVideoId: live ? '$id-live' : null,
      );

  return TimelineData(
    assets: [
      asset('nov-02-a', DateTime(2026, 11, 2, 9, 41)),
      asset('nov-02-b', DateTime(2026, 11, 2, 9, 42), live: true),
      asset('nov-02-c', DateTime(2026, 11, 2, 9, 43)),
      asset('nov-01-a', DateTime(2026, 11, 1, 18, 5)),
      asset('nov-01-b', DateTime(2026, 11, 1, 18, 6)),
      asset('nov-01-c', DateTime(2026, 11, 1, 18, 7)),
      asset('oct-13-a', DateTime(2026, 10, 13, 15, 12)),
      asset('oct-13-b', DateTime(2026, 10, 13, 15, 13)),
      asset('oct-13-c', DateTime(2026, 10, 13, 15, 14), live: true),
      asset('oct-02-a', DateTime(2026, 10, 2, 8, 30)),
      asset('oct-02-b', DateTime(2026, 10, 2, 8, 31)),
      asset('dec-25-a', DateTime(2025, 12, 25, 10, 2)),
      asset('dec-25-b', DateTime(2025, 12, 25, 10, 3)),
      asset('dec-25-c', DateTime(2025, 12, 25, 10, 4)),
    ],
    memories: const [
      MemorySummary(
        id: 'memory-qingdao',
        title: '2023 · Qingdao',
        photoCount: 18,
      ),
      MemorySummary(
        id: 'memory-moon',
        title: 'Mid-Autumn 2025',
        photoCount: 24,
      ),
      MemorySummary(
        id: 'memory-school',
        title: 'First day of school',
        photoCount: 6,
      ),
    ],
    backup:
        backup ??
        const BackupSnapshot(
          phase: BackupPhase.running,
          backedUpCount: 22,
          totalCount: 34,
        ),
  );
}
