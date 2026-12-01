// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_admin_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CreateAdminRequest extends CreateAdminRequest {
  @override
  final String? name;
  @override
  final String email;
  @override
  final String password;

  factory _$CreateAdminRequest(
          [void Function(CreateAdminRequestBuilder)? updates]) =>
      (CreateAdminRequestBuilder()..update(updates))._build();

  _$CreateAdminRequest._(
      {this.name, required this.email, required this.password})
      : super._();
  @override
  CreateAdminRequest rebuild(
          void Function(CreateAdminRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CreateAdminRequestBuilder toBuilder() =>
      CreateAdminRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CreateAdminRequest &&
        name == other.name &&
        email == other.email &&
        password == other.password;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, password.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CreateAdminRequest')
          ..add('name', name)
          ..add('email', email)
          ..add('password', password))
        .toString();
  }
}

class CreateAdminRequestBuilder
    implements Builder<CreateAdminRequest, CreateAdminRequestBuilder> {
  _$CreateAdminRequest? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  String? _password;
  String? get password => _$this._password;
  set password(String? password) => _$this._password = password;

  CreateAdminRequestBuilder() {
    CreateAdminRequest._defaults(this);
  }

  CreateAdminRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _email = $v.email;
      _password = $v.password;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CreateAdminRequest other) {
    _$v = other as _$CreateAdminRequest;
  }

  @override
  void update(void Function(CreateAdminRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CreateAdminRequest build() => _build();

  _$CreateAdminRequest _build() {
    final _$result = _$v ??
        _$CreateAdminRequest._(
          name: name,
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'CreateAdminRequest', 'email'),
          password: BuiltValueNullFieldError.checkNotNull(
              password, r'CreateAdminRequest', 'password'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
