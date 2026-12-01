// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timeline_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TimelineItemKindEnum _$timelineItemKindEnum_image =
    const TimelineItemKindEnum._('image');
const TimelineItemKindEnum _$timelineItemKindEnum_video =
    const TimelineItemKindEnum._('video');

TimelineItemKindEnum _$timelineItemKindEnumValueOf(String name) {
  switch (name) {
    case 'image':
      return _$timelineItemKindEnum_image;
    case 'video':
      return _$timelineItemKindEnum_video;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TimelineItemKindEnum> _$timelineItemKindEnumValues =
    BuiltSet<TimelineItemKindEnum>(const <TimelineItemKindEnum>[
  _$timelineItemKindEnum_image,
  _$timelineItemKindEnum_video,
]);

const TimelineItemTakenAtSourceEnum _$timelineItemTakenAtSourceEnum_exif =
    const TimelineItemTakenAtSourceEnum._('exif');
const TimelineItemTakenAtSourceEnum _$timelineItemTakenAtSourceEnum_file =
    const TimelineItemTakenAtSourceEnum._('file');
const TimelineItemTakenAtSourceEnum _$timelineItemTakenAtSourceEnum_import_ =
    const TimelineItemTakenAtSourceEnum._('import_');

TimelineItemTakenAtSourceEnum _$timelineItemTakenAtSourceEnumValueOf(
    String name) {
  switch (name) {
    case 'exif':
      return _$timelineItemTakenAtSourceEnum_exif;
    case 'file':
      return _$timelineItemTakenAtSourceEnum_file;
    case 'import_':
      return _$timelineItemTakenAtSourceEnum_import_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TimelineItemTakenAtSourceEnum>
    _$timelineItemTakenAtSourceEnumValues = BuiltSet<
        TimelineItemTakenAtSourceEnum>(const <TimelineItemTakenAtSourceEnum>[
  _$timelineItemTakenAtSourceEnum_exif,
  _$timelineItemTakenAtSourceEnum_file,
  _$timelineItemTakenAtSourceEnum_import_,
]);

Serializer<TimelineItemKindEnum> _$timelineItemKindEnumSerializer =
    _$TimelineItemKindEnumSerializer();
Serializer<TimelineItemTakenAtSourceEnum>
    _$timelineItemTakenAtSourceEnumSerializer =
    _$TimelineItemTakenAtSourceEnumSerializer();

class _$TimelineItemKindEnumSerializer
    implements PrimitiveSerializer<TimelineItemKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'image': 'image',
    'video': 'video',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'image': 'image',
    'video': 'video',
  };

  @override
  final Iterable<Type> types = const <Type>[TimelineItemKindEnum];
  @override
  final String wireName = 'TimelineItemKindEnum';

  @override
  Object serialize(Serializers serializers, TimelineItemKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TimelineItemKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TimelineItemKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$TimelineItemTakenAtSourceEnumSerializer
    implements PrimitiveSerializer<TimelineItemTakenAtSourceEnum> {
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
  final Iterable<Type> types = const <Type>[TimelineItemTakenAtSourceEnum];
  @override
  final String wireName = 'TimelineItemTakenAtSourceEnum';

  @override
  Object serialize(
          Serializers serializers, TimelineItemTakenAtSourceEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TimelineItemTakenAtSourceEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TimelineItemTakenAtSourceEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$TimelineItem extends TimelineItem {
  @override
  final String id;
  @override
  final String ownerId;
  @override
  final TimelineItemKindEnum kind;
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
  final TimelineItemTakenAtSourceEnum takenAtSource;
  @override
  final bool isTrashed;
  @override
  final bool isArchived;
  @override
  final bool isFavorite;
  @override
  final bool isReady;
  @override
  final int width;
  @override
  final int height;
  @override
  final int? durationMs;
  @override
  final String? blurhash;
  @override
  final String? livePhotoVideoId;

  factory _$TimelineItem([void Function(TimelineItemBuilder)? updates]) =>
      (TimelineItemBuilder()..update(updates))._build();

  _$TimelineItem._(
      {required this.id,
      required this.ownerId,
      required this.kind,
      required this.originalFilename,
      required this.fileSize,
      required this.mimeType,
      required this.checksum,
      required this.createdAt,
      required this.takenAt,
      required this.takenAtSource,
      required this.isTrashed,
      required this.isArchived,
      required this.isFavorite,
      required this.isReady,
      required this.width,
      required this.height,
      this.durationMs,
      this.blurhash,
      this.livePhotoVideoId})
      : super._();
  @override
  TimelineItem rebuild(void Function(TimelineItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TimelineItemBuilder toBuilder() => TimelineItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TimelineItem &&
        id == other.id &&
        ownerId == other.ownerId &&
        kind == other.kind &&
        originalFilename == other.originalFilename &&
        fileSize == other.fileSize &&
        mimeType == other.mimeType &&
        checksum == other.checksum &&
        createdAt == other.createdAt &&
        takenAt == other.takenAt &&
        takenAtSource == other.takenAtSource &&
        isTrashed == other.isTrashed &&
        isArchived == other.isArchived &&
        isFavorite == other.isFavorite &&
        isReady == other.isReady &&
        width == other.width &&
        height == other.height &&
        durationMs == other.durationMs &&
        blurhash == other.blurhash &&
        livePhotoVideoId == other.livePhotoVideoId;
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
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, takenAt.hashCode);
    _$hash = $jc(_$hash, takenAtSource.hashCode);
    _$hash = $jc(_$hash, isTrashed.hashCode);
    _$hash = $jc(_$hash, isArchived.hashCode);
    _$hash = $jc(_$hash, isFavorite.hashCode);
    _$hash = $jc(_$hash, isReady.hashCode);
    _$hash = $jc(_$hash, width.hashCode);
    _$hash = $jc(_$hash, height.hashCode);
    _$hash = $jc(_$hash, durationMs.hashCode);
    _$hash = $jc(_$hash, blurhash.hashCode);
    _$hash = $jc(_$hash, livePhotoVideoId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TimelineItem')
          ..add('id', id)
          ..add('ownerId', ownerId)
          ..add('kind', kind)
          ..add('originalFilename', originalFilename)
          ..add('fileSize', fileSize)
          ..add('mimeType', mimeType)
          ..add('checksum', checksum)
          ..add('createdAt', createdAt)
          ..add('takenAt', takenAt)
          ..add('takenAtSource', takenAtSource)
          ..add('isTrashed', isTrashed)
          ..add('isArchived', isArchived)
          ..add('isFavorite', isFavorite)
          ..add('isReady', isReady)
          ..add('width', width)
          ..add('height', height)
          ..add('durationMs', durationMs)
          ..add('blurhash', blurhash)
          ..add('livePhotoVideoId', livePhotoVideoId))
        .toString();
  }
}

class TimelineItemBuilder
    implements Builder<TimelineItem, TimelineItemBuilder> {
  _$TimelineItem? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _ownerId;
  String? get ownerId => _$this._ownerId;
  set ownerId(String? ownerId) => _$this._ownerId = ownerId;

  TimelineItemKindEnum? _kind;
  TimelineItemKindEnum? get kind => _$this._kind;
  set kind(TimelineItemKindEnum? kind) => _$this._kind = kind;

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

  TimelineItemTakenAtSourceEnum? _takenAtSource;
  TimelineItemTakenAtSourceEnum? get takenAtSource => _$this._takenAtSource;
  set takenAtSource(TimelineItemTakenAtSourceEnum? takenAtSource) =>
      _$this._takenAtSource = takenAtSource;

  bool? _isTrashed;
  bool? get isTrashed => _$this._isTrashed;
  set isTrashed(bool? isTrashed) => _$this._isTrashed = isTrashed;

  bool? _isArchived;
  bool? get isArchived => _$this._isArchived;
  set isArchived(bool? isArchived) => _$this._isArchived = isArchived;

  bool? _isFavorite;
  bool? get isFavorite => _$this._isFavorite;
  set isFavorite(bool? isFavorite) => _$this._isFavorite = isFavorite;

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

  TimelineItemBuilder() {
    TimelineItem._defaults(this);
  }

  TimelineItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _ownerId = $v.ownerId;
      _kind = $v.kind;
      _originalFilename = $v.originalFilename;
      _fileSize = $v.fileSize;
      _mimeType = $v.mimeType;
      _checksum = $v.checksum;
      _createdAt = $v.createdAt;
      _takenAt = $v.takenAt;
      _takenAtSource = $v.takenAtSource;
      _isTrashed = $v.isTrashed;
      _isArchived = $v.isArchived;
      _isFavorite = $v.isFavorite;
      _isReady = $v.isReady;
      _width = $v.width;
      _height = $v.height;
      _durationMs = $v.durationMs;
      _blurhash = $v.blurhash;
      _livePhotoVideoId = $v.livePhotoVideoId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TimelineItem other) {
    _$v = other as _$TimelineItem;
  }

  @override
  void update(void Function(TimelineItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TimelineItem build() => _build();

  _$TimelineItem _build() {
    final _$result = _$v ??
        _$TimelineItem._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'TimelineItem', 'id'),
          ownerId: BuiltValueNullFieldError.checkNotNull(
              ownerId, r'TimelineItem', 'ownerId'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'TimelineItem', 'kind'),
          originalFilename: BuiltValueNullFieldError.checkNotNull(
              originalFilename, r'TimelineItem', 'originalFilename'),
          fileSize: BuiltValueNullFieldError.checkNotNull(
              fileSize, r'TimelineItem', 'fileSize'),
          mimeType: BuiltValueNullFieldError.checkNotNull(
              mimeType, r'TimelineItem', 'mimeType'),
          checksum: BuiltValueNullFieldError.checkNotNull(
              checksum, r'TimelineItem', 'checksum'),
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'TimelineItem', 'createdAt'),
          takenAt: BuiltValueNullFieldError.checkNotNull(
              takenAt, r'TimelineItem', 'takenAt'),
          takenAtSource: BuiltValueNullFieldError.checkNotNull(
              takenAtSource, r'TimelineItem', 'takenAtSource'),
          isTrashed: BuiltValueNullFieldError.checkNotNull(
              isTrashed, r'TimelineItem', 'isTrashed'),
          isArchived: BuiltValueNullFieldError.checkNotNull(
              isArchived, r'TimelineItem', 'isArchived'),
          isFavorite: BuiltValueNullFieldError.checkNotNull(
              isFavorite, r'TimelineItem', 'isFavorite'),
          isReady: BuiltValueNullFieldError.checkNotNull(
              isReady, r'TimelineItem', 'isReady'),
          width: BuiltValueNullFieldError.checkNotNull(
              width, r'TimelineItem', 'width'),
          height: BuiltValueNullFieldError.checkNotNull(
              height, r'TimelineItem', 'height'),
          durationMs: durationMs,
          blurhash: blurhash,
          livePhotoVideoId: livePhotoVideoId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
