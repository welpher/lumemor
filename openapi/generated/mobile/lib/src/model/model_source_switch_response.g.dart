// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_source_switch_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelSourceSwitchResponse extends ModelSourceSwitchResponse {
  @override
  final ModelRef activated;
  @override
  final ModelSourceSwitchResponseDimensionChanged? dimensionChanged;
  @override
  final int? wipedEmbeddings;
  @override
  final String? recalcRunId;

  factory _$ModelSourceSwitchResponse(
          [void Function(ModelSourceSwitchResponseBuilder)? updates]) =>
      (ModelSourceSwitchResponseBuilder()..update(updates))._build();

  _$ModelSourceSwitchResponse._(
      {required this.activated,
      this.dimensionChanged,
      this.wipedEmbeddings,
      this.recalcRunId})
      : super._();
  @override
  ModelSourceSwitchResponse rebuild(
          void Function(ModelSourceSwitchResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelSourceSwitchResponseBuilder toBuilder() =>
      ModelSourceSwitchResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelSourceSwitchResponse &&
        activated == other.activated &&
        dimensionChanged == other.dimensionChanged &&
        wipedEmbeddings == other.wipedEmbeddings &&
        recalcRunId == other.recalcRunId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, activated.hashCode);
    _$hash = $jc(_$hash, dimensionChanged.hashCode);
    _$hash = $jc(_$hash, wipedEmbeddings.hashCode);
    _$hash = $jc(_$hash, recalcRunId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelSourceSwitchResponse')
          ..add('activated', activated)
          ..add('dimensionChanged', dimensionChanged)
          ..add('wipedEmbeddings', wipedEmbeddings)
          ..add('recalcRunId', recalcRunId))
        .toString();
  }
}

class ModelSourceSwitchResponseBuilder
    implements
        Builder<ModelSourceSwitchResponse, ModelSourceSwitchResponseBuilder> {
  _$ModelSourceSwitchResponse? _$v;

  ModelRefBuilder? _activated;
  ModelRefBuilder get activated => _$this._activated ??= ModelRefBuilder();
  set activated(ModelRefBuilder? activated) => _$this._activated = activated;

  ModelSourceSwitchResponseDimensionChangedBuilder? _dimensionChanged;
  ModelSourceSwitchResponseDimensionChangedBuilder get dimensionChanged =>
      _$this._dimensionChanged ??=
          ModelSourceSwitchResponseDimensionChangedBuilder();
  set dimensionChanged(
          ModelSourceSwitchResponseDimensionChangedBuilder? dimensionChanged) =>
      _$this._dimensionChanged = dimensionChanged;

  int? _wipedEmbeddings;
  int? get wipedEmbeddings => _$this._wipedEmbeddings;
  set wipedEmbeddings(int? wipedEmbeddings) =>
      _$this._wipedEmbeddings = wipedEmbeddings;

  String? _recalcRunId;
  String? get recalcRunId => _$this._recalcRunId;
  set recalcRunId(String? recalcRunId) => _$this._recalcRunId = recalcRunId;

  ModelSourceSwitchResponseBuilder() {
    ModelSourceSwitchResponse._defaults(this);
  }

  ModelSourceSwitchResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _activated = $v.activated.toBuilder();
      _dimensionChanged = $v.dimensionChanged?.toBuilder();
      _wipedEmbeddings = $v.wipedEmbeddings;
      _recalcRunId = $v.recalcRunId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelSourceSwitchResponse other) {
    _$v = other as _$ModelSourceSwitchResponse;
  }

  @override
  void update(void Function(ModelSourceSwitchResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelSourceSwitchResponse build() => _build();

  _$ModelSourceSwitchResponse _build() {
    _$ModelSourceSwitchResponse _$result;
    try {
      _$result = _$v ??
          _$ModelSourceSwitchResponse._(
            activated: activated.build(),
            dimensionChanged: _dimensionChanged?.build(),
            wipedEmbeddings: wipedEmbeddings,
            recalcRunId: recalcRunId,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'activated';
        activated.build();
        _$failedField = 'dimensionChanged';
        _dimensionChanged?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ModelSourceSwitchResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
