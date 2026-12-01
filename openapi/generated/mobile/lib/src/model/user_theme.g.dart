// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_theme.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const UserTheme _$auto = const UserTheme._('auto');
const UserTheme _$light = const UserTheme._('light');
const UserTheme _$dark = const UserTheme._('dark');

UserTheme _$valueOf(String name) {
  switch (name) {
    case 'auto':
      return _$auto;
    case 'light':
      return _$light;
    case 'dark':
      return _$dark;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<UserTheme> _$values = BuiltSet<UserTheme>(const <UserTheme>[
  _$auto,
  _$light,
  _$dark,
]);

class _$UserThemeMeta {
  const _$UserThemeMeta();
  UserTheme get auto => _$auto;
  UserTheme get light => _$light;
  UserTheme get dark => _$dark;
  UserTheme valueOf(String name) => _$valueOf(name);
  BuiltSet<UserTheme> get values => _$values;
}

abstract class _$UserThemeMixin {
  // ignore: non_constant_identifier_names
  _$UserThemeMeta get UserTheme => const _$UserThemeMeta();
}

Serializer<UserTheme> _$userThemeSerializer = _$UserThemeSerializer();

class _$UserThemeSerializer implements PrimitiveSerializer<UserTheme> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'auto': 'auto',
    'light': 'light',
    'dark': 'dark',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'auto': 'auto',
    'light': 'light',
    'dark': 'dark',
  };

  @override
  final Iterable<Type> types = const <Type>[UserTheme];
  @override
  final String wireName = 'UserTheme';

  @override
  Object serialize(Serializers serializers, UserTheme object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  UserTheme deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      UserTheme.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
