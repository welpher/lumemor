// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_create_user_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminCreateUserRequest extends AdminCreateUserRequest {
  @override
  final String? name;
  @override
  final String email;
  @override
  final String password;
  @override
  final UserRole? role;

  factory _$AdminCreateUserRequest(
          [void Function(AdminCreateUserRequestBuilder)? updates]) =>
      (AdminCreateUserRequestBuilder()..update(updates))._build();

  _$AdminCreateUserRequest._(
      {this.name, required this.email, required this.password, this.role})
      : super._();
  @override
  AdminCreateUserRequest rebuild(
          void Function(AdminCreateUserRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminCreateUserRequestBuilder toBuilder() =>
      AdminCreateUserRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminCreateUserRequest &&
        name == other.name &&
        email == other.email &&
        password == other.password &&
        role == other.role;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, password.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminCreateUserRequest')
          ..add('name', name)
          ..add('email', email)
          ..add('password', password)
          ..add('role', role))
        .toString();
  }
}

class AdminCreateUserRequestBuilder
    implements Builder<AdminCreateUserRequest, AdminCreateUserRequestBuilder> {
  _$AdminCreateUserRequest? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  String? _password;
  String? get password => _$this._password;
  set password(String? password) => _$this._password = password;

  UserRole? _role;
  UserRole? get role => _$this._role;
  set role(UserRole? role) => _$this._role = role;

  AdminCreateUserRequestBuilder() {
    AdminCreateUserRequest._defaults(this);
  }

  AdminCreateUserRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _email = $v.email;
      _password = $v.password;
      _role = $v.role;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminCreateUserRequest other) {
    _$v = other as _$AdminCreateUserRequest;
  }

  @override
  void update(void Function(AdminCreateUserRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminCreateUserRequest build() => _build();

  _$AdminCreateUserRequest _build() {
    final _$result = _$v ??
        _$AdminCreateUserRequest._(
          name: name,
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'AdminCreateUserRequest', 'email'),
          password: BuiltValueNullFieldError.checkNotNull(
              password, r'AdminCreateUserRequest', 'password'),
          role: role,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
