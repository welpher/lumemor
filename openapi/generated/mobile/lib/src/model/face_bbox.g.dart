// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'face_bbox.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FaceBbox extends FaceBbox {
  @override
  final int x;
  @override
  final int y;
  @override
  final int w;
  @override
  final int h;

  factory _$FaceBbox([void Function(FaceBboxBuilder)? updates]) =>
      (FaceBboxBuilder()..update(updates))._build();

  _$FaceBbox._(
      {required this.x, required this.y, required this.w, required this.h})
      : super._();
  @override
  FaceBbox rebuild(void Function(FaceBboxBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FaceBboxBuilder toBuilder() => FaceBboxBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FaceBbox &&
        x == other.x &&
        y == other.y &&
        w == other.w &&
        h == other.h;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, x.hashCode);
    _$hash = $jc(_$hash, y.hashCode);
    _$hash = $jc(_$hash, w.hashCode);
    _$hash = $jc(_$hash, h.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FaceBbox')
          ..add('x', x)
          ..add('y', y)
          ..add('w', w)
          ..add('h', h))
        .toString();
  }
}

class FaceBboxBuilder implements Builder<FaceBbox, FaceBboxBuilder> {
  _$FaceBbox? _$v;

  int? _x;
  int? get x => _$this._x;
  set x(int? x) => _$this._x = x;

  int? _y;
  int? get y => _$this._y;
  set y(int? y) => _$this._y = y;

  int? _w;
  int? get w => _$this._w;
  set w(int? w) => _$this._w = w;

  int? _h;
  int? get h => _$this._h;
  set h(int? h) => _$this._h = h;

  FaceBboxBuilder() {
    FaceBbox._defaults(this);
  }

  FaceBboxBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _x = $v.x;
      _y = $v.y;
      _w = $v.w;
      _h = $v.h;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FaceBbox other) {
    _$v = other as _$FaceBbox;
  }

  @override
  void update(void Function(FaceBboxBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FaceBbox build() => _build();

  _$FaceBbox _build() {
    final _$result = _$v ??
        _$FaceBbox._(
          x: BuiltValueNullFieldError.checkNotNull(x, r'FaceBbox', 'x'),
          y: BuiltValueNullFieldError.checkNotNull(y, r'FaceBbox', 'y'),
          w: BuiltValueNullFieldError.checkNotNull(w, r'FaceBbox', 'w'),
          h: BuiltValueNullFieldError.checkNotNull(h, r'FaceBbox', 'h'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
