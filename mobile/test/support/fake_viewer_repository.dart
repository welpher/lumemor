import 'dart:async';

import 'package:lumemor/repository/viewer_models.dart';
import 'package:lumemor/repository/viewer_repository.dart';

/// The viewer's data seam in widget/golden tests: one detail per asset id (a
/// generated one when the fixture has no entry), and a record of the favorite
/// writes.
class FakeViewerRepository implements ViewerRepository {
  FakeViewerRepository({Map<String, AssetDetailData>? details})
    : details = {...?details};

  final Map<String, AssetDetailData> details;

  /// Every write, in order: `favorite:<id>:true|false`.
  final List<String> calls = [];

  /// When set, every write throws it -- the heart's revert path.
  Object? writeError;

  /// When set, every detail read waits on it -- the sheet's loading face.
  Completer<void>? holdDetail;

  @override
  Future<AssetDetailData> detail(AssetDetailRequest request) async {
    final hold = holdDetail;
    if (hold != null) await hold.future;
    return details[request.assetId] ?? sampleDetail(request.assetId);
  }

  @override
  Future<void> setFavorite(String assetId, {required bool favorite}) async {
    calls.add('favorite:$assetId:$favorite');
    final error = writeError;
    if (error != null) throw error;
  }
}

/// The viewer fixture's detail: a Live Photo with one named face, a place, a
/// camera and real dimensions.
AssetDetailData sampleDetail(
  String id, {
  List<ViewerPerson> people = const [
    ViewerPerson(clusterId: 'p-ada', name: 'Ada'),
  ],
}) => AssetDetailData(
  id: id,
  takenAt: DateTime(2026, 11, 2, 9, 42),
  takenAtZone: '+08:00',
  width: 4032,
  height: 3024,
  fileSize: 4821933,
  cameraMake: 'iPhone',
  cameraModel: 'iPhone 15 Pro',
  placeName: 'Qingdao',
  latitude: 36.0671,
  longitude: 120.3826,
  isLivePhoto: true,
  motionAssetId: '$id-live',
  faces: const [
    FaceBox(
      x: .16,
      y: .2,
      width: .22,
      height: .29,
      label: 'Ada',
      clusterId: 'p-ada',
    ),
  ],
  people: people,
);
