// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lan_discovery_settings.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LanDiscoverySettings extends LanDiscoverySettings {
  @override
  final bool enabled;

  factory _$LanDiscoverySettings(
          [void Function(LanDiscoverySettingsBuilder)? updates]) =>
      (LanDiscoverySettingsBuilder()..update(updates))._build();

  _$LanDiscoverySettings._({required this.enabled}) : super._();
  @override
  LanDiscoverySettings rebuild(
          void Function(LanDiscoverySettingsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LanDiscoverySettingsBuilder toBuilder() =>
      LanDiscoverySettingsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LanDiscoverySettings && enabled == other.enabled;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, enabled.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LanDiscoverySettings')
          ..add('enabled', enabled))
        .toString();
  }
}

class LanDiscoverySettingsBuilder
    implements Builder<LanDiscoverySettings, LanDiscoverySettingsBuilder> {
  _$LanDiscoverySettings? _$v;

  bool? _enabled;
  bool? get enabled => _$this._enabled;
  set enabled(bool? enabled) => _$this._enabled = enabled;

  LanDiscoverySettingsBuilder() {
    LanDiscoverySettings._defaults(this);
  }

  LanDiscoverySettingsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _enabled = $v.enabled;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LanDiscoverySettings other) {
    _$v = other as _$LanDiscoverySettings;
  }

  @override
  void update(void Function(LanDiscoverySettingsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LanDiscoverySettings build() => _build();

  _$LanDiscoverySettings _build() {
    final _$result = _$v ??
        _$LanDiscoverySettings._(
          enabled: BuiltValueNullFieldError.checkNotNull(
              enabled, r'LanDiscoverySettings', 'enabled'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
