// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'face_create_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FaceCreateRequest extends FaceCreateRequest {
  @override
  final String assetId;
  @override
  final FaceBbox bbox;

  factory _$FaceCreateRequest(
          [void Function(FaceCreateRequestBuilder)? updates]) =>
      (FaceCreateRequestBuilder()..update(updates))._build();

  _$FaceCreateRequest._({required this.assetId, required this.bbox})
      : super._();
  @override
  FaceCreateRequest rebuild(void Function(FaceCreateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FaceCreateRequestBuilder toBuilder() =>
      FaceCreateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FaceCreateRequest &&
        assetId == other.assetId &&
        bbox == other.bbox;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assetId.hashCode);
    _$hash = $jc(_$hash, bbox.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FaceCreateRequest')
          ..add('assetId', assetId)
          ..add('bbox', bbox))
        .toString();
  }
}

class FaceCreateRequestBuilder
    implements Builder<FaceCreateRequest, FaceCreateRequestBuilder> {
  _$FaceCreateRequest? _$v;

  String? _assetId;
  String? get assetId => _$this._assetId;
  set assetId(String? assetId) => _$this._assetId = assetId;

  FaceBboxBuilder? _bbox;
  FaceBboxBuilder get bbox => _$this._bbox ??= FaceBboxBuilder();
  set bbox(FaceBboxBuilder? bbox) => _$this._bbox = bbox;

  FaceCreateRequestBuilder() {
    FaceCreateRequest._defaults(this);
  }

  FaceCreateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assetId = $v.assetId;
      _bbox = $v.bbox.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FaceCreateRequest other) {
    _$v = other as _$FaceCreateRequest;
  }

  @override
  void update(void Function(FaceCreateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FaceCreateRequest build() => _build();

  _$FaceCreateRequest _build() {
    _$FaceCreateRequest _$result;
    try {
      _$result = _$v ??
          _$FaceCreateRequest._(
            assetId: BuiltValueNullFieldError.checkNotNull(
                assetId, r'FaceCreateRequest', 'assetId'),
            bbox: bbox.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'bbox';
        bbox.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'FaceCreateRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
