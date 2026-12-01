// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_create_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AlbumCreateResponseTypeEnum _$albumCreateResponseTypeEnum_memory =
    const AlbumCreateResponseTypeEnum._('memory');
const AlbumCreateResponseTypeEnum _$albumCreateResponseTypeEnum_directory =
    const AlbumCreateResponseTypeEnum._('directory');
const AlbumCreateResponseTypeEnum _$albumCreateResponseTypeEnum_sync_ =
    const AlbumCreateResponseTypeEnum._('sync_');

AlbumCreateResponseTypeEnum _$albumCreateResponseTypeEnumValueOf(String name) {
  switch (name) {
    case 'memory':
      return _$albumCreateResponseTypeEnum_memory;
    case 'directory':
      return _$albumCreateResponseTypeEnum_directory;
    case 'sync_':
      return _$albumCreateResponseTypeEnum_sync_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AlbumCreateResponseTypeEnum>
    _$albumCreateResponseTypeEnumValues =
    BuiltSet<AlbumCreateResponseTypeEnum>(const <AlbumCreateResponseTypeEnum>[
  _$albumCreateResponseTypeEnum_memory,
  _$albumCreateResponseTypeEnum_directory,
  _$albumCreateResponseTypeEnum_sync_,
]);

const AlbumCreateResponseCallerRoleEnum
    _$albumCreateResponseCallerRoleEnum_owner =
    const AlbumCreateResponseCallerRoleEnum._('owner');
const AlbumCreateResponseCallerRoleEnum
    _$albumCreateResponseCallerRoleEnum_viewer =
    const AlbumCreateResponseCallerRoleEnum._('viewer');

AlbumCreateResponseCallerRoleEnum _$albumCreateResponseCallerRoleEnumValueOf(
    String name) {
  switch (name) {
    case 'owner':
      return _$albumCreateResponseCallerRoleEnum_owner;
    case 'viewer':
      return _$albumCreateResponseCallerRoleEnum_viewer;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AlbumCreateResponseCallerRoleEnum>
    _$albumCreateResponseCallerRoleEnumValues = BuiltSet<
        AlbumCreateResponseCallerRoleEnum>(const <AlbumCreateResponseCallerRoleEnum>[
  _$albumCreateResponseCallerRoleEnum_owner,
  _$albumCreateResponseCallerRoleEnum_viewer,
]);

Serializer<AlbumCreateResponseTypeEnum>
    _$albumCreateResponseTypeEnumSerializer =
    _$AlbumCreateResponseTypeEnumSerializer();
Serializer<AlbumCreateResponseCallerRoleEnum>
    _$albumCreateResponseCallerRoleEnumSerializer =
    _$AlbumCreateResponseCallerRoleEnumSerializer();

class _$AlbumCreateResponseTypeEnumSerializer
    implements PrimitiveSerializer<AlbumCreateResponseTypeEnum> {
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
  final Iterable<Type> types = const <Type>[AlbumCreateResponseTypeEnum];
  @override
  final String wireName = 'AlbumCreateResponseTypeEnum';

  @override
  Object serialize(Serializers serializers, AlbumCreateResponseTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AlbumCreateResponseTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AlbumCreateResponseTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AlbumCreateResponseCallerRoleEnumSerializer
    implements PrimitiveSerializer<AlbumCreateResponseCallerRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'owner': 'owner',
    'viewer': 'viewer',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'owner': 'owner',
    'viewer': 'viewer',
  };

  @override
  final Iterable<Type> types = const <Type>[AlbumCreateResponseCallerRoleEnum];
  @override
  final String wireName = 'AlbumCreateResponseCallerRoleEnum';

  @override
  Object serialize(
          Serializers serializers, AlbumCreateResponseCallerRoleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AlbumCreateResponseCallerRoleEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AlbumCreateResponseCallerRoleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AlbumCreateResponse extends AlbumCreateResponse {
  @override
  final bool sourceWritable;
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

  factory _$AlbumCreateResponse(
          [void Function(AlbumCreateResponseBuilder)? updates]) =>
      (AlbumCreateResponseBuilder()..update(updates))._build();

  _$AlbumCreateResponse._(
      {required this.sourceWritable,
      required this.skipped,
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
  AlbumCreateResponse rebuild(
          void Function(AlbumCreateResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumCreateResponseBuilder toBuilder() =>
      AlbumCreateResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumCreateResponse &&
        sourceWritable == other.sourceWritable &&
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
    _$hash = $jc(_$hash, sourceWritable.hashCode);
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
    return (newBuiltValueToStringHelper(r'AlbumCreateResponse')
          ..add('sourceWritable', sourceWritable)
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

class AlbumCreateResponseBuilder
    implements
        Builder<AlbumCreateResponse, AlbumCreateResponseBuilder>,
        AlbumSummaryBuilder {
  _$AlbumCreateResponse? _$v;

  bool? _sourceWritable;
  bool? get sourceWritable => _$this._sourceWritable;
  set sourceWritable(covariant bool? sourceWritable) =>
      _$this._sourceWritable = sourceWritable;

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

  AlbumCreateResponseBuilder() {
    AlbumCreateResponse._defaults(this);
  }

  AlbumCreateResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _sourceWritable = $v.sourceWritable;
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
  void replace(covariant AlbumCreateResponse other) {
    _$v = other as _$AlbumCreateResponse;
  }

  @override
  void update(void Function(AlbumCreateResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumCreateResponse build() => _build();

  _$AlbumCreateResponse _build() {
    _$AlbumCreateResponse _$result;
    try {
      _$result = _$v ??
          _$AlbumCreateResponse._(
            sourceWritable: BuiltValueNullFieldError.checkNotNull(
                sourceWritable, r'AlbumCreateResponse', 'sourceWritable'),
            skipped: skipped.build(),
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'AlbumCreateResponse', 'id'),
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'AlbumCreateResponse', 'title'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'AlbumCreateResponse', 'type'),
            isShared: BuiltValueNullFieldError.checkNotNull(
                isShared, r'AlbumCreateResponse', 'isShared'),
            coverAssetIds: coverAssetIds.build(),
            itemCount: BuiltValueNullFieldError.checkNotNull(
                itemCount, r'AlbumCreateResponse', 'itemCount'),
            photoCount: BuiltValueNullFieldError.checkNotNull(
                photoCount, r'AlbumCreateResponse', 'photoCount'),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
                updatedAt, r'AlbumCreateResponse', 'updatedAt'),
            callerRole: BuiltValueNullFieldError.checkNotNull(
                callerRole, r'AlbumCreateResponse', 'callerRole'),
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
            r'AlbumCreateResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
