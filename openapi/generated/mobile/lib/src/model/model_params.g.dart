// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_params.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelParams extends ModelParams {
  @override
  final num faceDetectMinScore;
  @override
  final num faceRecognizeThreshold;

  factory _$ModelParams([void Function(ModelParamsBuilder)? updates]) =>
      (ModelParamsBuilder()..update(updates))._build();

  _$ModelParams._(
      {required this.faceDetectMinScore, required this.faceRecognizeThreshold})
      : super._();
  @override
  ModelParams rebuild(void Function(ModelParamsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelParamsBuilder toBuilder() => ModelParamsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelParams &&
        faceDetectMinScore == other.faceDetectMinScore &&
        faceRecognizeThreshold == other.faceRecognizeThreshold;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, faceDetectMinScore.hashCode);
    _$hash = $jc(_$hash, faceRecognizeThreshold.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelParams')
          ..add('faceDetectMinScore', faceDetectMinScore)
          ..add('faceRecognizeThreshold', faceRecognizeThreshold))
        .toString();
  }
}

class ModelParamsBuilder implements Builder<ModelParams, ModelParamsBuilder> {
  _$ModelParams? _$v;

  num? _faceDetectMinScore;
  num? get faceDetectMinScore => _$this._faceDetectMinScore;
  set faceDetectMinScore(num? faceDetectMinScore) =>
      _$this._faceDetectMinScore = faceDetectMinScore;

  num? _faceRecognizeThreshold;
  num? get faceRecognizeThreshold => _$this._faceRecognizeThreshold;
  set faceRecognizeThreshold(num? faceRecognizeThreshold) =>
      _$this._faceRecognizeThreshold = faceRecognizeThreshold;

  ModelParamsBuilder() {
    ModelParams._defaults(this);
  }

  ModelParamsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _faceDetectMinScore = $v.faceDetectMinScore;
      _faceRecognizeThreshold = $v.faceRecognizeThreshold;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelParams other) {
    _$v = other as _$ModelParams;
  }

  @override
  void update(void Function(ModelParamsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelParams build() => _build();

  _$ModelParams _build() {
    final _$result = _$v ??
        _$ModelParams._(
          faceDetectMinScore: BuiltValueNullFieldError.checkNotNull(
              faceDetectMinScore, r'ModelParams', 'faceDetectMinScore'),
          faceRecognizeThreshold: BuiltValueNullFieldError.checkNotNull(
              faceRecognizeThreshold, r'ModelParams', 'faceRecognizeThreshold'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
