// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_source_switch_response_dimension_changed.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelSourceSwitchResponseDimensionChanged
    extends ModelSourceSwitchResponseDimensionChanged {
  @override
  final int from;
  @override
  final int to;

  factory _$ModelSourceSwitchResponseDimensionChanged(
          [void Function(ModelSourceSwitchResponseDimensionChangedBuilder)?
              updates]) =>
      (ModelSourceSwitchResponseDimensionChangedBuilder()..update(updates))
          ._build();

  _$ModelSourceSwitchResponseDimensionChanged._(
      {required this.from, required this.to})
      : super._();
  @override
  ModelSourceSwitchResponseDimensionChanged rebuild(
          void Function(ModelSourceSwitchResponseDimensionChangedBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelSourceSwitchResponseDimensionChangedBuilder toBuilder() =>
      ModelSourceSwitchResponseDimensionChangedBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelSourceSwitchResponseDimensionChanged &&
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
    return (newBuiltValueToStringHelper(
            r'ModelSourceSwitchResponseDimensionChanged')
          ..add('from', from)
          ..add('to', to))
        .toString();
  }
}

class ModelSourceSwitchResponseDimensionChangedBuilder
    implements
        Builder<ModelSourceSwitchResponseDimensionChanged,
            ModelSourceSwitchResponseDimensionChangedBuilder> {
  _$ModelSourceSwitchResponseDimensionChanged? _$v;

  int? _from;
  int? get from => _$this._from;
  set from(int? from) => _$this._from = from;

  int? _to;
  int? get to => _$this._to;
  set to(int? to) => _$this._to = to;

  ModelSourceSwitchResponseDimensionChangedBuilder() {
    ModelSourceSwitchResponseDimensionChanged._defaults(this);
  }

  ModelSourceSwitchResponseDimensionChangedBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _from = $v.from;
      _to = $v.to;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelSourceSwitchResponseDimensionChanged other) {
    _$v = other as _$ModelSourceSwitchResponseDimensionChanged;
  }

  @override
  void update(
      void Function(ModelSourceSwitchResponseDimensionChangedBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelSourceSwitchResponseDimensionChanged build() => _build();

  _$ModelSourceSwitchResponseDimensionChanged _build() {
    final _$result = _$v ??
        _$ModelSourceSwitchResponseDimensionChanged._(
          from: BuiltValueNullFieldError.checkNotNull(
              from, r'ModelSourceSwitchResponseDimensionChanged', 'from'),
          to: BuiltValueNullFieldError.checkNotNull(
              to, r'ModelSourceSwitchResponseDimensionChanged', 'to'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
