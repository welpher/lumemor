// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rebuild_derivatives_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RebuildDerivativesRequestScopeEnum
    _$rebuildDerivativesRequestScopeEnum_missing =
    const RebuildDerivativesRequestScopeEnum._('missing');
const RebuildDerivativesRequestScopeEnum
    _$rebuildDerivativesRequestScopeEnum_all =
    const RebuildDerivativesRequestScopeEnum._('all');

RebuildDerivativesRequestScopeEnum _$rebuildDerivativesRequestScopeEnumValueOf(
    String name) {
  switch (name) {
    case 'missing':
      return _$rebuildDerivativesRequestScopeEnum_missing;
    case 'all':
      return _$rebuildDerivativesRequestScopeEnum_all;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RebuildDerivativesRequestScopeEnum>
    _$rebuildDerivativesRequestScopeEnumValues = BuiltSet<
        RebuildDerivativesRequestScopeEnum>(const <RebuildDerivativesRequestScopeEnum>[
  _$rebuildDerivativesRequestScopeEnum_missing,
  _$rebuildDerivativesRequestScopeEnum_all,
]);

Serializer<RebuildDerivativesRequestScopeEnum>
    _$rebuildDerivativesRequestScopeEnumSerializer =
    _$RebuildDerivativesRequestScopeEnumSerializer();

class _$RebuildDerivativesRequestScopeEnumSerializer
    implements PrimitiveSerializer<RebuildDerivativesRequestScopeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'missing': 'missing',
    'all': 'all',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'missing': 'missing',
    'all': 'all',
  };

  @override
  final Iterable<Type> types = const <Type>[RebuildDerivativesRequestScopeEnum];
  @override
  final String wireName = 'RebuildDerivativesRequestScopeEnum';

  @override
  Object serialize(
          Serializers serializers, RebuildDerivativesRequestScopeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RebuildDerivativesRequestScopeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RebuildDerivativesRequestScopeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$RebuildDerivativesRequest extends RebuildDerivativesRequest {
  @override
  final RebuildDerivativesRequestScopeEnum scope;

  factory _$RebuildDerivativesRequest(
          [void Function(RebuildDerivativesRequestBuilder)? updates]) =>
      (RebuildDerivativesRequestBuilder()..update(updates))._build();

  _$RebuildDerivativesRequest._({required this.scope}) : super._();
  @override
  RebuildDerivativesRequest rebuild(
          void Function(RebuildDerivativesRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RebuildDerivativesRequestBuilder toBuilder() =>
      RebuildDerivativesRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RebuildDerivativesRequest && scope == other.scope;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, scope.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RebuildDerivativesRequest')
          ..add('scope', scope))
        .toString();
  }
}

class RebuildDerivativesRequestBuilder
    implements
        Builder<RebuildDerivativesRequest, RebuildDerivativesRequestBuilder> {
  _$RebuildDerivativesRequest? _$v;

  RebuildDerivativesRequestScopeEnum? _scope;
  RebuildDerivativesRequestScopeEnum? get scope => _$this._scope;
  set scope(RebuildDerivativesRequestScopeEnum? scope) => _$this._scope = scope;

  RebuildDerivativesRequestBuilder() {
    RebuildDerivativesRequest._defaults(this);
  }

  RebuildDerivativesRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _scope = $v.scope;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RebuildDerivativesRequest other) {
    _$v = other as _$RebuildDerivativesRequest;
  }

  @override
  void update(void Function(RebuildDerivativesRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RebuildDerivativesRequest build() => _build();

  _$RebuildDerivativesRequest _build() {
    final _$result = _$v ??
        _$RebuildDerivativesRequest._(
          scope: BuiltValueNullFieldError.checkNotNull(
              scope, r'RebuildDerivativesRequest', 'scope'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
