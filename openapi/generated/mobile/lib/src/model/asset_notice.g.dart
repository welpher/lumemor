// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_notice.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AssetNoticeCodeEnum
    _$assetNoticeCodeEnum_AssetNoticeCodeLivePhotoMotionAbsorbed =
    const AssetNoticeCodeEnum._('AssetNoticeCodeLivePhotoMotionAbsorbed');
const AssetNoticeCodeEnum
    _$assetNoticeCodeEnum_AssetNoticeCodeLivePhotoMotionAlreadyStored =
    const AssetNoticeCodeEnum._('AssetNoticeCodeLivePhotoMotionAlreadyStored');

AssetNoticeCodeEnum _$assetNoticeCodeEnumValueOf(String name) {
  switch (name) {
    case 'AssetNoticeCodeLivePhotoMotionAbsorbed':
      return _$assetNoticeCodeEnum_AssetNoticeCodeLivePhotoMotionAbsorbed;
    case 'AssetNoticeCodeLivePhotoMotionAlreadyStored':
      return _$assetNoticeCodeEnum_AssetNoticeCodeLivePhotoMotionAlreadyStored;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AssetNoticeCodeEnum> _$assetNoticeCodeEnumValues =
    BuiltSet<AssetNoticeCodeEnum>(const <AssetNoticeCodeEnum>[
  _$assetNoticeCodeEnum_AssetNoticeCodeLivePhotoMotionAbsorbed,
  _$assetNoticeCodeEnum_AssetNoticeCodeLivePhotoMotionAlreadyStored,
]);

Serializer<AssetNoticeCodeEnum> _$assetNoticeCodeEnumSerializer =
    _$AssetNoticeCodeEnumSerializer();

class _$AssetNoticeCodeEnumSerializer
    implements PrimitiveSerializer<AssetNoticeCodeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'AssetNoticeCodeLivePhotoMotionAbsorbed': 'LIVE_PHOTO_MOTION_ABSORBED',
    'AssetNoticeCodeLivePhotoMotionAlreadyStored':
        'LIVE_PHOTO_MOTION_ALREADY_STORED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'LIVE_PHOTO_MOTION_ABSORBED': 'AssetNoticeCodeLivePhotoMotionAbsorbed',
    'LIVE_PHOTO_MOTION_ALREADY_STORED':
        'AssetNoticeCodeLivePhotoMotionAlreadyStored',
  };

  @override
  final Iterable<Type> types = const <Type>[AssetNoticeCodeEnum];
  @override
  final String wireName = 'AssetNoticeCodeEnum';

  @override
  Object serialize(Serializers serializers, AssetNoticeCodeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AssetNoticeCodeEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AssetNoticeCodeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AssetNotice extends AssetNotice {
  @override
  final AssetNoticeCodeEnum code;
  @override
  final String assetId;
  @override
  final String name;

  factory _$AssetNotice([void Function(AssetNoticeBuilder)? updates]) =>
      (AssetNoticeBuilder()..update(updates))._build();

  _$AssetNotice._(
      {required this.code, required this.assetId, required this.name})
      : super._();
  @override
  AssetNotice rebuild(void Function(AssetNoticeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetNoticeBuilder toBuilder() => AssetNoticeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetNotice &&
        code == other.code &&
        assetId == other.assetId &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, assetId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetNotice')
          ..add('code', code)
          ..add('assetId', assetId)
          ..add('name', name))
        .toString();
  }
}

class AssetNoticeBuilder implements Builder<AssetNotice, AssetNoticeBuilder> {
  _$AssetNotice? _$v;

  AssetNoticeCodeEnum? _code;
  AssetNoticeCodeEnum? get code => _$this._code;
  set code(AssetNoticeCodeEnum? code) => _$this._code = code;

  String? _assetId;
  String? get assetId => _$this._assetId;
  set assetId(String? assetId) => _$this._assetId = assetId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  AssetNoticeBuilder() {
    AssetNotice._defaults(this);
  }

  AssetNoticeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _assetId = $v.assetId;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetNotice other) {
    _$v = other as _$AssetNotice;
  }

  @override
  void update(void Function(AssetNoticeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetNotice build() => _build();

  _$AssetNotice _build() {
    final _$result = _$v ??
        _$AssetNotice._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'AssetNotice', 'code'),
          assetId: BuiltValueNullFieldError.checkNotNull(
              assetId, r'AssetNotice', 'assetId'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'AssetNotice', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
