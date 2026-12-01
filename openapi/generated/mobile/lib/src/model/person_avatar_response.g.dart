// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'person_avatar_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PersonAvatarResponse extends PersonAvatarResponse {
  @override
  final String clusterId;
  @override
  final String avatarFaceId;

  factory _$PersonAvatarResponse(
          [void Function(PersonAvatarResponseBuilder)? updates]) =>
      (PersonAvatarResponseBuilder()..update(updates))._build();

  _$PersonAvatarResponse._(
      {required this.clusterId, required this.avatarFaceId})
      : super._();
  @override
  PersonAvatarResponse rebuild(
          void Function(PersonAvatarResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PersonAvatarResponseBuilder toBuilder() =>
      PersonAvatarResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PersonAvatarResponse &&
        clusterId == other.clusterId &&
        avatarFaceId == other.avatarFaceId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clusterId.hashCode);
    _$hash = $jc(_$hash, avatarFaceId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PersonAvatarResponse')
          ..add('clusterId', clusterId)
          ..add('avatarFaceId', avatarFaceId))
        .toString();
  }
}

class PersonAvatarResponseBuilder
    implements Builder<PersonAvatarResponse, PersonAvatarResponseBuilder> {
  _$PersonAvatarResponse? _$v;

  String? _clusterId;
  String? get clusterId => _$this._clusterId;
  set clusterId(String? clusterId) => _$this._clusterId = clusterId;

  String? _avatarFaceId;
  String? get avatarFaceId => _$this._avatarFaceId;
  set avatarFaceId(String? avatarFaceId) => _$this._avatarFaceId = avatarFaceId;

  PersonAvatarResponseBuilder() {
    PersonAvatarResponse._defaults(this);
  }

  PersonAvatarResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clusterId = $v.clusterId;
      _avatarFaceId = $v.avatarFaceId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PersonAvatarResponse other) {
    _$v = other as _$PersonAvatarResponse;
  }

  @override
  void update(void Function(PersonAvatarResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PersonAvatarResponse build() => _build();

  _$PersonAvatarResponse _build() {
    final _$result = _$v ??
        _$PersonAvatarResponse._(
          clusterId: BuiltValueNullFieldError.checkNotNull(
              clusterId, r'PersonAvatarResponse', 'clusterId'),
          avatarFaceId: BuiltValueNullFieldError.checkNotNull(
              avatarFaceId, r'PersonAvatarResponse', 'avatarFaceId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
