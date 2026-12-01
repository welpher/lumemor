// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelResponse extends ModelResponse {
  @override
  final String id;
  @override
  final ModelSlot slot;
  @override
  final String version;
  @override
  final ModelSource source_;
  @override
  final String license;
  @override
  final String? notice;
  @override
  final int? dim;
  @override
  final ModelResponseInputSize? inputSize;
  @override
  final bool isActive;
  @override
  final bool filesPresent;
  @override
  final BuiltMap<String, JsonObject?> params;

  factory _$ModelResponse([void Function(ModelResponseBuilder)? updates]) =>
      (ModelResponseBuilder()..update(updates))._build();

  _$ModelResponse._(
      {required this.id,
      required this.slot,
      required this.version,
      required this.source_,
      required this.license,
      this.notice,
      this.dim,
      this.inputSize,
      required this.isActive,
      required this.filesPresent,
      required this.params})
      : super._();
  @override
  ModelResponse rebuild(void Function(ModelResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelResponseBuilder toBuilder() => ModelResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelResponse &&
        id == other.id &&
        slot == other.slot &&
        version == other.version &&
        source_ == other.source_ &&
        license == other.license &&
        notice == other.notice &&
        dim == other.dim &&
        inputSize == other.inputSize &&
        isActive == other.isActive &&
        filesPresent == other.filesPresent &&
        params == other.params;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, slot.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, source_.hashCode);
    _$hash = $jc(_$hash, license.hashCode);
    _$hash = $jc(_$hash, notice.hashCode);
    _$hash = $jc(_$hash, dim.hashCode);
    _$hash = $jc(_$hash, inputSize.hashCode);
    _$hash = $jc(_$hash, isActive.hashCode);
    _$hash = $jc(_$hash, filesPresent.hashCode);
    _$hash = $jc(_$hash, params.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelResponse')
          ..add('id', id)
          ..add('slot', slot)
          ..add('version', version)
          ..add('source_', source_)
          ..add('license', license)
          ..add('notice', notice)
          ..add('dim', dim)
          ..add('inputSize', inputSize)
          ..add('isActive', isActive)
          ..add('filesPresent', filesPresent)
          ..add('params', params))
        .toString();
  }
}

class ModelResponseBuilder
    implements Builder<ModelResponse, ModelResponseBuilder> {
  _$ModelResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ModelSlot? _slot;
  ModelSlot? get slot => _$this._slot;
  set slot(ModelSlot? slot) => _$this._slot = slot;

  String? _version;
  String? get version => _$this._version;
  set version(String? version) => _$this._version = version;

  ModelSource? _source_;
  ModelSource? get source_ => _$this._source_;
  set source_(ModelSource? source_) => _$this._source_ = source_;

  String? _license;
  String? get license => _$this._license;
  set license(String? license) => _$this._license = license;

  String? _notice;
  String? get notice => _$this._notice;
  set notice(String? notice) => _$this._notice = notice;

  int? _dim;
  int? get dim => _$this._dim;
  set dim(int? dim) => _$this._dim = dim;

  ModelResponseInputSizeBuilder? _inputSize;
  ModelResponseInputSizeBuilder get inputSize =>
      _$this._inputSize ??= ModelResponseInputSizeBuilder();
  set inputSize(ModelResponseInputSizeBuilder? inputSize) =>
      _$this._inputSize = inputSize;

  bool? _isActive;
  bool? get isActive => _$this._isActive;
  set isActive(bool? isActive) => _$this._isActive = isActive;

  bool? _filesPresent;
  bool? get filesPresent => _$this._filesPresent;
  set filesPresent(bool? filesPresent) => _$this._filesPresent = filesPresent;

  MapBuilder<String, JsonObject?>? _params;
  MapBuilder<String, JsonObject?> get params =>
      _$this._params ??= MapBuilder<String, JsonObject?>();
  set params(MapBuilder<String, JsonObject?>? params) =>
      _$this._params = params;

  ModelResponseBuilder() {
    ModelResponse._defaults(this);
  }

  ModelResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _slot = $v.slot;
      _version = $v.version;
      _source_ = $v.source_;
      _license = $v.license;
      _notice = $v.notice;
      _dim = $v.dim;
      _inputSize = $v.inputSize?.toBuilder();
      _isActive = $v.isActive;
      _filesPresent = $v.filesPresent;
      _params = $v.params.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelResponse other) {
    _$v = other as _$ModelResponse;
  }

  @override
  void update(void Function(ModelResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelResponse build() => _build();

  _$ModelResponse _build() {
    _$ModelResponse _$result;
    try {
      _$result = _$v ??
          _$ModelResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'ModelResponse', 'id'),
            slot: BuiltValueNullFieldError.checkNotNull(
                slot, r'ModelResponse', 'slot'),
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'ModelResponse', 'version'),
            source_: BuiltValueNullFieldError.checkNotNull(
                source_, r'ModelResponse', 'source_'),
            license: BuiltValueNullFieldError.checkNotNull(
                license, r'ModelResponse', 'license'),
            notice: notice,
            dim: dim,
            inputSize: _inputSize?.build(),
            isActive: BuiltValueNullFieldError.checkNotNull(
                isActive, r'ModelResponse', 'isActive'),
            filesPresent: BuiltValueNullFieldError.checkNotNull(
                filesPresent, r'ModelResponse', 'filesPresent'),
            params: params.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'inputSize';
        _inputSize?.build();

        _$failedField = 'params';
        params.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ModelResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
