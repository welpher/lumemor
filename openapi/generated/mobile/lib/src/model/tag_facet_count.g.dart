// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tag_facet_count.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TagFacetCount extends TagFacetCount {
  @override
  final String id;
  @override
  final String name;
  @override
  final int assetCount;

  factory _$TagFacetCount([void Function(TagFacetCountBuilder)? updates]) =>
      (TagFacetCountBuilder()..update(updates))._build();

  _$TagFacetCount._(
      {required this.id, required this.name, required this.assetCount})
      : super._();
  @override
  TagFacetCount rebuild(void Function(TagFacetCountBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TagFacetCountBuilder toBuilder() => TagFacetCountBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TagFacetCount &&
        id == other.id &&
        name == other.name &&
        assetCount == other.assetCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, assetCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TagFacetCount')
          ..add('id', id)
          ..add('name', name)
          ..add('assetCount', assetCount))
        .toString();
  }
}

class TagFacetCountBuilder
    implements Builder<TagFacetCount, TagFacetCountBuilder> {
  _$TagFacetCount? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  int? _assetCount;
  int? get assetCount => _$this._assetCount;
  set assetCount(int? assetCount) => _$this._assetCount = assetCount;

  TagFacetCountBuilder() {
    TagFacetCount._defaults(this);
  }

  TagFacetCountBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _assetCount = $v.assetCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TagFacetCount other) {
    _$v = other as _$TagFacetCount;
  }

  @override
  void update(void Function(TagFacetCountBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TagFacetCount build() => _build();

  _$TagFacetCount _build() {
    final _$result = _$v ??
        _$TagFacetCount._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'TagFacetCount', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'TagFacetCount', 'name'),
          assetCount: BuiltValueNullFieldError.checkNotNull(
              assetCount, r'TagFacetCount', 'assetCount'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
