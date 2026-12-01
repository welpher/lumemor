// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumItem extends AlbumItem {
  @override
  final String assetId;
  @override
  final DateTime addedAt;
  @override
  final AlbumItemAsset asset;

  factory _$AlbumItem([void Function(AlbumItemBuilder)? updates]) =>
      (AlbumItemBuilder()..update(updates))._build();

  _$AlbumItem._(
      {required this.assetId, required this.addedAt, required this.asset})
      : super._();
  @override
  AlbumItem rebuild(void Function(AlbumItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumItemBuilder toBuilder() => AlbumItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumItem &&
        assetId == other.assetId &&
        addedAt == other.addedAt &&
        asset == other.asset;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assetId.hashCode);
    _$hash = $jc(_$hash, addedAt.hashCode);
    _$hash = $jc(_$hash, asset.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumItem')
          ..add('assetId', assetId)
          ..add('addedAt', addedAt)
          ..add('asset', asset))
        .toString();
  }
}

class AlbumItemBuilder implements Builder<AlbumItem, AlbumItemBuilder> {
  _$AlbumItem? _$v;

  String? _assetId;
  String? get assetId => _$this._assetId;
  set assetId(String? assetId) => _$this._assetId = assetId;

  DateTime? _addedAt;
  DateTime? get addedAt => _$this._addedAt;
  set addedAt(DateTime? addedAt) => _$this._addedAt = addedAt;

  AlbumItemAssetBuilder? _asset;
  AlbumItemAssetBuilder get asset => _$this._asset ??= AlbumItemAssetBuilder();
  set asset(AlbumItemAssetBuilder? asset) => _$this._asset = asset;

  AlbumItemBuilder() {
    AlbumItem._defaults(this);
  }

  AlbumItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assetId = $v.assetId;
      _addedAt = $v.addedAt;
      _asset = $v.asset.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumItem other) {
    _$v = other as _$AlbumItem;
  }

  @override
  void update(void Function(AlbumItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumItem build() => _build();

  _$AlbumItem _build() {
    _$AlbumItem _$result;
    try {
      _$result = _$v ??
          _$AlbumItem._(
            assetId: BuiltValueNullFieldError.checkNotNull(
                assetId, r'AlbumItem', 'assetId'),
            addedAt: BuiltValueNullFieldError.checkNotNull(
                addedAt, r'AlbumItem', 'addedAt'),
            asset: asset.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'asset';
        asset.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AlbumItem', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
