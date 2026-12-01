// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_share_entry.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumShareEntry extends AlbumShareEntry {
  @override
  final String userId;
  @override
  final String email;
  @override
  final DateTime grantedAt;

  factory _$AlbumShareEntry([void Function(AlbumShareEntryBuilder)? updates]) =>
      (AlbumShareEntryBuilder()..update(updates))._build();

  _$AlbumShareEntry._(
      {required this.userId, required this.email, required this.grantedAt})
      : super._();
  @override
  AlbumShareEntry rebuild(void Function(AlbumShareEntryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumShareEntryBuilder toBuilder() => AlbumShareEntryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumShareEntry &&
        userId == other.userId &&
        email == other.email &&
        grantedAt == other.grantedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, userId.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, grantedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumShareEntry')
          ..add('userId', userId)
          ..add('email', email)
          ..add('grantedAt', grantedAt))
        .toString();
  }
}

class AlbumShareEntryBuilder
    implements Builder<AlbumShareEntry, AlbumShareEntryBuilder> {
  _$AlbumShareEntry? _$v;

  String? _userId;
  String? get userId => _$this._userId;
  set userId(String? userId) => _$this._userId = userId;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  DateTime? _grantedAt;
  DateTime? get grantedAt => _$this._grantedAt;
  set grantedAt(DateTime? grantedAt) => _$this._grantedAt = grantedAt;

  AlbumShareEntryBuilder() {
    AlbumShareEntry._defaults(this);
  }

  AlbumShareEntryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _userId = $v.userId;
      _email = $v.email;
      _grantedAt = $v.grantedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumShareEntry other) {
    _$v = other as _$AlbumShareEntry;
  }

  @override
  void update(void Function(AlbumShareEntryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumShareEntry build() => _build();

  _$AlbumShareEntry _build() {
    final _$result = _$v ??
        _$AlbumShareEntry._(
          userId: BuiltValueNullFieldError.checkNotNull(
              userId, r'AlbumShareEntry', 'userId'),
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'AlbumShareEntry', 'email'),
          grantedAt: BuiltValueNullFieldError.checkNotNull(
              grantedAt, r'AlbumShareEntry', 'grantedAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
