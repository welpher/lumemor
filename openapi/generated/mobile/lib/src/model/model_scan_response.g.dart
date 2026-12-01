// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_scan_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelScanResponse extends ModelScanResponse {
  @override
  final BuiltList<ModelResponse> registered;

  factory _$ModelScanResponse(
          [void Function(ModelScanResponseBuilder)? updates]) =>
      (ModelScanResponseBuilder()..update(updates))._build();

  _$ModelScanResponse._({required this.registered}) : super._();
  @override
  ModelScanResponse rebuild(void Function(ModelScanResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelScanResponseBuilder toBuilder() =>
      ModelScanResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelScanResponse && registered == other.registered;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, registered.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelScanResponse')
          ..add('registered', registered))
        .toString();
  }
}

class ModelScanResponseBuilder
    implements Builder<ModelScanResponse, ModelScanResponseBuilder> {
  _$ModelScanResponse? _$v;

  ListBuilder<ModelResponse>? _registered;
  ListBuilder<ModelResponse> get registered =>
      _$this._registered ??= ListBuilder<ModelResponse>();
  set registered(ListBuilder<ModelResponse>? registered) =>
      _$this._registered = registered;

  ModelScanResponseBuilder() {
    ModelScanResponse._defaults(this);
  }

  ModelScanResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _registered = $v.registered.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelScanResponse other) {
    _$v = other as _$ModelScanResponse;
  }

  @override
  void update(void Function(ModelScanResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelScanResponse build() => _build();

  _$ModelScanResponse _build() {
    _$ModelScanResponse _$result;
    try {
      _$result = _$v ??
          _$ModelScanResponse._(
            registered: registered.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'registered';
        registered.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ModelScanResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
