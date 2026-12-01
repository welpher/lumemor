// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_facet_count.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PlaceFacetCount extends PlaceFacetCount {
  @override
  final int placeId;
  @override
  final String name;
  @override
  final String country;
  @override
  final int assetCount;

  factory _$PlaceFacetCount([void Function(PlaceFacetCountBuilder)? updates]) =>
      (PlaceFacetCountBuilder()..update(updates))._build();

  _$PlaceFacetCount._(
      {required this.placeId,
      required this.name,
      required this.country,
      required this.assetCount})
      : super._();
  @override
  PlaceFacetCount rebuild(void Function(PlaceFacetCountBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlaceFacetCountBuilder toBuilder() => PlaceFacetCountBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlaceFacetCount &&
        placeId == other.placeId &&
        name == other.name &&
        country == other.country &&
        assetCount == other.assetCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, placeId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, country.hashCode);
    _$hash = $jc(_$hash, assetCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PlaceFacetCount')
          ..add('placeId', placeId)
          ..add('name', name)
          ..add('country', country)
          ..add('assetCount', assetCount))
        .toString();
  }
}

class PlaceFacetCountBuilder
    implements Builder<PlaceFacetCount, PlaceFacetCountBuilder> {
  _$PlaceFacetCount? _$v;

  int? _placeId;
  int? get placeId => _$this._placeId;
  set placeId(int? placeId) => _$this._placeId = placeId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _country;
  String? get country => _$this._country;
  set country(String? country) => _$this._country = country;

  int? _assetCount;
  int? get assetCount => _$this._assetCount;
  set assetCount(int? assetCount) => _$this._assetCount = assetCount;

  PlaceFacetCountBuilder() {
    PlaceFacetCount._defaults(this);
  }

  PlaceFacetCountBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _placeId = $v.placeId;
      _name = $v.name;
      _country = $v.country;
      _assetCount = $v.assetCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlaceFacetCount other) {
    _$v = other as _$PlaceFacetCount;
  }

  @override
  void update(void Function(PlaceFacetCountBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlaceFacetCount build() => _build();

  _$PlaceFacetCount _build() {
    final _$result = _$v ??
        _$PlaceFacetCount._(
          placeId: BuiltValueNullFieldError.checkNotNull(
              placeId, r'PlaceFacetCount', 'placeId'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'PlaceFacetCount', 'name'),
          country: BuiltValueNullFieldError.checkNotNull(
              country, r'PlaceFacetCount', 'country'),
          assetCount: BuiltValueNullFieldError.checkNotNull(
              assetCount, r'PlaceFacetCount', 'assetCount'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
