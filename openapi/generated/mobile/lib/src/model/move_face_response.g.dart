// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'move_face_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MoveFaceResponse extends MoveFaceResponse {
  @override
  final String faceId;
  @override
  final String clusterId;

  factory _$MoveFaceResponse(
          [void Function(MoveFaceResponseBuilder)? updates]) =>
      (MoveFaceResponseBuilder()..update(updates))._build();

  _$MoveFaceResponse._({required this.faceId, required this.clusterId})
      : super._();
  @override
  MoveFaceResponse rebuild(void Function(MoveFaceResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MoveFaceResponseBuilder toBuilder() =>
      MoveFaceResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MoveFaceResponse &&
        faceId == other.faceId &&
        clusterId == other.clusterId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, faceId.hashCode);
    _$hash = $jc(_$hash, clusterId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MoveFaceResponse')
          ..add('faceId', faceId)
          ..add('clusterId', clusterId))
        .toString();
  }
}

class MoveFaceResponseBuilder
    implements Builder<MoveFaceResponse, MoveFaceResponseBuilder> {
  _$MoveFaceResponse? _$v;

  String? _faceId;
  String? get faceId => _$this._faceId;
  set faceId(String? faceId) => _$this._faceId = faceId;

  String? _clusterId;
  String? get clusterId => _$this._clusterId;
  set clusterId(String? clusterId) => _$this._clusterId = clusterId;

  MoveFaceResponseBuilder() {
    MoveFaceResponse._defaults(this);
  }

  MoveFaceResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _faceId = $v.faceId;
      _clusterId = $v.clusterId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MoveFaceResponse other) {
    _$v = other as _$MoveFaceResponse;
  }

  @override
  void update(void Function(MoveFaceResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MoveFaceResponse build() => _build();

  _$MoveFaceResponse _build() {
    final _$result = _$v ??
        _$MoveFaceResponse._(
          faceId: BuiltValueNullFieldError.checkNotNull(
              faceId, r'MoveFaceResponse', 'faceId'),
          clusterId: BuiltValueNullFieldError.checkNotNull(
              clusterId, r'MoveFaceResponse', 'clusterId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
