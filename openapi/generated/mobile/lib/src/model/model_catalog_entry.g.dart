// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_catalog_entry.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelCatalogEntry extends ModelCatalogEntry {
  @override
  final String id;
  @override
  final ModelSlot slot;
  @override
  final String name;
  @override
  final String license;
  @override
  final int? dim;
  @override
  final int bytes;
  @override
  final bool downloaded;

  factory _$ModelCatalogEntry(
          [void Function(ModelCatalogEntryBuilder)? updates]) =>
      (ModelCatalogEntryBuilder()..update(updates))._build();

  _$ModelCatalogEntry._(
      {required this.id,
      required this.slot,
      required this.name,
      required this.license,
      this.dim,
      required this.bytes,
      required this.downloaded})
      : super._();
  @override
  ModelCatalogEntry rebuild(void Function(ModelCatalogEntryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelCatalogEntryBuilder toBuilder() =>
      ModelCatalogEntryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelCatalogEntry &&
        id == other.id &&
        slot == other.slot &&
        name == other.name &&
        license == other.license &&
        dim == other.dim &&
        bytes == other.bytes &&
        downloaded == other.downloaded;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, slot.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, license.hashCode);
    _$hash = $jc(_$hash, dim.hashCode);
    _$hash = $jc(_$hash, bytes.hashCode);
    _$hash = $jc(_$hash, downloaded.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelCatalogEntry')
          ..add('id', id)
          ..add('slot', slot)
          ..add('name', name)
          ..add('license', license)
          ..add('dim', dim)
          ..add('bytes', bytes)
          ..add('downloaded', downloaded))
        .toString();
  }
}

class ModelCatalogEntryBuilder
    implements Builder<ModelCatalogEntry, ModelCatalogEntryBuilder> {
  _$ModelCatalogEntry? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ModelSlot? _slot;
  ModelSlot? get slot => _$this._slot;
  set slot(ModelSlot? slot) => _$this._slot = slot;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _license;
  String? get license => _$this._license;
  set license(String? license) => _$this._license = license;

  int? _dim;
  int? get dim => _$this._dim;
  set dim(int? dim) => _$this._dim = dim;

  int? _bytes;
  int? get bytes => _$this._bytes;
  set bytes(int? bytes) => _$this._bytes = bytes;

  bool? _downloaded;
  bool? get downloaded => _$this._downloaded;
  set downloaded(bool? downloaded) => _$this._downloaded = downloaded;

  ModelCatalogEntryBuilder() {
    ModelCatalogEntry._defaults(this);
  }

  ModelCatalogEntryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _slot = $v.slot;
      _name = $v.name;
      _license = $v.license;
      _dim = $v.dim;
      _bytes = $v.bytes;
      _downloaded = $v.downloaded;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelCatalogEntry other) {
    _$v = other as _$ModelCatalogEntry;
  }

  @override
  void update(void Function(ModelCatalogEntryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelCatalogEntry build() => _build();

  _$ModelCatalogEntry _build() {
    final _$result = _$v ??
        _$ModelCatalogEntry._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'ModelCatalogEntry', 'id'),
          slot: BuiltValueNullFieldError.checkNotNull(
              slot, r'ModelCatalogEntry', 'slot'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'ModelCatalogEntry', 'name'),
          license: BuiltValueNullFieldError.checkNotNull(
              license, r'ModelCatalogEntry', 'license'),
          dim: dim,
          bytes: BuiltValueNullFieldError.checkNotNull(
              bytes, r'ModelCatalogEntry', 'bytes'),
          downloaded: BuiltValueNullFieldError.checkNotNull(
              downloaded, r'ModelCatalogEntry', 'downloaded'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
