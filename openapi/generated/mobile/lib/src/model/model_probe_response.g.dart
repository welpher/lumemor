// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_probe_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ModelProbeResponseStateEnum _$modelProbeResponseStateEnum_queued =
    const ModelProbeResponseStateEnum._('queued');
const ModelProbeResponseStateEnum _$modelProbeResponseStateEnum_running =
    const ModelProbeResponseStateEnum._('running');
const ModelProbeResponseStateEnum _$modelProbeResponseStateEnum_ok =
    const ModelProbeResponseStateEnum._('ok');
const ModelProbeResponseStateEnum _$modelProbeResponseStateEnum_error =
    const ModelProbeResponseStateEnum._('error');
const ModelProbeResponseStateEnum _$modelProbeResponseStateEnum_warn =
    const ModelProbeResponseStateEnum._('warn');

ModelProbeResponseStateEnum _$modelProbeResponseStateEnumValueOf(String name) {
  switch (name) {
    case 'queued':
      return _$modelProbeResponseStateEnum_queued;
    case 'running':
      return _$modelProbeResponseStateEnum_running;
    case 'ok':
      return _$modelProbeResponseStateEnum_ok;
    case 'error':
      return _$modelProbeResponseStateEnum_error;
    case 'warn':
      return _$modelProbeResponseStateEnum_warn;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ModelProbeResponseStateEnum>
    _$modelProbeResponseStateEnumValues =
    BuiltSet<ModelProbeResponseStateEnum>(const <ModelProbeResponseStateEnum>[
  _$modelProbeResponseStateEnum_queued,
  _$modelProbeResponseStateEnum_running,
  _$modelProbeResponseStateEnum_ok,
  _$modelProbeResponseStateEnum_error,
  _$modelProbeResponseStateEnum_warn,
]);

Serializer<ModelProbeResponseStateEnum>
    _$modelProbeResponseStateEnumSerializer =
    _$ModelProbeResponseStateEnumSerializer();

class _$ModelProbeResponseStateEnumSerializer
    implements PrimitiveSerializer<ModelProbeResponseStateEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'queued': 'queued',
    'running': 'running',
    'ok': 'ok',
    'error': 'error',
    'warn': 'warn',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'queued': 'queued',
    'running': 'running',
    'ok': 'ok',
    'error': 'error',
    'warn': 'warn',
  };

  @override
  final Iterable<Type> types = const <Type>[ModelProbeResponseStateEnum];
  @override
  final String wireName = 'ModelProbeResponseStateEnum';

  @override
  Object serialize(Serializers serializers, ModelProbeResponseStateEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ModelProbeResponseStateEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ModelProbeResponseStateEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ModelProbeResponse extends ModelProbeResponse {
  @override
  final String probeId;
  @override
  final ModelProbeResponseStateEnum state;
  @override
  final ModelProbeResponseProgress? progress;
  @override
  final int? dims;
  @override
  final ModelProbeResponseInputSize? inputSize;
  @override
  final String? sha256;
  @override
  final bool hostDeclared;
  @override
  final String? reason;

  factory _$ModelProbeResponse(
          [void Function(ModelProbeResponseBuilder)? updates]) =>
      (ModelProbeResponseBuilder()..update(updates))._build();

  _$ModelProbeResponse._(
      {required this.probeId,
      required this.state,
      this.progress,
      this.dims,
      this.inputSize,
      this.sha256,
      required this.hostDeclared,
      this.reason})
      : super._();
  @override
  ModelProbeResponse rebuild(
          void Function(ModelProbeResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelProbeResponseBuilder toBuilder() =>
      ModelProbeResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelProbeResponse &&
        probeId == other.probeId &&
        state == other.state &&
        progress == other.progress &&
        dims == other.dims &&
        inputSize == other.inputSize &&
        sha256 == other.sha256 &&
        hostDeclared == other.hostDeclared &&
        reason == other.reason;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, probeId.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jc(_$hash, progress.hashCode);
    _$hash = $jc(_$hash, dims.hashCode);
    _$hash = $jc(_$hash, inputSize.hashCode);
    _$hash = $jc(_$hash, sha256.hashCode);
    _$hash = $jc(_$hash, hostDeclared.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelProbeResponse')
          ..add('probeId', probeId)
          ..add('state', state)
          ..add('progress', progress)
          ..add('dims', dims)
          ..add('inputSize', inputSize)
          ..add('sha256', sha256)
          ..add('hostDeclared', hostDeclared)
          ..add('reason', reason))
        .toString();
  }
}

class ModelProbeResponseBuilder
    implements Builder<ModelProbeResponse, ModelProbeResponseBuilder> {
  _$ModelProbeResponse? _$v;

  String? _probeId;
  String? get probeId => _$this._probeId;
  set probeId(String? probeId) => _$this._probeId = probeId;

  ModelProbeResponseStateEnum? _state;
  ModelProbeResponseStateEnum? get state => _$this._state;
  set state(ModelProbeResponseStateEnum? state) => _$this._state = state;

  ModelProbeResponseProgressBuilder? _progress;
  ModelProbeResponseProgressBuilder get progress =>
      _$this._progress ??= ModelProbeResponseProgressBuilder();
  set progress(ModelProbeResponseProgressBuilder? progress) =>
      _$this._progress = progress;

  int? _dims;
  int? get dims => _$this._dims;
  set dims(int? dims) => _$this._dims = dims;

  ModelProbeResponseInputSizeBuilder? _inputSize;
  ModelProbeResponseInputSizeBuilder get inputSize =>
      _$this._inputSize ??= ModelProbeResponseInputSizeBuilder();
  set inputSize(ModelProbeResponseInputSizeBuilder? inputSize) =>
      _$this._inputSize = inputSize;

  String? _sha256;
  String? get sha256 => _$this._sha256;
  set sha256(String? sha256) => _$this._sha256 = sha256;

  bool? _hostDeclared;
  bool? get hostDeclared => _$this._hostDeclared;
  set hostDeclared(bool? hostDeclared) => _$this._hostDeclared = hostDeclared;

  String? _reason;
  String? get reason => _$this._reason;
  set reason(String? reason) => _$this._reason = reason;

  ModelProbeResponseBuilder() {
    ModelProbeResponse._defaults(this);
  }

  ModelProbeResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _probeId = $v.probeId;
      _state = $v.state;
      _progress = $v.progress?.toBuilder();
      _dims = $v.dims;
      _inputSize = $v.inputSize?.toBuilder();
      _sha256 = $v.sha256;
      _hostDeclared = $v.hostDeclared;
      _reason = $v.reason;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelProbeResponse other) {
    _$v = other as _$ModelProbeResponse;
  }

  @override
  void update(void Function(ModelProbeResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelProbeResponse build() => _build();

  _$ModelProbeResponse _build() {
    _$ModelProbeResponse _$result;
    try {
      _$result = _$v ??
          _$ModelProbeResponse._(
            probeId: BuiltValueNullFieldError.checkNotNull(
                probeId, r'ModelProbeResponse', 'probeId'),
            state: BuiltValueNullFieldError.checkNotNull(
                state, r'ModelProbeResponse', 'state'),
            progress: _progress?.build(),
            dims: dims,
            inputSize: _inputSize?.build(),
            sha256: sha256,
            hostDeclared: BuiltValueNullFieldError.checkNotNull(
                hostDeclared, r'ModelProbeResponse', 'hostDeclared'),
            reason: reason,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'progress';
        _progress?.build();

        _$failedField = 'inputSize';
        _inputSize?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ModelProbeResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
