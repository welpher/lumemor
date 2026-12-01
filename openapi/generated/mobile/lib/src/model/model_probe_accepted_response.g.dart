// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_probe_accepted_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelProbeAcceptedResponse extends ModelProbeAcceptedResponse {
  @override
  final String probeId;

  factory _$ModelProbeAcceptedResponse(
          [void Function(ModelProbeAcceptedResponseBuilder)? updates]) =>
      (ModelProbeAcceptedResponseBuilder()..update(updates))._build();

  _$ModelProbeAcceptedResponse._({required this.probeId}) : super._();
  @override
  ModelProbeAcceptedResponse rebuild(
          void Function(ModelProbeAcceptedResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelProbeAcceptedResponseBuilder toBuilder() =>
      ModelProbeAcceptedResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelProbeAcceptedResponse && probeId == other.probeId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, probeId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelProbeAcceptedResponse')
          ..add('probeId', probeId))
        .toString();
  }
}

class ModelProbeAcceptedResponseBuilder
    implements
        Builder<ModelProbeAcceptedResponse, ModelProbeAcceptedResponseBuilder> {
  _$ModelProbeAcceptedResponse? _$v;

  String? _probeId;
  String? get probeId => _$this._probeId;
  set probeId(String? probeId) => _$this._probeId = probeId;

  ModelProbeAcceptedResponseBuilder() {
    ModelProbeAcceptedResponse._defaults(this);
  }

  ModelProbeAcceptedResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _probeId = $v.probeId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelProbeAcceptedResponse other) {
    _$v = other as _$ModelProbeAcceptedResponse;
  }

  @override
  void update(void Function(ModelProbeAcceptedResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelProbeAcceptedResponse build() => _build();

  _$ModelProbeAcceptedResponse _build() {
    final _$result = _$v ??
        _$ModelProbeAcceptedResponse._(
          probeId: BuiltValueNullFieldError.checkNotNull(
              probeId, r'ModelProbeAcceptedResponse', 'probeId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
