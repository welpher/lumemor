// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_user_delete_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AdminUserDeleteRequestDisposeEnum
    _$adminUserDeleteRequestDisposeEnum_UserDisposeTrash =
    const AdminUserDeleteRequestDisposeEnum._('UserDisposeTrash');

AdminUserDeleteRequestDisposeEnum _$adminUserDeleteRequestDisposeEnumValueOf(
    String name) {
  switch (name) {
    case 'UserDisposeTrash':
      return _$adminUserDeleteRequestDisposeEnum_UserDisposeTrash;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AdminUserDeleteRequestDisposeEnum>
    _$adminUserDeleteRequestDisposeEnumValues = BuiltSet<
        AdminUserDeleteRequestDisposeEnum>(const <AdminUserDeleteRequestDisposeEnum>[
  _$adminUserDeleteRequestDisposeEnum_UserDisposeTrash,
]);

Serializer<AdminUserDeleteRequestDisposeEnum>
    _$adminUserDeleteRequestDisposeEnumSerializer =
    _$AdminUserDeleteRequestDisposeEnumSerializer();

class _$AdminUserDeleteRequestDisposeEnumSerializer
    implements PrimitiveSerializer<AdminUserDeleteRequestDisposeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'UserDisposeTrash': 'trash',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'trash': 'UserDisposeTrash',
  };

  @override
  final Iterable<Type> types = const <Type>[AdminUserDeleteRequestDisposeEnum];
  @override
  final String wireName = 'AdminUserDeleteRequestDisposeEnum';

  @override
  Object serialize(
          Serializers serializers, AdminUserDeleteRequestDisposeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AdminUserDeleteRequestDisposeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AdminUserDeleteRequestDisposeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AdminUserDeleteRequest extends AdminUserDeleteRequest {
  @override
  final String? transferTo;
  @override
  final AdminUserDeleteRequestDisposeEnum? dispose;

  factory _$AdminUserDeleteRequest(
          [void Function(AdminUserDeleteRequestBuilder)? updates]) =>
      (AdminUserDeleteRequestBuilder()..update(updates))._build();

  _$AdminUserDeleteRequest._({this.transferTo, this.dispose}) : super._();
  @override
  AdminUserDeleteRequest rebuild(
          void Function(AdminUserDeleteRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AdminUserDeleteRequestBuilder toBuilder() =>
      AdminUserDeleteRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AdminUserDeleteRequest &&
        transferTo == other.transferTo &&
        dispose == other.dispose;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, transferTo.hashCode);
    _$hash = $jc(_$hash, dispose.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AdminUserDeleteRequest')
          ..add('transferTo', transferTo)
          ..add('dispose', dispose))
        .toString();
  }
}

class AdminUserDeleteRequestBuilder
    implements Builder<AdminUserDeleteRequest, AdminUserDeleteRequestBuilder> {
  _$AdminUserDeleteRequest? _$v;

  String? _transferTo;
  String? get transferTo => _$this._transferTo;
  set transferTo(String? transferTo) => _$this._transferTo = transferTo;

  AdminUserDeleteRequestDisposeEnum? _dispose;
  AdminUserDeleteRequestDisposeEnum? get dispose => _$this._dispose;
  set dispose(AdminUserDeleteRequestDisposeEnum? dispose) =>
      _$this._dispose = dispose;

  AdminUserDeleteRequestBuilder() {
    AdminUserDeleteRequest._defaults(this);
  }

  AdminUserDeleteRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _transferTo = $v.transferTo;
      _dispose = $v.dispose;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AdminUserDeleteRequest other) {
    _$v = other as _$AdminUserDeleteRequest;
  }

  @override
  void update(void Function(AdminUserDeleteRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AdminUserDeleteRequest build() => _build();

  _$AdminUserDeleteRequest _build() {
    final _$result = _$v ??
        _$AdminUserDeleteRequest._(
          transferTo: transferTo,
          dispose: dispose,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
