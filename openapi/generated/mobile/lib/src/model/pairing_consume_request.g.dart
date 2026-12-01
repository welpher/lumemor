// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pairing_consume_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PairingConsumeRequest extends PairingConsumeRequest {
  @override
  final String token;
  @override
  final String deviceName;
  @override
  final String deviceId;

  factory _$PairingConsumeRequest(
          [void Function(PairingConsumeRequestBuilder)? updates]) =>
      (PairingConsumeRequestBuilder()..update(updates))._build();

  _$PairingConsumeRequest._(
      {required this.token, required this.deviceName, required this.deviceId})
      : super._();
  @override
  PairingConsumeRequest rebuild(
          void Function(PairingConsumeRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PairingConsumeRequestBuilder toBuilder() =>
      PairingConsumeRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PairingConsumeRequest &&
        token == other.token &&
        deviceName == other.deviceName &&
        deviceId == other.deviceId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, token.hashCode);
    _$hash = $jc(_$hash, deviceName.hashCode);
    _$hash = $jc(_$hash, deviceId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PairingConsumeRequest')
          ..add('token', token)
          ..add('deviceName', deviceName)
          ..add('deviceId', deviceId))
        .toString();
  }
}

class PairingConsumeRequestBuilder
    implements Builder<PairingConsumeRequest, PairingConsumeRequestBuilder> {
  _$PairingConsumeRequest? _$v;

  String? _token;
  String? get token => _$this._token;
  set token(String? token) => _$this._token = token;

  String? _deviceName;
  String? get deviceName => _$this._deviceName;
  set deviceName(String? deviceName) => _$this._deviceName = deviceName;

  String? _deviceId;
  String? get deviceId => _$this._deviceId;
  set deviceId(String? deviceId) => _$this._deviceId = deviceId;

  PairingConsumeRequestBuilder() {
    PairingConsumeRequest._defaults(this);
  }

  PairingConsumeRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _token = $v.token;
      _deviceName = $v.deviceName;
      _deviceId = $v.deviceId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PairingConsumeRequest other) {
    _$v = other as _$PairingConsumeRequest;
  }

  @override
  void update(void Function(PairingConsumeRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PairingConsumeRequest build() => _build();

  _$PairingConsumeRequest _build() {
    final _$result = _$v ??
        _$PairingConsumeRequest._(
          token: BuiltValueNullFieldError.checkNotNull(
              token, r'PairingConsumeRequest', 'token'),
          deviceName: BuiltValueNullFieldError.checkNotNull(
              deviceName, r'PairingConsumeRequest', 'deviceName'),
          deviceId: BuiltValueNullFieldError.checkNotNull(
              deviceId, r'PairingConsumeRequest', 'deviceId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
