// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PlaceSummary extends PlaceSummary {
  @override
  final int placeId;
  @override
  final String name;
  @override
  final String country;
  @override
  final int assetCount;
  @override
  final double latitude;
  @override
  final double longitude;
  @override
  final DateTime takenAtFrom;
  @override
  final DateTime takenAtTo;
  @override
  final BuiltList<String> representativeCoverAssetIds;

  factory _$PlaceSummary([void Function(PlaceSummaryBuilder)? updates]) =>
      (PlaceSummaryBuilder()..update(updates))._build();

  _$PlaceSummary._(
      {required this.placeId,
      required this.name,
      required this.country,
      required this.assetCount,
      required this.latitude,
      required this.longitude,
      required this.takenAtFrom,
      required this.takenAtTo,
      required this.representativeCoverAssetIds})
      : super._();
  @override
  PlaceSummary rebuild(void Function(PlaceSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlaceSummaryBuilder toBuilder() => PlaceSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlaceSummary &&
        placeId == other.placeId &&
        name == other.name &&
        country == other.country &&
        assetCount == other.assetCount &&
        latitude == other.latitude &&
        longitude == other.longitude &&
        takenAtFrom == other.takenAtFrom &&
        takenAtTo == other.takenAtTo &&
        representativeCoverAssetIds == other.representativeCoverAssetIds;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, placeId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, country.hashCode);
    _$hash = $jc(_$hash, assetCount.hashCode);
    _$hash = $jc(_$hash, latitude.hashCode);
    _$hash = $jc(_$hash, longitude.hashCode);
    _$hash = $jc(_$hash, takenAtFrom.hashCode);
    _$hash = $jc(_$hash, takenAtTo.hashCode);
    _$hash = $jc(_$hash, representativeCoverAssetIds.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PlaceSummary')
          ..add('placeId', placeId)
          ..add('name', name)
          ..add('country', country)
          ..add('assetCount', assetCount)
          ..add('latitude', latitude)
          ..add('longitude', longitude)
          ..add('takenAtFrom', takenAtFrom)
          ..add('takenAtTo', takenAtTo)
          ..add('representativeCoverAssetIds', representativeCoverAssetIds))
        .toString();
  }
}

class PlaceSummaryBuilder
    implements Builder<PlaceSummary, PlaceSummaryBuilder> {
  _$PlaceSummary? _$v;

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

  double? _latitude;
  double? get latitude => _$this._latitude;
  set latitude(double? latitude) => _$this._latitude = latitude;

  double? _longitude;
  double? get longitude => _$this._longitude;
  set longitude(double? longitude) => _$this._longitude = longitude;

  DateTime? _takenAtFrom;
  DateTime? get takenAtFrom => _$this._takenAtFrom;
  set takenAtFrom(DateTime? takenAtFrom) => _$this._takenAtFrom = takenAtFrom;

  DateTime? _takenAtTo;
  DateTime? get takenAtTo => _$this._takenAtTo;
  set takenAtTo(DateTime? takenAtTo) => _$this._takenAtTo = takenAtTo;

  ListBuilder<String>? _representativeCoverAssetIds;
  ListBuilder<String> get representativeCoverAssetIds =>
      _$this._representativeCoverAssetIds ??= ListBuilder<String>();
  set representativeCoverAssetIds(
          ListBuilder<String>? representativeCoverAssetIds) =>
      _$this._representativeCoverAssetIds = representativeCoverAssetIds;

  PlaceSummaryBuilder() {
    PlaceSummary._defaults(this);
  }

  PlaceSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _placeId = $v.placeId;
      _name = $v.name;
      _country = $v.country;
      _assetCount = $v.assetCount;
      _latitude = $v.latitude;
      _longitude = $v.longitude;
      _takenAtFrom = $v.takenAtFrom;
      _takenAtTo = $v.takenAtTo;
      _representativeCoverAssetIds = $v.representativeCoverAssetIds.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlaceSummary other) {
    _$v = other as _$PlaceSummary;
  }

  @override
  void update(void Function(PlaceSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlaceSummary build() => _build();

  _$PlaceSummary _build() {
    _$PlaceSummary _$result;
    try {
      _$result = _$v ??
          _$PlaceSummary._(
            placeId: BuiltValueNullFieldError.checkNotNull(
                placeId, r'PlaceSummary', 'placeId'),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'PlaceSummary', 'name'),
            country: BuiltValueNullFieldError.checkNotNull(
                country, r'PlaceSummary', 'country'),
            assetCount: BuiltValueNullFieldError.checkNotNull(
                assetCount, r'PlaceSummary', 'assetCount'),
            latitude: BuiltValueNullFieldError.checkNotNull(
                latitude, r'PlaceSummary', 'latitude'),
            longitude: BuiltValueNullFieldError.checkNotNull(
                longitude, r'PlaceSummary', 'longitude'),
            takenAtFrom: BuiltValueNullFieldError.checkNotNull(
                takenAtFrom, r'PlaceSummary', 'takenAtFrom'),
            takenAtTo: BuiltValueNullFieldError.checkNotNull(
                takenAtTo, r'PlaceSummary', 'takenAtTo'),
            representativeCoverAssetIds: representativeCoverAssetIds.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'representativeCoverAssetIds';
        representativeCoverAssetIds.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PlaceSummary', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
