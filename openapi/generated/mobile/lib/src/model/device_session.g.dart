// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_session.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const DeviceSessionKindEnum _$deviceSessionKindEnum_web =
    const DeviceSessionKindEnum._('web');
const DeviceSessionKindEnum _$deviceSessionKindEnum_mobile =
    const DeviceSessionKindEnum._('mobile');

DeviceSessionKindEnum _$deviceSessionKindEnumValueOf(String name) {
  switch (name) {
    case 'web':
      return _$deviceSessionKindEnum_web;
    case 'mobile':
      return _$deviceSessionKindEnum_mobile;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<DeviceSessionKindEnum> _$deviceSessionKindEnumValues =
    BuiltSet<DeviceSessionKindEnum>(const <DeviceSessionKindEnum>[
  _$deviceSessionKindEnum_web,
  _$deviceSessionKindEnum_mobile,
]);

Serializer<DeviceSessionKindEnum> _$deviceSessionKindEnumSerializer =
    _$DeviceSessionKindEnumSerializer();

class _$DeviceSessionKindEnumSerializer
    implements PrimitiveSerializer<DeviceSessionKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'web': 'web',
    'mobile': 'mobile',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'web': 'web',
    'mobile': 'mobile',
  };

  @override
  final Iterable<Type> types = const <Type>[DeviceSessionKindEnum];
  @override
  final String wireName = 'DeviceSessionKindEnum';

  @override
  Object serialize(Serializers serializers, DeviceSessionKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  DeviceSessionKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      DeviceSessionKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$DeviceSession extends DeviceSession {
  @override
  final String id;
  @override
  final DeviceSessionKindEnum kind;
  @override
  final String? deviceName;
  @override
  final DateTime lastSeenAt;
  @override
  final String? ipAddress;
  @override
  final bool isCurrent;

  factory _$DeviceSession([void Function(DeviceSessionBuilder)? updates]) =>
      (DeviceSessionBuilder()..update(updates))._build();

  _$DeviceSession._(
      {required this.id,
      required this.kind,
      this.deviceName,
      required this.lastSeenAt,
      this.ipAddress,
      required this.isCurrent})
      : super._();
  @override
  DeviceSession rebuild(void Function(DeviceSessionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DeviceSessionBuilder toBuilder() => DeviceSessionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DeviceSession &&
        id == other.id &&
        kind == other.kind &&
        deviceName == other.deviceName &&
        lastSeenAt == other.lastSeenAt &&
        ipAddress == other.ipAddress &&
        isCurrent == other.isCurrent;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, deviceName.hashCode);
    _$hash = $jc(_$hash, lastSeenAt.hashCode);
    _$hash = $jc(_$hash, ipAddress.hashCode);
    _$hash = $jc(_$hash, isCurrent.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DeviceSession')
          ..add('id', id)
          ..add('kind', kind)
          ..add('deviceName', deviceName)
          ..add('lastSeenAt', lastSeenAt)
          ..add('ipAddress', ipAddress)
          ..add('isCurrent', isCurrent))
        .toString();
  }
}

class DeviceSessionBuilder
    implements Builder<DeviceSession, DeviceSessionBuilder> {
  _$DeviceSession? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  DeviceSessionKindEnum? _kind;
  DeviceSessionKindEnum? get kind => _$this._kind;
  set kind(DeviceSessionKindEnum? kind) => _$this._kind = kind;

  String? _deviceName;
  String? get deviceName => _$this._deviceName;
  set deviceName(String? deviceName) => _$this._deviceName = deviceName;

  DateTime? _lastSeenAt;
  DateTime? get lastSeenAt => _$this._lastSeenAt;
  set lastSeenAt(DateTime? lastSeenAt) => _$this._lastSeenAt = lastSeenAt;

  String? _ipAddress;
  String? get ipAddress => _$this._ipAddress;
  set ipAddress(String? ipAddress) => _$this._ipAddress = ipAddress;

  bool? _isCurrent;
  bool? get isCurrent => _$this._isCurrent;
  set isCurrent(bool? isCurrent) => _$this._isCurrent = isCurrent;

  DeviceSessionBuilder() {
    DeviceSession._defaults(this);
  }

  DeviceSessionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _kind = $v.kind;
      _deviceName = $v.deviceName;
      _lastSeenAt = $v.lastSeenAt;
      _ipAddress = $v.ipAddress;
      _isCurrent = $v.isCurrent;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DeviceSession other) {
    _$v = other as _$DeviceSession;
  }

  @override
  void update(void Function(DeviceSessionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DeviceSession build() => _build();

  _$DeviceSession _build() {
    final _$result = _$v ??
        _$DeviceSession._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'DeviceSession', 'id'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'DeviceSession', 'kind'),
          deviceName: deviceName,
          lastSeenAt: BuiltValueNullFieldError.checkNotNull(
              lastSeenAt, r'DeviceSession', 'lastSeenAt'),
          ipAddress: ipAddress,
          isCurrent: BuiltValueNullFieldError.checkNotNull(
              isCurrent, r'DeviceSession', 'isCurrent'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
