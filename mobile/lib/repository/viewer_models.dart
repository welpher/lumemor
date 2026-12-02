import 'package:flutter/foundation.dart';

/// One face of the asset, as the stage draws it: the contract's pixel box
/// inside the ORIGINAL media, normalized here so the stage can place it inside
/// whatever contained rect it ends up painting.
@immutable
class FaceBox {
  const FaceBox({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.label,
    this.clusterId,
    this.thumbnailUrl,
  });

  /// The box's left, top, width and height as fractions of the media (0..1).
  final double x;
  final double y;
  final double width;
  final double height;

  /// The caller's label of this face's cluster; null for an unnamed group.
  final String? label;
  final String? clusterId;
  final String? thumbnailUrl;
}

/// One person chip of the info sheet: a labelled cluster of this asset.
@immutable
class ViewerPerson {
  const ViewerPerson({required this.clusterId, required this.name});

  final String clusterId;
  final String name;
}

/// `GET /assets/{id}` reduced to what the viewer's stage and info sheet read.
@immutable
class AssetDetailData {
  const AssetDetailData({
    required this.id,
    required this.takenAt,
    this.takenAtZone,
    this.width,
    this.height,
    this.fileSize,
    this.cameraMake,
    this.cameraModel,
    this.placeName,
    this.latitude,
    this.longitude,
    this.isLivePhoto = false,
    this.durationMs,
    this.motionAssetId,
    this.faces = const [],
    this.people = const [],
  });

  final String id;
  final DateTime takenAt;

  /// The capture zone the contract carries (`+08:00`): a value, not copy.
  final String? takenAtZone;

  final int? width;
  final int? height;
  final int? fileSize;
  final String? cameraMake;
  final String? cameraModel;

  /// The locale-joined city; null when nothing resolved.
  final String? placeName;

  final double? latitude;
  final double? longitude;

  final bool isLivePhoto;
  final int? durationMs;

  /// The id whose stream `GET /assets/{id}/play` serves: the Live Photo's
  /// component row, or the video's own id. Null when there is no motion.
  final String? motionAssetId;

  final List<FaceBox> faces;
  final List<ViewerPerson> people;

  String? get cameraLine {
    final make = cameraMake?.trim() ?? '';
    final model = cameraModel?.trim() ?? '';
    if (make.isEmpty && model.isEmpty) return null;
    if (make.isEmpty) return model;
    if (model.isEmpty || model.startsWith(make)) {
      return model.isEmpty ? make : model;
    }
    return '$make $model';
  }

  bool get hasMotion => motionAssetId != null;
}

/// The key of one detail read: the asset and the locale its place joins at.
@immutable
class AssetDetailRequest {
  const AssetDetailRequest({required this.assetId, required this.locale});

  final String assetId;
  final String locale;

  @override
  bool operator ==(Object other) =>
      other is AssetDetailRequest &&
      other.assetId == assetId &&
      other.locale == locale;

  @override
  int get hashCode => Object.hash(assetId, locale);
}
