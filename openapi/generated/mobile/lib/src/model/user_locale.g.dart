// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_locale.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const UserLocale _$en = const UserLocale._('en');
const UserLocale _$zhHans = const UserLocale._('zhHans');

UserLocale _$valueOf(String name) {
  switch (name) {
    case 'en':
      return _$en;
    case 'zhHans':
      return _$zhHans;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<UserLocale> _$values = BuiltSet<UserLocale>(const <UserLocale>[
  _$en,
  _$zhHans,
]);

class _$UserLocaleMeta {
  const _$UserLocaleMeta();
  UserLocale get en => _$en;
  UserLocale get zhHans => _$zhHans;
  UserLocale valueOf(String name) => _$valueOf(name);
  BuiltSet<UserLocale> get values => _$values;
}

abstract class _$UserLocaleMixin {
  // ignore: non_constant_identifier_names
  _$UserLocaleMeta get UserLocale => const _$UserLocaleMeta();
}

Serializer<UserLocale> _$userLocaleSerializer = _$UserLocaleSerializer();

class _$UserLocaleSerializer implements PrimitiveSerializer<UserLocale> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'en': 'en',
    'zhHans': 'zh-Hans',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'en': 'en',
    'zh-Hans': 'zhHans',
  };

  @override
  final Iterable<Type> types = const <Type>[UserLocale];
  @override
  final String wireName = 'UserLocale';

  @override
  Object serialize(Serializers serializers, UserLocale object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  UserLocale deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      UserLocale.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
