// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_dimension_change.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelDimensionChange extends ModelDimensionChange {
  @override
  final int from;
  @override
  final int to;

  factory _$ModelDimensionChange(
          [void Function(ModelDimensionChangeBuilder)? updates]) =>
      (ModelDimensionChangeBuilder()..update(updates))._build();

  _$ModelDimensionChange._({required this.from, required this.to}) : super._();
  @override
  ModelDimensionChange rebuild(
          void Function(ModelDimensionChangeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelDimensionChangeBuilder toBuilder() =>
      ModelDimensionChangeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelDimensionChange &&
        from == other.from &&
        to == other.to;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, from.hashCode);
    _$hash = $jc(_$hash, to.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelDimensionChange')
          ..add('from', from)
          ..add('to', to))
        .toString();
  }
}

class ModelDimensionChangeBuilder
    implements Builder<ModelDimensionChange, ModelDimensionChangeBuilder> {
  _$ModelDimensionChange? _$v;

  int? _from;
  int? get from => _$this._from;
  set from(int? from) => _$this._from = from;

  int? _to;
  int? get to => _$this._to;
  set to(int? to) => _$this._to = to;

  ModelDimensionChangeBuilder() {
    ModelDimensionChange._defaults(this);
  }

  ModelDimensionChangeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _from = $v.from;
      _to = $v.to;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelDimensionChange other) {
    _$v = other as _$ModelDimensionChange;
  }

  @override
  void update(void Function(ModelDimensionChangeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelDimensionChange build() => _build();

  _$ModelDimensionChange _build() {
    final _$result = _$v ??
        _$ModelDimensionChange._(
          from: BuiltValueNullFieldError.checkNotNull(
              from, r'ModelDimensionChange', 'from'),
          to: BuiltValueNullFieldError.checkNotNull(
              to, r'ModelDimensionChange', 'to'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
