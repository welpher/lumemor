// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pairing_token_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PairingTokenResponse extends PairingTokenResponse {
  @override
  final String token;
  @override
  final DateTime expiresAt;

  factory _$PairingTokenResponse(
          [void Function(PairingTokenResponseBuilder)? updates]) =>
      (PairingTokenResponseBuilder()..update(updates))._build();

  _$PairingTokenResponse._({required this.token, required this.expiresAt})
      : super._();
  @override
  PairingTokenResponse rebuild(
          void Function(PairingTokenResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PairingTokenResponseBuilder toBuilder() =>
      PairingTokenResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PairingTokenResponse &&
        token == other.token &&
        expiresAt == other.expiresAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, token.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PairingTokenResponse')
          ..add('token', token)
          ..add('expiresAt', expiresAt))
        .toString();
  }
}

class PairingTokenResponseBuilder
    implements Builder<PairingTokenResponse, PairingTokenResponseBuilder> {
  _$PairingTokenResponse? _$v;

  String? _token;
  String? get token => _$this._token;
  set token(String? token) => _$this._token = token;

  DateTime? _expiresAt;
  DateTime? get expiresAt => _$this._expiresAt;
  set expiresAt(DateTime? expiresAt) => _$this._expiresAt = expiresAt;

  PairingTokenResponseBuilder() {
    PairingTokenResponse._defaults(this);
  }

  PairingTokenResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _token = $v.token;
      _expiresAt = $v.expiresAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PairingTokenResponse other) {
    _$v = other as _$PairingTokenResponse;
  }

  @override
  void update(void Function(PairingTokenResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PairingTokenResponse build() => _build();

  _$PairingTokenResponse _build() {
    final _$result = _$v ??
        _$PairingTokenResponse._(
          token: BuiltValueNullFieldError.checkNotNull(
              token, r'PairingTokenResponse', 'token'),
          expiresAt: BuiltValueNullFieldError.checkNotNull(
              expiresAt, r'PairingTokenResponse', 'expiresAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
