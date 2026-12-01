// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_item_asset.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AlbumItemAssetKindEnum _$albumItemAssetKindEnum_image =
    const AlbumItemAssetKindEnum._('image');
const AlbumItemAssetKindEnum _$albumItemAssetKindEnum_video =
    const AlbumItemAssetKindEnum._('video');

AlbumItemAssetKindEnum _$albumItemAssetKindEnumValueOf(String name) {
  switch (name) {
    case 'image':
      return _$albumItemAssetKindEnum_image;
    case 'video':
      return _$albumItemAssetKindEnum_video;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AlbumItemAssetKindEnum> _$albumItemAssetKindEnumValues =
    BuiltSet<AlbumItemAssetKindEnum>(const <AlbumItemAssetKindEnum>[
  _$albumItemAssetKindEnum_image,
  _$albumItemAssetKindEnum_video,
]);

Serializer<AlbumItemAssetKindEnum> _$albumItemAssetKindEnumSerializer =
    _$AlbumItemAssetKindEnumSerializer();

class _$AlbumItemAssetKindEnumSerializer
    implements PrimitiveSerializer<AlbumItemAssetKindEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'image': 'image',
    'video': 'video',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'image': 'image',
    'video': 'video',
  };

  @override
  final Iterable<Type> types = const <Type>[AlbumItemAssetKindEnum];
  @override
  final String wireName = 'AlbumItemAssetKindEnum';

  @override
  Object serialize(Serializers serializers, AlbumItemAssetKindEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AlbumItemAssetKindEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AlbumItemAssetKindEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AlbumItemAsset extends AlbumItemAsset {
  @override
  final DateTime takenAt;
  @override
  final String originalFilename;
  @override
  final AlbumItemAssetKindEnum kind;
  @override
  final String thumbnail;

  factory _$AlbumItemAsset([void Function(AlbumItemAssetBuilder)? updates]) =>
      (AlbumItemAssetBuilder()..update(updates))._build();

  _$AlbumItemAsset._(
      {required this.takenAt,
      required this.originalFilename,
      required this.kind,
      required this.thumbnail})
      : super._();
  @override
  AlbumItemAsset rebuild(void Function(AlbumItemAssetBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumItemAssetBuilder toBuilder() => AlbumItemAssetBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumItemAsset &&
        takenAt == other.takenAt &&
        originalFilename == other.originalFilename &&
        kind == other.kind &&
        thumbnail == other.thumbnail;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, takenAt.hashCode);
    _$hash = $jc(_$hash, originalFilename.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, thumbnail.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumItemAsset')
          ..add('takenAt', takenAt)
          ..add('originalFilename', originalFilename)
          ..add('kind', kind)
          ..add('thumbnail', thumbnail))
        .toString();
  }
}

class AlbumItemAssetBuilder
    implements Builder<AlbumItemAsset, AlbumItemAssetBuilder> {
  _$AlbumItemAsset? _$v;

  DateTime? _takenAt;
  DateTime? get takenAt => _$this._takenAt;
  set takenAt(DateTime? takenAt) => _$this._takenAt = takenAt;

  String? _originalFilename;
  String? get originalFilename => _$this._originalFilename;
  set originalFilename(String? originalFilename) =>
      _$this._originalFilename = originalFilename;

  AlbumItemAssetKindEnum? _kind;
  AlbumItemAssetKindEnum? get kind => _$this._kind;
  set kind(AlbumItemAssetKindEnum? kind) => _$this._kind = kind;

  String? _thumbnail;
  String? get thumbnail => _$this._thumbnail;
  set thumbnail(String? thumbnail) => _$this._thumbnail = thumbnail;

  AlbumItemAssetBuilder() {
    AlbumItemAsset._defaults(this);
  }

  AlbumItemAssetBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _takenAt = $v.takenAt;
      _originalFilename = $v.originalFilename;
      _kind = $v.kind;
      _thumbnail = $v.thumbnail;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumItemAsset other) {
    _$v = other as _$AlbumItemAsset;
  }

  @override
  void update(void Function(AlbumItemAssetBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumItemAsset build() => _build();

  _$AlbumItemAsset _build() {
    final _$result = _$v ??
        _$AlbumItemAsset._(
          takenAt: BuiltValueNullFieldError.checkNotNull(
              takenAt, r'AlbumItemAsset', 'takenAt'),
          originalFilename: BuiltValueNullFieldError.checkNotNull(
              originalFilename, r'AlbumItemAsset', 'originalFilename'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'AlbumItemAsset', 'kind'),
          thumbnail: BuiltValueNullFieldError.checkNotNull(
              thumbnail, r'AlbumItemAsset', 'thumbnail'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
