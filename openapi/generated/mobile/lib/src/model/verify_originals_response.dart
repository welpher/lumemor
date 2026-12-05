//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'verify_originals_response.g.dart';

/// The identifier of one originals verification run: the single `job_runs` row the walk drives and the `job.*` events announce. The run's `total` is the instance's live blob row count; `done` counts rows walked and `failed` the rows the pass could not resolve. 
///
/// Properties:
/// * [jobRunId] - UUIDv7 identifier of the run's `job_runs` row. `202` carries the freshly created run; `200` the in-flight one the request joined instead. 
@BuiltValue()
abstract class VerifyOriginalsResponse implements Built<VerifyOriginalsResponse, VerifyOriginalsResponseBuilder> {
  /// UUIDv7 identifier of the run's `job_runs` row. `202` carries the freshly created run; `200` the in-flight one the request joined instead. 
  @BuiltValueField(wireName: r'jobRunId')
  String get jobRunId;

  VerifyOriginalsResponse._();

  factory VerifyOriginalsResponse([void updates(VerifyOriginalsResponseBuilder b)]) = _$VerifyOriginalsResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(VerifyOriginalsResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<VerifyOriginalsResponse> get serializer => _$VerifyOriginalsResponseSerializer();
}

class _$VerifyOriginalsResponseSerializer implements PrimitiveSerializer<VerifyOriginalsResponse> {
  @override
  final Iterable<Type> types = const [VerifyOriginalsResponse, _$VerifyOriginalsResponse];

  @override
  final String wireName = r'VerifyOriginalsResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    VerifyOriginalsResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'jobRunId';
    yield serializers.serialize(
      object.jobRunId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    VerifyOriginalsResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required VerifyOriginalsResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'jobRunId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.jobRunId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  VerifyOriginalsResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = VerifyOriginalsResponseBuilder();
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


