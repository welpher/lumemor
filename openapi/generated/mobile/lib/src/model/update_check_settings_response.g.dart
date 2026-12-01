// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_check_settings_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UpdateCheckSettingsResponse extends UpdateCheckSettingsResponse {
  @override
  final bool enabled;
  @override
  final String endpoint;
  @override
  final int intervalHours;

  factory _$UpdateCheckSettingsResponse(
          [void Function(UpdateCheckSettingsResponseBuilder)? updates]) =>
      (UpdateCheckSettingsResponseBuilder()..update(updates))._build();

  _$UpdateCheckSettingsResponse._(
      {required this.enabled,
      required this.endpoint,
      required this.intervalHours})
      : super._();
  @override
  UpdateCheckSettingsResponse rebuild(
          void Function(UpdateCheckSettingsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UpdateCheckSettingsResponseBuilder toBuilder() =>
      UpdateCheckSettingsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UpdateCheckSettingsResponse &&
        enabled == other.enabled &&
        endpoint == other.endpoint &&
        intervalHours == other.intervalHours;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, enabled.hashCode);
    _$hash = $jc(_$hash, endpoint.hashCode);
    _$hash = $jc(_$hash, intervalHours.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UpdateCheckSettingsResponse')
          ..add('enabled', enabled)
          ..add('endpoint', endpoint)
          ..add('intervalHours', intervalHours))
        .toString();
  }
}

class UpdateCheckSettingsResponseBuilder
    implements
        Builder<UpdateCheckSettingsResponse,
            UpdateCheckSettingsResponseBuilder> {
  _$UpdateCheckSettingsResponse? _$v;

  bool? _enabled;
  bool? get enabled => _$this._enabled;
  set enabled(bool? enabled) => _$this._enabled = enabled;

  String? _endpoint;
  String? get endpoint => _$this._endpoint;
  set endpoint(String? endpoint) => _$this._endpoint = endpoint;

  int? _intervalHours;
  int? get intervalHours => _$this._intervalHours;
  set intervalHours(int? intervalHours) =>
      _$this._intervalHours = intervalHours;

  UpdateCheckSettingsResponseBuilder() {
    UpdateCheckSettingsResponse._defaults(this);
  }

  UpdateCheckSettingsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _enabled = $v.enabled;
      _endpoint = $v.endpoint;
      _intervalHours = $v.intervalHours;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UpdateCheckSettingsResponse other) {
    _$v = other as _$UpdateCheckSettingsResponse;
  }

  @override
  void update(void Function(UpdateCheckSettingsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UpdateCheckSettingsResponse build() => _build();

  _$UpdateCheckSettingsResponse _build() {
    final _$result = _$v ??
        _$UpdateCheckSettingsResponse._(
          enabled: BuiltValueNullFieldError.checkNotNull(
              enabled, r'UpdateCheckSettingsResponse', 'enabled'),
          endpoint: BuiltValueNullFieldError.checkNotNull(
              endpoint, r'UpdateCheckSettingsResponse', 'endpoint'),
          intervalHours: BuiltValueNullFieldError.checkNotNull(
              intervalHours, r'UpdateCheckSettingsResponse', 'intervalHours'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
