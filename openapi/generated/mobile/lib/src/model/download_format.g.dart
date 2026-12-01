// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'download_format.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const DownloadFormat _$zip = const DownloadFormat._('zip');
const DownloadFormat _$tar = const DownloadFormat._('tar');

DownloadFormat _$valueOf(String name) {
  switch (name) {
    case 'zip':
      return _$zip;
    case 'tar':
      return _$tar;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<DownloadFormat> _$values =
    BuiltSet<DownloadFormat>(const <DownloadFormat>[
  _$zip,
  _$tar,
]);

class _$DownloadFormatMeta {
  const _$DownloadFormatMeta();
  DownloadFormat get zip => _$zip;
  DownloadFormat get tar => _$tar;
  DownloadFormat valueOf(String name) => _$valueOf(name);
  BuiltSet<DownloadFormat> get values => _$values;
}

abstract class _$DownloadFormatMixin {
  // ignore: non_constant_identifier_names
  _$DownloadFormatMeta get DownloadFormat => const _$DownloadFormatMeta();
}

Serializer<DownloadFormat> _$downloadFormatSerializer =
    _$DownloadFormatSerializer();

class _$DownloadFormatSerializer
    implements PrimitiveSerializer<DownloadFormat> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'zip': 'zip',
    'tar': 'tar',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'zip': 'zip',
    'tar': 'tar',
  };

  @override
  final Iterable<Type> types = const <Type>[DownloadFormat];
  @override
  final String wireName = 'DownloadFormat';

  @override
  Object serialize(Serializers serializers, DownloadFormat object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  DownloadFormat deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      DownloadFormat.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
