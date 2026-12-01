// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cluster_face_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ClusterFaceResponse extends ClusterFaceResponse {
  @override
  final String faceId;
  @override
  final String clusterId;

  factory _$ClusterFaceResponse(
          [void Function(ClusterFaceResponseBuilder)? updates]) =>
      (ClusterFaceResponseBuilder()..update(updates))._build();

  _$ClusterFaceResponse._({required this.faceId, required this.clusterId})
      : super._();
  @override
  ClusterFaceResponse rebuild(
          void Function(ClusterFaceResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ClusterFaceResponseBuilder toBuilder() =>
      ClusterFaceResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ClusterFaceResponse &&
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
    return (newBuiltValueToStringHelper(r'ClusterFaceResponse')
          ..add('faceId', faceId)
          ..add('clusterId', clusterId))
        .toString();
  }
}

class ClusterFaceResponseBuilder
    implements Builder<ClusterFaceResponse, ClusterFaceResponseBuilder> {
  _$ClusterFaceResponse? _$v;

  String? _faceId;
  String? get faceId => _$this._faceId;
  set faceId(String? faceId) => _$this._faceId = faceId;

  String? _clusterId;
  String? get clusterId => _$this._clusterId;
  set clusterId(String? clusterId) => _$this._clusterId = clusterId;

  ClusterFaceResponseBuilder() {
    ClusterFaceResponse._defaults(this);
  }

  ClusterFaceResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _faceId = $v.faceId;
      _clusterId = $v.clusterId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ClusterFaceResponse other) {
    _$v = other as _$ClusterFaceResponse;
  }

  @override
  void update(void Function(ClusterFaceResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ClusterFaceResponse build() => _build();

  _$ClusterFaceResponse _build() {
    final _$result = _$v ??
        _$ClusterFaceResponse._(
          faceId: BuiltValueNullFieldError.checkNotNull(
              faceId, r'ClusterFaceResponse', 'faceId'),
          clusterId: BuiltValueNullFieldError.checkNotNull(
              clusterId, r'ClusterFaceResponse', 'clusterId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
