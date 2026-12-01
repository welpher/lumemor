// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'person_facet_count.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PersonFacetCount extends PersonFacetCount {
  @override
  final String id;
  @override
  final String name;
  @override
  final int assetCount;

  factory _$PersonFacetCount(
          [void Function(PersonFacetCountBuilder)? updates]) =>
      (PersonFacetCountBuilder()..update(updates))._build();

  _$PersonFacetCount._(
      {required this.id, required this.name, required this.assetCount})
      : super._();
  @override
  PersonFacetCount rebuild(void Function(PersonFacetCountBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PersonFacetCountBuilder toBuilder() =>
      PersonFacetCountBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PersonFacetCount &&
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
    return (newBuiltValueToStringHelper(r'PersonFacetCount')
          ..add('id', id)
          ..add('name', name)
          ..add('assetCount', assetCount))
        .toString();
  }
}

class PersonFacetCountBuilder
    implements Builder<PersonFacetCount, PersonFacetCountBuilder> {
  _$PersonFacetCount? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  int? _assetCount;
  int? get assetCount => _$this._assetCount;
  set assetCount(int? assetCount) => _$this._assetCount = assetCount;

  PersonFacetCountBuilder() {
    PersonFacetCount._defaults(this);
  }

  PersonFacetCountBuilder get _$this {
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
  void replace(PersonFacetCount other) {
    _$v = other as _$PersonFacetCount;
  }

  @override
  void update(void Function(PersonFacetCountBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PersonFacetCount build() => _build();

  _$PersonFacetCount _build() {
    final _$result = _$v ??
        _$PersonFacetCount._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'PersonFacetCount', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'PersonFacetCount', 'name'),
          assetCount: BuiltValueNullFieldError.checkNotNull(
              assetCount, r'PersonFacetCount', 'assetCount'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
