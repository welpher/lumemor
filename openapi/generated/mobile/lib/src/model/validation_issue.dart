//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'validation_issue.g.dart';

/// One machine-readable reason a `VALIDATION_FAILED` request was refused. `path` names the request field, `code` is the finite vocabulary the clients localize, and the optional bounds carry the rule's numbers. `message` is the English technical description kept for debugging only -- clients must not parse it. 
///
/// Properties:
/// * [path] - The offending field's JSON path from the request root (`[\"body\"]` for the request body itself). 
/// * [code] - The reason's stable code. The client localizes it as the `validation_<code>` i18n key, narrowed by `format` or `unit` where the code carries one. 
/// * [message] - English technical description for debugging.
/// * [format] - The expected shape of an `invalid_format` value.
/// * [unit] - The unit a length bound counts.
/// * [minimum] - The smallest allowed value (or length).
/// * [maximum] - The largest allowed value (or length).
/// * [inclusive] - Whether the `minimum` / `maximum` bound includes its endpoint.
/// * [exact] - The exact length the value must have.
@BuiltValue()
abstract class ValidationIssue implements Built<ValidationIssue, ValidationIssueBuilder> {
  /// The offending field's JSON path from the request root (`[\"body\"]` for the request body itself). 
  @BuiltValueField(wireName: r'path')
  BuiltList<String> get path;

  /// The reason's stable code. The client localizes it as the `validation_<code>` i18n key, narrowed by `format` or `unit` where the code carries one. 
  @BuiltValueField(wireName: r'code')
  ValidationIssueCodeEnum get code;
  // enum codeEnum {  required,  invalid_format,  too_short,  too_long,  too_few,  too_many,  too_small,  too_big,  invalid_choice,  invalid_value,  malformed_body,  body_too_large,  file_rejected,  };

  /// English technical description for debugging.
  @BuiltValueField(wireName: r'message')
  String get message;

  /// The expected shape of an `invalid_format` value.
  @BuiltValueField(wireName: r'format')
  ValidationIssueFormatEnum? get format;
  // enum formatEnum {  email,  url,  uuid,  date,  time,  hex,  path,  cursor,  };

  /// The unit a length bound counts.
  @BuiltValueField(wireName: r'unit')
  ValidationIssueUnitEnum? get unit;
  // enum unitEnum {  characters,  items,  bytes,  };

  /// The smallest allowed value (or length).
  @BuiltValueField(wireName: r'minimum')
  double? get minimum;

  /// The largest allowed value (or length).
  @BuiltValueField(wireName: r'maximum')
  double? get maximum;

  /// Whether the `minimum` / `maximum` bound includes its endpoint.
  @BuiltValueField(wireName: r'inclusive')
  bool? get inclusive;

  /// The exact length the value must have.
  @BuiltValueField(wireName: r'exact')
  int? get exact;

  ValidationIssue._();

  factory ValidationIssue([void updates(ValidationIssueBuilder b)]) = _$ValidationIssue;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ValidationIssueBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ValidationIssue> get serializer => _$ValidationIssueSerializer();
}

class _$ValidationIssueSerializer implements PrimitiveSerializer<ValidationIssue> {
  @override
  final Iterable<Type> types = const [ValidationIssue, _$ValidationIssue];

  @override
  final String wireName = r'ValidationIssue';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ValidationIssue object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'path';
    yield serializers.serialize(
      object.path,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(ValidationIssueCodeEnum),
    );
    yield r'message';
    yield serializers.serialize(
      object.message,
      specifiedType: const FullType(String),
    );
    if (object.format != null) {
      yield r'format';
      yield serializers.serialize(
        object.format,
        specifiedType: const FullType(ValidationIssueFormatEnum),
      );
    }
    if (object.unit != null) {
      yield r'unit';
      yield serializers.serialize(
        object.unit,
        specifiedType: const FullType(ValidationIssueUnitEnum),
      );
    }
    if (object.minimum != null) {
      yield r'minimum';
      yield serializers.serialize(
        object.minimum,
        specifiedType: const FullType(double),
      );
    }
    if (object.maximum != null) {
      yield r'maximum';
      yield serializers.serialize(
        object.maximum,
        specifiedType: const FullType(double),
      );
    }
    if (object.inclusive != null) {
      yield r'inclusive';
      yield serializers.serialize(
        object.inclusive,
        specifiedType: const FullType(bool),
      );
    }
    if (object.exact != null) {
      yield r'exact';
      yield serializers.serialize(
        object.exact,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ValidationIssue object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ValidationIssueBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'path':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.path.replace(valueDes);
          break;
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ValidationIssueCodeEnum),
          ) as ValidationIssueCodeEnum;
          result.code = valueDes;
          break;
        case r'message':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.message = valueDes;
          break;
        case r'format':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ValidationIssueFormatEnum),
          ) as ValidationIssueFormatEnum?;
          if (valueDes == null) continue;
          result.format = valueDes;
          break;
        case r'unit':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(ValidationIssueUnitEnum),
          ) as ValidationIssueUnitEnum?;
          if (valueDes == null) continue;
          result.unit = valueDes;
          break;
        case r'minimum':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(double),
          ) as double?;
          if (valueDes == null) continue;
          result.minimum = valueDes;
          break;
        case r'maximum':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(double),
          ) as double?;
          if (valueDes == null) continue;
          result.maximum = valueDes;
          break;
        case r'inclusive':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.inclusive = valueDes;
          break;
        case r'exact':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.exact = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ValidationIssue deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ValidationIssueBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


/// The reason's stable code. The client localizes it as the `validation_<code>` i18n key, narrowed by `format` or `unit` where the code carries one. 
class ValidationIssueCodeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'required')
  static const ValidationIssueCodeEnum required_ = _$validationIssueCodeEnum_required_;
  @BuiltValueEnumConst(wireName: r'invalid_format')
  static const ValidationIssueCodeEnum invalidFormat = _$validationIssueCodeEnum_invalidFormat;
  @BuiltValueEnumConst(wireName: r'too_short')
  static const ValidationIssueCodeEnum tooShort = _$validationIssueCodeEnum_tooShort;
  @BuiltValueEnumConst(wireName: r'too_long')
  static const ValidationIssueCodeEnum tooLong = _$validationIssueCodeEnum_tooLong;
  @BuiltValueEnumConst(wireName: r'too_few')
  static const ValidationIssueCodeEnum tooFew = _$validationIssueCodeEnum_tooFew;
  @BuiltValueEnumConst(wireName: r'too_many')
  static const ValidationIssueCodeEnum tooMany = _$validationIssueCodeEnum_tooMany;
  @BuiltValueEnumConst(wireName: r'too_small')
  static const ValidationIssueCodeEnum tooSmall = _$validationIssueCodeEnum_tooSmall;
  @BuiltValueEnumConst(wireName: r'too_big')
  static const ValidationIssueCodeEnum tooBig = _$validationIssueCodeEnum_tooBig;
  @BuiltValueEnumConst(wireName: r'invalid_choice')
  static const ValidationIssueCodeEnum invalidChoice = _$validationIssueCodeEnum_invalidChoice;
  @BuiltValueEnumConst(wireName: r'invalid_value')
  static const ValidationIssueCodeEnum invalidValue = _$validationIssueCodeEnum_invalidValue;
  @BuiltValueEnumConst(wireName: r'malformed_body')
  static const ValidationIssueCodeEnum malformedBody = _$validationIssueCodeEnum_malformedBody;
  @BuiltValueEnumConst(wireName: r'body_too_large')
  static const ValidationIssueCodeEnum bodyTooLarge = _$validationIssueCodeEnum_bodyTooLarge;
  @BuiltValueEnumConst(wireName: r'file_rejected')
  static const ValidationIssueCodeEnum fileRejected = _$validationIssueCodeEnum_fileRejected;

  static Serializer<ValidationIssueCodeEnum> get serializer => _$validationIssueCodeEnumSerializer;

  const ValidationIssueCodeEnum._(String name): super(name);

  static BuiltSet<ValidationIssueCodeEnum> get values => _$validationIssueCodeEnumValues;
  static ValidationIssueCodeEnum valueOf(String name) => _$validationIssueCodeEnumValueOf(name);
}

/// The expected shape of an `invalid_format` value.
class ValidationIssueFormatEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'email')
  static const ValidationIssueFormatEnum email = _$validationIssueFormatEnum_email;
  @BuiltValueEnumConst(wireName: r'url')
  static const ValidationIssueFormatEnum url = _$validationIssueFormatEnum_url;
  @BuiltValueEnumConst(wireName: r'uuid')
  static const ValidationIssueFormatEnum uuid = _$validationIssueFormatEnum_uuid;
  @BuiltValueEnumConst(wireName: r'date')
  static const ValidationIssueFormatEnum date = _$validationIssueFormatEnum_date;
  @BuiltValueEnumConst(wireName: r'time')
  static const ValidationIssueFormatEnum time = _$validationIssueFormatEnum_time;
  @BuiltValueEnumConst(wireName: r'hex')
  static const ValidationIssueFormatEnum hex = _$validationIssueFormatEnum_hex;
  @BuiltValueEnumConst(wireName: r'path')
  static const ValidationIssueFormatEnum path = _$validationIssueFormatEnum_path;
  @BuiltValueEnumConst(wireName: r'cursor')
  static const ValidationIssueFormatEnum cursor = _$validationIssueFormatEnum_cursor;

  static Serializer<ValidationIssueFormatEnum> get serializer => _$validationIssueFormatEnumSerializer;

  const ValidationIssueFormatEnum._(String name): super(name);

  static BuiltSet<ValidationIssueFormatEnum> get values => _$validationIssueFormatEnumValues;
  static ValidationIssueFormatEnum valueOf(String name) => _$validationIssueFormatEnumValueOf(name);
}

/// The unit a length bound counts.
class ValidationIssueUnitEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'characters')
  static const ValidationIssueUnitEnum characters = _$validationIssueUnitEnum_characters;
  @BuiltValueEnumConst(wireName: r'items')
  static const ValidationIssueUnitEnum items = _$validationIssueUnitEnum_items;
  @BuiltValueEnumConst(wireName: r'bytes')
  static const ValidationIssueUnitEnum bytes = _$validationIssueUnitEnum_bytes;

  static Serializer<ValidationIssueUnitEnum> get serializer => _$validationIssueUnitEnumSerializer;

  const ValidationIssueUnitEnum._(String name): super(name);

  static BuiltSet<ValidationIssueUnitEnum> get values => _$validationIssueUnitEnumValues;
  static ValidationIssueUnitEnum valueOf(String name) => _$validationIssueUnitEnumValueOf(name);
}

