// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trash_batch_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TrashBatchRequestActionEnum _$trashBatchRequestActionEnum_restore =
    const TrashBatchRequestActionEnum._('restore');
const TrashBatchRequestActionEnum _$trashBatchRequestActionEnum_delete =
    const TrashBatchRequestActionEnum._('delete');

TrashBatchRequestActionEnum _$trashBatchRequestActionEnumValueOf(String name) {
  switch (name) {
    case 'restore':
      return _$trashBatchRequestActionEnum_restore;
    case 'delete':
      return _$trashBatchRequestActionEnum_delete;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TrashBatchRequestActionEnum>
    _$trashBatchRequestActionEnumValues =
    BuiltSet<TrashBatchRequestActionEnum>(const <TrashBatchRequestActionEnum>[
  _$trashBatchRequestActionEnum_restore,
  _$trashBatchRequestActionEnum_delete,
]);

Serializer<TrashBatchRequestActionEnum>
    _$trashBatchRequestActionEnumSerializer =
    _$TrashBatchRequestActionEnumSerializer();

class _$TrashBatchRequestActionEnumSerializer
    implements PrimitiveSerializer<TrashBatchRequestActionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'restore': 'restore',
    'delete': 'delete',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'restore': 'restore',
    'delete': 'delete',
  };

  @override
  final Iterable<Type> types = const <Type>[TrashBatchRequestActionEnum];
  @override
  final String wireName = 'TrashBatchRequestActionEnum';

  @override
  Object serialize(Serializers serializers, TrashBatchRequestActionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TrashBatchRequestActionEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TrashBatchRequestActionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$TrashBatchRequest extends TrashBatchRequest {
  @override
  final TrashBatchRequestActionEnum action;
  @override
  final BuiltList<String> ids;

  factory _$TrashBatchRequest(
          [void Function(TrashBatchRequestBuilder)? updates]) =>
      (TrashBatchRequestBuilder()..update(updates))._build();

  _$TrashBatchRequest._({required this.action, required this.ids}) : super._();
  @override
  TrashBatchRequest rebuild(void Function(TrashBatchRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TrashBatchRequestBuilder toBuilder() =>
      TrashBatchRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TrashBatchRequest &&
        action == other.action &&
        ids == other.ids;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, action.hashCode);
    _$hash = $jc(_$hash, ids.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TrashBatchRequest')
          ..add('action', action)
          ..add('ids', ids))
        .toString();
  }
}

class TrashBatchRequestBuilder
    implements Builder<TrashBatchRequest, TrashBatchRequestBuilder> {
  _$TrashBatchRequest? _$v;

  TrashBatchRequestActionEnum? _action;
  TrashBatchRequestActionEnum? get action => _$this._action;
  set action(TrashBatchRequestActionEnum? action) => _$this._action = action;

  ListBuilder<String>? _ids;
  ListBuilder<String> get ids => _$this._ids ??= ListBuilder<String>();
  set ids(ListBuilder<String>? ids) => _$this._ids = ids;

  TrashBatchRequestBuilder() {
    TrashBatchRequest._defaults(this);
  }

  TrashBatchRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _action = $v.action;
      _ids = $v.ids.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TrashBatchRequest other) {
    _$v = other as _$TrashBatchRequest;
  }

  @override
  void update(void Function(TrashBatchRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TrashBatchRequest build() => _build();

  _$TrashBatchRequest _build() {
    _$TrashBatchRequest _$result;
    try {
      _$result = _$v ??
          _$TrashBatchRequest._(
            action: BuiltValueNullFieldError.checkNotNull(
                action, r'TrashBatchRequest', 'action'),
            ids: ids.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'ids';
        ids.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TrashBatchRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
