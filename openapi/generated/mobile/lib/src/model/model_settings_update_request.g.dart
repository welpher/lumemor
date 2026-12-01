// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_settings_update_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelSettingsUpdateRequest extends ModelSettingsUpdateRequest {
  @override
  final bool autoDownload;
  @override
  final BuiltList<String> allowedHosts;
  @override
  final String mirrorBaseUrl;
  @override
  final ModelParams params;

  factory _$ModelSettingsUpdateRequest(
          [void Function(ModelSettingsUpdateRequestBuilder)? updates]) =>
      (ModelSettingsUpdateRequestBuilder()..update(updates))._build();

  _$ModelSettingsUpdateRequest._(
      {required this.autoDownload,
      required this.allowedHosts,
      required this.mirrorBaseUrl,
      required this.params})
      : super._();
  @override
  ModelSettingsUpdateRequest rebuild(
          void Function(ModelSettingsUpdateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelSettingsUpdateRequestBuilder toBuilder() =>
      ModelSettingsUpdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelSettingsUpdateRequest &&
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
    return (newBuiltValueToStringHelper(r'ModelSettingsUpdateRequest')
          ..add('autoDownload', autoDownload)
          ..add('allowedHosts', allowedHosts)
          ..add('mirrorBaseUrl', mirrorBaseUrl)
          ..add('params', params))
        .toString();
  }
}

class ModelSettingsUpdateRequestBuilder
    implements
        Builder<ModelSettingsUpdateRequest, ModelSettingsUpdateRequestBuilder> {
  _$ModelSettingsUpdateRequest? _$v;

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

  ModelSettingsUpdateRequestBuilder() {
    ModelSettingsUpdateRequest._defaults(this);
  }

  ModelSettingsUpdateRequestBuilder get _$this {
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
  void replace(ModelSettingsUpdateRequest other) {
    _$v = other as _$ModelSettingsUpdateRequest;
  }

  @override
  void update(void Function(ModelSettingsUpdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelSettingsUpdateRequest build() => _build();

  _$ModelSettingsUpdateRequest _build() {
    _$ModelSettingsUpdateRequest _$result;
    try {
      _$result = _$v ??
          _$ModelSettingsUpdateRequest._(
            autoDownload: BuiltValueNullFieldError.checkNotNull(
                autoDownload, r'ModelSettingsUpdateRequest', 'autoDownload'),
            allowedHosts: allowedHosts.build(),
            mirrorBaseUrl: BuiltValueNullFieldError.checkNotNull(
                mirrorBaseUrl, r'ModelSettingsUpdateRequest', 'mirrorBaseUrl'),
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
            r'ModelSettingsUpdateRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
