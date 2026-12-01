// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tiles_settings_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TilesSettingsResponse extends TilesSettingsResponse {
  @override
  final String tilejsonUrl;
  @override
  final String darkTilejsonUrl;

  factory _$TilesSettingsResponse(
          [void Function(TilesSettingsResponseBuilder)? updates]) =>
      (TilesSettingsResponseBuilder()..update(updates))._build();

  _$TilesSettingsResponse._(
      {required this.tilejsonUrl, required this.darkTilejsonUrl})
      : super._();
  @override
  TilesSettingsResponse rebuild(
          void Function(TilesSettingsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TilesSettingsResponseBuilder toBuilder() =>
      TilesSettingsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TilesSettingsResponse &&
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
    return (newBuiltValueToStringHelper(r'TilesSettingsResponse')
          ..add('tilejsonUrl', tilejsonUrl)
          ..add('darkTilejsonUrl', darkTilejsonUrl))
        .toString();
  }
}

class TilesSettingsResponseBuilder
    implements Builder<TilesSettingsResponse, TilesSettingsResponseBuilder> {
  _$TilesSettingsResponse? _$v;

  String? _tilejsonUrl;
  String? get tilejsonUrl => _$this._tilejsonUrl;
  set tilejsonUrl(String? tilejsonUrl) => _$this._tilejsonUrl = tilejsonUrl;

  String? _darkTilejsonUrl;
  String? get darkTilejsonUrl => _$this._darkTilejsonUrl;
  set darkTilejsonUrl(String? darkTilejsonUrl) =>
      _$this._darkTilejsonUrl = darkTilejsonUrl;

  TilesSettingsResponseBuilder() {
    TilesSettingsResponse._defaults(this);
  }

  TilesSettingsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _tilejsonUrl = $v.tilejsonUrl;
      _darkTilejsonUrl = $v.darkTilejsonUrl;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TilesSettingsResponse other) {
    _$v = other as _$TilesSettingsResponse;
  }

  @override
  void update(void Function(TilesSettingsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TilesSettingsResponse build() => _build();

  _$TilesSettingsResponse _build() {
    final _$result = _$v ??
        _$TilesSettingsResponse._(
          tilejsonUrl: BuiltValueNullFieldError.checkNotNull(
              tilejsonUrl, r'TilesSettingsResponse', 'tilejsonUrl'),
          darkTilejsonUrl: BuiltValueNullFieldError.checkNotNull(
              darkTilejsonUrl, r'TilesSettingsResponse', 'darkTilejsonUrl'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
