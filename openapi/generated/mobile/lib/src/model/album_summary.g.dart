// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AlbumSummaryTypeEnum _$albumSummaryTypeEnum_memory =
    const AlbumSummaryTypeEnum._('memory');
const AlbumSummaryTypeEnum _$albumSummaryTypeEnum_directory =
    const AlbumSummaryTypeEnum._('directory');
const AlbumSummaryTypeEnum _$albumSummaryTypeEnum_sync_ =
    const AlbumSummaryTypeEnum._('sync_');

AlbumSummaryTypeEnum _$albumSummaryTypeEnumValueOf(String name) {
  switch (name) {
    case 'memory':
      return _$albumSummaryTypeEnum_memory;
    case 'directory':
      return _$albumSummaryTypeEnum_directory;
    case 'sync_':
      return _$albumSummaryTypeEnum_sync_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AlbumSummaryTypeEnum> _$albumSummaryTypeEnumValues =
    BuiltSet<AlbumSummaryTypeEnum>(const <AlbumSummaryTypeEnum>[
  _$albumSummaryTypeEnum_memory,
  _$albumSummaryTypeEnum_directory,
  _$albumSummaryTypeEnum_sync_,
]);

const AlbumSummaryCallerRoleEnum _$albumSummaryCallerRoleEnum_owner =
    const AlbumSummaryCallerRoleEnum._('owner');
const AlbumSummaryCallerRoleEnum _$albumSummaryCallerRoleEnum_viewer =
    const AlbumSummaryCallerRoleEnum._('viewer');

AlbumSummaryCallerRoleEnum _$albumSummaryCallerRoleEnumValueOf(String name) {
  switch (name) {
    case 'owner':
      return _$albumSummaryCallerRoleEnum_owner;
    case 'viewer':
      return _$albumSummaryCallerRoleEnum_viewer;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AlbumSummaryCallerRoleEnum> _$albumSummaryCallerRoleEnumValues =
    BuiltSet<AlbumSummaryCallerRoleEnum>(const <AlbumSummaryCallerRoleEnum>[
  _$albumSummaryCallerRoleEnum_owner,
  _$albumSummaryCallerRoleEnum_viewer,
]);

Serializer<AlbumSummaryTypeEnum> _$albumSummaryTypeEnumSerializer =
    _$AlbumSummaryTypeEnumSerializer();
Serializer<AlbumSummaryCallerRoleEnum> _$albumSummaryCallerRoleEnumSerializer =
    _$AlbumSummaryCallerRoleEnumSerializer();

class _$AlbumSummaryTypeEnumSerializer
    implements PrimitiveSerializer<AlbumSummaryTypeEnum> {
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
  final Iterable<Type> types = const <Type>[AlbumSummaryTypeEnum];
  @override
  final String wireName = 'AlbumSummaryTypeEnum';

  @override
  Object serialize(Serializers serializers, AlbumSummaryTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AlbumSummaryTypeEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AlbumSummaryTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AlbumSummaryCallerRoleEnumSerializer
    implements PrimitiveSerializer<AlbumSummaryCallerRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'owner': 'owner',
    'viewer': 'viewer',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'owner': 'owner',
    'viewer': 'viewer',
  };

  @override
  final Iterable<Type> types = const <Type>[AlbumSummaryCallerRoleEnum];
  @override
  final String wireName = 'AlbumSummaryCallerRoleEnum';

  @override
  Object serialize(Serializers serializers, AlbumSummaryCallerRoleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AlbumSummaryCallerRoleEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AlbumSummaryCallerRoleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

abstract class AlbumSummaryBuilder {
  void replace(AlbumSummary other);
  void update(void Function(AlbumSummaryBuilder) updates);
  String? get id;
  set id(String? id);

  String? get title;
  set title(String? title);

  AlbumSummaryTypeEnum? get type;
  set type(AlbumSummaryTypeEnum? type);

  bool? get isShared;
  set isShared(bool? isShared);

  ListBuilder<String> get coverAssetIds;
  set coverAssetIds(ListBuilder<String>? coverAssetIds);

  int? get itemCount;
  set itemCount(int? itemCount);

  int? get photoCount;
  set photoCount(int? photoCount);

  DateTime? get updatedAt;
  set updatedAt(DateTime? updatedAt);

  AlbumSummaryCallerRoleEnum? get callerRole;
  set callerRole(AlbumSummaryCallerRoleEnum? callerRole);

  AlbumOwnerRefBuilder get owner;
  set owner(AlbumOwnerRefBuilder? owner);

  bool? get inTimeline;
  set inTimeline(bool? inTimeline);
}

class _$$AlbumSummary extends $AlbumSummary {
  @override
  final String id;
  @override
  final String title;
  @override
  final AlbumSummaryTypeEnum type;
  @override
  final bool isShared;
  @override
  final BuiltList<String> coverAssetIds;
  @override
  final int itemCount;
  @override
  final int photoCount;
  @override
  final DateTime updatedAt;
  @override
  final AlbumSummaryCallerRoleEnum callerRole;
  @override
  final AlbumOwnerRef? owner;
  @override
  final bool? inTimeline;

  factory _$$AlbumSummary([void Function($AlbumSummaryBuilder)? updates]) =>
      ($AlbumSummaryBuilder()..update(updates))._build();

  _$$AlbumSummary._(
      {required this.id,
      required this.title,
      required this.type,
      required this.isShared,
      required this.coverAssetIds,
      required this.itemCount,
      required this.photoCount,
      required this.updatedAt,
      required this.callerRole,
      this.owner,
      this.inTimeline})
      : super._();
  @override
  $AlbumSummary rebuild(void Function($AlbumSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  $AlbumSummaryBuilder toBuilder() => $AlbumSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is $AlbumSummary &&
        id == other.id &&
        title == other.title &&
        type == other.type &&
        isShared == other.isShared &&
        coverAssetIds == other.coverAssetIds &&
        itemCount == other.itemCount &&
        photoCount == other.photoCount &&
        updatedAt == other.updatedAt &&
        callerRole == other.callerRole &&
        owner == other.owner &&
        inTimeline == other.inTimeline;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, isShared.hashCode);
    _$hash = $jc(_$hash, coverAssetIds.hashCode);
    _$hash = $jc(_$hash, itemCount.hashCode);
    _$hash = $jc(_$hash, photoCount.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jc(_$hash, callerRole.hashCode);
    _$hash = $jc(_$hash, owner.hashCode);
    _$hash = $jc(_$hash, inTimeline.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'$AlbumSummary')
          ..add('id', id)
          ..add('title', title)
          ..add('type', type)
          ..add('isShared', isShared)
          ..add('coverAssetIds', coverAssetIds)
          ..add('itemCount', itemCount)
          ..add('photoCount', photoCount)
          ..add('updatedAt', updatedAt)
          ..add('callerRole', callerRole)
          ..add('owner', owner)
          ..add('inTimeline', inTimeline))
        .toString();
  }
}

class $AlbumSummaryBuilder
    implements
        Builder<$AlbumSummary, $AlbumSummaryBuilder>,
        AlbumSummaryBuilder {
  _$$AlbumSummary? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(covariant String? id) => _$this._id = id;

  String? _title;
  String? get title => _$this._title;
  set title(covariant String? title) => _$this._title = title;

  AlbumSummaryTypeEnum? _type;
  AlbumSummaryTypeEnum? get type => _$this._type;
  set type(covariant AlbumSummaryTypeEnum? type) => _$this._type = type;

  bool? _isShared;
  bool? get isShared => _$this._isShared;
  set isShared(covariant bool? isShared) => _$this._isShared = isShared;

  ListBuilder<String>? _coverAssetIds;
  ListBuilder<String> get coverAssetIds =>
      _$this._coverAssetIds ??= ListBuilder<String>();
  set coverAssetIds(covariant ListBuilder<String>? coverAssetIds) =>
      _$this._coverAssetIds = coverAssetIds;

  int? _itemCount;
  int? get itemCount => _$this._itemCount;
  set itemCount(covariant int? itemCount) => _$this._itemCount = itemCount;

  int? _photoCount;
  int? get photoCount => _$this._photoCount;
  set photoCount(covariant int? photoCount) => _$this._photoCount = photoCount;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(covariant DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  AlbumSummaryCallerRoleEnum? _callerRole;
  AlbumSummaryCallerRoleEnum? get callerRole => _$this._callerRole;
  set callerRole(covariant AlbumSummaryCallerRoleEnum? callerRole) =>
      _$this._callerRole = callerRole;

  AlbumOwnerRefBuilder? _owner;
  AlbumOwnerRefBuilder get owner => _$this._owner ??= AlbumOwnerRefBuilder();
  set owner(covariant AlbumOwnerRefBuilder? owner) => _$this._owner = owner;

  bool? _inTimeline;
  bool? get inTimeline => _$this._inTimeline;
  set inTimeline(covariant bool? inTimeline) => _$this._inTimeline = inTimeline;

  $AlbumSummaryBuilder() {
    $AlbumSummary._defaults(this);
  }

  $AlbumSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _title = $v.title;
      _type = $v.type;
      _isShared = $v.isShared;
      _coverAssetIds = $v.coverAssetIds.toBuilder();
      _itemCount = $v.itemCount;
      _photoCount = $v.photoCount;
      _updatedAt = $v.updatedAt;
      _callerRole = $v.callerRole;
      _owner = $v.owner?.toBuilder();
      _inTimeline = $v.inTimeline;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(covariant $AlbumSummary other) {
    _$v = other as _$$AlbumSummary;
  }

  @override
  void update(void Function($AlbumSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  $AlbumSummary build() => _build();

  _$$AlbumSummary _build() {
    _$$AlbumSummary _$result;
    try {
      _$result = _$v ??
          _$$AlbumSummary._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'$AlbumSummary', 'id'),
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'$AlbumSummary', 'title'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'$AlbumSummary', 'type'),
            isShared: BuiltValueNullFieldError.checkNotNull(
                isShared, r'$AlbumSummary', 'isShared'),
            coverAssetIds: coverAssetIds.build(),
            itemCount: BuiltValueNullFieldError.checkNotNull(
                itemCount, r'$AlbumSummary', 'itemCount'),
            photoCount: BuiltValueNullFieldError.checkNotNull(
                photoCount, r'$AlbumSummary', 'photoCount'),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
                updatedAt, r'$AlbumSummary', 'updatedAt'),
            callerRole: BuiltValueNullFieldError.checkNotNull(
                callerRole, r'$AlbumSummary', 'callerRole'),
            owner: _owner?.build(),
            inTimeline: inTimeline,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'coverAssetIds';
        coverAssetIds.build();

        _$failedField = 'owner';
        _owner?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'$AlbumSummary', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
