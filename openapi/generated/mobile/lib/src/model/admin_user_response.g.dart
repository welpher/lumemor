// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_user_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AdminUserResponse extends AdminUserResponse {
  @override
  final String id;
  @override
  final String name;
  @override
  final String email;
  @override
  final UserRole role;
  @override
  final bool isDisabled;
  @override
  final DateTime createdAt;

  factory _$AdminUserResponse(
          [void Function(AdminUserResponseBuilder)? updates]) =>
      (AdminUserResponseBuilder()..update(updates))._build();

  _$AdminUserResponse._(
      {required this.id,
      required this.name,
      required this.email,
      required this.role,
      required this.isDisabled,
      required this.createdAt})
      : super._();
  @override
  AdminUserResponse rebuild(void Function(AdminUserResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminUserResponseBuilder toBuilder() =>
      AdminUserResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminUserResponse &&
        id == other.id &&
        name == other.name &&
        email == other.email &&
        role == other.role &&
        isDisabled == other.isDisabled &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, isDisabled.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminUserResponse')
          ..add('id', id)
          ..add('name', name)
          ..add('email', email)
          ..add('role', role)
          ..add('isDisabled', isDisabled)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class AdminUserResponseBuilder
    implements Builder<AdminUserResponse, AdminUserResponseBuilder> {
  _$AdminUserResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  UserRole? _role;
  UserRole? get role => _$this._role;
  set role(UserRole? role) => _$this._role = role;

  bool? _isDisabled;
  bool? get isDisabled => _$this._isDisabled;
  set isDisabled(bool? isDisabled) => _$this._isDisabled = isDisabled;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  AdminUserResponseBuilder() {
    AdminUserResponse._defaults(this);
  }

  AdminUserResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _email = $v.email;
      _role = $v.role;
      _isDisabled = $v.isDisabled;
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminUserResponse other) {
    _$v = other as _$AdminUserResponse;
  }

  @override
  void update(void Function(AdminUserResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminUserResponse build() => _build();

  _$AdminUserResponse _build() {
    final _$result = _$v ??
        _$AdminUserResponse._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'AdminUserResponse', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'AdminUserResponse', 'name'),
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'AdminUserResponse', 'email'),
          role: BuiltValueNullFieldError.checkNotNull(
              role, r'AdminUserResponse', 'role'),
          isDisabled: BuiltValueNullFieldError.checkNotNull(
              isDisabled, r'AdminUserResponse', 'isDisabled'),
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'AdminUserResponse', 'createdAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
