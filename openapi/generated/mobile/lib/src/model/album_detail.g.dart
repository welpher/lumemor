// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_detail.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AlbumDetailTypeEnum _$albumDetailTypeEnum_memory =
    const AlbumDetailTypeEnum._('memory');
const AlbumDetailTypeEnum _$albumDetailTypeEnum_directory =
    const AlbumDetailTypeEnum._('directory');
const AlbumDetailTypeEnum _$albumDetailTypeEnum_sync_ =
    const AlbumDetailTypeEnum._('sync_');

AlbumDetailTypeEnum _$albumDetailTypeEnumValueOf(String name) {
  switch (name) {
    case 'memory':
      return _$albumDetailTypeEnum_memory;
    case 'directory':
      return _$albumDetailTypeEnum_directory;
    case 'sync_':
      return _$albumDetailTypeEnum_sync_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AlbumDetailTypeEnum> _$albumDetailTypeEnumValues =
    BuiltSet<AlbumDetailTypeEnum>(const <AlbumDetailTypeEnum>[
  _$albumDetailTypeEnum_memory,
  _$albumDetailTypeEnum_directory,
  _$albumDetailTypeEnum_sync_,
]);

const AlbumDetailCallerRoleEnum _$albumDetailCallerRoleEnum_owner =
    const AlbumDetailCallerRoleEnum._('owner');
const AlbumDetailCallerRoleEnum _$albumDetailCallerRoleEnum_viewer =
    const AlbumDetailCallerRoleEnum._('viewer');

AlbumDetailCallerRoleEnum _$albumDetailCallerRoleEnumValueOf(String name) {
  switch (name) {
    case 'owner':
      return _$albumDetailCallerRoleEnum_owner;
    case 'viewer':
      return _$albumDetailCallerRoleEnum_viewer;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AlbumDetailCallerRoleEnum> _$albumDetailCallerRoleEnumValues =
    BuiltSet<AlbumDetailCallerRoleEnum>(const <AlbumDetailCallerRoleEnum>[
  _$albumDetailCallerRoleEnum_owner,
  _$albumDetailCallerRoleEnum_viewer,
]);

Serializer<AlbumDetailTypeEnum> _$albumDetailTypeEnumSerializer =
    _$AlbumDetailTypeEnumSerializer();
Serializer<AlbumDetailCallerRoleEnum> _$albumDetailCallerRoleEnumSerializer =
    _$AlbumDetailCallerRoleEnumSerializer();

class _$AlbumDetailTypeEnumSerializer
    implements PrimitiveSerializer<AlbumDetailTypeEnum> {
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
  final Iterable<Type> types = const <Type>[AlbumDetailTypeEnum];
  @override
  final String wireName = 'AlbumDetailTypeEnum';

  @override
  Object serialize(Serializers serializers, AlbumDetailTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AlbumDetailTypeEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AlbumDetailTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AlbumDetailCallerRoleEnumSerializer
    implements PrimitiveSerializer<AlbumDetailCallerRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'owner': 'owner',
    'viewer': 'viewer',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'owner': 'owner',
    'viewer': 'viewer',
  };

  @override
  final Iterable<Type> types = const <Type>[AlbumDetailCallerRoleEnum];
  @override
  final String wireName = 'AlbumDetailCallerRoleEnum';

  @override
  Object serialize(Serializers serializers, AlbumDetailCallerRoleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AlbumDetailCallerRoleEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AlbumDetailCallerRoleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AlbumDetail extends AlbumDetail {
  @override
  final String id;
  @override
  final String title;
  @override
  final AlbumDetailTypeEnum type;
  @override
  final BuiltList<String> coverAssetIds;
  @override
  final String? rootPath;
  @override
  final bool? sourceWritable;
  @override
  final bool? allowAppWrites;
  @override
  final bool? deletable;
  @override
  final AlbumDetailCallerRoleEnum callerRole;
  @override
  final int itemCount;
  @override
  final int photoCount;
  @override
  final BuiltList<AlbumItem> items;
  @override
  final String? nextCursor;
  @override
  final BuiltList<AlbumShareEntry>? shares;
  @override
  final bool? inTimeline;

  factory _$AlbumDetail([void Function(AlbumDetailBuilder)? updates]) =>
      (AlbumDetailBuilder()..update(updates))._build();

  _$AlbumDetail._(
      {required this.id,
      required this.title,
      required this.type,
      required this.coverAssetIds,
      this.rootPath,
      this.sourceWritable,
      this.allowAppWrites,
      this.deletable,
      required this.callerRole,
      required this.itemCount,
      required this.photoCount,
      required this.items,
      this.nextCursor,
      this.shares,
      this.inTimeline})
      : super._();
  @override
  AlbumDetail rebuild(void Function(AlbumDetailBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumDetailBuilder toBuilder() => AlbumDetailBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumDetail &&
        id == other.id &&
        title == other.title &&
        type == other.type &&
        coverAssetIds == other.coverAssetIds &&
        rootPath == other.rootPath &&
        sourceWritable == other.sourceWritable &&
        allowAppWrites == other.allowAppWrites &&
        deletable == other.deletable &&
        callerRole == other.callerRole &&
        itemCount == other.itemCount &&
        photoCount == other.photoCount &&
        items == other.items &&
        nextCursor == other.nextCursor &&
        shares == other.shares &&
        inTimeline == other.inTimeline;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, coverAssetIds.hashCode);
    _$hash = $jc(_$hash, rootPath.hashCode);
    _$hash = $jc(_$hash, sourceWritable.hashCode);
    _$hash = $jc(_$hash, allowAppWrites.hashCode);
    _$hash = $jc(_$hash, deletable.hashCode);
    _$hash = $jc(_$hash, callerRole.hashCode);
    _$hash = $jc(_$hash, itemCount.hashCode);
    _$hash = $jc(_$hash, photoCount.hashCode);
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, nextCursor.hashCode);
    _$hash = $jc(_$hash, shares.hashCode);
    _$hash = $jc(_$hash, inTimeline.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumDetail')
          ..add('id', id)
          ..add('title', title)
          ..add('type', type)
          ..add('coverAssetIds', coverAssetIds)
          ..add('rootPath', rootPath)
          ..add('sourceWritable', sourceWritable)
          ..add('allowAppWrites', allowAppWrites)
          ..add('deletable', deletable)
          ..add('callerRole', callerRole)
          ..add('itemCount', itemCount)
          ..add('photoCount', photoCount)
          ..add('items', items)
          ..add('nextCursor', nextCursor)
          ..add('shares', shares)
          ..add('inTimeline', inTimeline))
        .toString();
  }
}

class AlbumDetailBuilder implements Builder<AlbumDetail, AlbumDetailBuilder> {
  _$AlbumDetail? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  AlbumDetailTypeEnum? _type;
  AlbumDetailTypeEnum? get type => _$this._type;
  set type(AlbumDetailTypeEnum? type) => _$this._type = type;

  ListBuilder<String>? _coverAssetIds;
  ListBuilder<String> get coverAssetIds =>
      _$this._coverAssetIds ??= ListBuilder<String>();
  set coverAssetIds(ListBuilder<String>? coverAssetIds) =>
      _$this._coverAssetIds = coverAssetIds;

  String? _rootPath;
  String? get rootPath => _$this._rootPath;
  set rootPath(String? rootPath) => _$this._rootPath = rootPath;

  bool? _sourceWritable;
  bool? get sourceWritable => _$this._sourceWritable;
  set sourceWritable(bool? sourceWritable) =>
      _$this._sourceWritable = sourceWritable;

  bool? _allowAppWrites;
  bool? get allowAppWrites => _$this._allowAppWrites;
  set allowAppWrites(bool? allowAppWrites) =>
      _$this._allowAppWrites = allowAppWrites;

  bool? _deletable;
  bool? get deletable => _$this._deletable;
  set deletable(bool? deletable) => _$this._deletable = deletable;

  AlbumDetailCallerRoleEnum? _callerRole;
  AlbumDetailCallerRoleEnum? get callerRole => _$this._callerRole;
  set callerRole(AlbumDetailCallerRoleEnum? callerRole) =>
      _$this._callerRole = callerRole;

  int? _itemCount;
  int? get itemCount => _$this._itemCount;
  set itemCount(int? itemCount) => _$this._itemCount = itemCount;

  int? _photoCount;
  int? get photoCount => _$this._photoCount;
  set photoCount(int? photoCount) => _$this._photoCount = photoCount;

  ListBuilder<AlbumItem>? _items;
  ListBuilder<AlbumItem> get items =>
      _$this._items ??= ListBuilder<AlbumItem>();
  set items(ListBuilder<AlbumItem>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  ListBuilder<AlbumShareEntry>? _shares;
  ListBuilder<AlbumShareEntry> get shares =>
      _$this._shares ??= ListBuilder<AlbumShareEntry>();
  set shares(ListBuilder<AlbumShareEntry>? shares) => _$this._shares = shares;

  bool? _inTimeline;
  bool? get inTimeline => _$this._inTimeline;
  set inTimeline(bool? inTimeline) => _$this._inTimeline = inTimeline;

  AlbumDetailBuilder() {
    AlbumDetail._defaults(this);
  }

  AlbumDetailBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _title = $v.title;
      _type = $v.type;
      _coverAssetIds = $v.coverAssetIds.toBuilder();
      _rootPath = $v.rootPath;
      _sourceWritable = $v.sourceWritable;
      _allowAppWrites = $v.allowAppWrites;
      _deletable = $v.deletable;
      _callerRole = $v.callerRole;
      _itemCount = $v.itemCount;
      _photoCount = $v.photoCount;
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _shares = $v.shares?.toBuilder();
      _inTimeline = $v.inTimeline;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumDetail other) {
    _$v = other as _$AlbumDetail;
  }

  @override
  void update(void Function(AlbumDetailBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumDetail build() => _build();

  _$AlbumDetail _build() {
    _$AlbumDetail _$result;
    try {
      _$result = _$v ??
          _$AlbumDetail._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'AlbumDetail', 'id'),
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'AlbumDetail', 'title'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'AlbumDetail', 'type'),
            coverAssetIds: coverAssetIds.build(),
            rootPath: rootPath,
            sourceWritable: sourceWritable,
            allowAppWrites: allowAppWrites,
            deletable: deletable,
            callerRole: BuiltValueNullFieldError.checkNotNull(
                callerRole, r'AlbumDetail', 'callerRole'),
            itemCount: BuiltValueNullFieldError.checkNotNull(
                itemCount, r'AlbumDetail', 'itemCount'),
            photoCount: BuiltValueNullFieldError.checkNotNull(
                photoCount, r'AlbumDetail', 'photoCount'),
            items: items.build(),
            nextCursor: nextCursor,
            shares: _shares?.build(),
            inTimeline: inTimeline,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'coverAssetIds';
        coverAssetIds.build();

        _$failedField = 'items';
        items.build();

        _$failedField = 'shares';
        _shares?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AlbumDetail', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
