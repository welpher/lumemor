// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_owner_ref.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumOwnerRef extends AlbumOwnerRef {
  @override
  final String id;
  @override
  final String email;
  @override
  final String name;

  factory _$AlbumOwnerRef([void Function(AlbumOwnerRefBuilder)? updates]) =>
      (AlbumOwnerRefBuilder()..update(updates))._build();

  _$AlbumOwnerRef._({required this.id, required this.email, required this.name})
      : super._();
  @override
  AlbumOwnerRef rebuild(void Function(AlbumOwnerRefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumOwnerRefBuilder toBuilder() => AlbumOwnerRefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumOwnerRef &&
        id == other.id &&
        email == other.email &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumOwnerRef')
          ..add('id', id)
          ..add('email', email)
          ..add('name', name))
        .toString();
  }
}

class AlbumOwnerRefBuilder
    implements Builder<AlbumOwnerRef, AlbumOwnerRefBuilder> {
  _$AlbumOwnerRef? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  AlbumOwnerRefBuilder() {
    AlbumOwnerRef._defaults(this);
  }

  AlbumOwnerRefBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _email = $v.email;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumOwnerRef other) {
    _$v = other as _$AlbumOwnerRef;
  }

  @override
  void update(void Function(AlbumOwnerRefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumOwnerRef build() => _build();

  _$AlbumOwnerRef _build() {
    final _$result = _$v ??
        _$AlbumOwnerRef._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'AlbumOwnerRef', 'id'),
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'AlbumOwnerRef', 'email'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'AlbumOwnerRef', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
