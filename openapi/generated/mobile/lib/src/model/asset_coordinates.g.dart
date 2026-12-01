// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_coordinates.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssetCoordinates extends AssetCoordinates {
  @override
  final double lat;
  @override
  final double lon;

  factory _$AssetCoordinates(
          [void Function(AssetCoordinatesBuilder)? updates]) =>
      (AssetCoordinatesBuilder()..update(updates))._build();

  _$AssetCoordinates._({required this.lat, required this.lon}) : super._();
  @override
  AssetCoordinates rebuild(void Function(AssetCoordinatesBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetCoordinatesBuilder toBuilder() =>
      AssetCoordinatesBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetCoordinates && lat == other.lat && lon == other.lon;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, lat.hashCode);
    _$hash = $jc(_$hash, lon.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetCoordinates')
          ..add('lat', lat)
          ..add('lon', lon))
        .toString();
  }
}

class AssetCoordinatesBuilder
    implements Builder<AssetCoordinates, AssetCoordinatesBuilder> {
  _$AssetCoordinates? _$v;

  double? _lat;
  double? get lat => _$this._lat;
  set lat(double? lat) => _$this._lat = lat;

  double? _lon;
  double? get lon => _$this._lon;
  set lon(double? lon) => _$this._lon = lon;

  AssetCoordinatesBuilder() {
    AssetCoordinates._defaults(this);
  }

  AssetCoordinatesBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _lat = $v.lat;
      _lon = $v.lon;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetCoordinates other) {
    _$v = other as _$AssetCoordinates;
  }

  @override
  void update(void Function(AssetCoordinatesBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetCoordinates build() => _build();

  _$AssetCoordinates _build() {
    final _$result = _$v ??
        _$AssetCoordinates._(
          lat: BuiltValueNullFieldError.checkNotNull(
              lat, r'AssetCoordinates', 'lat'),
          lon: BuiltValueNullFieldError.checkNotNull(
              lon, r'AssetCoordinates', 'lon'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
