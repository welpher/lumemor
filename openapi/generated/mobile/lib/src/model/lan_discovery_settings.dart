//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'lan_discovery_settings.g.dart';

/// The LAN discovery switch of `GET /admin/settings/lan-discovery` and the successful `PUT`. 
///
/// Properties:
/// * [enabled] - Whether the server announces itself on the local network over mDNS. `true` registers the `_lumemor._tcp` service and its TXT record (`version`, plus `scheme=https` on a TLS deployment); `false` withdraws it, immediately. The switch decides only whether the instance can be found -- the address, the QR code and already-paired devices are unaffected. 
@BuiltValue()
abstract class LanDiscoverySettings implements Built<LanDiscoverySettings, LanDiscoverySettingsBuilder> {
  /// Whether the server announces itself on the local network over mDNS. `true` registers the `_lumemor._tcp` service and its TXT record (`version`, plus `scheme=https` on a TLS deployment); `false` withdraws it, immediately. The switch decides only whether the instance can be found -- the address, the QR code and already-paired devices are unaffected. 
  @BuiltValueField(wireName: r'enabled')
  bool get enabled;

  LanDiscoverySettings._();

  factory LanDiscoverySettings([void updates(LanDiscoverySettingsBuilder b)]) = _$LanDiscoverySettings;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LanDiscoverySettingsBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LanDiscoverySettings> get serializer => _$LanDiscoverySettingsSerializer();
}

class _$LanDiscoverySettingsSerializer implements PrimitiveSerializer<LanDiscoverySettings> {
  @override
  final Iterable<Type> types = const [LanDiscoverySettings, _$LanDiscoverySettings];

  @override
  final String wireName = r'LanDiscoverySettings';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LanDiscoverySettings object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'enabled';
    yield serializers.serialize(
      object.enabled,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    LanDiscoverySettings object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LanDiscoverySettingsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'enabled':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.enabled = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  LanDiscoverySettings deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LanDiscoverySettingsBuilder();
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


