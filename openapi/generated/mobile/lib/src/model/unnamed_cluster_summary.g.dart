// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unnamed_cluster_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UnnamedClusterSummary extends UnnamedClusterSummary {
  @override
  final String clusterId;
  @override
  final int faceCount;
  @override
  final String representativeFaceId;
  @override
  final String thumbnail;

  factory _$UnnamedClusterSummary(
          [void Function(UnnamedClusterSummaryBuilder)? updates]) =>
      (UnnamedClusterSummaryBuilder()..update(updates))._build();

  _$UnnamedClusterSummary._(
      {required this.clusterId,
      required this.faceCount,
      required this.representativeFaceId,
      required this.thumbnail})
      : super._();
  @override
  UnnamedClusterSummary rebuild(
          void Function(UnnamedClusterSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UnnamedClusterSummaryBuilder toBuilder() =>
      UnnamedClusterSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UnnamedClusterSummary &&
        clusterId == other.clusterId &&
        faceCount == other.faceCount &&
        representativeFaceId == other.representativeFaceId &&
        thumbnail == other.thumbnail;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clusterId.hashCode);
    _$hash = $jc(_$hash, faceCount.hashCode);
    _$hash = $jc(_$hash, representativeFaceId.hashCode);
    _$hash = $jc(_$hash, thumbnail.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UnnamedClusterSummary')
          ..add('clusterId', clusterId)
          ..add('faceCount', faceCount)
          ..add('representativeFaceId', representativeFaceId)
          ..add('thumbnail', thumbnail))
        .toString();
  }
}

class UnnamedClusterSummaryBuilder
    implements Builder<UnnamedClusterSummary, UnnamedClusterSummaryBuilder> {
  _$UnnamedClusterSummary? _$v;

  String? _clusterId;
  String? get clusterId => _$this._clusterId;
  set clusterId(String? clusterId) => _$this._clusterId = clusterId;

  int? _faceCount;
  int? get faceCount => _$this._faceCount;
  set faceCount(int? faceCount) => _$this._faceCount = faceCount;

  String? _representativeFaceId;
  String? get representativeFaceId => _$this._representativeFaceId;
  set representativeFaceId(String? representativeFaceId) =>
      _$this._representativeFaceId = representativeFaceId;

  String? _thumbnail;
  String? get thumbnail => _$this._thumbnail;
  set thumbnail(String? thumbnail) => _$this._thumbnail = thumbnail;

  UnnamedClusterSummaryBuilder() {
    UnnamedClusterSummary._defaults(this);
  }

  UnnamedClusterSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clusterId = $v.clusterId;
      _faceCount = $v.faceCount;
      _representativeFaceId = $v.representativeFaceId;
      _thumbnail = $v.thumbnail;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UnnamedClusterSummary other) {
    _$v = other as _$UnnamedClusterSummary;
  }

  @override
  void update(void Function(UnnamedClusterSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UnnamedClusterSummary build() => _build();

  _$UnnamedClusterSummary _build() {
    final _$result = _$v ??
        _$UnnamedClusterSummary._(
          clusterId: BuiltValueNullFieldError.checkNotNull(
              clusterId, r'UnnamedClusterSummary', 'clusterId'),
          faceCount: BuiltValueNullFieldError.checkNotNull(
              faceCount, r'UnnamedClusterSummary', 'faceCount'),
          representativeFaceId: BuiltValueNullFieldError.checkNotNull(
              representativeFaceId,
              r'UnnamedClusterSummary',
              'representativeFaceId'),
          thumbnail: BuiltValueNullFieldError.checkNotNull(
              thumbnail, r'UnnamedClusterSummary', 'thumbnail'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
