// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_person_avatar_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SetPersonAvatarRequest extends SetPersonAvatarRequest {
  @override
  final String faceId;

  factory _$SetPersonAvatarRequest(
          [void Function(SetPersonAvatarRequestBuilder)? updates]) =>
      (SetPersonAvatarRequestBuilder()..update(updates))._build();

  _$SetPersonAvatarRequest._({required this.faceId}) : super._();
  @override
  SetPersonAvatarRequest rebuild(
          void Function(SetPersonAvatarRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SetPersonAvatarRequestBuilder toBuilder() =>
      SetPersonAvatarRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SetPersonAvatarRequest && faceId == other.faceId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, faceId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SetPersonAvatarRequest')
          ..add('faceId', faceId))
        .toString();
  }
}

class SetPersonAvatarRequestBuilder
    implements Builder<SetPersonAvatarRequest, SetPersonAvatarRequestBuilder> {
  _$SetPersonAvatarRequest? _$v;

  String? _faceId;
  String? get faceId => _$this._faceId;
  set faceId(String? faceId) => _$this._faceId = faceId;

  SetPersonAvatarRequestBuilder() {
    SetPersonAvatarRequest._defaults(this);
  }

  SetPersonAvatarRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _faceId = $v.faceId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SetPersonAvatarRequest other) {
    _$v = other as _$SetPersonAvatarRequest;
  }

  @override
  void update(void Function(SetPersonAvatarRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SetPersonAvatarRequest build() => _build();

  _$SetPersonAvatarRequest _build() {
    final _$result = _$v ??
        _$SetPersonAvatarRequest._(
          faceId: BuiltValueNullFieldError.checkNotNull(
              faceId, r'SetPersonAvatarRequest', 'faceId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
