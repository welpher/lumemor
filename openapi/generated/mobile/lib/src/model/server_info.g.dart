// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'server_info.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ServerInfo extends ServerInfo {
  @override
  final String version;
  @override
  final bool initialized;
  @override
  final BuiltMap<String, bool> features;

  factory _$ServerInfo([void Function(ServerInfoBuilder)? updates]) =>
      (ServerInfoBuilder()..update(updates))._build();

  _$ServerInfo._(
      {required this.version,
      required this.initialized,
      required this.features})
      : super._();
  @override
  ServerInfo rebuild(void Function(ServerInfoBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ServerInfoBuilder toBuilder() => ServerInfoBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ServerInfo &&
        version == other.version &&
        initialized == other.initialized &&
        features == other.features;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, initialized.hashCode);
    _$hash = $jc(_$hash, features.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ServerInfo')
          ..add('version', version)
          ..add('initialized', initialized)
          ..add('features', features))
        .toString();
  }
}

class ServerInfoBuilder implements Builder<ServerInfo, ServerInfoBuilder> {
  _$ServerInfo? _$v;

  String? _version;
  String? get version => _$this._version;
  set version(String? version) => _$this._version = version;

  bool? _initialized;
  bool? get initialized => _$this._initialized;
  set initialized(bool? initialized) => _$this._initialized = initialized;

  MapBuilder<String, bool>? _features;
  MapBuilder<String, bool> get features =>
      _$this._features ??= MapBuilder<String, bool>();
  set features(MapBuilder<String, bool>? features) =>
      _$this._features = features;

  ServerInfoBuilder() {
    ServerInfo._defaults(this);
  }

  ServerInfoBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _version = $v.version;
      _initialized = $v.initialized;
      _features = $v.features.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ServerInfo other) {
    _$v = other as _$ServerInfo;
  }

  @override
  void update(void Function(ServerInfoBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ServerInfo build() => _build();

  _$ServerInfo _build() {
    _$ServerInfo _$result;
    try {
      _$result = _$v ??
          _$ServerInfo._(
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'ServerInfo', 'version'),
            initialized: BuiltValueNullFieldError.checkNotNull(
                initialized, r'ServerInfo', 'initialized'),
            features: features.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'features';
        features.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ServerInfo', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
