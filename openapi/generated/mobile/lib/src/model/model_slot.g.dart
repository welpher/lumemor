// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_slot.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ModelSlot _$faceDetect = const ModelSlot._('faceDetect');
const ModelSlot _$faceRecognize = const ModelSlot._('faceRecognize');
const ModelSlot _$clipEmbed = const ModelSlot._('clipEmbed');
const ModelSlot _$clipText = const ModelSlot._('clipText');
const ModelSlot _$ocr = const ModelSlot._('ocr');

ModelSlot _$valueOf(String name) {
  switch (name) {
    case 'faceDetect':
      return _$faceDetect;
    case 'faceRecognize':
      return _$faceRecognize;
    case 'clipEmbed':
      return _$clipEmbed;
    case 'clipText':
      return _$clipText;
    case 'ocr':
      return _$ocr;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ModelSlot> _$values = BuiltSet<ModelSlot>(const <ModelSlot>[
  _$faceDetect,
  _$faceRecognize,
  _$clipEmbed,
  _$clipText,
  _$ocr,
]);

class _$ModelSlotMeta {
  const _$ModelSlotMeta();
  ModelSlot get faceDetect => _$faceDetect;
  ModelSlot get faceRecognize => _$faceRecognize;
  ModelSlot get clipEmbed => _$clipEmbed;
  ModelSlot get clipText => _$clipText;
  ModelSlot get ocr => _$ocr;
  ModelSlot valueOf(String name) => _$valueOf(name);
  BuiltSet<ModelSlot> get values => _$values;
}

abstract class _$ModelSlotMixin {
  // ignore: non_constant_identifier_names
  _$ModelSlotMeta get ModelSlot => const _$ModelSlotMeta();
}

Serializer<ModelSlot> _$modelSlotSerializer = _$ModelSlotSerializer();

class _$ModelSlotSerializer implements PrimitiveSerializer<ModelSlot> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'faceDetect': 'face_detect',
    'faceRecognize': 'face_recognize',
    'clipEmbed': 'clip_embed',
    'clipText': 'clip_text',
    'ocr': 'ocr',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'face_detect': 'faceDetect',
    'face_recognize': 'faceRecognize',
    'clip_embed': 'clipEmbed',
    'clip_text': 'clipText',
    'ocr': 'ocr',
  };

  @override
  final Iterable<Type> types = const <Type>[ModelSlot];
  @override
  final String wireName = 'ModelSlot';

  @override
  Object serialize(Serializers serializers, ModelSlot object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ModelSlot deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ModelSlot.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
