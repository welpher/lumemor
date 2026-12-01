// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_audience_skip.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AlbumAudienceSkipReasonEnum _$albumAudienceSkipReasonEnum_owner =
    const AlbumAudienceSkipReasonEnum._('owner');
const AlbumAudienceSkipReasonEnum _$albumAudienceSkipReasonEnum_invalidAccount =
    const AlbumAudienceSkipReasonEnum._('invalidAccount');

AlbumAudienceSkipReasonEnum _$albumAudienceSkipReasonEnumValueOf(String name) {
  switch (name) {
    case 'owner':
      return _$albumAudienceSkipReasonEnum_owner;
    case 'invalidAccount':
      return _$albumAudienceSkipReasonEnum_invalidAccount;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AlbumAudienceSkipReasonEnum>
    _$albumAudienceSkipReasonEnumValues =
    BuiltSet<AlbumAudienceSkipReasonEnum>(const <AlbumAudienceSkipReasonEnum>[
  _$albumAudienceSkipReasonEnum_owner,
  _$albumAudienceSkipReasonEnum_invalidAccount,
]);

Serializer<AlbumAudienceSkipReasonEnum>
    _$albumAudienceSkipReasonEnumSerializer =
    _$AlbumAudienceSkipReasonEnumSerializer();

class _$AlbumAudienceSkipReasonEnumSerializer
    implements PrimitiveSerializer<AlbumAudienceSkipReasonEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'owner': 'owner',
    'invalidAccount': 'invalid_account',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'owner': 'owner',
    'invalid_account': 'invalidAccount',
  };

  @override
  final Iterable<Type> types = const <Type>[AlbumAudienceSkipReasonEnum];
  @override
  final String wireName = 'AlbumAudienceSkipReasonEnum';

  @override
  Object serialize(Serializers serializers, AlbumAudienceSkipReasonEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AlbumAudienceSkipReasonEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AlbumAudienceSkipReasonEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AlbumAudienceSkip extends AlbumAudienceSkip {
  @override
  final String userId;
  @override
  final AlbumAudienceSkipReasonEnum reason;

  factory _$AlbumAudienceSkip(
          [void Function(AlbumAudienceSkipBuilder)? updates]) =>
      (AlbumAudienceSkipBuilder()..update(updates))._build();

  _$AlbumAudienceSkip._({required this.userId, required this.reason})
      : super._();
  @override
  AlbumAudienceSkip rebuild(void Function(AlbumAudienceSkipBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumAudienceSkipBuilder toBuilder() =>
      AlbumAudienceSkipBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumAudienceSkip &&
        userId == other.userId &&
        reason == other.reason;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, userId.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumAudienceSkip')
          ..add('userId', userId)
          ..add('reason', reason))
        .toString();
  }
}

class AlbumAudienceSkipBuilder
    implements Builder<AlbumAudienceSkip, AlbumAudienceSkipBuilder> {
  _$AlbumAudienceSkip? _$v;

  String? _userId;
  String? get userId => _$this._userId;
  set userId(String? userId) => _$this._userId = userId;

  AlbumAudienceSkipReasonEnum? _reason;
  AlbumAudienceSkipReasonEnum? get reason => _$this._reason;
  set reason(AlbumAudienceSkipReasonEnum? reason) => _$this._reason = reason;

  AlbumAudienceSkipBuilder() {
    AlbumAudienceSkip._defaults(this);
  }

  AlbumAudienceSkipBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _userId = $v.userId;
      _reason = $v.reason;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumAudienceSkip other) {
    _$v = other as _$AlbumAudienceSkip;
  }

  @override
  void update(void Function(AlbumAudienceSkipBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumAudienceSkip build() => _build();

  _$AlbumAudienceSkip _build() {
    final _$result = _$v ??
        _$AlbumAudienceSkip._(
          userId: BuiltValueNullFieldError.checkNotNull(
              userId, r'AlbumAudienceSkip', 'userId'),
          reason: BuiltValueNullFieldError.checkNotNull(
              reason, r'AlbumAudienceSkip', 'reason'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
