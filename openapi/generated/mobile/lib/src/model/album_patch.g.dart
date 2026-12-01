// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_patch.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumPatch extends AlbumPatch {
  @override
  final String? title;
  @override
  final BuiltList<String>? coverAssetIds;
  @override
  final bool? allowAppWrites;

  factory _$AlbumPatch([void Function(AlbumPatchBuilder)? updates]) =>
      (AlbumPatchBuilder()..update(updates))._build();

  _$AlbumPatch._({this.title, this.coverAssetIds, this.allowAppWrites})
      : super._();
  @override
  AlbumPatch rebuild(void Function(AlbumPatchBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumPatchBuilder toBuilder() => AlbumPatchBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumPatch &&
        title == other.title &&
        coverAssetIds == other.coverAssetIds &&
        allowAppWrites == other.allowAppWrites;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, coverAssetIds.hashCode);
    _$hash = $jc(_$hash, allowAppWrites.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumPatch')
          ..add('title', title)
          ..add('coverAssetIds', coverAssetIds)
          ..add('allowAppWrites', allowAppWrites))
        .toString();
  }
}

class AlbumPatchBuilder implements Builder<AlbumPatch, AlbumPatchBuilder> {
  _$AlbumPatch? _$v;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  ListBuilder<String>? _coverAssetIds;
  ListBuilder<String> get coverAssetIds =>
      _$this._coverAssetIds ??= ListBuilder<String>();
  set coverAssetIds(ListBuilder<String>? coverAssetIds) =>
      _$this._coverAssetIds = coverAssetIds;

  bool? _allowAppWrites;
  bool? get allowAppWrites => _$this._allowAppWrites;
  set allowAppWrites(bool? allowAppWrites) =>
      _$this._allowAppWrites = allowAppWrites;

  AlbumPatchBuilder() {
    AlbumPatch._defaults(this);
  }

  AlbumPatchBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _title = $v.title;
      _coverAssetIds = $v.coverAssetIds?.toBuilder();
      _allowAppWrites = $v.allowAppWrites;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumPatch other) {
    _$v = other as _$AlbumPatch;
  }

  @override
  void update(void Function(AlbumPatchBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumPatch build() => _build();

  _$AlbumPatch _build() {
    _$AlbumPatch _$result;
    try {
      _$result = _$v ??
          _$AlbumPatch._(
            title: title,
            coverAssetIds: _coverAssetIds?.build(),
            allowAppWrites: allowAppWrites,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'coverAssetIds';
        _coverAssetIds?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AlbumPatch', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
