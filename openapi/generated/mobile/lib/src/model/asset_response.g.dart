// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AssetResponseKindEnum _$assetResponseKindEnum_image =
    const AssetResponseKindEnum._('image');
const AssetResponseKindEnum _$assetResponseKindEnum_video =
    const AssetResponseKindEnum._('video');

AssetResponseKindEnum _$assetResponseKindEnumValueOf(String name) {
  switch (name) {
    case 'image':
      return _$assetResponseKindEnum_image;
    case 'video':
      return _$assetResponseKindEnum_video;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AssetResponseKindEnum> _$assetResponseKindEnumValues =
    BuiltSet<AssetResponseKindEnum>(const <AssetResponseKindEnum>[
  _$assetResponseKindEnum_image,
  _$assetResponseKindEnum_video,
]);

const AssetResponseStateEnum _$assetResponseStateEnum_created =
    const AssetResponseStateEnum._('created');
const AssetResponseStateEnum _$assetResponseStateEnum_duplicate =
    const AssetResponseStateEnum._('duplicate');
const AssetResponseStateEnum _$assetResponseStateEnum_trashed =
    const AssetResponseStateEnum._('trashed');

AssetResponseStateEnum _$assetResponseStateEnumValueOf(String name) {
  switch (name) {
    case 'created':
      return _$assetResponseStateEnum_created;
    case 'duplicate':
      return _$assetResponseStateEnum_duplicate;
    case 'trashed':
      return _$assetResponseStateEnum_trashed;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AssetResponseStateEnum> _$assetResponseStateEnumValues =
    BuiltSet<AssetResponseStateEnum>(const <AssetResponseStateEnum>[
  _$assetResponseStateEnum_created,
  _$assetResponseStateEnum_duplicate,
  _$assetResponseStateEnum_trashed,
]);

Serializer<AssetResponseKindEnum> _$assetResponseKindEnumSerializer =
    _$AssetResponseKindEnumSerializer();
Serializer<AssetResponseStateEnum> _$assetResponseStateEnumSerializer =
    _$AssetResponseStateEnumSerializer();

class _$AssetResponseKindEnumSerializer
    implements PrimitiveSerializer<AssetResponseKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'image': 'image',
    'video': 'video',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'image': 'image',
    'video': 'video',
  };

  @override
  final Iterable<Type> types = const <Type>[AssetResponseKindEnum];
  @override
  final String wireName = 'AssetResponseKindEnum';

  @override
  Object serialize(Serializers serializers, AssetResponseKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AssetResponseKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AssetResponseKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AssetResponseStateEnumSerializer
    implements PrimitiveSerializer<AssetResponseStateEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'created': 'created',
    'duplicate': 'duplicate',
    'trashed': 'trashed',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'created': 'created',
    'duplicate': 'duplicate',
    'trashed': 'trashed',
  };

  @override
  final Iterable<Type> types = const <Type>[AssetResponseStateEnum];
  @override
  final String wireName = 'AssetResponseStateEnum';

  @override
  Object serialize(Serializers serializers, AssetResponseStateEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AssetResponseStateEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AssetResponseStateEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AssetResponse extends AssetResponse {
  @override
  final String id;
  @override
  final String ownerId;
  @override
  final AssetResponseKindEnum kind;
  @override
  final String originalFilename;
  @override
  final int fileSize;
  @override
  final String mimeType;
  @override
  final String checksum;
  @override
  final AssetResponseStateEnum state;
  @override
  final DateTime createdAt;
  @override
  final DateTime takenAt;
  @override
  final bool isTrashed;
  @override
  final BuiltList<AssetNotice>? notices;

  factory _$AssetResponse([void Function(AssetResponseBuilder)? updates]) =>
      (AssetResponseBuilder()..update(updates))._build();

  _$AssetResponse._(
      {required this.id,
      required this.ownerId,
      required this.kind,
      required this.originalFilename,
      required this.fileSize,
      required this.mimeType,
      required this.checksum,
      required this.state,
      required this.createdAt,
      required this.takenAt,
      required this.isTrashed,
      this.notices})
      : super._();
  @override
  AssetResponse rebuild(void Function(AssetResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetResponseBuilder toBuilder() => AssetResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetResponse &&
        id == other.id &&
        ownerId == other.ownerId &&
        kind == other.kind &&
        originalFilename == other.originalFilename &&
        fileSize == other.fileSize &&
        mimeType == other.mimeType &&
        checksum == other.checksum &&
        state == other.state &&
        createdAt == other.createdAt &&
        takenAt == other.takenAt &&
        isTrashed == other.isTrashed &&
        notices == other.notices;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, ownerId.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, originalFilename.hashCode);
    _$hash = $jc(_$hash, fileSize.hashCode);
    _$hash = $jc(_$hash, mimeType.hashCode);
    _$hash = $jc(_$hash, checksum.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, takenAt.hashCode);
    _$hash = $jc(_$hash, isTrashed.hashCode);
    _$hash = $jc(_$hash, notices.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetResponse')
          ..add('id', id)
          ..add('ownerId', ownerId)
          ..add('kind', kind)
          ..add('originalFilename', originalFilename)
          ..add('fileSize', fileSize)
          ..add('mimeType', mimeType)
          ..add('checksum', checksum)
          ..add('state', state)
          ..add('createdAt', createdAt)
          ..add('takenAt', takenAt)
          ..add('isTrashed', isTrashed)
          ..add('notices', notices))
        .toString();
  }
}

class AssetResponseBuilder
    implements Builder<AssetResponse, AssetResponseBuilder> {
  _$AssetResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _ownerId;
  String? get ownerId => _$this._ownerId;
  set ownerId(String? ownerId) => _$this._ownerId = ownerId;

  AssetResponseKindEnum? _kind;
  AssetResponseKindEnum? get kind => _$this._kind;
  set kind(AssetResponseKindEnum? kind) => _$this._kind = kind;

  String? _originalFilename;
  String? get originalFilename => _$this._originalFilename;
  set originalFilename(String? originalFilename) =>
      _$this._originalFilename = originalFilename;

  int? _fileSize;
  int? get fileSize => _$this._fileSize;
  set fileSize(int? fileSize) => _$this._fileSize = fileSize;

  String? _mimeType;
  String? get mimeType => _$this._mimeType;
  set mimeType(String? mimeType) => _$this._mimeType = mimeType;

  String? _checksum;
  String? get checksum => _$this._checksum;
  set checksum(String? checksum) => _$this._checksum = checksum;

  AssetResponseStateEnum? _state;
  AssetResponseStateEnum? get state => _$this._state;
  set state(AssetResponseStateEnum? state) => _$this._state = state;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _takenAt;
  DateTime? get takenAt => _$this._takenAt;
  set takenAt(DateTime? takenAt) => _$this._takenAt = takenAt;

  bool? _isTrashed;
  bool? get isTrashed => _$this._isTrashed;
  set isTrashed(bool? isTrashed) => _$this._isTrashed = isTrashed;

  ListBuilder<AssetNotice>? _notices;
  ListBuilder<AssetNotice> get notices =>
      _$this._notices ??= ListBuilder<AssetNotice>();
  set notices(ListBuilder<AssetNotice>? notices) => _$this._notices = notices;

  AssetResponseBuilder() {
    AssetResponse._defaults(this);
  }

  AssetResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _ownerId = $v.ownerId;
      _kind = $v.kind;
      _originalFilename = $v.originalFilename;
      _fileSize = $v.fileSize;
      _mimeType = $v.mimeType;
      _checksum = $v.checksum;
      _state = $v.state;
      _createdAt = $v.createdAt;
      _takenAt = $v.takenAt;
      _isTrashed = $v.isTrashed;
      _notices = $v.notices?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetResponse other) {
    _$v = other as _$AssetResponse;
  }

  @override
  void update(void Function(AssetResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetResponse build() => _build();

  _$AssetResponse _build() {
    _$AssetResponse _$result;
    try {
      _$result = _$v ??
          _$AssetResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'AssetResponse', 'id'),
            ownerId: BuiltValueNullFieldError.checkNotNull(
                ownerId, r'AssetResponse', 'ownerId'),
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'AssetResponse', 'kind'),
            originalFilename: BuiltValueNullFieldError.checkNotNull(
                originalFilename, r'AssetResponse', 'originalFilename'),
            fileSize: BuiltValueNullFieldError.checkNotNull(
                fileSize, r'AssetResponse', 'fileSize'),
            mimeType: BuiltValueNullFieldError.checkNotNull(
                mimeType, r'AssetResponse', 'mimeType'),
            checksum: BuiltValueNullFieldError.checkNotNull(
                checksum, r'AssetResponse', 'checksum'),
            state: BuiltValueNullFieldError.checkNotNull(
                state, r'AssetResponse', 'state'),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'AssetResponse', 'createdAt'),
            takenAt: BuiltValueNullFieldError.checkNotNull(
                takenAt, r'AssetResponse', 'takenAt'),
            isTrashed: BuiltValueNullFieldError.checkNotNull(
                isTrashed, r'AssetResponse', 'isTrashed'),
            notices: _notices?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'notices';
        _notices?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AssetResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
