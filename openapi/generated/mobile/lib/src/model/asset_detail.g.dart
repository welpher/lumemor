// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_detail.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AssetDetailKindEnum _$assetDetailKindEnum_image =
    const AssetDetailKindEnum._('image');
const AssetDetailKindEnum _$assetDetailKindEnum_video =
    const AssetDetailKindEnum._('video');

AssetDetailKindEnum _$assetDetailKindEnumValueOf(String name) {
  switch (name) {
    case 'image':
      return _$assetDetailKindEnum_image;
    case 'video':
      return _$assetDetailKindEnum_video;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AssetDetailKindEnum> _$assetDetailKindEnumValues =
    BuiltSet<AssetDetailKindEnum>(const <AssetDetailKindEnum>[
  _$assetDetailKindEnum_image,
  _$assetDetailKindEnum_video,
]);

const AssetDetailTakenAtSourceEnum _$assetDetailTakenAtSourceEnum_exif =
    const AssetDetailTakenAtSourceEnum._('exif');
const AssetDetailTakenAtSourceEnum _$assetDetailTakenAtSourceEnum_file =
    const AssetDetailTakenAtSourceEnum._('file');
const AssetDetailTakenAtSourceEnum _$assetDetailTakenAtSourceEnum_import_ =
    const AssetDetailTakenAtSourceEnum._('import_');

AssetDetailTakenAtSourceEnum _$assetDetailTakenAtSourceEnumValueOf(
    String name) {
  switch (name) {
    case 'exif':
      return _$assetDetailTakenAtSourceEnum_exif;
    case 'file':
      return _$assetDetailTakenAtSourceEnum_file;
    case 'import_':
      return _$assetDetailTakenAtSourceEnum_import_;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AssetDetailTakenAtSourceEnum>
    _$assetDetailTakenAtSourceEnumValues =
    BuiltSet<AssetDetailTakenAtSourceEnum>(const <AssetDetailTakenAtSourceEnum>[
  _$assetDetailTakenAtSourceEnum_exif,
  _$assetDetailTakenAtSourceEnum_file,
  _$assetDetailTakenAtSourceEnum_import_,
]);

Serializer<AssetDetailKindEnum> _$assetDetailKindEnumSerializer =
    _$AssetDetailKindEnumSerializer();
Serializer<AssetDetailTakenAtSourceEnum>
    _$assetDetailTakenAtSourceEnumSerializer =
    _$AssetDetailTakenAtSourceEnumSerializer();

class _$AssetDetailKindEnumSerializer
    implements PrimitiveSerializer<AssetDetailKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'image': 'image',
    'video': 'video',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'image': 'image',
    'video': 'video',
  };

  @override
  final Iterable<Type> types = const <Type>[AssetDetailKindEnum];
  @override
  final String wireName = 'AssetDetailKindEnum';

  @override
  Object serialize(Serializers serializers, AssetDetailKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AssetDetailKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AssetDetailKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AssetDetailTakenAtSourceEnumSerializer
    implements PrimitiveSerializer<AssetDetailTakenAtSourceEnum> {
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
  final Iterable<Type> types = const <Type>[AssetDetailTakenAtSourceEnum];
  @override
  final String wireName = 'AssetDetailTakenAtSourceEnum';

  @override
  Object serialize(Serializers serializers, AssetDetailTakenAtSourceEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AssetDetailTakenAtSourceEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AssetDetailTakenAtSourceEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AssetDetail extends AssetDetail {
  @override
  final String id;
  @override
  final String ownerId;
  @override
  final AssetDetailKindEnum kind;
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
  final AssetDetailTakenAtSourceEnum takenAtSource;
  @override
  final String? takenAtZone;
  @override
  final bool isTrashed;
  @override
  final bool isArchived;
  @override
  final String description;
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
  final int contentCopies;
  @override
  final bool metadataSupported;
  @override
  final bool metadataWritable;
  @override
  final String? livePhotoVideoId;
  @override
  final ExifSummary exif;
  @override
  final AssetCoordinates? location;
  @override
  final String? path;
  @override
  final BuiltList<AssetFaceSummary> faces;
  @override
  final BuiltList<AssetTagSummary> tags;
  @override
  final BuiltList<AssetAlbumRef> albums;
  @override
  final AssetPlaceRef? place;

  factory _$AssetDetail([void Function(AssetDetailBuilder)? updates]) =>
      (AssetDetailBuilder()..update(updates))._build();

  _$AssetDetail._(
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
      this.takenAtZone,
      required this.isTrashed,
      required this.isArchived,
      required this.description,
      required this.isReady,
      this.width,
      this.height,
      this.durationMs,
      this.blurhash,
      required this.contentCopies,
      required this.metadataSupported,
      required this.metadataWritable,
      this.livePhotoVideoId,
      required this.exif,
      this.location,
      this.path,
      required this.faces,
      required this.tags,
      required this.albums,
      this.place})
      : super._();
  @override
  AssetDetail rebuild(void Function(AssetDetailBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetDetailBuilder toBuilder() => AssetDetailBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetDetail &&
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
        takenAtZone == other.takenAtZone &&
        isTrashed == other.isTrashed &&
        isArchived == other.isArchived &&
        description == other.description &&
        isReady == other.isReady &&
        width == other.width &&
        height == other.height &&
        durationMs == other.durationMs &&
        blurhash == other.blurhash &&
        contentCopies == other.contentCopies &&
        metadataSupported == other.metadataSupported &&
        metadataWritable == other.metadataWritable &&
        livePhotoVideoId == other.livePhotoVideoId &&
        exif == other.exif &&
        location == other.location &&
        path == other.path &&
        faces == other.faces &&
        tags == other.tags &&
        albums == other.albums &&
        place == other.place;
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
    _$hash = $jc(_$hash, takenAtZone.hashCode);
    _$hash = $jc(_$hash, isTrashed.hashCode);
    _$hash = $jc(_$hash, isArchived.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, isReady.hashCode);
    _$hash = $jc(_$hash, width.hashCode);
    _$hash = $jc(_$hash, height.hashCode);
    _$hash = $jc(_$hash, durationMs.hashCode);
    _$hash = $jc(_$hash, blurhash.hashCode);
    _$hash = $jc(_$hash, contentCopies.hashCode);
    _$hash = $jc(_$hash, metadataSupported.hashCode);
    _$hash = $jc(_$hash, metadataWritable.hashCode);
    _$hash = $jc(_$hash, livePhotoVideoId.hashCode);
    _$hash = $jc(_$hash, exif.hashCode);
    _$hash = $jc(_$hash, location.hashCode);
    _$hash = $jc(_$hash, path.hashCode);
    _$hash = $jc(_$hash, faces.hashCode);
    _$hash = $jc(_$hash, tags.hashCode);
    _$hash = $jc(_$hash, albums.hashCode);
    _$hash = $jc(_$hash, place.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetDetail')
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
          ..add('takenAtZone', takenAtZone)
          ..add('isTrashed', isTrashed)
          ..add('isArchived', isArchived)
          ..add('description', description)
          ..add('isReady', isReady)
          ..add('width', width)
          ..add('height', height)
          ..add('durationMs', durationMs)
          ..add('blurhash', blurhash)
          ..add('contentCopies', contentCopies)
          ..add('metadataSupported', metadataSupported)
          ..add('metadataWritable', metadataWritable)
          ..add('livePhotoVideoId', livePhotoVideoId)
          ..add('exif', exif)
          ..add('location', location)
          ..add('path', path)
          ..add('faces', faces)
          ..add('tags', tags)
          ..add('albums', albums)
          ..add('place', place))
        .toString();
  }
}

class AssetDetailBuilder implements Builder<AssetDetail, AssetDetailBuilder> {
  _$AssetDetail? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _ownerId;
  String? get ownerId => _$this._ownerId;
  set ownerId(String? ownerId) => _$this._ownerId = ownerId;

  AssetDetailKindEnum? _kind;
  AssetDetailKindEnum? get kind => _$this._kind;
  set kind(AssetDetailKindEnum? kind) => _$this._kind = kind;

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

  AssetDetailTakenAtSourceEnum? _takenAtSource;
  AssetDetailTakenAtSourceEnum? get takenAtSource => _$this._takenAtSource;
  set takenAtSource(AssetDetailTakenAtSourceEnum? takenAtSource) =>
      _$this._takenAtSource = takenAtSource;

  String? _takenAtZone;
  String? get takenAtZone => _$this._takenAtZone;
  set takenAtZone(String? takenAtZone) => _$this._takenAtZone = takenAtZone;

  bool? _isTrashed;
  bool? get isTrashed => _$this._isTrashed;
  set isTrashed(bool? isTrashed) => _$this._isTrashed = isTrashed;

  bool? _isArchived;
  bool? get isArchived => _$this._isArchived;
  set isArchived(bool? isArchived) => _$this._isArchived = isArchived;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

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

  int? _contentCopies;
  int? get contentCopies => _$this._contentCopies;
  set contentCopies(int? contentCopies) =>
      _$this._contentCopies = contentCopies;

  bool? _metadataSupported;
  bool? get metadataSupported => _$this._metadataSupported;
  set metadataSupported(bool? metadataSupported) =>
      _$this._metadataSupported = metadataSupported;

  bool? _metadataWritable;
  bool? get metadataWritable => _$this._metadataWritable;
  set metadataWritable(bool? metadataWritable) =>
      _$this._metadataWritable = metadataWritable;

  String? _livePhotoVideoId;
  String? get livePhotoVideoId => _$this._livePhotoVideoId;
  set livePhotoVideoId(String? livePhotoVideoId) =>
      _$this._livePhotoVideoId = livePhotoVideoId;

  ExifSummaryBuilder? _exif;
  ExifSummaryBuilder get exif => _$this._exif ??= ExifSummaryBuilder();
  set exif(ExifSummaryBuilder? exif) => _$this._exif = exif;

  AssetCoordinatesBuilder? _location;
  AssetCoordinatesBuilder get location =>
      _$this._location ??= AssetCoordinatesBuilder();
  set location(AssetCoordinatesBuilder? location) =>
      _$this._location = location;

  String? _path;
  String? get path => _$this._path;
  set path(String? path) => _$this._path = path;

  ListBuilder<AssetFaceSummary>? _faces;
  ListBuilder<AssetFaceSummary> get faces =>
      _$this._faces ??= ListBuilder<AssetFaceSummary>();
  set faces(ListBuilder<AssetFaceSummary>? faces) => _$this._faces = faces;

  ListBuilder<AssetTagSummary>? _tags;
  ListBuilder<AssetTagSummary> get tags =>
      _$this._tags ??= ListBuilder<AssetTagSummary>();
  set tags(ListBuilder<AssetTagSummary>? tags) => _$this._tags = tags;

  ListBuilder<AssetAlbumRef>? _albums;
  ListBuilder<AssetAlbumRef> get albums =>
      _$this._albums ??= ListBuilder<AssetAlbumRef>();
  set albums(ListBuilder<AssetAlbumRef>? albums) => _$this._albums = albums;

  AssetPlaceRefBuilder? _place;
  AssetPlaceRefBuilder get place => _$this._place ??= AssetPlaceRefBuilder();
  set place(AssetPlaceRefBuilder? place) => _$this._place = place;

  AssetDetailBuilder() {
    AssetDetail._defaults(this);
  }

  AssetDetailBuilder get _$this {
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
      _takenAtZone = $v.takenAtZone;
      _isTrashed = $v.isTrashed;
      _isArchived = $v.isArchived;
      _description = $v.description;
      _isReady = $v.isReady;
      _width = $v.width;
      _height = $v.height;
      _durationMs = $v.durationMs;
      _blurhash = $v.blurhash;
      _contentCopies = $v.contentCopies;
      _metadataSupported = $v.metadataSupported;
      _metadataWritable = $v.metadataWritable;
      _livePhotoVideoId = $v.livePhotoVideoId;
      _exif = $v.exif.toBuilder();
      _location = $v.location?.toBuilder();
      _path = $v.path;
      _faces = $v.faces.toBuilder();
      _tags = $v.tags.toBuilder();
      _albums = $v.albums.toBuilder();
      _place = $v.place?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetDetail other) {
    _$v = other as _$AssetDetail;
  }

  @override
  void update(void Function(AssetDetailBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetDetail build() => _build();

  _$AssetDetail _build() {
    _$AssetDetail _$result;
    try {
      _$result = _$v ??
          _$AssetDetail._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'AssetDetail', 'id'),
            ownerId: BuiltValueNullFieldError.checkNotNull(
                ownerId, r'AssetDetail', 'ownerId'),
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'AssetDetail', 'kind'),
            originalFilename: BuiltValueNullFieldError.checkNotNull(
                originalFilename, r'AssetDetail', 'originalFilename'),
            fileSize: BuiltValueNullFieldError.checkNotNull(
                fileSize, r'AssetDetail', 'fileSize'),
            mimeType: BuiltValueNullFieldError.checkNotNull(
                mimeType, r'AssetDetail', 'mimeType'),
            checksum: BuiltValueNullFieldError.checkNotNull(
                checksum, r'AssetDetail', 'checksum'),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'AssetDetail', 'createdAt'),
            takenAt: BuiltValueNullFieldError.checkNotNull(
                takenAt, r'AssetDetail', 'takenAt'),
            takenAtSource: BuiltValueNullFieldError.checkNotNull(
                takenAtSource, r'AssetDetail', 'takenAtSource'),
            takenAtZone: takenAtZone,
            isTrashed: BuiltValueNullFieldError.checkNotNull(
                isTrashed, r'AssetDetail', 'isTrashed'),
            isArchived: BuiltValueNullFieldError.checkNotNull(
                isArchived, r'AssetDetail', 'isArchived'),
            description: BuiltValueNullFieldError.checkNotNull(
                description, r'AssetDetail', 'description'),
            isReady: BuiltValueNullFieldError.checkNotNull(
                isReady, r'AssetDetail', 'isReady'),
            width: width,
            height: height,
            durationMs: durationMs,
            blurhash: blurhash,
            contentCopies: BuiltValueNullFieldError.checkNotNull(
                contentCopies, r'AssetDetail', 'contentCopies'),
            metadataSupported: BuiltValueNullFieldError.checkNotNull(
                metadataSupported, r'AssetDetail', 'metadataSupported'),
            metadataWritable: BuiltValueNullFieldError.checkNotNull(
                metadataWritable, r'AssetDetail', 'metadataWritable'),
            livePhotoVideoId: livePhotoVideoId,
            exif: exif.build(),
            location: _location?.build(),
            path: path,
            faces: faces.build(),
            tags: tags.build(),
            albums: albums.build(),
            place: _place?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'exif';
        exif.build();
        _$failedField = 'location';
        _location?.build();

        _$failedField = 'faces';
        faces.build();
        _$failedField = 'tags';
        tags.build();
        _$failedField = 'albums';
        albums.build();
        _$failedField = 'place';
        _place?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AssetDetail', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
