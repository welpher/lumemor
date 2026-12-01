// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tiles_settings_update_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TilesSettingsUpdateRequest extends TilesSettingsUpdateRequest {
  @override
  final String tilejsonUrl;
  @override
  final String? darkTilejsonUrl;

  factory _$TilesSettingsUpdateRequest(
          [void Function(TilesSettingsUpdateRequestBuilder)? updates]) =>
      (TilesSettingsUpdateRequestBuilder()..update(updates))._build();

  _$TilesSettingsUpdateRequest._(
      {required this.tilejsonUrl, this.darkTilejsonUrl})
      : super._();
  @override
  TilesSettingsUpdateRequest rebuild(
          void Function(TilesSettingsUpdateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TilesSettingsUpdateRequestBuilder toBuilder() =>
      TilesSettingsUpdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TilesSettingsUpdateRequest &&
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
    return (newBuiltValueToStringHelper(r'TilesSettingsUpdateRequest')
          ..add('tilejsonUrl', tilejsonUrl)
          ..add('darkTilejsonUrl', darkTilejsonUrl))
        .toString();
  }
}

class TilesSettingsUpdateRequestBuilder
    implements
        Builder<TilesSettingsUpdateRequest, TilesSettingsUpdateRequestBuilder> {
  _$TilesSettingsUpdateRequest? _$v;

  String? _tilejsonUrl;
  String? get tilejsonUrl => _$this._tilejsonUrl;
  set tilejsonUrl(String? tilejsonUrl) => _$this._tilejsonUrl = tilejsonUrl;

  String? _darkTilejsonUrl;
  String? get darkTilejsonUrl => _$this._darkTilejsonUrl;
  set darkTilejsonUrl(String? darkTilejsonUrl) =>
      _$this._darkTilejsonUrl = darkTilejsonUrl;

  TilesSettingsUpdateRequestBuilder() {
    TilesSettingsUpdateRequest._defaults(this);
  }

  TilesSettingsUpdateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _tilejsonUrl = $v.tilejsonUrl;
      _darkTilejsonUrl = $v.darkTilejsonUrl;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TilesSettingsUpdateRequest other) {
    _$v = other as _$TilesSettingsUpdateRequest;
  }

  @override
  void update(void Function(TilesSettingsUpdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TilesSettingsUpdateRequest build() => _build();

  _$TilesSettingsUpdateRequest _build() {
    final _$result = _$v ??
        _$TilesSettingsUpdateRequest._(
          tilejsonUrl: BuiltValueNullFieldError.checkNotNull(
              tilejsonUrl, r'TilesSettingsUpdateRequest', 'tilejsonUrl'),
          darkTilejsonUrl: darkTilejsonUrl,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
