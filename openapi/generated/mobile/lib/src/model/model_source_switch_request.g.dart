// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_source_switch_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ModelSourceSwitchRequestKindEnum
    _$modelSourceSwitchRequestKindEnum_builtin =
    const ModelSourceSwitchRequestKindEnum._('builtin');
const ModelSourceSwitchRequestKindEnum _$modelSourceSwitchRequestKindEnum_url =
    const ModelSourceSwitchRequestKindEnum._('url');
const ModelSourceSwitchRequestKindEnum _$modelSourceSwitchRequestKindEnum_file =
    const ModelSourceSwitchRequestKindEnum._('file');

ModelSourceSwitchRequestKindEnum _$modelSourceSwitchRequestKindEnumValueOf(
    String name) {
  switch (name) {
    case 'builtin':
      return _$modelSourceSwitchRequestKindEnum_builtin;
    case 'url':
      return _$modelSourceSwitchRequestKindEnum_url;
    case 'file':
      return _$modelSourceSwitchRequestKindEnum_file;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ModelSourceSwitchRequestKindEnum>
    _$modelSourceSwitchRequestKindEnumValues = BuiltSet<
        ModelSourceSwitchRequestKindEnum>(const <ModelSourceSwitchRequestKindEnum>[
  _$modelSourceSwitchRequestKindEnum_builtin,
  _$modelSourceSwitchRequestKindEnum_url,
  _$modelSourceSwitchRequestKindEnum_file,
]);

Serializer<ModelSourceSwitchRequestKindEnum>
    _$modelSourceSwitchRequestKindEnumSerializer =
    _$ModelSourceSwitchRequestKindEnumSerializer();

class _$ModelSourceSwitchRequestKindEnumSerializer
    implements PrimitiveSerializer<ModelSourceSwitchRequestKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'builtin': 'builtin',
    'url': 'url',
    'file': 'file',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'builtin': 'builtin',
    'url': 'url',
    'file': 'file',
  };

  @override
  final Iterable<Type> types = const <Type>[ModelSourceSwitchRequestKindEnum];
  @override
  final String wireName = 'ModelSourceSwitchRequestKindEnum';

  @override
  Object serialize(
          Serializers serializers, ModelSourceSwitchRequestKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ModelSourceSwitchRequestKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ModelSourceSwitchRequestKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ModelSourceSwitchRequest extends ModelSourceSwitchRequest {
  @override
  final ModelSourceSwitchRequestKindEnum kind;
  @override
  final String? modelId;
  @override
  final String? probeId;
  @override
  final bool? confirmWipe;

  factory _$ModelSourceSwitchRequest(
          [void Function(ModelSourceSwitchRequestBuilder)? updates]) =>
      (ModelSourceSwitchRequestBuilder()..update(updates))._build();

  _$ModelSourceSwitchRequest._(
      {required this.kind, this.modelId, this.probeId, this.confirmWipe})
      : super._();
  @override
  ModelSourceSwitchRequest rebuild(
          void Function(ModelSourceSwitchRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelSourceSwitchRequestBuilder toBuilder() =>
      ModelSourceSwitchRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelSourceSwitchRequest &&
        kind == other.kind &&
        modelId == other.modelId &&
        probeId == other.probeId &&
        confirmWipe == other.confirmWipe;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, modelId.hashCode);
    _$hash = $jc(_$hash, probeId.hashCode);
    _$hash = $jc(_$hash, confirmWipe.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelSourceSwitchRequest')
          ..add('kind', kind)
          ..add('modelId', modelId)
          ..add('probeId', probeId)
          ..add('confirmWipe', confirmWipe))
        .toString();
  }
}

class ModelSourceSwitchRequestBuilder
    implements
        Builder<ModelSourceSwitchRequest, ModelSourceSwitchRequestBuilder> {
  _$ModelSourceSwitchRequest? _$v;

  ModelSourceSwitchRequestKindEnum? _kind;
  ModelSourceSwitchRequestKindEnum? get kind => _$this._kind;
  set kind(ModelSourceSwitchRequestKindEnum? kind) => _$this._kind = kind;

  String? _modelId;
  String? get modelId => _$this._modelId;
  set modelId(String? modelId) => _$this._modelId = modelId;

  String? _probeId;
  String? get probeId => _$this._probeId;
  set probeId(String? probeId) => _$this._probeId = probeId;

  bool? _confirmWipe;
  bool? get confirmWipe => _$this._confirmWipe;
  set confirmWipe(bool? confirmWipe) => _$this._confirmWipe = confirmWipe;

  ModelSourceSwitchRequestBuilder() {
    ModelSourceSwitchRequest._defaults(this);
  }

  ModelSourceSwitchRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _kind = $v.kind;
      _modelId = $v.modelId;
      _probeId = $v.probeId;
      _confirmWipe = $v.confirmWipe;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelSourceSwitchRequest other) {
    _$v = other as _$ModelSourceSwitchRequest;
  }

  @override
  void update(void Function(ModelSourceSwitchRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelSourceSwitchRequest build() => _build();

  _$ModelSourceSwitchRequest _build() {
    final _$result = _$v ??
        _$ModelSourceSwitchRequest._(
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'ModelSourceSwitchRequest', 'kind'),
          modelId: modelId,
          probeId: probeId,
          confirmWipe: confirmWipe,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
