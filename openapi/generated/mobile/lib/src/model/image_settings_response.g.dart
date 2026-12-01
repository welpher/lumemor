// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_settings_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ImageSettingsResponseTileSizeEnum
    _$imageSettingsResponseTileSizeEnum_number250 =
    const ImageSettingsResponseTileSizeEnum._('number250');
const ImageSettingsResponseTileSizeEnum
    _$imageSettingsResponseTileSizeEnum_number320 =
    const ImageSettingsResponseTileSizeEnum._('number320');

ImageSettingsResponseTileSizeEnum _$imageSettingsResponseTileSizeEnumValueOf(
    String name) {
  switch (name) {
    case 'number250':
      return _$imageSettingsResponseTileSizeEnum_number250;
    case 'number320':
      return _$imageSettingsResponseTileSizeEnum_number320;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ImageSettingsResponseTileSizeEnum>
    _$imageSettingsResponseTileSizeEnumValues = BuiltSet<
        ImageSettingsResponseTileSizeEnum>(const <ImageSettingsResponseTileSizeEnum>[
  _$imageSettingsResponseTileSizeEnum_number250,
  _$imageSettingsResponseTileSizeEnum_number320,
]);

const ImageSettingsResponsePreviewSizeEnum
    _$imageSettingsResponsePreviewSizeEnum_number1080 =
    const ImageSettingsResponsePreviewSizeEnum._('number1080');
const ImageSettingsResponsePreviewSizeEnum
    _$imageSettingsResponsePreviewSizeEnum_number1440 =
    const ImageSettingsResponsePreviewSizeEnum._('number1440');
const ImageSettingsResponsePreviewSizeEnum
    _$imageSettingsResponsePreviewSizeEnum_number2048 =
    const ImageSettingsResponsePreviewSizeEnum._('number2048');

ImageSettingsResponsePreviewSizeEnum
    _$imageSettingsResponsePreviewSizeEnumValueOf(String name) {
  switch (name) {
    case 'number1080':
      return _$imageSettingsResponsePreviewSizeEnum_number1080;
    case 'number1440':
      return _$imageSettingsResponsePreviewSizeEnum_number1440;
    case 'number2048':
      return _$imageSettingsResponsePreviewSizeEnum_number2048;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ImageSettingsResponsePreviewSizeEnum>
    _$imageSettingsResponsePreviewSizeEnumValues = BuiltSet<
        ImageSettingsResponsePreviewSizeEnum>(const <ImageSettingsResponsePreviewSizeEnum>[
  _$imageSettingsResponsePreviewSizeEnum_number1080,
  _$imageSettingsResponsePreviewSizeEnum_number1440,
  _$imageSettingsResponsePreviewSizeEnum_number2048,
]);

Serializer<ImageSettingsResponseTileSizeEnum>
    _$imageSettingsResponseTileSizeEnumSerializer =
    _$ImageSettingsResponseTileSizeEnumSerializer();
Serializer<ImageSettingsResponsePreviewSizeEnum>
    _$imageSettingsResponsePreviewSizeEnumSerializer =
    _$ImageSettingsResponsePreviewSizeEnumSerializer();

class _$ImageSettingsResponseTileSizeEnumSerializer
    implements PrimitiveSerializer<ImageSettingsResponseTileSizeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'number250': 250,
    'number320': 320,
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    250: 'number250',
    320: 'number320',
  };

  @override
  final Iterable<Type> types = const <Type>[ImageSettingsResponseTileSizeEnum];
  @override
  final String wireName = 'ImageSettingsResponseTileSizeEnum';

  @override
  Object serialize(
          Serializers serializers, ImageSettingsResponseTileSizeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ImageSettingsResponseTileSizeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ImageSettingsResponseTileSizeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ImageSettingsResponsePreviewSizeEnumSerializer
    implements PrimitiveSerializer<ImageSettingsResponsePreviewSizeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'number1080': 1080,
    'number1440': 1440,
    'number2048': 2048,
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    1080: 'number1080',
    1440: 'number1440',
    2048: 'number2048',
  };

  @override
  final Iterable<Type> types = const <Type>[
    ImageSettingsResponsePreviewSizeEnum
  ];
  @override
  final String wireName = 'ImageSettingsResponsePreviewSizeEnum';

  @override
  Object serialize(
          Serializers serializers, ImageSettingsResponsePreviewSizeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ImageSettingsResponsePreviewSizeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ImageSettingsResponsePreviewSizeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ImageSettingsResponse extends ImageSettingsResponse {
  @override
  final ImageSettingsResponseTileSizeEnum tileSize;
  @override
  final ImageSettingsResponsePreviewSizeEnum previewSize;
  @override
  final DerivativeFormat format;
  @override
  final bool fullSize;
  @override
  final bool rawEmbedded;

  factory _$ImageSettingsResponse(
          [void Function(ImageSettingsResponseBuilder)? updates]) =>
      (ImageSettingsResponseBuilder()..update(updates))._build();

  _$ImageSettingsResponse._(
      {required this.tileSize,
      required this.previewSize,
      required this.format,
      required this.fullSize,
      required this.rawEmbedded})
      : super._();
  @override
  ImageSettingsResponse rebuild(
          void Function(ImageSettingsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ImageSettingsResponseBuilder toBuilder() =>
      ImageSettingsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImageSettingsResponse &&
        tileSize == other.tileSize &&
        previewSize == other.previewSize &&
        format == other.format &&
        fullSize == other.fullSize &&
        rawEmbedded == other.rawEmbedded;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, tileSize.hashCode);
    _$hash = $jc(_$hash, previewSize.hashCode);
    _$hash = $jc(_$hash, format.hashCode);
    _$hash = $jc(_$hash, fullSize.hashCode);
    _$hash = $jc(_$hash, rawEmbedded.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ImageSettingsResponse')
          ..add('tileSize', tileSize)
          ..add('previewSize', previewSize)
          ..add('format', format)
          ..add('fullSize', fullSize)
          ..add('rawEmbedded', rawEmbedded))
        .toString();
  }
}

class ImageSettingsResponseBuilder
    implements Builder<ImageSettingsResponse, ImageSettingsResponseBuilder> {
  _$ImageSettingsResponse? _$v;

  ImageSettingsResponseTileSizeEnum? _tileSize;
  ImageSettingsResponseTileSizeEnum? get tileSize => _$this._tileSize;
  set tileSize(ImageSettingsResponseTileSizeEnum? tileSize) =>
      _$this._tileSize = tileSize;

  ImageSettingsResponsePreviewSizeEnum? _previewSize;
  ImageSettingsResponsePreviewSizeEnum? get previewSize => _$this._previewSize;
  set previewSize(ImageSettingsResponsePreviewSizeEnum? previewSize) =>
      _$this._previewSize = previewSize;

  DerivativeFormat? _format;
  DerivativeFormat? get format => _$this._format;
  set format(DerivativeFormat? format) => _$this._format = format;

  bool? _fullSize;
  bool? get fullSize => _$this._fullSize;
  set fullSize(bool? fullSize) => _$this._fullSize = fullSize;

  bool? _rawEmbedded;
  bool? get rawEmbedded => _$this._rawEmbedded;
  set rawEmbedded(bool? rawEmbedded) => _$this._rawEmbedded = rawEmbedded;

  ImageSettingsResponseBuilder() {
    ImageSettingsResponse._defaults(this);
  }

  ImageSettingsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _tileSize = $v.tileSize;
      _previewSize = $v.previewSize;
      _format = $v.format;
      _fullSize = $v.fullSize;
      _rawEmbedded = $v.rawEmbedded;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ImageSettingsResponse other) {
    _$v = other as _$ImageSettingsResponse;
  }

  @override
  void update(void Function(ImageSettingsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImageSettingsResponse build() => _build();

  _$ImageSettingsResponse _build() {
    final _$result = _$v ??
        _$ImageSettingsResponse._(
          tileSize: BuiltValueNullFieldError.checkNotNull(
              tileSize, r'ImageSettingsResponse', 'tileSize'),
          previewSize: BuiltValueNullFieldError.checkNotNull(
              previewSize, r'ImageSettingsResponse', 'previewSize'),
          format: BuiltValueNullFieldError.checkNotNull(
              format, r'ImageSettingsResponse', 'format'),
          fullSize: BuiltValueNullFieldError.checkNotNull(
              fullSize, r'ImageSettingsResponse', 'fullSize'),
          rawEmbedded: BuiltValueNullFieldError.checkNotNull(
              rawEmbedded, r'ImageSettingsResponse', 'rawEmbedded'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
