// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'face_detail_asset.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FaceDetailAsset extends FaceDetailAsset {
  @override
  final DateTime takenAt;
  @override
  final String originalFilename;

  factory _$FaceDetailAsset([void Function(FaceDetailAssetBuilder)? updates]) =>
      (FaceDetailAssetBuilder()..update(updates))._build();

  _$FaceDetailAsset._({required this.takenAt, required this.originalFilename})
      : super._();
  @override
  FaceDetailAsset rebuild(void Function(FaceDetailAssetBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FaceDetailAssetBuilder toBuilder() => FaceDetailAssetBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FaceDetailAsset &&
        takenAt == other.takenAt &&
        originalFilename == other.originalFilename;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, takenAt.hashCode);
    _$hash = $jc(_$hash, originalFilename.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FaceDetailAsset')
          ..add('takenAt', takenAt)
          ..add('originalFilename', originalFilename))
        .toString();
  }
}

class FaceDetailAssetBuilder
    implements Builder<FaceDetailAsset, FaceDetailAssetBuilder> {
  _$FaceDetailAsset? _$v;

  DateTime? _takenAt;
  DateTime? get takenAt => _$this._takenAt;
  set takenAt(DateTime? takenAt) => _$this._takenAt = takenAt;

  String? _originalFilename;
  String? get originalFilename => _$this._originalFilename;
  set originalFilename(String? originalFilename) =>
      _$this._originalFilename = originalFilename;

  FaceDetailAssetBuilder() {
    FaceDetailAsset._defaults(this);
  }

  FaceDetailAssetBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _takenAt = $v.takenAt;
      _originalFilename = $v.originalFilename;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FaceDetailAsset other) {
    _$v = other as _$FaceDetailAsset;
  }

  @override
  void update(void Function(FaceDetailAssetBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FaceDetailAsset build() => _build();

  _$FaceDetailAsset _build() {
    final _$result = _$v ??
        _$FaceDetailAsset._(
          takenAt: BuiltValueNullFieldError.checkNotNull(
              takenAt, r'FaceDetailAsset', 'takenAt'),
          originalFilename: BuiltValueNullFieldError.checkNotNull(
              originalFilename, r'FaceDetailAsset', 'originalFilename'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
