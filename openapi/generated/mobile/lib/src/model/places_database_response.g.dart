// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'places_database_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PlacesDatabaseResponse extends PlacesDatabaseResponse {
  @override
  final String version;
  @override
  final BuiltList<String> languages;
  @override
  final int gpsAssets;
  @override
  final int missingPlaces;

  factory _$PlacesDatabaseResponse(
          [void Function(PlacesDatabaseResponseBuilder)? updates]) =>
      (PlacesDatabaseResponseBuilder()..update(updates))._build();

  _$PlacesDatabaseResponse._(
      {required this.version,
      required this.languages,
      required this.gpsAssets,
      required this.missingPlaces})
      : super._();
  @override
  PlacesDatabaseResponse rebuild(
          void Function(PlacesDatabaseResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlacesDatabaseResponseBuilder toBuilder() =>
      PlacesDatabaseResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlacesDatabaseResponse &&
        version == other.version &&
        languages == other.languages &&
        gpsAssets == other.gpsAssets &&
        missingPlaces == other.missingPlaces;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, languages.hashCode);
    _$hash = $jc(_$hash, gpsAssets.hashCode);
    _$hash = $jc(_$hash, missingPlaces.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PlacesDatabaseResponse')
          ..add('version', version)
          ..add('languages', languages)
          ..add('gpsAssets', gpsAssets)
          ..add('missingPlaces', missingPlaces))
        .toString();
  }
}

class PlacesDatabaseResponseBuilder
    implements Builder<PlacesDatabaseResponse, PlacesDatabaseResponseBuilder> {
  _$PlacesDatabaseResponse? _$v;

  String? _version;
  String? get version => _$this._version;
  set version(String? version) => _$this._version = version;

  ListBuilder<String>? _languages;
  ListBuilder<String> get languages =>
      _$this._languages ??= ListBuilder<String>();
  set languages(ListBuilder<String>? languages) =>
      _$this._languages = languages;

  int? _gpsAssets;
  int? get gpsAssets => _$this._gpsAssets;
  set gpsAssets(int? gpsAssets) => _$this._gpsAssets = gpsAssets;

  int? _missingPlaces;
  int? get missingPlaces => _$this._missingPlaces;
  set missingPlaces(int? missingPlaces) =>
      _$this._missingPlaces = missingPlaces;

  PlacesDatabaseResponseBuilder() {
    PlacesDatabaseResponse._defaults(this);
  }

  PlacesDatabaseResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _version = $v.version;
      _languages = $v.languages.toBuilder();
      _gpsAssets = $v.gpsAssets;
      _missingPlaces = $v.missingPlaces;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlacesDatabaseResponse other) {
    _$v = other as _$PlacesDatabaseResponse;
  }

  @override
  void update(void Function(PlacesDatabaseResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlacesDatabaseResponse build() => _build();

  _$PlacesDatabaseResponse _build() {
    _$PlacesDatabaseResponse _$result;
    try {
      _$result = _$v ??
          _$PlacesDatabaseResponse._(
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'PlacesDatabaseResponse', 'version'),
            languages: languages.build(),
            gpsAssets: BuiltValueNullFieldError.checkNotNull(
                gpsAssets, r'PlacesDatabaseResponse', 'gpsAssets'),
            missingPlaces: BuiltValueNullFieldError.checkNotNull(
                missingPlaces, r'PlacesDatabaseResponse', 'missingPlaces'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'languages';
        languages.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PlacesDatabaseResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
