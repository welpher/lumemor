// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transcode_preset.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TranscodePreset _$auto = const TranscodePreset._('auto');
const TranscodePreset _$n1080p = const TranscodePreset._('n1080p');
const TranscodePreset _$n720p = const TranscodePreset._('n720p');
const TranscodePreset _$n480p = const TranscodePreset._('n480p');
const TranscodePreset _$off = const TranscodePreset._('off');

TranscodePreset _$valueOf(String name) {
  switch (name) {
    case 'auto':
      return _$auto;
    case 'n1080p':
      return _$n1080p;
    case 'n720p':
      return _$n720p;
    case 'n480p':
      return _$n480p;
    case 'off':
      return _$off;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TranscodePreset> _$values =
    BuiltSet<TranscodePreset>(const <TranscodePreset>[
  _$auto,
  _$n1080p,
  _$n720p,
  _$n480p,
  _$off,
]);

class _$TranscodePresetMeta {
  const _$TranscodePresetMeta();
  TranscodePreset get auto => _$auto;
  TranscodePreset get n1080p => _$n1080p;
  TranscodePreset get n720p => _$n720p;
  TranscodePreset get n480p => _$n480p;
  TranscodePreset get off => _$off;
  TranscodePreset valueOf(String name) => _$valueOf(name);
  BuiltSet<TranscodePreset> get values => _$values;
}

abstract class _$TranscodePresetMixin {
  // ignore: non_constant_identifier_names
  _$TranscodePresetMeta get TranscodePreset => const _$TranscodePresetMeta();
}

Serializer<TranscodePreset> _$transcodePresetSerializer =
    _$TranscodePresetSerializer();

class _$TranscodePresetSerializer
    implements PrimitiveSerializer<TranscodePreset> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'auto': 'auto',
    'n1080p': '1080p',
    'n720p': '720p',
    'n480p': '480p',
    'off': 'off',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'auto': 'auto',
    '1080p': 'n1080p',
    '720p': 'n720p',
    '480p': 'n480p',
    'off': 'off',
  };

  @override
  final Iterable<Type> types = const <Type>[TranscodePreset];
  @override
  final String wireName = 'TranscodePreset';

  @override
  Object serialize(Serializers serializers, TranscodePreset object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TranscodePreset deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TranscodePreset.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
