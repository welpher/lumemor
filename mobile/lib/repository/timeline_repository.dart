import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/session.dart';
import 'api_timeline_repository.dart';
import 'timeline_models.dart';

/// The timeline's data seam: the API implementation for a configured dev
/// session, the empty one otherwise, and a fake in widget/golden tests.
abstract interface class TimelineRepository {
  Future<TimelineData> load();

  Future<void> favorite(Iterable<String> ids);

  Future<void> archive(Iterable<String> ids);

  Future<void> trash(Iterable<String> ids);
}

/// The no-session answer. Pairing is a later slice (§7.12); until then an app
/// started without the dev defines has nothing to show.
class EmptyTimelineRepository implements TimelineRepository {
  const EmptyTimelineRepository();

  @override
  Future<TimelineData> load() async => const TimelineData(
    assets: [],
    memories: [],
    backup: BackupSnapshot(phase: BackupPhase.paused),
  );

  @override
  Future<void> favorite(Iterable<String> ids) async {}

  @override
  Future<void> archive(Iterable<String> ids) async {}

  @override
  Future<void> trash(Iterable<String> ids) async {}
}

final timelineRepositoryProvider = Provider<TimelineRepository>((ref) {
  final session = ref.watch(sessionProvider);
  if (!session.isConfigured) return const EmptyTimelineRepository();
  return ApiTimelineRepository(
    session: session,
    hooks: ref.watch(apiHooksProvider),
  );
});

final timelineProvider = FutureProvider<TimelineData>(
  (ref) => ref.watch(timelineRepositoryProvider).load(),
);
