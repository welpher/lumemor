// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bearer_session.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BearerSession extends BearerSession {
  @override
  final String token;
  @override
  final SessionInfo session;

  factory _$BearerSession([void Function(BearerSessionBuilder)? updates]) =>
      (BearerSessionBuilder()..update(updates))._build();

  _$BearerSession._({required this.token, required this.session}) : super._();
  @override
  BearerSession rebuild(void Function(BearerSessionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BearerSessionBuilder toBuilder() => BearerSessionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BearerSession &&
        token == other.token &&
        session == other.session;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, token.hashCode);
    _$hash = $jc(_$hash, session.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BearerSession')
          ..add('token', token)
          ..add('session', session))
        .toString();
  }
}

class BearerSessionBuilder
    implements Builder<BearerSession, BearerSessionBuilder> {
  _$BearerSession? _$v;

  String? _token;
  String? get token => _$this._token;
  set token(String? token) => _$this._token = token;

  SessionInfoBuilder? _session;
  SessionInfoBuilder get session => _$this._session ??= SessionInfoBuilder();
  set session(SessionInfoBuilder? session) => _$this._session = session;

  BearerSessionBuilder() {
    BearerSession._defaults(this);
  }

  BearerSessionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _token = $v.token;
      _session = $v.session.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BearerSession other) {
    _$v = other as _$BearerSession;
  }

  @override
  void update(void Function(BearerSessionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BearerSession build() => _build();

  _$BearerSession _build() {
    _$BearerSession _$result;
    try {
      _$result = _$v ??
          _$BearerSession._(
            token: BuiltValueNullFieldError.checkNotNull(
                token, r'BearerSession', 'token'),
            session: session.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'session';
        session.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'BearerSession', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
