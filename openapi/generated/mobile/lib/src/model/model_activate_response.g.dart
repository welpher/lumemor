// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_activate_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelActivateResponse extends ModelActivateResponse {
  @override
  final ModelRef activated;
  @override
  final ModelDimensionChange? dimensionChanged;
  @override
  final int? wipedEmbeddings;

  factory _$ModelActivateResponse(
          [void Function(ModelActivateResponseBuilder)? updates]) =>
      (ModelActivateResponseBuilder()..update(updates))._build();

  _$ModelActivateResponse._(
      {required this.activated, this.dimensionChanged, this.wipedEmbeddings})
      : super._();
  @override
  ModelActivateResponse rebuild(
          void Function(ModelActivateResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelActivateResponseBuilder toBuilder() =>
      ModelActivateResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelActivateResponse &&
        activated == other.activated &&
        dimensionChanged == other.dimensionChanged &&
        wipedEmbeddings == other.wipedEmbeddings;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, activated.hashCode);
    _$hash = $jc(_$hash, dimensionChanged.hashCode);
    _$hash = $jc(_$hash, wipedEmbeddings.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelActivateResponse')
          ..add('activated', activated)
          ..add('dimensionChanged', dimensionChanged)
          ..add('wipedEmbeddings', wipedEmbeddings))
        .toString();
  }
}

class ModelActivateResponseBuilder
    implements Builder<ModelActivateResponse, ModelActivateResponseBuilder> {
  _$ModelActivateResponse? _$v;

  ModelRefBuilder? _activated;
  ModelRefBuilder get activated => _$this._activated ??= ModelRefBuilder();
  set activated(ModelRefBuilder? activated) => _$this._activated = activated;

  ModelDimensionChangeBuilder? _dimensionChanged;
  ModelDimensionChangeBuilder get dimensionChanged =>
      _$this._dimensionChanged ??= ModelDimensionChangeBuilder();
  set dimensionChanged(ModelDimensionChangeBuilder? dimensionChanged) =>
      _$this._dimensionChanged = dimensionChanged;

  int? _wipedEmbeddings;
  int? get wipedEmbeddings => _$this._wipedEmbeddings;
  set wipedEmbeddings(int? wipedEmbeddings) =>
      _$this._wipedEmbeddings = wipedEmbeddings;

  ModelActivateResponseBuilder() {
    ModelActivateResponse._defaults(this);
  }

  ModelActivateResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _activated = $v.activated.toBuilder();
      _dimensionChanged = $v.dimensionChanged?.toBuilder();
      _wipedEmbeddings = $v.wipedEmbeddings;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelActivateResponse other) {
    _$v = other as _$ModelActivateResponse;
  }

  @override
  void update(void Function(ModelActivateResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelActivateResponse build() => _build();

  _$ModelActivateResponse _build() {
    _$ModelActivateResponse _$result;
    try {
      _$result = _$v ??
          _$ModelActivateResponse._(
            activated: activated.build(),
            dimensionChanged: _dimensionChanged?.build(),
            wipedEmbeddings: wipedEmbeddings,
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
            r'ModelActivateResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
