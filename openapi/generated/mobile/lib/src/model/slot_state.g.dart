// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot_state.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SlotState _$active = const SlotState._('active');
const SlotState _$downloading = const SlotState._('downloading');
const SlotState _$notDownloaded = const SlotState._('notDownloaded');
const SlotState _$failed = const SlotState._('failed');

SlotState _$valueOf(String name) {
  switch (name) {
    case 'active':
      return _$active;
    case 'downloading':
      return _$downloading;
    case 'notDownloaded':
      return _$notDownloaded;
    case 'failed':
      return _$failed;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SlotState> _$values = BuiltSet<SlotState>(const <SlotState>[
  _$active,
  _$downloading,
  _$notDownloaded,
  _$failed,
]);

class _$SlotStateMeta {
  const _$SlotStateMeta();
  SlotState get active => _$active;
  SlotState get downloading => _$downloading;
  SlotState get notDownloaded => _$notDownloaded;
  SlotState get failed => _$failed;
  SlotState valueOf(String name) => _$valueOf(name);
  BuiltSet<SlotState> get values => _$values;
}

abstract class _$SlotStateMixin {
  // ignore: non_constant_identifier_names
  _$SlotStateMeta get SlotState => const _$SlotStateMeta();
}

Serializer<SlotState> _$slotStateSerializer = _$SlotStateSerializer();

class _$SlotStateSerializer implements PrimitiveSerializer<SlotState> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'active': 'active',
    'downloading': 'downloading',
    'notDownloaded': 'not_downloaded',
    'failed': 'failed',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'active': 'active',
    'downloading': 'downloading',
    'not_downloaded': 'notDownloaded',
    'failed': 'failed',
  };

  @override
  final Iterable<Type> types = const <Type>[SlotState];
  @override
  final String wireName = 'SlotState';

  @override
  Object serialize(Serializers serializers, SlotState object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SlotState deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SlotState.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
