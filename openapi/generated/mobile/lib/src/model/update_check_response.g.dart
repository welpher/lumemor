// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_check_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UpdateCheckResponse extends UpdateCheckResponse {
  @override
  final bool enabled;
  @override
  final UpdateCheckStatus status;
  @override
  final String currentVersion;
  @override
  final String? latestVersion;
  @override
  final DateTime? checkedAt;

  factory _$UpdateCheckResponse(
          [void Function(UpdateCheckResponseBuilder)? updates]) =>
      (UpdateCheckResponseBuilder()..update(updates))._build();

  _$UpdateCheckResponse._(
      {required this.enabled,
      required this.status,
      required this.currentVersion,
      this.latestVersion,
      this.checkedAt})
      : super._();
  @override
  UpdateCheckResponse rebuild(
          void Function(UpdateCheckResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UpdateCheckResponseBuilder toBuilder() =>
      UpdateCheckResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UpdateCheckResponse &&
        enabled == other.enabled &&
        status == other.status &&
        currentVersion == other.currentVersion &&
        latestVersion == other.latestVersion &&
        checkedAt == other.checkedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, enabled.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, currentVersion.hashCode);
    _$hash = $jc(_$hash, latestVersion.hashCode);
    _$hash = $jc(_$hash, checkedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UpdateCheckResponse')
          ..add('enabled', enabled)
          ..add('status', status)
          ..add('currentVersion', currentVersion)
          ..add('latestVersion', latestVersion)
          ..add('checkedAt', checkedAt))
        .toString();
  }
}

class UpdateCheckResponseBuilder
    implements Builder<UpdateCheckResponse, UpdateCheckResponseBuilder> {
  _$UpdateCheckResponse? _$v;

  bool? _enabled;
  bool? get enabled => _$this._enabled;
  set enabled(bool? enabled) => _$this._enabled = enabled;

  UpdateCheckStatus? _status;
  UpdateCheckStatus? get status => _$this._status;
  set status(UpdateCheckStatus? status) => _$this._status = status;

  String? _currentVersion;
  String? get currentVersion => _$this._currentVersion;
  set currentVersion(String? currentVersion) =>
      _$this._currentVersion = currentVersion;

  String? _latestVersion;
  String? get latestVersion => _$this._latestVersion;
  set latestVersion(String? latestVersion) =>
      _$this._latestVersion = latestVersion;

  DateTime? _checkedAt;
  DateTime? get checkedAt => _$this._checkedAt;
  set checkedAt(DateTime? checkedAt) => _$this._checkedAt = checkedAt;

  UpdateCheckResponseBuilder() {
    UpdateCheckResponse._defaults(this);
  }

  UpdateCheckResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _enabled = $v.enabled;
      _status = $v.status;
      _currentVersion = $v.currentVersion;
      _latestVersion = $v.latestVersion;
      _checkedAt = $v.checkedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UpdateCheckResponse other) {
    _$v = other as _$UpdateCheckResponse;
  }

  @override
  void update(void Function(UpdateCheckResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UpdateCheckResponse build() => _build();

  _$UpdateCheckResponse _build() {
    final _$result = _$v ??
        _$UpdateCheckResponse._(
          enabled: BuiltValueNullFieldError.checkNotNull(
              enabled, r'UpdateCheckResponse', 'enabled'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'UpdateCheckResponse', 'status'),
          currentVersion: BuiltValueNullFieldError.checkNotNull(
              currentVersion, r'UpdateCheckResponse', 'currentVersion'),
          latestVersion: latestVersion,
          checkedAt: checkedAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
