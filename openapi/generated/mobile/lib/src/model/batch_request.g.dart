// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'batch_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const BatchRequestActionEnum _$batchRequestActionEnum_favorite =
    const BatchRequestActionEnum._('favorite');
const BatchRequestActionEnum _$batchRequestActionEnum_unfavorite =
    const BatchRequestActionEnum._('unfavorite');
const BatchRequestActionEnum _$batchRequestActionEnum_hide_ =
    const BatchRequestActionEnum._('hide_');
const BatchRequestActionEnum _$batchRequestActionEnum_unhide =
    const BatchRequestActionEnum._('unhide');
const BatchRequestActionEnum _$batchRequestActionEnum_trash =
    const BatchRequestActionEnum._('trash');
const BatchRequestActionEnum _$batchRequestActionEnum_restore =
    const BatchRequestActionEnum._('restore');

BatchRequestActionEnum _$batchRequestActionEnumValueOf(String name) {
  switch (name) {
    case 'favorite':
      return _$batchRequestActionEnum_favorite;
    case 'unfavorite':
      return _$batchRequestActionEnum_unfavorite;
    case 'hide_':
      return _$batchRequestActionEnum_hide_;
    case 'unhide':
      return _$batchRequestActionEnum_unhide;
    case 'trash':
      return _$batchRequestActionEnum_trash;
    case 'restore':
      return _$batchRequestActionEnum_restore;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<BatchRequestActionEnum> _$batchRequestActionEnumValues =
    BuiltSet<BatchRequestActionEnum>(const <BatchRequestActionEnum>[
  _$batchRequestActionEnum_favorite,
  _$batchRequestActionEnum_unfavorite,
  _$batchRequestActionEnum_hide_,
  _$batchRequestActionEnum_unhide,
  _$batchRequestActionEnum_trash,
  _$batchRequestActionEnum_restore,
]);

Serializer<BatchRequestActionEnum> _$batchRequestActionEnumSerializer =
    _$BatchRequestActionEnumSerializer();

class _$BatchRequestActionEnumSerializer
    implements PrimitiveSerializer<BatchRequestActionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'favorite': 'favorite',
    'unfavorite': 'unfavorite',
    'hide_': 'hide',
    'unhide': 'unhide',
    'trash': 'trash',
    'restore': 'restore',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'favorite': 'favorite',
    'unfavorite': 'unfavorite',
    'hide': 'hide_',
    'unhide': 'unhide',
    'trash': 'trash',
    'restore': 'restore',
  };

  @override
  final Iterable<Type> types = const <Type>[BatchRequestActionEnum];
  @override
  final String wireName = 'BatchRequestActionEnum';

  @override
  Object serialize(Serializers serializers, BatchRequestActionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  BatchRequestActionEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      BatchRequestActionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$BatchRequest extends BatchRequest {
  @override
  final BatchRequestActionEnum action;
  @override
  final BuiltList<String> ids;

  factory _$BatchRequest([void Function(BatchRequestBuilder)? updates]) =>
      (BatchRequestBuilder()..update(updates))._build();

  _$BatchRequest._({required this.action, required this.ids}) : super._();
  @override
  BatchRequest rebuild(void Function(BatchRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BatchRequestBuilder toBuilder() => BatchRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BatchRequest && action == other.action && ids == other.ids;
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
    return (newBuiltValueToStringHelper(r'BatchRequest')
          ..add('action', action)
          ..add('ids', ids))
        .toString();
  }
}

class BatchRequestBuilder
    implements Builder<BatchRequest, BatchRequestBuilder> {
  _$BatchRequest? _$v;

  BatchRequestActionEnum? _action;
  BatchRequestActionEnum? get action => _$this._action;
  set action(BatchRequestActionEnum? action) => _$this._action = action;

  ListBuilder<String>? _ids;
  ListBuilder<String> get ids => _$this._ids ??= ListBuilder<String>();
  set ids(ListBuilder<String>? ids) => _$this._ids = ids;

  BatchRequestBuilder() {
    BatchRequest._defaults(this);
  }

  BatchRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _action = $v.action;
      _ids = $v.ids.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BatchRequest other) {
    _$v = other as _$BatchRequest;
  }

  @override
  void update(void Function(BatchRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BatchRequest build() => _build();

  _$BatchRequest _build() {
    _$BatchRequest _$result;
    try {
      _$result = _$v ??
          _$BatchRequest._(
            action: BuiltValueNullFieldError.checkNotNull(
                action, r'BatchRequest', 'action'),
            ids: ids.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'ids';
        ids.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'BatchRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
