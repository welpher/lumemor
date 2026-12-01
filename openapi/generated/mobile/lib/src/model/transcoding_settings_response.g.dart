// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transcoding_settings_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TranscodingSettingsResponseConcurrencyEnum
    _$transcodingSettingsResponseConcurrencyEnum_number1 =
    const TranscodingSettingsResponseConcurrencyEnum._('number1');
const TranscodingSettingsResponseConcurrencyEnum
    _$transcodingSettingsResponseConcurrencyEnum_number2 =
    const TranscodingSettingsResponseConcurrencyEnum._('number2');
const TranscodingSettingsResponseConcurrencyEnum
    _$transcodingSettingsResponseConcurrencyEnum_number4 =
    const TranscodingSettingsResponseConcurrencyEnum._('number4');

TranscodingSettingsResponseConcurrencyEnum
    _$transcodingSettingsResponseConcurrencyEnumValueOf(String name) {
  switch (name) {
    case 'number1':
      return _$transcodingSettingsResponseConcurrencyEnum_number1;
    case 'number2':
      return _$transcodingSettingsResponseConcurrencyEnum_number2;
    case 'number4':
      return _$transcodingSettingsResponseConcurrencyEnum_number4;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TranscodingSettingsResponseConcurrencyEnum>
    _$transcodingSettingsResponseConcurrencyEnumValues = BuiltSet<
        TranscodingSettingsResponseConcurrencyEnum>(const <TranscodingSettingsResponseConcurrencyEnum>[
  _$transcodingSettingsResponseConcurrencyEnum_number1,
  _$transcodingSettingsResponseConcurrencyEnum_number2,
  _$transcodingSettingsResponseConcurrencyEnum_number4,
]);

Serializer<TranscodingSettingsResponseConcurrencyEnum>
    _$transcodingSettingsResponseConcurrencyEnumSerializer =
    _$TranscodingSettingsResponseConcurrencyEnumSerializer();

class _$TranscodingSettingsResponseConcurrencyEnumSerializer
    implements PrimitiveSerializer<TranscodingSettingsResponseConcurrencyEnum> {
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
    TranscodingSettingsResponseConcurrencyEnum
  ];
  @override
  final String wireName = 'TranscodingSettingsResponseConcurrencyEnum';

  @override
  Object serialize(Serializers serializers,
          TranscodingSettingsResponseConcurrencyEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TranscodingSettingsResponseConcurrencyEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TranscodingSettingsResponseConcurrencyEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$TranscodingSettingsResponse extends TranscodingSettingsResponse {
  @override
  final TranscodePreset preset;
  @override
  final TranscodingSettingsResponseConcurrencyEnum concurrency;
  @override
  final bool thumbnailFrame;
  @override
  final bool keepOriginal;

  factory _$TranscodingSettingsResponse(
          [void Function(TranscodingSettingsResponseBuilder)? updates]) =>
      (TranscodingSettingsResponseBuilder()..update(updates))._build();

  _$TranscodingSettingsResponse._(
      {required this.preset,
      required this.concurrency,
      required this.thumbnailFrame,
      required this.keepOriginal})
      : super._();
  @override
  TranscodingSettingsResponse rebuild(
          void Function(TranscodingSettingsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TranscodingSettingsResponseBuilder toBuilder() =>
      TranscodingSettingsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TranscodingSettingsResponse &&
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
    return (newBuiltValueToStringHelper(r'TranscodingSettingsResponse')
          ..add('preset', preset)
          ..add('concurrency', concurrency)
          ..add('thumbnailFrame', thumbnailFrame)
          ..add('keepOriginal', keepOriginal))
        .toString();
  }
}

class TranscodingSettingsResponseBuilder
    implements
        Builder<TranscodingSettingsResponse,
            TranscodingSettingsResponseBuilder> {
  _$TranscodingSettingsResponse? _$v;

  TranscodePreset? _preset;
  TranscodePreset? get preset => _$this._preset;
  set preset(TranscodePreset? preset) => _$this._preset = preset;

  TranscodingSettingsResponseConcurrencyEnum? _concurrency;
  TranscodingSettingsResponseConcurrencyEnum? get concurrency =>
      _$this._concurrency;
  set concurrency(TranscodingSettingsResponseConcurrencyEnum? concurrency) =>
      _$this._concurrency = concurrency;

  bool? _thumbnailFrame;
  bool? get thumbnailFrame => _$this._thumbnailFrame;
  set thumbnailFrame(bool? thumbnailFrame) =>
      _$this._thumbnailFrame = thumbnailFrame;

  bool? _keepOriginal;
  bool? get keepOriginal => _$this._keepOriginal;
  set keepOriginal(bool? keepOriginal) => _$this._keepOriginal = keepOriginal;

  TranscodingSettingsResponseBuilder() {
    TranscodingSettingsResponse._defaults(this);
  }

  TranscodingSettingsResponseBuilder get _$this {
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
  void replace(TranscodingSettingsResponse other) {
    _$v = other as _$TranscodingSettingsResponse;
  }

  @override
  void update(void Function(TranscodingSettingsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TranscodingSettingsResponse build() => _build();

  _$TranscodingSettingsResponse _build() {
    final _$result = _$v ??
        _$TranscodingSettingsResponse._(
          preset: BuiltValueNullFieldError.checkNotNull(
              preset, r'TranscodingSettingsResponse', 'preset'),
          concurrency: BuiltValueNullFieldError.checkNotNull(
              concurrency, r'TranscodingSettingsResponse', 'concurrency'),
          thumbnailFrame: BuiltValueNullFieldError.checkNotNull(
              thumbnailFrame, r'TranscodingSettingsResponse', 'thumbnailFrame'),
          keepOriginal: BuiltValueNullFieldError.checkNotNull(
              keepOriginal, r'TranscodingSettingsResponse', 'keepOriginal'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
