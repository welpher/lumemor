// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_check_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const UpdateCheckStatus _$disabled = const UpdateCheckStatus._('disabled');
const UpdateCheckStatus _$unknown = const UpdateCheckStatus._('unknown');
const UpdateCheckStatus _$upToDate = const UpdateCheckStatus._('upToDate');
const UpdateCheckStatus _$updateAvailable =
    const UpdateCheckStatus._('updateAvailable');

UpdateCheckStatus _$valueOf(String name) {
  switch (name) {
    case 'disabled':
      return _$disabled;
    case 'unknown':
      return _$unknown;
    case 'upToDate':
      return _$upToDate;
    case 'updateAvailable':
      return _$updateAvailable;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<UpdateCheckStatus> _$values =
    BuiltSet<UpdateCheckStatus>(const <UpdateCheckStatus>[
  _$disabled,
  _$unknown,
  _$upToDate,
  _$updateAvailable,
]);

class _$UpdateCheckStatusMeta {
  const _$UpdateCheckStatusMeta();
  UpdateCheckStatus get disabled => _$disabled;
  UpdateCheckStatus get unknown => _$unknown;
  UpdateCheckStatus get upToDate => _$upToDate;
  UpdateCheckStatus get updateAvailable => _$updateAvailable;
  UpdateCheckStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<UpdateCheckStatus> get values => _$values;
}

abstract class _$UpdateCheckStatusMixin {
  // ignore: non_constant_identifier_names
  _$UpdateCheckStatusMeta get UpdateCheckStatus =>
      const _$UpdateCheckStatusMeta();
}

Serializer<UpdateCheckStatus> _$updateCheckStatusSerializer =
    _$UpdateCheckStatusSerializer();

class _$UpdateCheckStatusSerializer
    implements PrimitiveSerializer<UpdateCheckStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'disabled': 'disabled',
    'unknown': 'unknown',
    'upToDate': 'up_to_date',
    'updateAvailable': 'update_available',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'disabled': 'disabled',
    'unknown': 'unknown',
    'up_to_date': 'upToDate',
    'update_available': 'updateAvailable',
  };

  @override
  final Iterable<Type> types = const <Type>[UpdateCheckStatus];
  @override
  final String wireName = 'UpdateCheckStatus';

  @override
  Object serialize(Serializers serializers, UpdateCheckStatus object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  UpdateCheckStatus deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      UpdateCheckStatus.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
