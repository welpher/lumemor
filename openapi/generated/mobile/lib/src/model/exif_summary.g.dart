// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exif_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ExifSummary extends ExifSummary {
  @override
  final String? cameraMake;
  @override
  final String? cameraModel;
  @override
  final String? lens;
  @override
  final int? iso;
  @override
  final num? aperture;
  @override
  final String? shutter;
  @override
  final num? focal;
  @override
  final double? lat;
  @override
  final double? lon;
  @override
  final num? alt;
  @override
  final String? tzOffset;

  factory _$ExifSummary([void Function(ExifSummaryBuilder)? updates]) =>
      (ExifSummaryBuilder()..update(updates))._build();

  _$ExifSummary._(
      {this.cameraMake,
      this.cameraModel,
      this.lens,
      this.iso,
      this.aperture,
      this.shutter,
      this.focal,
      this.lat,
      this.lon,
      this.alt,
      this.tzOffset})
      : super._();
  @override
  ExifSummary rebuild(void Function(ExifSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ExifSummaryBuilder toBuilder() => ExifSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ExifSummary &&
        cameraMake == other.cameraMake &&
        cameraModel == other.cameraModel &&
        lens == other.lens &&
        iso == other.iso &&
        aperture == other.aperture &&
        shutter == other.shutter &&
        focal == other.focal &&
        lat == other.lat &&
        lon == other.lon &&
        alt == other.alt &&
        tzOffset == other.tzOffset;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, cameraMake.hashCode);
    _$hash = $jc(_$hash, cameraModel.hashCode);
    _$hash = $jc(_$hash, lens.hashCode);
    _$hash = $jc(_$hash, iso.hashCode);
    _$hash = $jc(_$hash, aperture.hashCode);
    _$hash = $jc(_$hash, shutter.hashCode);
    _$hash = $jc(_$hash, focal.hashCode);
    _$hash = $jc(_$hash, lat.hashCode);
    _$hash = $jc(_$hash, lon.hashCode);
    _$hash = $jc(_$hash, alt.hashCode);
    _$hash = $jc(_$hash, tzOffset.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ExifSummary')
          ..add('cameraMake', cameraMake)
          ..add('cameraModel', cameraModel)
          ..add('lens', lens)
          ..add('iso', iso)
          ..add('aperture', aperture)
          ..add('shutter', shutter)
          ..add('focal', focal)
          ..add('lat', lat)
          ..add('lon', lon)
          ..add('alt', alt)
          ..add('tzOffset', tzOffset))
        .toString();
  }
}

class ExifSummaryBuilder implements Builder<ExifSummary, ExifSummaryBuilder> {
  _$ExifSummary? _$v;

  String? _cameraMake;
  String? get cameraMake => _$this._cameraMake;
  set cameraMake(String? cameraMake) => _$this._cameraMake = cameraMake;

  String? _cameraModel;
  String? get cameraModel => _$this._cameraModel;
  set cameraModel(String? cameraModel) => _$this._cameraModel = cameraModel;

  String? _lens;
  String? get lens => _$this._lens;
  set lens(String? lens) => _$this._lens = lens;

  int? _iso;
  int? get iso => _$this._iso;
  set iso(int? iso) => _$this._iso = iso;

  num? _aperture;
  num? get aperture => _$this._aperture;
  set aperture(num? aperture) => _$this._aperture = aperture;

  String? _shutter;
  String? get shutter => _$this._shutter;
  set shutter(String? shutter) => _$this._shutter = shutter;

  num? _focal;
  num? get focal => _$this._focal;
  set focal(num? focal) => _$this._focal = focal;

  double? _lat;
  double? get lat => _$this._lat;
  set lat(double? lat) => _$this._lat = lat;

  double? _lon;
  double? get lon => _$this._lon;
  set lon(double? lon) => _$this._lon = lon;

  num? _alt;
  num? get alt => _$this._alt;
  set alt(num? alt) => _$this._alt = alt;

  String? _tzOffset;
  String? get tzOffset => _$this._tzOffset;
  set tzOffset(String? tzOffset) => _$this._tzOffset = tzOffset;

  ExifSummaryBuilder() {
    ExifSummary._defaults(this);
  }

  ExifSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _cameraMake = $v.cameraMake;
      _cameraModel = $v.cameraModel;
      _lens = $v.lens;
      _iso = $v.iso;
      _aperture = $v.aperture;
      _shutter = $v.shutter;
      _focal = $v.focal;
      _lat = $v.lat;
      _lon = $v.lon;
      _alt = $v.alt;
      _tzOffset = $v.tzOffset;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ExifSummary other) {
    _$v = other as _$ExifSummary;
  }

  @override
  void update(void Function(ExifSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ExifSummary build() => _build();

  _$ExifSummary _build() {
    final _$result = _$v ??
        _$ExifSummary._(
          cameraMake: cameraMake,
          cameraModel: cameraModel,
          lens: lens,
          iso: iso,
          aperture: aperture,
          shutter: shutter,
          focal: focal,
          lat: lat,
          lon: lon,
          alt: alt,
          tzOffset: tzOffset,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
