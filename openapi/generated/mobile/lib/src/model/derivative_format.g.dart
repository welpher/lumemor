// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'derivative_format.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const DerivativeFormat _$avif = const DerivativeFormat._('avif');
const DerivativeFormat _$webp = const DerivativeFormat._('webp');

DerivativeFormat _$valueOf(String name) {
  switch (name) {
    case 'avif':
      return _$avif;
    case 'webp':
      return _$webp;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<DerivativeFormat> _$values =
    BuiltSet<DerivativeFormat>(const <DerivativeFormat>[
  _$avif,
  _$webp,
]);

class _$DerivativeFormatMeta {
  const _$DerivativeFormatMeta();
  DerivativeFormat get avif => _$avif;
  DerivativeFormat get webp => _$webp;
  DerivativeFormat valueOf(String name) => _$valueOf(name);
  BuiltSet<DerivativeFormat> get values => _$values;
}

abstract class _$DerivativeFormatMixin {
  // ignore: non_constant_identifier_names
  _$DerivativeFormatMeta get DerivativeFormat => const _$DerivativeFormatMeta();
}

Serializer<DerivativeFormat> _$derivativeFormatSerializer =
    _$DerivativeFormatSerializer();

class _$DerivativeFormatSerializer
    implements PrimitiveSerializer<DerivativeFormat> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'avif': 'avif',
    'webp': 'webp',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'avif': 'avif',
    'webp': 'webp',
  };

  @override
  final Iterable<Type> types = const <Type>[DerivativeFormat];
  @override
  final String wireName = 'DerivativeFormat';

  @override
  Object serialize(Serializers serializers, DerivativeFormat object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  DerivativeFormat deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      DerivativeFormat.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
