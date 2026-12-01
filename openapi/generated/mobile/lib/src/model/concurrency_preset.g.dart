// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'concurrency_preset.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ConcurrencyPreset _$light = const ConcurrencyPreset._('light');
const ConcurrencyPreset _$standard = const ConcurrencyPreset._('standard');
const ConcurrencyPreset _$full = const ConcurrencyPreset._('full');

ConcurrencyPreset _$valueOf(String name) {
  switch (name) {
    case 'light':
      return _$light;
    case 'standard':
      return _$standard;
    case 'full':
      return _$full;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ConcurrencyPreset> _$values =
    BuiltSet<ConcurrencyPreset>(const <ConcurrencyPreset>[
  _$light,
  _$standard,
  _$full,
]);

class _$ConcurrencyPresetMeta {
  const _$ConcurrencyPresetMeta();
  ConcurrencyPreset get light => _$light;
  ConcurrencyPreset get standard => _$standard;
  ConcurrencyPreset get full => _$full;
  ConcurrencyPreset valueOf(String name) => _$valueOf(name);
  BuiltSet<ConcurrencyPreset> get values => _$values;
}

abstract class _$ConcurrencyPresetMixin {
  // ignore: non_constant_identifier_names
  _$ConcurrencyPresetMeta get ConcurrencyPreset =>
      const _$ConcurrencyPresetMeta();
}

Serializer<ConcurrencyPreset> _$concurrencyPresetSerializer =
    _$ConcurrencyPresetSerializer();

class _$ConcurrencyPresetSerializer
    implements PrimitiveSerializer<ConcurrencyPreset> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'light': 'light',
    'standard': 'standard',
    'full': 'full',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'light': 'light',
    'standard': 'standard',
    'full': 'full',
  };

  @override
  final Iterable<Type> types = const <Type>[ConcurrencyPreset];
  @override
  final String wireName = 'ConcurrencyPreset';

  @override
  Object serialize(Serializers serializers, ConcurrencyPreset object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ConcurrencyPreset deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ConcurrencyPreset.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
