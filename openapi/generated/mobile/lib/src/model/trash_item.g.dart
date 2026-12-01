// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trash_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TrashItemKindEnum _$trashItemKindEnum_image =
    const TrashItemKindEnum._('image');
const TrashItemKindEnum _$trashItemKindEnum_video =
    const TrashItemKindEnum._('video');

TrashItemKindEnum _$trashItemKindEnumValueOf(String name) {
  switch (name) {
    case 'image':
      return _$trashItemKindEnum_image;
    case 'video':
      return _$trashItemKindEnum_video;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TrashItemKindEnum> _$trashItemKindEnumValues =
    BuiltSet<TrashItemKindEnum>(const <TrashItemKindEnum>[
  _$trashItemKindEnum_image,
  _$trashItemKindEnum_video,
]);

const TrashItemStorageKindEnum _$trashItemStorageKindEnum_blob =
    const TrashItemStorageKindEnum._('blob');
const TrashItemStorageKindEnum _$trashItemStorageKindEnum_external_ =
    const TrashItemStorageKindEnum._('external_');

TrashItemStorageKindEnum _$trashItemStorageKindEnumValueOf(String name) {
  switch (name) {
    case 'blob':
      return _$trashItemStorageKindEnum_blob;
    case 'external_':
      return _$trashItemStorageKindEnum_external_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TrashItemStorageKindEnum> _$trashItemStorageKindEnumValues =
    BuiltSet<TrashItemStorageKindEnum>(const <TrashItemStorageKindEnum>[
  _$trashItemStorageKindEnum_blob,
  _$trashItemStorageKindEnum_external_,
]);

const TrashItemTakenAtSourceEnum _$trashItemTakenAtSourceEnum_exif =
    const TrashItemTakenAtSourceEnum._('exif');
const TrashItemTakenAtSourceEnum _$trashItemTakenAtSourceEnum_file =
    const TrashItemTakenAtSourceEnum._('file');
const TrashItemTakenAtSourceEnum _$trashItemTakenAtSourceEnum_import_ =
    const TrashItemTakenAtSourceEnum._('import_');

TrashItemTakenAtSourceEnum _$trashItemTakenAtSourceEnumValueOf(String name) {
  switch (name) {
    case 'exif':
      return _$trashItemTakenAtSourceEnum_exif;
    case 'file':
      return _$trashItemTakenAtSourceEnum_file;
    case 'import_':
      return _$trashItemTakenAtSourceEnum_import_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TrashItemTakenAtSourceEnum> _$trashItemTakenAtSourceEnumValues =
    BuiltSet<TrashItemTakenAtSourceEnum>(const <TrashItemTakenAtSourceEnum>[
  _$trashItemTakenAtSourceEnum_exif,
  _$trashItemTakenAtSourceEnum_file,
  _$trashItemTakenAtSourceEnum_import_,
]);

Serializer<TrashItemKindEnum> _$trashItemKindEnumSerializer =
    _$TrashItemKindEnumSerializer();
Serializer<TrashItemStorageKindEnum> _$trashItemStorageKindEnumSerializer =
    _$TrashItemStorageKindEnumSerializer();
Serializer<TrashItemTakenAtSourceEnum> _$trashItemTakenAtSourceEnumSerializer =
    _$TrashItemTakenAtSourceEnumSerializer();

class _$TrashItemKindEnumSerializer
    implements PrimitiveSerializer<TrashItemKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'image': 'image',
    'video': 'video',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'image': 'image',
    'video': 'video',
  };

  @override
  final Iterable<Type> types = const <Type>[TrashItemKindEnum];
  @override
  final String wireName = 'TrashItemKindEnum';

  @override
  Object serialize(Serializers serializers, TrashItemKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TrashItemKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TrashItemKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$TrashItemStorageKindEnumSerializer
    implements PrimitiveSerializer<TrashItemStorageKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'blob': 'blob',
    'external_': 'external',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'blob': 'blob',
    'external': 'external_',
  };

  @override
  final Iterable<Type> types = const <Type>[TrashItemStorageKindEnum];
  @override
  final String wireName = 'TrashItemStorageKindEnum';

  @override
  Object serialize(Serializers serializers, TrashItemStorageKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TrashItemStorageKindEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TrashItemStorageKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$TrashItemTakenAtSourceEnumSerializer
    implements PrimitiveSerializer<TrashItemTakenAtSourceEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'exif': 'exif',
    'file': 'file',
    'import_': 'import',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'exif': 'exif',
    'file': 'file',
    'import': 'import_',
  };

  @override
  final Iterable<Type> types = const <Type>[TrashItemTakenAtSourceEnum];
  @override
  final String wireName = 'TrashItemTakenAtSourceEnum';

  @override
  Object serialize(Serializers serializers, TrashItemTakenAtSourceEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TrashItemTakenAtSourceEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TrashItemTakenAtSourceEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$TrashItem extends TrashItem {
  @override
  final String id;
  @override
  final String ownerId;
  @override
  final TrashItemKindEnum kind;
  @override
  final TrashItemStorageKindEnum storageKind;
  @override
  final String originalFilename;
  @override
  final int fileSize;
  @override
  final String mimeType;
  @override
  final String checksum;
  @override
  final DateTime createdAt;
  @override
  final DateTime takenAt;
  @override
  final TrashItemTakenAtSourceEnum takenAtSource;
  @override
  final bool isReady;
  @override
  final int? width;
  @override
  final int? height;
  @override
  final int? durationMs;
  @override
  final String? blurhash;
  @override
  final String? livePhotoVideoId;
  @override
  final DateTime deletedAt;
  @override
  final int remainingDays;

  factory _$TrashItem([void Function(TrashItemBuilder)? updates]) =>
      (TrashItemBuilder()..update(updates))._build();

  _$TrashItem._(
      {required this.id,
      required this.ownerId,
      required this.kind,
      required this.storageKind,
      required this.originalFilename,
      required this.fileSize,
      required this.mimeType,
      required this.checksum,
      required this.createdAt,
      required this.takenAt,
      required this.takenAtSource,
      required this.isReady,
      this.width,
      this.height,
      this.durationMs,
      this.blurhash,
      this.livePhotoVideoId,
      required this.deletedAt,
      required this.remainingDays})
      : super._();
  @override
  TrashItem rebuild(void Function(TrashItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TrashItemBuilder toBuilder() => TrashItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TrashItem &&
        id == other.id &&
        ownerId == other.ownerId &&
        kind == other.kind &&
        storageKind == other.storageKind &&
        originalFilename == other.originalFilename &&
        fileSize == other.fileSize &&
        mimeType == other.mimeType &&
        checksum == other.checksum &&
        createdAt == other.createdAt &&
        takenAt == other.takenAt &&
        takenAtSource == other.takenAtSource &&
        isReady == other.isReady &&
        width == other.width &&
        height == other.height &&
        durationMs == other.durationMs &&
        blurhash == other.blurhash &&
        livePhotoVideoId == other.livePhotoVideoId &&
        deletedAt == other.deletedAt &&
        remainingDays == other.remainingDays;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, ownerId.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, storageKind.hashCode);
    _$hash = $jc(_$hash, originalFilename.hashCode);
    _$hash = $jc(_$hash, fileSize.hashCode);
    _$hash = $jc(_$hash, mimeType.hashCode);
    _$hash = $jc(_$hash, checksum.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, takenAt.hashCode);
    _$hash = $jc(_$hash, takenAtSource.hashCode);
    _$hash = $jc(_$hash, isReady.hashCode);
    _$hash = $jc(_$hash, width.hashCode);
    _$hash = $jc(_$hash, height.hashCode);
    _$hash = $jc(_$hash, durationMs.hashCode);
    _$hash = $jc(_$hash, blurhash.hashCode);
    _$hash = $jc(_$hash, livePhotoVideoId.hashCode);
    _$hash = $jc(_$hash, deletedAt.hashCode);
    _$hash = $jc(_$hash, remainingDays.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TrashItem')
          ..add('id', id)
          ..add('ownerId', ownerId)
          ..add('kind', kind)
          ..add('storageKind', storageKind)
          ..add('originalFilename', originalFilename)
          ..add('fileSize', fileSize)
          ..add('mimeType', mimeType)
          ..add('checksum', checksum)
          ..add('createdAt', createdAt)
          ..add('takenAt', takenAt)
          ..add('takenAtSource', takenAtSource)
          ..add('isReady', isReady)
          ..add('width', width)
          ..add('height', height)
          ..add('durationMs', durationMs)
          ..add('blurhash', blurhash)
          ..add('livePhotoVideoId', livePhotoVideoId)
          ..add('deletedAt', deletedAt)
          ..add('remainingDays', remainingDays))
        .toString();
  }
}

class TrashItemBuilder implements Builder<TrashItem, TrashItemBuilder> {
  _$TrashItem? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _ownerId;
  String? get ownerId => _$this._ownerId;
  set ownerId(String? ownerId) => _$this._ownerId = ownerId;

  TrashItemKindEnum? _kind;
  TrashItemKindEnum? get kind => _$this._kind;
  set kind(TrashItemKindEnum? kind) => _$this._kind = kind;

  TrashItemStorageKindEnum? _storageKind;
  TrashItemStorageKindEnum? get storageKind => _$this._storageKind;
  set storageKind(TrashItemStorageKindEnum? storageKind) =>
      _$this._storageKind = storageKind;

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

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _takenAt;
  DateTime? get takenAt => _$this._takenAt;
  set takenAt(DateTime? takenAt) => _$this._takenAt = takenAt;

  TrashItemTakenAtSourceEnum? _takenAtSource;
  TrashItemTakenAtSourceEnum? get takenAtSource => _$this._takenAtSource;
  set takenAtSource(TrashItemTakenAtSourceEnum? takenAtSource) =>
      _$this._takenAtSource = takenAtSource;

  bool? _isReady;
  bool? get isReady => _$this._isReady;
  set isReady(bool? isReady) => _$this._isReady = isReady;

  int? _width;
  int? get width => _$this._width;
  set width(int? width) => _$this._width = width;

  int? _height;
  int? get height => _$this._height;
  set height(int? height) => _$this._height = height;

  int? _durationMs;
  int? get durationMs => _$this._durationMs;
  set durationMs(int? durationMs) => _$this._durationMs = durationMs;

  String? _blurhash;
  String? get blurhash => _$this._blurhash;
  set blurhash(String? blurhash) => _$this._blurhash = blurhash;

  String? _livePhotoVideoId;
  String? get livePhotoVideoId => _$this._livePhotoVideoId;
  set livePhotoVideoId(String? livePhotoVideoId) =>
      _$this._livePhotoVideoId = livePhotoVideoId;

  DateTime? _deletedAt;
  DateTime? get deletedAt => _$this._deletedAt;
  set deletedAt(DateTime? deletedAt) => _$this._deletedAt = deletedAt;

  int? _remainingDays;
  int? get remainingDays => _$this._remainingDays;
  set remainingDays(int? remainingDays) =>
      _$this._remainingDays = remainingDays;

  TrashItemBuilder() {
    TrashItem._defaults(this);
  }

  TrashItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _ownerId = $v.ownerId;
      _kind = $v.kind;
      _storageKind = $v.storageKind;
      _originalFilename = $v.originalFilename;
      _fileSize = $v.fileSize;
      _mimeType = $v.mimeType;
      _checksum = $v.checksum;
      _createdAt = $v.createdAt;
      _takenAt = $v.takenAt;
      _takenAtSource = $v.takenAtSource;
      _isReady = $v.isReady;
      _width = $v.width;
      _height = $v.height;
      _durationMs = $v.durationMs;
      _blurhash = $v.blurhash;
      _livePhotoVideoId = $v.livePhotoVideoId;
      _deletedAt = $v.deletedAt;
      _remainingDays = $v.remainingDays;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TrashItem other) {
    _$v = other as _$TrashItem;
  }

  @override
  void update(void Function(TrashItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TrashItem build() => _build();

  _$TrashItem _build() {
    final _$result = _$v ??
        _$TrashItem._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'TrashItem', 'id'),
          ownerId: BuiltValueNullFieldError.checkNotNull(
              ownerId, r'TrashItem', 'ownerId'),
          kind:
              BuiltValueNullFieldError.checkNotNull(kind, r'TrashItem', 'kind'),
          storageKind: BuiltValueNullFieldError.checkNotNull(
              storageKind, r'TrashItem', 'storageKind'),
          originalFilename: BuiltValueNullFieldError.checkNotNull(
              originalFilename, r'TrashItem', 'originalFilename'),
          fileSize: BuiltValueNullFieldError.checkNotNull(
              fileSize, r'TrashItem', 'fileSize'),
          mimeType: BuiltValueNullFieldError.checkNotNull(
              mimeType, r'TrashItem', 'mimeType'),
          checksum: BuiltValueNullFieldError.checkNotNull(
              checksum, r'TrashItem', 'checksum'),
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'TrashItem', 'createdAt'),
          takenAt: BuiltValueNullFieldError.checkNotNull(
              takenAt, r'TrashItem', 'takenAt'),
          takenAtSource: BuiltValueNullFieldError.checkNotNull(
              takenAtSource, r'TrashItem', 'takenAtSource'),
          isReady: BuiltValueNullFieldError.checkNotNull(
              isReady, r'TrashItem', 'isReady'),
          width: width,
          height: height,
          durationMs: durationMs,
          blurhash: blurhash,
          livePhotoVideoId: livePhotoVideoId,
          deletedAt: BuiltValueNullFieldError.checkNotNull(
              deletedAt, r'TrashItem', 'deletedAt'),
          remainingDays: BuiltValueNullFieldError.checkNotNull(
              remainingDays, r'TrashItem', 'remainingDays'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
