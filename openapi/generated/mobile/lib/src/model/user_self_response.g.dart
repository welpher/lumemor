// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_self_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UserSelfResponse extends UserSelfResponse {
  @override
  final String id;
  @override
  final String name;
  @override
  final String email;
  @override
  final UserRole role;
  @override
  final UserTheme theme;
  @override
  final UserLocale locale;
  @override
  final DownloadFormat downloadFormat;
  @override
  final bool downloadIncludeVideos;
  @override
  final bool downloadIncludeSidecars;
  @override
  final bool downloadIncludeEmbeddedVideos;

  factory _$UserSelfResponse(
          [void Function(UserSelfResponseBuilder)? updates]) =>
      (UserSelfResponseBuilder()..update(updates))._build();

  _$UserSelfResponse._(
      {required this.id,
      required this.name,
      required this.email,
      required this.role,
      required this.theme,
      required this.locale,
      required this.downloadFormat,
      required this.downloadIncludeVideos,
      required this.downloadIncludeSidecars,
      required this.downloadIncludeEmbeddedVideos})
      : super._();
  @override
  UserSelfResponse rebuild(void Function(UserSelfResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UserSelfResponseBuilder toBuilder() =>
      UserSelfResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UserSelfResponse &&
        id == other.id &&
        name == other.name &&
        email == other.email &&
        role == other.role &&
        theme == other.theme &&
        locale == other.locale &&
        downloadFormat == other.downloadFormat &&
        downloadIncludeVideos == other.downloadIncludeVideos &&
        downloadIncludeSidecars == other.downloadIncludeSidecars &&
        downloadIncludeEmbeddedVideos == other.downloadIncludeEmbeddedVideos;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, theme.hashCode);
    _$hash = $jc(_$hash, locale.hashCode);
    _$hash = $jc(_$hash, downloadFormat.hashCode);
    _$hash = $jc(_$hash, downloadIncludeVideos.hashCode);
    _$hash = $jc(_$hash, downloadIncludeSidecars.hashCode);
    _$hash = $jc(_$hash, downloadIncludeEmbeddedVideos.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UserSelfResponse')
          ..add('id', id)
          ..add('name', name)
          ..add('email', email)
          ..add('role', role)
          ..add('theme', theme)
          ..add('locale', locale)
          ..add('downloadFormat', downloadFormat)
          ..add('downloadIncludeVideos', downloadIncludeVideos)
          ..add('downloadIncludeSidecars', downloadIncludeSidecars)
          ..add('downloadIncludeEmbeddedVideos', downloadIncludeEmbeddedVideos))
        .toString();
  }
}

class UserSelfResponseBuilder
    implements Builder<UserSelfResponse, UserSelfResponseBuilder> {
  _$UserSelfResponse? _$v;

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

  UserTheme? _theme;
  UserTheme? get theme => _$this._theme;
  set theme(UserTheme? theme) => _$this._theme = theme;

  UserLocale? _locale;
  UserLocale? get locale => _$this._locale;
  set locale(UserLocale? locale) => _$this._locale = locale;

  DownloadFormat? _downloadFormat;
  DownloadFormat? get downloadFormat => _$this._downloadFormat;
  set downloadFormat(DownloadFormat? downloadFormat) =>
      _$this._downloadFormat = downloadFormat;

  bool? _downloadIncludeVideos;
  bool? get downloadIncludeVideos => _$this._downloadIncludeVideos;
  set downloadIncludeVideos(bool? downloadIncludeVideos) =>
      _$this._downloadIncludeVideos = downloadIncludeVideos;

  bool? _downloadIncludeSidecars;
  bool? get downloadIncludeSidecars => _$this._downloadIncludeSidecars;
  set downloadIncludeSidecars(bool? downloadIncludeSidecars) =>
      _$this._downloadIncludeSidecars = downloadIncludeSidecars;

  bool? _downloadIncludeEmbeddedVideos;
  bool? get downloadIncludeEmbeddedVideos =>
      _$this._downloadIncludeEmbeddedVideos;
  set downloadIncludeEmbeddedVideos(bool? downloadIncludeEmbeddedVideos) =>
      _$this._downloadIncludeEmbeddedVideos = downloadIncludeEmbeddedVideos;

  UserSelfResponseBuilder() {
    UserSelfResponse._defaults(this);
  }

  UserSelfResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _email = $v.email;
      _role = $v.role;
      _theme = $v.theme;
      _locale = $v.locale;
      _downloadFormat = $v.downloadFormat;
      _downloadIncludeVideos = $v.downloadIncludeVideos;
      _downloadIncludeSidecars = $v.downloadIncludeSidecars;
      _downloadIncludeEmbeddedVideos = $v.downloadIncludeEmbeddedVideos;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UserSelfResponse other) {
    _$v = other as _$UserSelfResponse;
  }

  @override
  void update(void Function(UserSelfResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UserSelfResponse build() => _build();

  _$UserSelfResponse _build() {
    final _$result = _$v ??
        _$UserSelfResponse._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'UserSelfResponse', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'UserSelfResponse', 'name'),
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'UserSelfResponse', 'email'),
          role: BuiltValueNullFieldError.checkNotNull(
              role, r'UserSelfResponse', 'role'),
          theme: BuiltValueNullFieldError.checkNotNull(
              theme, r'UserSelfResponse', 'theme'),
          locale: BuiltValueNullFieldError.checkNotNull(
              locale, r'UserSelfResponse', 'locale'),
          downloadFormat: BuiltValueNullFieldError.checkNotNull(
              downloadFormat, r'UserSelfResponse', 'downloadFormat'),
          downloadIncludeVideos: BuiltValueNullFieldError.checkNotNull(
              downloadIncludeVideos,
              r'UserSelfResponse',
              'downloadIncludeVideos'),
          downloadIncludeSidecars: BuiltValueNullFieldError.checkNotNull(
              downloadIncludeSidecars,
              r'UserSelfResponse',
              'downloadIncludeSidecars'),
          downloadIncludeEmbeddedVideos: BuiltValueNullFieldError.checkNotNull(
              downloadIncludeEmbeddedVideos,
              r'UserSelfResponse',
              'downloadIncludeEmbeddedVideos'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
