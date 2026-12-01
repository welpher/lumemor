// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_probe_response_input_size.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelProbeResponseInputSize extends ModelProbeResponseInputSize {
  @override
  final int width;
  @override
  final int height;

  factory _$ModelProbeResponseInputSize(
          [void Function(ModelProbeResponseInputSizeBuilder)? updates]) =>
      (ModelProbeResponseInputSizeBuilder()..update(updates))._build();

  _$ModelProbeResponseInputSize._({required this.width, required this.height})
      : super._();
  @override
  ModelProbeResponseInputSize rebuild(
          void Function(ModelProbeResponseInputSizeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelProbeResponseInputSizeBuilder toBuilder() =>
      ModelProbeResponseInputSizeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelProbeResponseInputSize &&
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
    return (newBuiltValueToStringHelper(r'ModelProbeResponseInputSize')
          ..add('width', width)
          ..add('height', height))
        .toString();
  }
}

class ModelProbeResponseInputSizeBuilder
    implements
        Builder<ModelProbeResponseInputSize,
            ModelProbeResponseInputSizeBuilder> {
  _$ModelProbeResponseInputSize? _$v;

  int? _width;
  int? get width => _$this._width;
  set width(int? width) => _$this._width = width;

  int? _height;
  int? get height => _$this._height;
  set height(int? height) => _$this._height = height;

  ModelProbeResponseInputSizeBuilder() {
    ModelProbeResponseInputSize._defaults(this);
  }

  ModelProbeResponseInputSizeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _width = $v.width;
      _height = $v.height;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelProbeResponseInputSize other) {
    _$v = other as _$ModelProbeResponseInputSize;
  }

  @override
  void update(void Function(ModelProbeResponseInputSizeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelProbeResponseInputSize build() => _build();

  _$ModelProbeResponseInputSize _build() {
    final _$result = _$v ??
        _$ModelProbeResponseInputSize._(
          width: BuiltValueNullFieldError.checkNotNull(
              width, r'ModelProbeResponseInputSize', 'width'),
          height: BuiltValueNullFieldError.checkNotNull(
              height, r'ModelProbeResponseInputSize', 'height'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
