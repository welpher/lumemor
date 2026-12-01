// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transcoding_settings_update_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TranscodingSettingsUpdateRequestConcurrencyEnum
    _$transcodingSettingsUpdateRequestConcurrencyEnum_number1 =
    const TranscodingSettingsUpdateRequestConcurrencyEnum._('number1');
const TranscodingSettingsUpdateRequestConcurrencyEnum
    _$transcodingSettingsUpdateRequestConcurrencyEnum_number2 =
    const TranscodingSettingsUpdateRequestConcurrencyEnum._('number2');
const TranscodingSettingsUpdateRequestConcurrencyEnum
    _$transcodingSettingsUpdateRequestConcurrencyEnum_number4 =
    const TranscodingSettingsUpdateRequestConcurrencyEnum._('number4');

TranscodingSettingsUpdateRequestConcurrencyEnum
    _$transcodingSettingsUpdateRequestConcurrencyEnumValueOf(String name) {
  switch (name) {
    case 'number1':
      return _$transcodingSettingsUpdateRequestConcurrencyEnum_number1;
    case 'number2':
      return _$transcodingSettingsUpdateRequestConcurrencyEnum_number2;
    case 'number4':
      return _$transcodingSettingsUpdateRequestConcurrencyEnum_number4;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TranscodingSettingsUpdateRequestConcurrencyEnum>
    _$transcodingSettingsUpdateRequestConcurrencyEnumValues = BuiltSet<
        TranscodingSettingsUpdateRequestConcurrencyEnum>(const <TranscodingSettingsUpdateRequestConcurrencyEnum>[
  _$transcodingSettingsUpdateRequestConcurrencyEnum_number1,
  _$transcodingSettingsUpdateRequestConcurrencyEnum_number2,
  _$transcodingSettingsUpdateRequestConcurrencyEnum_number4,
]);

Serializer<TranscodingSettingsUpdateRequestConcurrencyEnum>
    _$transcodingSettingsUpdateRequestConcurrencyEnumSerializer =
    _$TranscodingSettingsUpdateRequestConcurrencyEnumSerializer();

class _$TranscodingSettingsUpdateRequestConcurrencyEnumSerializer
    implements
        PrimitiveSerializer<TranscodingSettingsUpdateRequestConcurrencyEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'number1': 1,
    'number2': 2,
    'number4': 4,
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    1: 'number1',
    2: 'number2',
    4: 'number4',
  };

  @override
  final Iterable<Type> types = const <Type>[
    TranscodingSettingsUpdateRequestConcurrencyEnum
  ];
  @override
  final String wireName = 'TranscodingSettingsUpdateRequestConcurrencyEnum';

  @override
  Object serialize(Serializers serializers,
          TranscodingSettingsUpdateRequestConcurrencyEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TranscodingSettingsUpdateRequestConcurrencyEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TranscodingSettingsUpdateRequestConcurrencyEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$TranscodingSettingsUpdateRequest
    extends TranscodingSettingsUpdateRequest {
  @override
  final TranscodePreset preset;
  @override
  final TranscodingSettingsUpdateRequestConcurrencyEnum concurrency;
  @override
  final bool thumbnailFrame;
  @override
  final bool keepOriginal;

  factory _$TranscodingSettingsUpdateRequest(
          [void Function(TranscodingSettingsUpdateRequestBuilder)? updates]) =>
      (TranscodingSettingsUpdateRequestBuilder()..update(updates))._build();

  _$TranscodingSettingsUpdateRequest._(
      {required this.preset,
      required this.concurrency,
      required this.thumbnailFrame,
      required this.keepOriginal})
      : super._();
  @override
  TranscodingSettingsUpdateRequest rebuild(
          void Function(TranscodingSettingsUpdateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TranscodingSettingsUpdateRequestBuilder toBuilder() =>
      TranscodingSettingsUpdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TranscodingSettingsUpdateRequest &&
        preset == other.preset &&
        concurrency == other.concurrency &&
        thumbnailFrame == other.thumbnailFrame &&
        keepOriginal == other.keepOriginal;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, preset.hashCode);
    _$hash = $jc(_$hash, concurrency.hashCode);
    _$hash = $jc(_$hash, thumbnailFrame.hashCode);
    _$hash = $jc(_$hash, keepOriginal.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TranscodingSettingsUpdateRequest')
          ..add('preset', preset)
          ..add('concurrency', concurrency)
          ..add('thumbnailFrame', thumbnailFrame)
          ..add('keepOriginal', keepOriginal))
        .toString();
  }
}

class TranscodingSettingsUpdateRequestBuilder
    implements
        Builder<TranscodingSettingsUpdateRequest,
            TranscodingSettingsUpdateRequestBuilder> {
  _$TranscodingSettingsUpdateRequest? _$v;

  TranscodePreset? _preset;
  TranscodePreset? get preset => _$this._preset;
  set preset(TranscodePreset? preset) => _$this._preset = preset;

  TranscodingSettingsUpdateRequestConcurrencyEnum? _concurrency;
  TranscodingSettingsUpdateRequestConcurrencyEnum? get concurrency =>
      _$this._concurrency;
  set concurrency(
          TranscodingSettingsUpdateRequestConcurrencyEnum? concurrency) =>
      _$this._concurrency = concurrency;

  bool? _thumbnailFrame;
  bool? get thumbnailFrame => _$this._thumbnailFrame;
  set thumbnailFrame(bool? thumbnailFrame) =>
      _$this._thumbnailFrame = thumbnailFrame;

  bool? _keepOriginal;
  bool? get keepOriginal => _$this._keepOriginal;
  set keepOriginal(bool? keepOriginal) => _$this._keepOriginal = keepOriginal;

  TranscodingSettingsUpdateRequestBuilder() {
    TranscodingSettingsUpdateRequest._defaults(this);
  }

  TranscodingSettingsUpdateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _preset = $v.preset;
      _concurrency = $v.concurrency;
      _thumbnailFrame = $v.thumbnailFrame;
      _keepOriginal = $v.keepOriginal;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TranscodingSettingsUpdateRequest other) {
    _$v = other as _$TranscodingSettingsUpdateRequest;
  }

  @override
  void update(void Function(TranscodingSettingsUpdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TranscodingSettingsUpdateRequest build() => _build();

  _$TranscodingSettingsUpdateRequest _build() {
    final _$result = _$v ??
        _$TranscodingSettingsUpdateRequest._(
          preset: BuiltValueNullFieldError.checkNotNull(
              preset, r'TranscodingSettingsUpdateRequest', 'preset'),
          concurrency: BuiltValueNullFieldError.checkNotNull(
              concurrency, r'TranscodingSettingsUpdateRequest', 'concurrency'),
          thumbnailFrame: BuiltValueNullFieldError.checkNotNull(thumbnailFrame,
              r'TranscodingSettingsUpdateRequest', 'thumbnailFrame'),
          keepOriginal: BuiltValueNullFieldError.checkNotNull(keepOriginal,
              r'TranscodingSettingsUpdateRequest', 'keepOriginal'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
