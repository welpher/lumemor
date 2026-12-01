// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'face_box_patch_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FaceBoxPatchResponse extends FaceBoxPatchResponse {
  @override
  final String faceId;
  @override
  final String thumbnail;
  @override
  final FaceBbox bbox;

  factory _$FaceBoxPatchResponse(
          [void Function(FaceBoxPatchResponseBuilder)? updates]) =>
      (FaceBoxPatchResponseBuilder()..update(updates))._build();

  _$FaceBoxPatchResponse._(
      {required this.faceId, required this.thumbnail, required this.bbox})
      : super._();
  @override
  FaceBoxPatchResponse rebuild(
          void Function(FaceBoxPatchResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FaceBoxPatchResponseBuilder toBuilder() =>
      FaceBoxPatchResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FaceBoxPatchResponse &&
        faceId == other.faceId &&
        thumbnail == other.thumbnail &&
        bbox == other.bbox;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, faceId.hashCode);
    _$hash = $jc(_$hash, thumbnail.hashCode);
    _$hash = $jc(_$hash, bbox.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FaceBoxPatchResponse')
          ..add('faceId', faceId)
          ..add('thumbnail', thumbnail)
          ..add('bbox', bbox))
        .toString();
  }
}

class FaceBoxPatchResponseBuilder
    implements Builder<FaceBoxPatchResponse, FaceBoxPatchResponseBuilder> {
  _$FaceBoxPatchResponse? _$v;

  String? _faceId;
  String? get faceId => _$this._faceId;
  set faceId(String? faceId) => _$this._faceId = faceId;

  String? _thumbnail;
  String? get thumbnail => _$this._thumbnail;
  set thumbnail(String? thumbnail) => _$this._thumbnail = thumbnail;

  FaceBboxBuilder? _bbox;
  FaceBboxBuilder get bbox => _$this._bbox ??= FaceBboxBuilder();
  set bbox(FaceBboxBuilder? bbox) => _$this._bbox = bbox;

  FaceBoxPatchResponseBuilder() {
    FaceBoxPatchResponse._defaults(this);
  }

  FaceBoxPatchResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _faceId = $v.faceId;
      _thumbnail = $v.thumbnail;
      _bbox = $v.bbox.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FaceBoxPatchResponse other) {
    _$v = other as _$FaceBoxPatchResponse;
  }

  @override
  void update(void Function(FaceBoxPatchResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FaceBoxPatchResponse build() => _build();

  _$FaceBoxPatchResponse _build() {
    _$FaceBoxPatchResponse _$result;
    try {
      _$result = _$v ??
          _$FaceBoxPatchResponse._(
            faceId: BuiltValueNullFieldError.checkNotNull(
                faceId, r'FaceBoxPatchResponse', 'faceId'),
            thumbnail: BuiltValueNullFieldError.checkNotNull(
                thumbnail, r'FaceBoxPatchResponse', 'thumbnail'),
            bbox: bbox.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'bbox';
        bbox.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'FaceBoxPatchResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
