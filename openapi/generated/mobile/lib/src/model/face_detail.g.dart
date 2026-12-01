// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'face_detail.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FaceDetail extends FaceDetail {
  @override
  final String id;
  @override
  final String assetId;
  @override
  final double score;
  @override
  final String thumbnail;
  @override
  final FaceDetailAsset asset;

  factory _$FaceDetail([void Function(FaceDetailBuilder)? updates]) =>
      (FaceDetailBuilder()..update(updates))._build();

  _$FaceDetail._(
      {required this.id,
      required this.assetId,
      required this.score,
      required this.thumbnail,
      required this.asset})
      : super._();
  @override
  FaceDetail rebuild(void Function(FaceDetailBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FaceDetailBuilder toBuilder() => FaceDetailBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FaceDetail &&
        id == other.id &&
        assetId == other.assetId &&
        score == other.score &&
        thumbnail == other.thumbnail &&
        asset == other.asset;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, assetId.hashCode);
    _$hash = $jc(_$hash, score.hashCode);
    _$hash = $jc(_$hash, thumbnail.hashCode);
    _$hash = $jc(_$hash, asset.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FaceDetail')
          ..add('id', id)
          ..add('assetId', assetId)
          ..add('score', score)
          ..add('thumbnail', thumbnail)
          ..add('asset', asset))
        .toString();
  }
}

class FaceDetailBuilder implements Builder<FaceDetail, FaceDetailBuilder> {
  _$FaceDetail? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _assetId;
  String? get assetId => _$this._assetId;
  set assetId(String? assetId) => _$this._assetId = assetId;

  double? _score;
  double? get score => _$this._score;
  set score(double? score) => _$this._score = score;

  String? _thumbnail;
  String? get thumbnail => _$this._thumbnail;
  set thumbnail(String? thumbnail) => _$this._thumbnail = thumbnail;

  FaceDetailAssetBuilder? _asset;
  FaceDetailAssetBuilder get asset =>
      _$this._asset ??= FaceDetailAssetBuilder();
  set asset(FaceDetailAssetBuilder? asset) => _$this._asset = asset;

  FaceDetailBuilder() {
    FaceDetail._defaults(this);
  }

  FaceDetailBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _assetId = $v.assetId;
      _score = $v.score;
      _thumbnail = $v.thumbnail;
      _asset = $v.asset.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FaceDetail other) {
    _$v = other as _$FaceDetail;
  }

  @override
  void update(void Function(FaceDetailBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FaceDetail build() => _build();

  _$FaceDetail _build() {
    _$FaceDetail _$result;
    try {
      _$result = _$v ??
          _$FaceDetail._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'FaceDetail', 'id'),
            assetId: BuiltValueNullFieldError.checkNotNull(
                assetId, r'FaceDetail', 'assetId'),
            score: BuiltValueNullFieldError.checkNotNull(
                score, r'FaceDetail', 'score'),
            thumbnail: BuiltValueNullFieldError.checkNotNull(
                thumbnail, r'FaceDetail', 'thumbnail'),
            asset: asset.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'asset';
        asset.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'FaceDetail', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
