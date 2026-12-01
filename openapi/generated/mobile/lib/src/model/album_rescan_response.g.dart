// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_rescan_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumRescanResponse extends AlbumRescanResponse {
  @override
  final String jobRunId;

  factory _$AlbumRescanResponse(
          [void Function(AlbumRescanResponseBuilder)? updates]) =>
      (AlbumRescanResponseBuilder()..update(updates))._build();

  _$AlbumRescanResponse._({required this.jobRunId}) : super._();
  @override
  AlbumRescanResponse rebuild(
          void Function(AlbumRescanResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumRescanResponseBuilder toBuilder() =>
      AlbumRescanResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumRescanResponse && jobRunId == other.jobRunId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, jobRunId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumRescanResponse')
          ..add('jobRunId', jobRunId))
        .toString();
  }
}

class AlbumRescanResponseBuilder
    implements Builder<AlbumRescanResponse, AlbumRescanResponseBuilder> {
  _$AlbumRescanResponse? _$v;

  String? _jobRunId;
  String? get jobRunId => _$this._jobRunId;
  set jobRunId(String? jobRunId) => _$this._jobRunId = jobRunId;

  AlbumRescanResponseBuilder() {
    AlbumRescanResponse._defaults(this);
  }

  AlbumRescanResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _jobRunId = $v.jobRunId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumRescanResponse other) {
    _$v = other as _$AlbumRescanResponse;
  }

  @override
  void update(void Function(AlbumRescanResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumRescanResponse build() => _build();

  _$AlbumRescanResponse _build() {
    final _$result = _$v ??
        _$AlbumRescanResponse._(
          jobRunId: BuiltValueNullFieldError.checkNotNull(
              jobRunId, r'AlbumRescanResponse', 'jobRunId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
