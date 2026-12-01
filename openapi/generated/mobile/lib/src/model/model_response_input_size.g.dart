// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_response_input_size.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelResponseInputSize extends ModelResponseInputSize {
  @override
  final int width;
  @override
  final int height;

  factory _$ModelResponseInputSize(
          [void Function(ModelResponseInputSizeBuilder)? updates]) =>
      (ModelResponseInputSizeBuilder()..update(updates))._build();

  _$ModelResponseInputSize._({required this.width, required this.height})
      : super._();
  @override
  ModelResponseInputSize rebuild(
          void Function(ModelResponseInputSizeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelResponseInputSizeBuilder toBuilder() =>
      ModelResponseInputSizeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelResponseInputSize &&
        width == other.width &&
        height == other.height;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, width.hashCode);
    _$hash = $jc(_$hash, height.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelResponseInputSize')
          ..add('width', width)
          ..add('height', height))
        .toString();
  }
}

class ModelResponseInputSizeBuilder
    implements Builder<ModelResponseInputSize, ModelResponseInputSizeBuilder> {
  _$ModelResponseInputSize? _$v;

  int? _width;
  int? get width => _$this._width;
  set width(int? width) => _$this._width = width;

  int? _height;
  int? get height => _$this._height;
  set height(int? height) => _$this._height = height;

  ModelResponseInputSizeBuilder() {
    ModelResponseInputSize._defaults(this);
  }

  ModelResponseInputSizeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _width = $v.width;
      _height = $v.height;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelResponseInputSize other) {
    _$v = other as _$ModelResponseInputSize;
  }

  @override
  void update(void Function(ModelResponseInputSizeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelResponseInputSize build() => _build();

  _$ModelResponseInputSize _build() {
    final _$result = _$v ??
        _$ModelResponseInputSize._(
          width: BuiltValueNullFieldError.checkNotNull(
              width, r'ModelResponseInputSize', 'width'),
          height: BuiltValueNullFieldError.checkNotNull(
              height, r'ModelResponseInputSize', 'height'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
