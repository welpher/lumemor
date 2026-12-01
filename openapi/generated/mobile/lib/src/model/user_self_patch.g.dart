// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_self_patch.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UserSelfPatch extends UserSelfPatch {
  @override
  final String? name;
  @override
  final String? email;
  @override
  final UserTheme? theme;
  @override
  final UserLocale? locale;
  @override
  final DownloadFormat? downloadFormat;
  @override
  final bool? downloadIncludeVideos;
  @override
  final bool? downloadIncludeSidecars;
  @override
  final bool? downloadIncludeEmbeddedVideos;

  factory _$UserSelfPatch([void Function(UserSelfPatchBuilder)? updates]) =>
      (UserSelfPatchBuilder()..update(updates))._build();

  _$UserSelfPatch._(
      {this.name,
      this.email,
      this.theme,
      this.locale,
      this.downloadFormat,
      this.downloadIncludeVideos,
      this.downloadIncludeSidecars,
      this.downloadIncludeEmbeddedVideos})
      : super._();
  @override
  UserSelfPatch rebuild(void Function(UserSelfPatchBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UserSelfPatchBuilder toBuilder() => UserSelfPatchBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UserSelfPatch &&
        name == other.name &&
        email == other.email &&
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
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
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
    return (newBuiltValueToStringHelper(r'UserSelfPatch')
          ..add('name', name)
          ..add('email', email)
          ..add('theme', theme)
          ..add('locale', locale)
          ..add('downloadFormat', downloadFormat)
          ..add('downloadIncludeVideos', downloadIncludeVideos)
          ..add('downloadIncludeSidecars', downloadIncludeSidecars)
          ..add('downloadIncludeEmbeddedVideos', downloadIncludeEmbeddedVideos))
        .toString();
  }
}

class UserSelfPatchBuilder
    implements Builder<UserSelfPatch, UserSelfPatchBuilder> {
  _$UserSelfPatch? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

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

  UserSelfPatchBuilder() {
    UserSelfPatch._defaults(this);
  }

  UserSelfPatchBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _email = $v.email;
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
  void replace(UserSelfPatch other) {
    _$v = other as _$UserSelfPatch;
  }

  @override
  void update(void Function(UserSelfPatchBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UserSelfPatch build() => _build();

  _$UserSelfPatch _build() {
    final _$result = _$v ??
        _$UserSelfPatch._(
          name: name,
          email: email,
          theme: theme,
          locale: locale,
          downloadFormat: downloadFormat,
          downloadIncludeVideos: downloadIncludeVideos,
          downloadIncludeSidecars: downloadIncludeSidecars,
          downloadIncludeEmbeddedVideos: downloadIncludeEmbeddedVideos,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
