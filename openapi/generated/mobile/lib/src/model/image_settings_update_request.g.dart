// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_settings_update_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ImageSettingsUpdateRequestTileSizeEnum
    _$imageSettingsUpdateRequestTileSizeEnum_number250 =
    const ImageSettingsUpdateRequestTileSizeEnum._('number250');
const ImageSettingsUpdateRequestTileSizeEnum
    _$imageSettingsUpdateRequestTileSizeEnum_number320 =
    const ImageSettingsUpdateRequestTileSizeEnum._('number320');

ImageSettingsUpdateRequestTileSizeEnum
    _$imageSettingsUpdateRequestTileSizeEnumValueOf(String name) {
  switch (name) {
    case 'number250':
      return _$imageSettingsUpdateRequestTileSizeEnum_number250;
    case 'number320':
      return _$imageSettingsUpdateRequestTileSizeEnum_number320;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ImageSettingsUpdateRequestTileSizeEnum>
    _$imageSettingsUpdateRequestTileSizeEnumValues = BuiltSet<
        ImageSettingsUpdateRequestTileSizeEnum>(const <ImageSettingsUpdateRequestTileSizeEnum>[
  _$imageSettingsUpdateRequestTileSizeEnum_number250,
  _$imageSettingsUpdateRequestTileSizeEnum_number320,
]);

const ImageSettingsUpdateRequestPreviewSizeEnum
    _$imageSettingsUpdateRequestPreviewSizeEnum_number1080 =
    const ImageSettingsUpdateRequestPreviewSizeEnum._('number1080');
const ImageSettingsUpdateRequestPreviewSizeEnum
    _$imageSettingsUpdateRequestPreviewSizeEnum_number1440 =
    const ImageSettingsUpdateRequestPreviewSizeEnum._('number1440');
const ImageSettingsUpdateRequestPreviewSizeEnum
    _$imageSettingsUpdateRequestPreviewSizeEnum_number2048 =
    const ImageSettingsUpdateRequestPreviewSizeEnum._('number2048');

ImageSettingsUpdateRequestPreviewSizeEnum
    _$imageSettingsUpdateRequestPreviewSizeEnumValueOf(String name) {
  switch (name) {
    case 'number1080':
      return _$imageSettingsUpdateRequestPreviewSizeEnum_number1080;
    case 'number1440':
      return _$imageSettingsUpdateRequestPreviewSizeEnum_number1440;
    case 'number2048':
      return _$imageSettingsUpdateRequestPreviewSizeEnum_number2048;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ImageSettingsUpdateRequestPreviewSizeEnum>
    _$imageSettingsUpdateRequestPreviewSizeEnumValues = BuiltSet<
        ImageSettingsUpdateRequestPreviewSizeEnum>(const <ImageSettingsUpdateRequestPreviewSizeEnum>[
  _$imageSettingsUpdateRequestPreviewSizeEnum_number1080,
  _$imageSettingsUpdateRequestPreviewSizeEnum_number1440,
  _$imageSettingsUpdateRequestPreviewSizeEnum_number2048,
]);

Serializer<ImageSettingsUpdateRequestTileSizeEnum>
    _$imageSettingsUpdateRequestTileSizeEnumSerializer =
    _$ImageSettingsUpdateRequestTileSizeEnumSerializer();
Serializer<ImageSettingsUpdateRequestPreviewSizeEnum>
    _$imageSettingsUpdateRequestPreviewSizeEnumSerializer =
    _$ImageSettingsUpdateRequestPreviewSizeEnumSerializer();

class _$ImageSettingsUpdateRequestTileSizeEnumSerializer
    implements PrimitiveSerializer<ImageSettingsUpdateRequestTileSizeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'number250': 250,
    'number320': 320,
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    250: 'number250',
    320: 'number320',
  };

  @override
  final Iterable<Type> types = const <Type>[
    ImageSettingsUpdateRequestTileSizeEnum
  ];
  @override
  final String wireName = 'ImageSettingsUpdateRequestTileSizeEnum';

  @override
  Object serialize(Serializers serializers,
          ImageSettingsUpdateRequestTileSizeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ImageSettingsUpdateRequestTileSizeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ImageSettingsUpdateRequestTileSizeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ImageSettingsUpdateRequestPreviewSizeEnumSerializer
    implements PrimitiveSerializer<ImageSettingsUpdateRequestPreviewSizeEnum> {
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
    ImageSettingsUpdateRequestPreviewSizeEnum
  ];
  @override
  final String wireName = 'ImageSettingsUpdateRequestPreviewSizeEnum';

  @override
  Object serialize(Serializers serializers,
          ImageSettingsUpdateRequestPreviewSizeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ImageSettingsUpdateRequestPreviewSizeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ImageSettingsUpdateRequestPreviewSizeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ImageSettingsUpdateRequest extends ImageSettingsUpdateRequest {
  @override
  final ImageSettingsUpdateRequestTileSizeEnum tileSize;
  @override
  final ImageSettingsUpdateRequestPreviewSizeEnum previewSize;
  @override
  final DerivativeFormat format;
  @override
  final bool fullSize;
  @override
  final bool rawEmbedded;

  factory _$ImageSettingsUpdateRequest(
          [void Function(ImageSettingsUpdateRequestBuilder)? updates]) =>
      (ImageSettingsUpdateRequestBuilder()..update(updates))._build();

  _$ImageSettingsUpdateRequest._(
      {required this.tileSize,
      required this.previewSize,
      required this.format,
      required this.fullSize,
      required this.rawEmbedded})
      : super._();
  @override
  ImageSettingsUpdateRequest rebuild(
          void Function(ImageSettingsUpdateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ImageSettingsUpdateRequestBuilder toBuilder() =>
      ImageSettingsUpdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ImageSettingsUpdateRequest &&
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
    return (newBuiltValueToStringHelper(r'ImageSettingsUpdateRequest')
          ..add('tileSize', tileSize)
          ..add('previewSize', previewSize)
          ..add('format', format)
          ..add('fullSize', fullSize)
          ..add('rawEmbedded', rawEmbedded))
        .toString();
  }
}

class ImageSettingsUpdateRequestBuilder
    implements
        Builder<ImageSettingsUpdateRequest, ImageSettingsUpdateRequestBuilder> {
  _$ImageSettingsUpdateRequest? _$v;

  ImageSettingsUpdateRequestTileSizeEnum? _tileSize;
  ImageSettingsUpdateRequestTileSizeEnum? get tileSize => _$this._tileSize;
  set tileSize(ImageSettingsUpdateRequestTileSizeEnum? tileSize) =>
      _$this._tileSize = tileSize;

  ImageSettingsUpdateRequestPreviewSizeEnum? _previewSize;
  ImageSettingsUpdateRequestPreviewSizeEnum? get previewSize =>
      _$this._previewSize;
  set previewSize(ImageSettingsUpdateRequestPreviewSizeEnum? previewSize) =>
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

  ImageSettingsUpdateRequestBuilder() {
    ImageSettingsUpdateRequest._defaults(this);
  }

  ImageSettingsUpdateRequestBuilder get _$this {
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
  void replace(ImageSettingsUpdateRequest other) {
    _$v = other as _$ImageSettingsUpdateRequest;
  }

  @override
  void update(void Function(ImageSettingsUpdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ImageSettingsUpdateRequest build() => _build();

  _$ImageSettingsUpdateRequest _build() {
    final _$result = _$v ??
        _$ImageSettingsUpdateRequest._(
          tileSize: BuiltValueNullFieldError.checkNotNull(
              tileSize, r'ImageSettingsUpdateRequest', 'tileSize'),
          previewSize: BuiltValueNullFieldError.checkNotNull(
              previewSize, r'ImageSettingsUpdateRequest', 'previewSize'),
          format: BuiltValueNullFieldError.checkNotNull(
              format, r'ImageSettingsUpdateRequest', 'format'),
          fullSize: BuiltValueNullFieldError.checkNotNull(
              fullSize, r'ImageSettingsUpdateRequest', 'fullSize'),
          rawEmbedded: BuiltValueNullFieldError.checkNotNull(
              rawEmbedded, r'ImageSettingsUpdateRequest', 'rawEmbedded'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
