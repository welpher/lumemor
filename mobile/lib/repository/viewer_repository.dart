import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/session.dart';
import 'api_viewer_repository.dart';
import 'viewer_models.dart';

/// The viewer's data seam (§7.9): one asset's detail (the stage's faces, the
/// info sheet's facts and the motion's id) and the favorite toggle.
///
/// Photos-only surfaces never invent endpoints: the detail is
/// `GET /assets/{id}` and the toggle is the batch endpoint's
/// `favorite` / `unfavorite` action on one id.
abstract interface class ViewerRepository {
  Future<AssetDetailData> detail(AssetDetailRequest request);

  Future<void> setFavorite(String assetId, {required bool favorite});
}

/// The no-session answer: a detail with nothing in it, so the stage keeps the
/// still and the sheet says it could not load. Toggling is a no-op.
class EmptyViewerRepository implements ViewerRepository {
  const EmptyViewerRepository();

  @override
  Future<AssetDetailData> detail(AssetDetailRequest request) async =>
      AssetDetailData(
        id: request.assetId,
        takenAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      );

  @override
  Future<void> setFavorite(String assetId, {required bool favorite}) async {}
}

final viewerRepositoryProvider = Provider<ViewerRepository>((ref) {
  final session = ref.watch(sessionProvider);
  if (!session.isConfigured) return const EmptyViewerRepository();
  return ApiViewerRepository(
    session: session,
    hooks: ref.watch(apiHooksProvider),
  );
});

/// One asset's detail, cached while the viewer stays on that photo.
final assetDetailProvider =
    FutureProvider.family<AssetDetailData, AssetDetailRequest>(
      (ref, request) => ref.watch(viewerRepositoryProvider).detail(request),
    );
