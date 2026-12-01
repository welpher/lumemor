// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot_state_response_source.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SlotStateResponseSourceKindEnum
    _$slotStateResponseSourceKindEnum_official =
    const SlotStateResponseSourceKindEnum._('official');
const SlotStateResponseSourceKindEnum _$slotStateResponseSourceKindEnum_custom =
    const SlotStateResponseSourceKindEnum._('custom');

SlotStateResponseSourceKindEnum _$slotStateResponseSourceKindEnumValueOf(
    String name) {
  switch (name) {
    case 'official':
      return _$slotStateResponseSourceKindEnum_official;
    case 'custom':
      return _$slotStateResponseSourceKindEnum_custom;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SlotStateResponseSourceKindEnum>
    _$slotStateResponseSourceKindEnumValues = BuiltSet<
        SlotStateResponseSourceKindEnum>(const <SlotStateResponseSourceKindEnum>[
  _$slotStateResponseSourceKindEnum_official,
  _$slotStateResponseSourceKindEnum_custom,
]);

Serializer<SlotStateResponseSourceKindEnum>
    _$slotStateResponseSourceKindEnumSerializer =
    _$SlotStateResponseSourceKindEnumSerializer();

class _$SlotStateResponseSourceKindEnumSerializer
    implements PrimitiveSerializer<SlotStateResponseSourceKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'official': 'official',
    'custom': 'custom',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'official': 'official',
    'custom': 'custom',
  };

  @override
  final Iterable<Type> types = const <Type>[SlotStateResponseSourceKindEnum];
  @override
  final String wireName = 'SlotStateResponseSourceKindEnum';

  @override
  Object serialize(
          Serializers serializers, SlotStateResponseSourceKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SlotStateResponseSourceKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SlotStateResponseSourceKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SlotStateResponseSource extends SlotStateResponseSource {
  @override
  final SlotStateResponseSourceKindEnum kind;
  @override
  final String? host;
  @override
  final String? sha256;
  @override
  final DateTime downloadedAt;

  factory _$SlotStateResponseSource(
          [void Function(SlotStateResponseSourceBuilder)? updates]) =>
      (SlotStateResponseSourceBuilder()..update(updates))._build();

  _$SlotStateResponseSource._(
      {required this.kind, this.host, this.sha256, required this.downloadedAt})
      : super._();
  @override
  SlotStateResponseSource rebuild(
          void Function(SlotStateResponseSourceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SlotStateResponseSourceBuilder toBuilder() =>
      SlotStateResponseSourceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SlotStateResponseSource &&
        kind == other.kind &&
        host == other.host &&
        sha256 == other.sha256 &&
        downloadedAt == other.downloadedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, host.hashCode);
    _$hash = $jc(_$hash, sha256.hashCode);
    _$hash = $jc(_$hash, downloadedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SlotStateResponseSource')
          ..add('kind', kind)
          ..add('host', host)
          ..add('sha256', sha256)
          ..add('downloadedAt', downloadedAt))
        .toString();
  }
}

class SlotStateResponseSourceBuilder
    implements
        Builder<SlotStateResponseSource, SlotStateResponseSourceBuilder> {
  _$SlotStateResponseSource? _$v;

  SlotStateResponseSourceKindEnum? _kind;
  SlotStateResponseSourceKindEnum? get kind => _$this._kind;
  set kind(SlotStateResponseSourceKindEnum? kind) => _$this._kind = kind;

  String? _host;
  String? get host => _$this._host;
  set host(String? host) => _$this._host = host;

  String? _sha256;
  String? get sha256 => _$this._sha256;
  set sha256(String? sha256) => _$this._sha256 = sha256;

  DateTime? _downloadedAt;
  DateTime? get downloadedAt => _$this._downloadedAt;
  set downloadedAt(DateTime? downloadedAt) =>
      _$this._downloadedAt = downloadedAt;

  SlotStateResponseSourceBuilder() {
    SlotStateResponseSource._defaults(this);
  }

  SlotStateResponseSourceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _kind = $v.kind;
      _host = $v.host;
      _sha256 = $v.sha256;
      _downloadedAt = $v.downloadedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SlotStateResponseSource other) {
    _$v = other as _$SlotStateResponseSource;
  }

  @override
  void update(void Function(SlotStateResponseSourceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SlotStateResponseSource build() => _build();

  _$SlotStateResponseSource _build() {
    final _$result = _$v ??
        _$SlotStateResponseSource._(
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'SlotStateResponseSource', 'kind'),
          host: host,
          sha256: sha256,
          downloadedAt: BuiltValueNullFieldError.checkNotNull(
              downloadedAt, r'SlotStateResponseSource', 'downloadedAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
