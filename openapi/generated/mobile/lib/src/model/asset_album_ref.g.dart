// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_album_ref.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AssetAlbumRefTypeEnum _$assetAlbumRefTypeEnum_memory =
    const AssetAlbumRefTypeEnum._('memory');
const AssetAlbumRefTypeEnum _$assetAlbumRefTypeEnum_directory =
    const AssetAlbumRefTypeEnum._('directory');
const AssetAlbumRefTypeEnum _$assetAlbumRefTypeEnum_sync_ =
    const AssetAlbumRefTypeEnum._('sync_');

AssetAlbumRefTypeEnum _$assetAlbumRefTypeEnumValueOf(String name) {
  switch (name) {
    case 'memory':
      return _$assetAlbumRefTypeEnum_memory;
    case 'directory':
      return _$assetAlbumRefTypeEnum_directory;
    case 'sync_':
      return _$assetAlbumRefTypeEnum_sync_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AssetAlbumRefTypeEnum> _$assetAlbumRefTypeEnumValues =
    BuiltSet<AssetAlbumRefTypeEnum>(const <AssetAlbumRefTypeEnum>[
  _$assetAlbumRefTypeEnum_memory,
  _$assetAlbumRefTypeEnum_directory,
  _$assetAlbumRefTypeEnum_sync_,
]);

const AssetAlbumRefCallerRoleEnum _$assetAlbumRefCallerRoleEnum_owner =
    const AssetAlbumRefCallerRoleEnum._('owner');
const AssetAlbumRefCallerRoleEnum _$assetAlbumRefCallerRoleEnum_viewer =
    const AssetAlbumRefCallerRoleEnum._('viewer');

AssetAlbumRefCallerRoleEnum _$assetAlbumRefCallerRoleEnumValueOf(String name) {
  switch (name) {
    case 'owner':
      return _$assetAlbumRefCallerRoleEnum_owner;
    case 'viewer':
      return _$assetAlbumRefCallerRoleEnum_viewer;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AssetAlbumRefCallerRoleEnum>
    _$assetAlbumRefCallerRoleEnumValues =
    BuiltSet<AssetAlbumRefCallerRoleEnum>(const <AssetAlbumRefCallerRoleEnum>[
  _$assetAlbumRefCallerRoleEnum_owner,
  _$assetAlbumRefCallerRoleEnum_viewer,
]);

Serializer<AssetAlbumRefTypeEnum> _$assetAlbumRefTypeEnumSerializer =
    _$AssetAlbumRefTypeEnumSerializer();
Serializer<AssetAlbumRefCallerRoleEnum>
    _$assetAlbumRefCallerRoleEnumSerializer =
    _$AssetAlbumRefCallerRoleEnumSerializer();

class _$AssetAlbumRefTypeEnumSerializer
    implements PrimitiveSerializer<AssetAlbumRefTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'memory': 'memory',
    'directory': 'directory',
    'sync_': 'sync',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'memory': 'memory',
    'directory': 'directory',
    'sync': 'sync_',
  };

  @override
  final Iterable<Type> types = const <Type>[AssetAlbumRefTypeEnum];
  @override
  final String wireName = 'AssetAlbumRefTypeEnum';

  @override
  Object serialize(Serializers serializers, AssetAlbumRefTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AssetAlbumRefTypeEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AssetAlbumRefTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AssetAlbumRefCallerRoleEnumSerializer
    implements PrimitiveSerializer<AssetAlbumRefCallerRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'owner': 'owner',
    'viewer': 'viewer',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'owner': 'owner',
    'viewer': 'viewer',
  };

  @override
  final Iterable<Type> types = const <Type>[AssetAlbumRefCallerRoleEnum];
  @override
  final String wireName = 'AssetAlbumRefCallerRoleEnum';

  @override
  Object serialize(Serializers serializers, AssetAlbumRefCallerRoleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AssetAlbumRefCallerRoleEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AssetAlbumRefCallerRoleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AssetAlbumRef extends AssetAlbumRef {
  @override
  final String id;
  @override
  final bool? deletable;
  @override
  final bool allowAppWrites;
  @override
  final bool sourceWritable;
  @override
  final String title;
  @override
  final AssetAlbumRefTypeEnum type;
  @override
  final AssetAlbumRefCallerRoleEnum callerRole;

  factory _$AssetAlbumRef([void Function(AssetAlbumRefBuilder)? updates]) =>
      (AssetAlbumRefBuilder()..update(updates))._build();

  _$AssetAlbumRef._(
      {required this.id,
      this.deletable,
      required this.allowAppWrites,
      required this.sourceWritable,
      required this.title,
      required this.type,
      required this.callerRole})
      : super._();
  @override
  AssetAlbumRef rebuild(void Function(AssetAlbumRefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetAlbumRefBuilder toBuilder() => AssetAlbumRefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetAlbumRef &&
        id == other.id &&
        deletable == other.deletable &&
        allowAppWrites == other.allowAppWrites &&
        sourceWritable == other.sourceWritable &&
        title == other.title &&
        type == other.type &&
        callerRole == other.callerRole;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, deletable.hashCode);
    _$hash = $jc(_$hash, allowAppWrites.hashCode);
    _$hash = $jc(_$hash, sourceWritable.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, callerRole.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetAlbumRef')
          ..add('id', id)
          ..add('deletable', deletable)
          ..add('allowAppWrites', allowAppWrites)
          ..add('sourceWritable', sourceWritable)
          ..add('title', title)
          ..add('type', type)
          ..add('callerRole', callerRole))
        .toString();
  }
}

class AssetAlbumRefBuilder
    implements Builder<AssetAlbumRef, AssetAlbumRefBuilder> {
  _$AssetAlbumRef? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  bool? _deletable;
  bool? get deletable => _$this._deletable;
  set deletable(bool? deletable) => _$this._deletable = deletable;

  bool? _allowAppWrites;
  bool? get allowAppWrites => _$this._allowAppWrites;
  set allowAppWrites(bool? allowAppWrites) =>
      _$this._allowAppWrites = allowAppWrites;

  bool? _sourceWritable;
  bool? get sourceWritable => _$this._sourceWritable;
  set sourceWritable(bool? sourceWritable) =>
      _$this._sourceWritable = sourceWritable;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  AssetAlbumRefTypeEnum? _type;
  AssetAlbumRefTypeEnum? get type => _$this._type;
  set type(AssetAlbumRefTypeEnum? type) => _$this._type = type;

  AssetAlbumRefCallerRoleEnum? _callerRole;
  AssetAlbumRefCallerRoleEnum? get callerRole => _$this._callerRole;
  set callerRole(AssetAlbumRefCallerRoleEnum? callerRole) =>
      _$this._callerRole = callerRole;

  AssetAlbumRefBuilder() {
    AssetAlbumRef._defaults(this);
  }

  AssetAlbumRefBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _deletable = $v.deletable;
      _allowAppWrites = $v.allowAppWrites;
      _sourceWritable = $v.sourceWritable;
      _title = $v.title;
      _type = $v.type;
      _callerRole = $v.callerRole;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetAlbumRef other) {
    _$v = other as _$AssetAlbumRef;
  }

  @override
  void update(void Function(AssetAlbumRefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetAlbumRef build() => _build();

  _$AssetAlbumRef _build() {
    final _$result = _$v ??
        _$AssetAlbumRef._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'AssetAlbumRef', 'id'),
          deletable: deletable,
          allowAppWrites: BuiltValueNullFieldError.checkNotNull(
              allowAppWrites, r'AssetAlbumRef', 'allowAppWrites'),
          sourceWritable: BuiltValueNullFieldError.checkNotNull(
              sourceWritable, r'AssetAlbumRef', 'sourceWritable'),
          title: BuiltValueNullFieldError.checkNotNull(
              title, r'AssetAlbumRef', 'title'),
          type: BuiltValueNullFieldError.checkNotNull(
              type, r'AssetAlbumRef', 'type'),
          callerRole: BuiltValueNullFieldError.checkNotNull(
              callerRole, r'AssetAlbumRef', 'callerRole'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
