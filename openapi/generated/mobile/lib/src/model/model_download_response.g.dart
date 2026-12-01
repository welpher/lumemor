// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_download_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelDownloadResponse extends ModelDownloadResponse {
  @override
  final String jobRunId;

  factory _$ModelDownloadResponse(
          [void Function(ModelDownloadResponseBuilder)? updates]) =>
      (ModelDownloadResponseBuilder()..update(updates))._build();

  _$ModelDownloadResponse._({required this.jobRunId}) : super._();
  @override
  ModelDownloadResponse rebuild(
          void Function(ModelDownloadResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelDownloadResponseBuilder toBuilder() =>
      ModelDownloadResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelDownloadResponse && jobRunId == other.jobRunId;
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
    return (newBuiltValueToStringHelper(r'ModelDownloadResponse')
          ..add('jobRunId', jobRunId))
        .toString();
  }
}

class ModelDownloadResponseBuilder
    implements Builder<ModelDownloadResponse, ModelDownloadResponseBuilder> {
  _$ModelDownloadResponse? _$v;

  String? _jobRunId;
  String? get jobRunId => _$this._jobRunId;
  set jobRunId(String? jobRunId) => _$this._jobRunId = jobRunId;

  ModelDownloadResponseBuilder() {
    ModelDownloadResponse._defaults(this);
  }

  ModelDownloadResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _jobRunId = $v.jobRunId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelDownloadResponse other) {
    _$v = other as _$ModelDownloadResponse;
  }

  @override
  void update(void Function(ModelDownloadResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelDownloadResponse build() => _build();

  _$ModelDownloadResponse _build() {
    final _$result = _$v ??
        _$ModelDownloadResponse._(
          jobRunId: BuiltValueNullFieldError.checkNotNull(
              jobRunId, r'ModelDownloadResponse', 'jobRunId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
