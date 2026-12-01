// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'move_face_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MoveFaceRequest extends MoveFaceRequest {
  @override
  final String targetClusterId;

  factory _$MoveFaceRequest([void Function(MoveFaceRequestBuilder)? updates]) =>
      (MoveFaceRequestBuilder()..update(updates))._build();

  _$MoveFaceRequest._({required this.targetClusterId}) : super._();
  @override
  MoveFaceRequest rebuild(void Function(MoveFaceRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MoveFaceRequestBuilder toBuilder() => MoveFaceRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MoveFaceRequest && targetClusterId == other.targetClusterId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, targetClusterId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MoveFaceRequest')
          ..add('targetClusterId', targetClusterId))
        .toString();
  }
}

class MoveFaceRequestBuilder
    implements Builder<MoveFaceRequest, MoveFaceRequestBuilder> {
  _$MoveFaceRequest? _$v;

  String? _targetClusterId;
  String? get targetClusterId => _$this._targetClusterId;
  set targetClusterId(String? targetClusterId) =>
      _$this._targetClusterId = targetClusterId;

  MoveFaceRequestBuilder() {
    MoveFaceRequest._defaults(this);
  }

  MoveFaceRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _targetClusterId = $v.targetClusterId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MoveFaceRequest other) {
    _$v = other as _$MoveFaceRequest;
  }

  @override
  void update(void Function(MoveFaceRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MoveFaceRequest build() => _build();

  _$MoveFaceRequest _build() {
    final _$result = _$v ??
        _$MoveFaceRequest._(
          targetClusterId: BuiltValueNullFieldError.checkNotNull(
              targetClusterId, r'MoveFaceRequest', 'targetClusterId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
