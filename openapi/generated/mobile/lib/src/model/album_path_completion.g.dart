// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_path_completion.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumPathCompletion extends AlbumPathCompletion {
  @override
  final String path;
  @override
  final bool writable;

  factory _$AlbumPathCompletion(
          [void Function(AlbumPathCompletionBuilder)? updates]) =>
      (AlbumPathCompletionBuilder()..update(updates))._build();

  _$AlbumPathCompletion._({required this.path, required this.writable})
      : super._();
  @override
  AlbumPathCompletion rebuild(
          void Function(AlbumPathCompletionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumPathCompletionBuilder toBuilder() =>
      AlbumPathCompletionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumPathCompletion &&
        path == other.path &&
        writable == other.writable;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, path.hashCode);
    _$hash = $jc(_$hash, writable.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumPathCompletion')
          ..add('path', path)
          ..add('writable', writable))
        .toString();
  }
}

class AlbumPathCompletionBuilder
    implements Builder<AlbumPathCompletion, AlbumPathCompletionBuilder> {
  _$AlbumPathCompletion? _$v;

  String? _path;
  String? get path => _$this._path;
  set path(String? path) => _$this._path = path;

  bool? _writable;
  bool? get writable => _$this._writable;
  set writable(bool? writable) => _$this._writable = writable;

  AlbumPathCompletionBuilder() {
    AlbumPathCompletion._defaults(this);
  }

  AlbumPathCompletionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _path = $v.path;
      _writable = $v.writable;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumPathCompletion other) {
    _$v = other as _$AlbumPathCompletion;
  }

  @override
  void update(void Function(AlbumPathCompletionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumPathCompletion build() => _build();

  _$AlbumPathCompletion _build() {
    final _$result = _$v ??
        _$AlbumPathCompletion._(
          path: BuiltValueNullFieldError.checkNotNull(
              path, r'AlbumPathCompletion', 'path'),
          writable: BuiltValueNullFieldError.checkNotNull(
              writable, r'AlbumPathCompletion', 'writable'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
