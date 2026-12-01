// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'face_box_patch_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FaceBoxPatchRequest extends FaceBoxPatchRequest {
  @override
  final double x;
  @override
  final double y;
  @override
  final double width;
  @override
  final double height;

  factory _$FaceBoxPatchRequest(
          [void Function(FaceBoxPatchRequestBuilder)? updates]) =>
      (FaceBoxPatchRequestBuilder()..update(updates))._build();

  _$FaceBoxPatchRequest._(
      {required this.x,
      required this.y,
      required this.width,
      required this.height})
      : super._();
  @override
  FaceBoxPatchRequest rebuild(
          void Function(FaceBoxPatchRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FaceBoxPatchRequestBuilder toBuilder() =>
      FaceBoxPatchRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FaceBoxPatchRequest &&
        x == other.x &&
        y == other.y &&
        width == other.width &&
        height == other.height;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, x.hashCode);
    _$hash = $jc(_$hash, y.hashCode);
    _$hash = $jc(_$hash, width.hashCode);
    _$hash = $jc(_$hash, height.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FaceBoxPatchRequest')
          ..add('x', x)
          ..add('y', y)
          ..add('width', width)
          ..add('height', height))
        .toString();
  }
}

class FaceBoxPatchRequestBuilder
    implements Builder<FaceBoxPatchRequest, FaceBoxPatchRequestBuilder> {
  _$FaceBoxPatchRequest? _$v;

  double? _x;
  double? get x => _$this._x;
  set x(double? x) => _$this._x = x;

  double? _y;
  double? get y => _$this._y;
  set y(double? y) => _$this._y = y;

  double? _width;
  double? get width => _$this._width;
  set width(double? width) => _$this._width = width;

  double? _height;
  double? get height => _$this._height;
  set height(double? height) => _$this._height = height;

  FaceBoxPatchRequestBuilder() {
    FaceBoxPatchRequest._defaults(this);
  }

  FaceBoxPatchRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _x = $v.x;
      _y = $v.y;
      _width = $v.width;
      _height = $v.height;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FaceBoxPatchRequest other) {
    _$v = other as _$FaceBoxPatchRequest;
  }

  @override
  void update(void Function(FaceBoxPatchRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FaceBoxPatchRequest build() => _build();

  _$FaceBoxPatchRequest _build() {
    final _$result = _$v ??
        _$FaceBoxPatchRequest._(
          x: BuiltValueNullFieldError.checkNotNull(
              x, r'FaceBoxPatchRequest', 'x'),
          y: BuiltValueNullFieldError.checkNotNull(
              y, r'FaceBoxPatchRequest', 'y'),
          width: BuiltValueNullFieldError.checkNotNull(
              width, r'FaceBoxPatchRequest', 'width'),
          height: BuiltValueNullFieldError.checkNotNull(
              height, r'FaceBoxPatchRequest', 'height'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
