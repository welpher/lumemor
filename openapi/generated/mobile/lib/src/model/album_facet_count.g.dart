// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_facet_count.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumFacetCount extends AlbumFacetCount {
  @override
  final String id;
  @override
  final String title;
  @override
  final int assetCount;

  factory _$AlbumFacetCount([void Function(AlbumFacetCountBuilder)? updates]) =>
      (AlbumFacetCountBuilder()..update(updates))._build();

  _$AlbumFacetCount._(
      {required this.id, required this.title, required this.assetCount})
      : super._();
  @override
  AlbumFacetCount rebuild(void Function(AlbumFacetCountBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumFacetCountBuilder toBuilder() => AlbumFacetCountBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumFacetCount &&
        id == other.id &&
        title == other.title &&
        assetCount == other.assetCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, assetCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumFacetCount')
          ..add('id', id)
          ..add('title', title)
          ..add('assetCount', assetCount))
        .toString();
  }
}

class AlbumFacetCountBuilder
    implements Builder<AlbumFacetCount, AlbumFacetCountBuilder> {
  _$AlbumFacetCount? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  int? _assetCount;
  int? get assetCount => _$this._assetCount;
  set assetCount(int? assetCount) => _$this._assetCount = assetCount;

  AlbumFacetCountBuilder() {
    AlbumFacetCount._defaults(this);
  }

  AlbumFacetCountBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _title = $v.title;
      _assetCount = $v.assetCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumFacetCount other) {
    _$v = other as _$AlbumFacetCount;
  }

  @override
  void update(void Function(AlbumFacetCountBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumFacetCount build() => _build();

  _$AlbumFacetCount _build() {
    final _$result = _$v ??
        _$AlbumFacetCount._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'AlbumFacetCount', 'id'),
          title: BuiltValueNullFieldError.checkNotNull(
              title, r'AlbumFacetCount', 'title'),
          assetCount: BuiltValueNullFieldError.checkNotNull(
              assetCount, r'AlbumFacetCount', 'assetCount'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
