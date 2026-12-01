// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_run_list_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$JobRunListResponse extends JobRunListResponse {
  @override
  final BuiltList<JobRunResponse> jobs;

  factory _$JobRunListResponse(
          [void Function(JobRunListResponseBuilder)? updates]) =>
      (JobRunListResponseBuilder()..update(updates))._build();

  _$JobRunListResponse._({required this.jobs}) : super._();
  @override
  JobRunListResponse rebuild(
          void Function(JobRunListResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JobRunListResponseBuilder toBuilder() =>
      JobRunListResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JobRunListResponse && jobs == other.jobs;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, jobs.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JobRunListResponse')
          ..add('jobs', jobs))
        .toString();
  }
}

class JobRunListResponseBuilder
    implements Builder<JobRunListResponse, JobRunListResponseBuilder> {
  _$JobRunListResponse? _$v;

  ListBuilder<JobRunResponse>? _jobs;
  ListBuilder<JobRunResponse> get jobs =>
      _$this._jobs ??= ListBuilder<JobRunResponse>();
  set jobs(ListBuilder<JobRunResponse>? jobs) => _$this._jobs = jobs;

  JobRunListResponseBuilder() {
    JobRunListResponse._defaults(this);
  }

  JobRunListResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _jobs = $v.jobs.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JobRunListResponse other) {
    _$v = other as _$JobRunListResponse;
  }

  @override
  void update(void Function(JobRunListResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JobRunListResponse build() => _build();

  _$JobRunListResponse _build() {
    _$JobRunListResponse _$result;
    try {
      _$result = _$v ??
          _$JobRunListResponse._(
            jobs: jobs.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'jobs';
        jobs.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'JobRunListResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
