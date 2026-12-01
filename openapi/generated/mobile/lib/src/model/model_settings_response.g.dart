// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_settings_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelSettingsResponse extends ModelSettingsResponse {
  @override
  final bool autoDownload;
  @override
  final BuiltList<String> allowedHosts;
  @override
  final String mirrorBaseUrl;
  @override
  final ModelParams params;

  factory _$ModelSettingsResponse(
          [void Function(ModelSettingsResponseBuilder)? updates]) =>
      (ModelSettingsResponseBuilder()..update(updates))._build();

  _$ModelSettingsResponse._(
      {required this.autoDownload,
      required this.allowedHosts,
      required this.mirrorBaseUrl,
      required this.params})
      : super._();
  @override
  ModelSettingsResponse rebuild(
          void Function(ModelSettingsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelSettingsResponseBuilder toBuilder() =>
      ModelSettingsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelSettingsResponse &&
        autoDownload == other.autoDownload &&
        allowedHosts == other.allowedHosts &&
        mirrorBaseUrl == other.mirrorBaseUrl &&
        params == other.params;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, autoDownload.hashCode);
    _$hash = $jc(_$hash, allowedHosts.hashCode);
    _$hash = $jc(_$hash, mirrorBaseUrl.hashCode);
    _$hash = $jc(_$hash, params.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelSettingsResponse')
          ..add('autoDownload', autoDownload)
          ..add('allowedHosts', allowedHosts)
          ..add('mirrorBaseUrl', mirrorBaseUrl)
          ..add('params', params))
        .toString();
  }
}

class ModelSettingsResponseBuilder
    implements Builder<ModelSettingsResponse, ModelSettingsResponseBuilder> {
  _$ModelSettingsResponse? _$v;

  bool? _autoDownload;
  bool? get autoDownload => _$this._autoDownload;
  set autoDownload(bool? autoDownload) => _$this._autoDownload = autoDownload;

  ListBuilder<String>? _allowedHosts;
  ListBuilder<String> get allowedHosts =>
      _$this._allowedHosts ??= ListBuilder<String>();
  set allowedHosts(ListBuilder<String>? allowedHosts) =>
      _$this._allowedHosts = allowedHosts;

  String? _mirrorBaseUrl;
  String? get mirrorBaseUrl => _$this._mirrorBaseUrl;
  set mirrorBaseUrl(String? mirrorBaseUrl) =>
      _$this._mirrorBaseUrl = mirrorBaseUrl;

  ModelParamsBuilder? _params;
  ModelParamsBuilder get params => _$this._params ??= ModelParamsBuilder();
  set params(ModelParamsBuilder? params) => _$this._params = params;

  ModelSettingsResponseBuilder() {
    ModelSettingsResponse._defaults(this);
  }

  ModelSettingsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _autoDownload = $v.autoDownload;
      _allowedHosts = $v.allowedHosts.toBuilder();
      _mirrorBaseUrl = $v.mirrorBaseUrl;
      _params = $v.params.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelSettingsResponse other) {
    _$v = other as _$ModelSettingsResponse;
  }

  @override
  void update(void Function(ModelSettingsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelSettingsResponse build() => _build();

  _$ModelSettingsResponse _build() {
    _$ModelSettingsResponse _$result;
    try {
      _$result = _$v ??
          _$ModelSettingsResponse._(
            autoDownload: BuiltValueNullFieldError.checkNotNull(
                autoDownload, r'ModelSettingsResponse', 'autoDownload'),
            allowedHosts: allowedHosts.build(),
            mirrorBaseUrl: BuiltValueNullFieldError.checkNotNull(
                mirrorBaseUrl, r'ModelSettingsResponse', 'mirrorBaseUrl'),
            params: params.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'allowedHosts';
        allowedHosts.build();

        _$failedField = 'params';
        params.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ModelSettingsResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
