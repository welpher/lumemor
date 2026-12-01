// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'places_rerun_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PlacesRerunRequestModeEnum _$placesRerunRequestModeEnum_missing =
    const PlacesRerunRequestModeEnum._('missing');
const PlacesRerunRequestModeEnum _$placesRerunRequestModeEnum_all =
    const PlacesRerunRequestModeEnum._('all');

PlacesRerunRequestModeEnum _$placesRerunRequestModeEnumValueOf(String name) {
  switch (name) {
    case 'missing':
      return _$placesRerunRequestModeEnum_missing;
    case 'all':
      return _$placesRerunRequestModeEnum_all;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PlacesRerunRequestModeEnum> _$placesRerunRequestModeEnumValues =
    BuiltSet<PlacesRerunRequestModeEnum>(const <PlacesRerunRequestModeEnum>[
  _$placesRerunRequestModeEnum_missing,
  _$placesRerunRequestModeEnum_all,
]);

Serializer<PlacesRerunRequestModeEnum> _$placesRerunRequestModeEnumSerializer =
    _$PlacesRerunRequestModeEnumSerializer();

class _$PlacesRerunRequestModeEnumSerializer
    implements PrimitiveSerializer<PlacesRerunRequestModeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'missing': 'missing',
    'all': 'all',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'missing': 'missing',
    'all': 'all',
  };

  @override
  final Iterable<Type> types = const <Type>[PlacesRerunRequestModeEnum];
  @override
  final String wireName = 'PlacesRerunRequestModeEnum';

  @override
  Object serialize(Serializers serializers, PlacesRerunRequestModeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PlacesRerunRequestModeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PlacesRerunRequestModeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PlacesRerunRequest extends PlacesRerunRequest {
  @override
  final PlacesRerunRequestModeEnum? mode;

  factory _$PlacesRerunRequest(
          [void Function(PlacesRerunRequestBuilder)? updates]) =>
      (PlacesRerunRequestBuilder()..update(updates))._build();

  _$PlacesRerunRequest._({this.mode}) : super._();
  @override
  PlacesRerunRequest rebuild(
          void Function(PlacesRerunRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlacesRerunRequestBuilder toBuilder() =>
      PlacesRerunRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlacesRerunRequest && mode == other.mode;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, mode.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PlacesRerunRequest')
          ..add('mode', mode))
        .toString();
  }
}

class PlacesRerunRequestBuilder
    implements Builder<PlacesRerunRequest, PlacesRerunRequestBuilder> {
  _$PlacesRerunRequest? _$v;

  PlacesRerunRequestModeEnum? _mode;
  PlacesRerunRequestModeEnum? get mode => _$this._mode;
  set mode(PlacesRerunRequestModeEnum? mode) => _$this._mode = mode;

  PlacesRerunRequestBuilder() {
    PlacesRerunRequest._defaults(this);
  }

  PlacesRerunRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _mode = $v.mode;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlacesRerunRequest other) {
    _$v = other as _$PlacesRerunRequest;
  }

  @override
  void update(void Function(PlacesRerunRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlacesRerunRequest build() => _build();

  _$PlacesRerunRequest _build() {
    final _$result = _$v ??
        _$PlacesRerunRequest._(
          mode: mode,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
