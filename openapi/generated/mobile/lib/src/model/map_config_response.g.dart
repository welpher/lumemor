// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'map_config_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MapConfigResponse extends MapConfigResponse {
  @override
  final String? tilejsonUrl;
  @override
  final String? darkTilejsonUrl;

  factory _$MapConfigResponse(
          [void Function(MapConfigResponseBuilder)? updates]) =>
      (MapConfigResponseBuilder()..update(updates))._build();

  _$MapConfigResponse._({this.tilejsonUrl, this.darkTilejsonUrl}) : super._();
  @override
  MapConfigResponse rebuild(void Function(MapConfigResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MapConfigResponseBuilder toBuilder() =>
      MapConfigResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MapConfigResponse &&
        tilejsonUrl == other.tilejsonUrl &&
        darkTilejsonUrl == other.darkTilejsonUrl;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, tilejsonUrl.hashCode);
    _$hash = $jc(_$hash, darkTilejsonUrl.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MapConfigResponse')
          ..add('tilejsonUrl', tilejsonUrl)
          ..add('darkTilejsonUrl', darkTilejsonUrl))
        .toString();
  }
}

class MapConfigResponseBuilder
    implements Builder<MapConfigResponse, MapConfigResponseBuilder> {
  _$MapConfigResponse? _$v;

  String? _tilejsonUrl;
  String? get tilejsonUrl => _$this._tilejsonUrl;
  set tilejsonUrl(String? tilejsonUrl) => _$this._tilejsonUrl = tilejsonUrl;

  String? _darkTilejsonUrl;
  String? get darkTilejsonUrl => _$this._darkTilejsonUrl;
  set darkTilejsonUrl(String? darkTilejsonUrl) =>
      _$this._darkTilejsonUrl = darkTilejsonUrl;

  MapConfigResponseBuilder() {
    MapConfigResponse._defaults(this);
  }

  MapConfigResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _tilejsonUrl = $v.tilejsonUrl;
      _darkTilejsonUrl = $v.darkTilejsonUrl;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MapConfigResponse other) {
    _$v = other as _$MapConfigResponse;
  }

  @override
  void update(void Function(MapConfigResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MapConfigResponse build() => _build();

  _$MapConfigResponse _build() {
    final _$result = _$v ??
        _$MapConfigResponse._(
          tilejsonUrl: tilejsonUrl,
          darkTilejsonUrl: darkTilejsonUrl,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
