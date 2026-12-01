// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_rescan_all_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumRescanAllResponse extends AlbumRescanAllResponse {
  @override
  final String jobRunId;

  factory _$AlbumRescanAllResponse(
          [void Function(AlbumRescanAllResponseBuilder)? updates]) =>
      (AlbumRescanAllResponseBuilder()..update(updates))._build();

  _$AlbumRescanAllResponse._({required this.jobRunId}) : super._();
  @override
  AlbumRescanAllResponse rebuild(
          void Function(AlbumRescanAllResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumRescanAllResponseBuilder toBuilder() =>
      AlbumRescanAllResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumRescanAllResponse && jobRunId == other.jobRunId;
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
    return (newBuiltValueToStringHelper(r'AlbumRescanAllResponse')
          ..add('jobRunId', jobRunId))
        .toString();
  }
}

class AlbumRescanAllResponseBuilder
    implements Builder<AlbumRescanAllResponse, AlbumRescanAllResponseBuilder> {
  _$AlbumRescanAllResponse? _$v;

  String? _jobRunId;
  String? get jobRunId => _$this._jobRunId;
  set jobRunId(String? jobRunId) => _$this._jobRunId = jobRunId;

  AlbumRescanAllResponseBuilder() {
    AlbumRescanAllResponse._defaults(this);
  }

  AlbumRescanAllResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _jobRunId = $v.jobRunId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumRescanAllResponse other) {
    _$v = other as _$AlbumRescanAllResponse;
  }

  @override
  void update(void Function(AlbumRescanAllResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumRescanAllResponse build() => _build();

  _$AlbumRescanAllResponse _build() {
    final _$result = _$v ??
        _$AlbumRescanAllResponse._(
          jobRunId: BuiltValueNullFieldError.checkNotNull(
              jobRunId, r'AlbumRescanAllResponse', 'jobRunId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
