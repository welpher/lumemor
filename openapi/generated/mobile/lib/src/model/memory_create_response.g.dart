// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_create_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MemoryCreateResponseTypeEnum _$memoryCreateResponseTypeEnum_memory =
    const MemoryCreateResponseTypeEnum._('memory');
const MemoryCreateResponseTypeEnum _$memoryCreateResponseTypeEnum_directory =
    const MemoryCreateResponseTypeEnum._('directory');
const MemoryCreateResponseTypeEnum _$memoryCreateResponseTypeEnum_sync_ =
    const MemoryCreateResponseTypeEnum._('sync_');

MemoryCreateResponseTypeEnum _$memoryCreateResponseTypeEnumValueOf(
    String name) {
  switch (name) {
    case 'memory':
      return _$memoryCreateResponseTypeEnum_memory;
    case 'directory':
      return _$memoryCreateResponseTypeEnum_directory;
    case 'sync_':
      return _$memoryCreateResponseTypeEnum_sync_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MemoryCreateResponseTypeEnum>
    _$memoryCreateResponseTypeEnumValues =
    BuiltSet<MemoryCreateResponseTypeEnum>(const <MemoryCreateResponseTypeEnum>[
  _$memoryCreateResponseTypeEnum_memory,
  _$memoryCreateResponseTypeEnum_directory,
  _$memoryCreateResponseTypeEnum_sync_,
]);

const MemoryCreateResponseCallerRoleEnum
    _$memoryCreateResponseCallerRoleEnum_owner =
    const MemoryCreateResponseCallerRoleEnum._('owner');
const MemoryCreateResponseCallerRoleEnum
    _$memoryCreateResponseCallerRoleEnum_viewer =
    const MemoryCreateResponseCallerRoleEnum._('viewer');

MemoryCreateResponseCallerRoleEnum _$memoryCreateResponseCallerRoleEnumValueOf(
    String name) {
  switch (name) {
    case 'owner':
      return _$memoryCreateResponseCallerRoleEnum_owner;
    case 'viewer':
      return _$memoryCreateResponseCallerRoleEnum_viewer;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MemoryCreateResponseCallerRoleEnum>
    _$memoryCreateResponseCallerRoleEnumValues = BuiltSet<
        MemoryCreateResponseCallerRoleEnum>(const <MemoryCreateResponseCallerRoleEnum>[
  _$memoryCreateResponseCallerRoleEnum_owner,
  _$memoryCreateResponseCallerRoleEnum_viewer,
]);

Serializer<MemoryCreateResponseTypeEnum>
    _$memoryCreateResponseTypeEnumSerializer =
    _$MemoryCreateResponseTypeEnumSerializer();
Serializer<MemoryCreateResponseCallerRoleEnum>
    _$memoryCreateResponseCallerRoleEnumSerializer =
    _$MemoryCreateResponseCallerRoleEnumSerializer();

class _$MemoryCreateResponseTypeEnumSerializer
    implements PrimitiveSerializer<MemoryCreateResponseTypeEnum> {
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
  final Iterable<Type> types = const <Type>[MemoryCreateResponseTypeEnum];
  @override
  final String wireName = 'MemoryCreateResponseTypeEnum';

  @override
  Object serialize(Serializers serializers, MemoryCreateResponseTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MemoryCreateResponseTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MemoryCreateResponseTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MemoryCreateResponseCallerRoleEnumSerializer
    implements PrimitiveSerializer<MemoryCreateResponseCallerRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'owner': 'owner',
    'viewer': 'viewer',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'owner': 'owner',
    'viewer': 'viewer',
  };

  @override
  final Iterable<Type> types = const <Type>[MemoryCreateResponseCallerRoleEnum];
  @override
  final String wireName = 'MemoryCreateResponseCallerRoleEnum';

  @override
  Object serialize(
          Serializers serializers, MemoryCreateResponseCallerRoleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MemoryCreateResponseCallerRoleEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MemoryCreateResponseCallerRoleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MemoryCreateResponse extends MemoryCreateResponse {
  @override
  final BuiltList<AlbumAudienceSkip> skipped;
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

  factory _$MemoryCreateResponse(
          [void Function(MemoryCreateResponseBuilder)? updates]) =>
      (MemoryCreateResponseBuilder()..update(updates))._build();

  _$MemoryCreateResponse._(
      {required this.skipped,
      required this.id,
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
  MemoryCreateResponse rebuild(
          void Function(MemoryCreateResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MemoryCreateResponseBuilder toBuilder() =>
      MemoryCreateResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MemoryCreateResponse &&
        skipped == other.skipped &&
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
    _$hash = $jc(_$hash, skipped.hashCode);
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
    return (newBuiltValueToStringHelper(r'MemoryCreateResponse')
          ..add('skipped', skipped)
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

class MemoryCreateResponseBuilder
    implements
        Builder<MemoryCreateResponse, MemoryCreateResponseBuilder>,
        AlbumSummaryBuilder {
  _$MemoryCreateResponse? _$v;

  ListBuilder<AlbumAudienceSkip>? _skipped;
  ListBuilder<AlbumAudienceSkip> get skipped =>
      _$this._skipped ??= ListBuilder<AlbumAudienceSkip>();
  set skipped(covariant ListBuilder<AlbumAudienceSkip>? skipped) =>
      _$this._skipped = skipped;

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

  MemoryCreateResponseBuilder() {
    MemoryCreateResponse._defaults(this);
  }

  MemoryCreateResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _skipped = $v.skipped.toBuilder();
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
  void replace(covariant MemoryCreateResponse other) {
    _$v = other as _$MemoryCreateResponse;
  }

  @override
  void update(void Function(MemoryCreateResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MemoryCreateResponse build() => _build();

  _$MemoryCreateResponse _build() {
    _$MemoryCreateResponse _$result;
    try {
      _$result = _$v ??
          _$MemoryCreateResponse._(
            skipped: skipped.build(),
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'MemoryCreateResponse', 'id'),
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'MemoryCreateResponse', 'title'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'MemoryCreateResponse', 'type'),
            isShared: BuiltValueNullFieldError.checkNotNull(
                isShared, r'MemoryCreateResponse', 'isShared'),
            coverAssetIds: coverAssetIds.build(),
            itemCount: BuiltValueNullFieldError.checkNotNull(
                itemCount, r'MemoryCreateResponse', 'itemCount'),
            photoCount: BuiltValueNullFieldError.checkNotNull(
                photoCount, r'MemoryCreateResponse', 'photoCount'),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
                updatedAt, r'MemoryCreateResponse', 'updatedAt'),
            callerRole: BuiltValueNullFieldError.checkNotNull(
                callerRole, r'MemoryCreateResponse', 'callerRole'),
            owner: _owner?.build(),
            inTimeline: inTimeline,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'skipped';
        skipped.build();

        _$failedField = 'coverAssetIds';
        coverAssetIds.build();

        _$failedField = 'owner';
        _owner?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MemoryCreateResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
