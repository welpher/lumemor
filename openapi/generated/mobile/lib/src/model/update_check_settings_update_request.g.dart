// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_check_settings_update_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UpdateCheckSettingsUpdateRequest
    extends UpdateCheckSettingsUpdateRequest {
  @override
  final bool enabled;
  @override
  final String endpoint;
  @override
  final int intervalHours;

  factory _$UpdateCheckSettingsUpdateRequest(
          [void Function(UpdateCheckSettingsUpdateRequestBuilder)? updates]) =>
      (UpdateCheckSettingsUpdateRequestBuilder()..update(updates))._build();

  _$UpdateCheckSettingsUpdateRequest._(
      {required this.enabled,
      required this.endpoint,
      required this.intervalHours})
      : super._();
  @override
  UpdateCheckSettingsUpdateRequest rebuild(
          void Function(UpdateCheckSettingsUpdateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UpdateCheckSettingsUpdateRequestBuilder toBuilder() =>
      UpdateCheckSettingsUpdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UpdateCheckSettingsUpdateRequest &&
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
    return (newBuiltValueToStringHelper(r'UpdateCheckSettingsUpdateRequest')
          ..add('enabled', enabled)
          ..add('endpoint', endpoint)
          ..add('intervalHours', intervalHours))
        .toString();
  }
}

class UpdateCheckSettingsUpdateRequestBuilder
    implements
        Builder<UpdateCheckSettingsUpdateRequest,
            UpdateCheckSettingsUpdateRequestBuilder> {
  _$UpdateCheckSettingsUpdateRequest? _$v;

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

  UpdateCheckSettingsUpdateRequestBuilder() {
    UpdateCheckSettingsUpdateRequest._defaults(this);
  }

  UpdateCheckSettingsUpdateRequestBuilder get _$this {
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
  void replace(UpdateCheckSettingsUpdateRequest other) {
    _$v = other as _$UpdateCheckSettingsUpdateRequest;
  }

  @override
  void update(void Function(UpdateCheckSettingsUpdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UpdateCheckSettingsUpdateRequest build() => _build();

  _$UpdateCheckSettingsUpdateRequest _build() {
    final _$result = _$v ??
        _$UpdateCheckSettingsUpdateRequest._(
          enabled: BuiltValueNullFieldError.checkNotNull(
              enabled, r'UpdateCheckSettingsUpdateRequest', 'enabled'),
          endpoint: BuiltValueNullFieldError.checkNotNull(
              endpoint, r'UpdateCheckSettingsUpdateRequest', 'endpoint'),
          intervalHours: BuiltValueNullFieldError.checkNotNull(intervalHours,
              r'UpdateCheckSettingsUpdateRequest', 'intervalHours'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
