// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'jobs_summary_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$JobsSummaryResponse extends JobsSummaryResponse {
  @override
  final PipelineCounts pipeline;
  @override
  final PausedJobsState paused;
  @override
  final LatestJobRuns runs;

  factory _$JobsSummaryResponse(
          [void Function(JobsSummaryResponseBuilder)? updates]) =>
      (JobsSummaryResponseBuilder()..update(updates))._build();

  _$JobsSummaryResponse._(
      {required this.pipeline, required this.paused, required this.runs})
      : super._();
  @override
  JobsSummaryResponse rebuild(
          void Function(JobsSummaryResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JobsSummaryResponseBuilder toBuilder() =>
      JobsSummaryResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JobsSummaryResponse &&
        pipeline == other.pipeline &&
        paused == other.paused &&
        runs == other.runs;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, pipeline.hashCode);
    _$hash = $jc(_$hash, paused.hashCode);
    _$hash = $jc(_$hash, runs.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JobsSummaryResponse')
          ..add('pipeline', pipeline)
          ..add('paused', paused)
          ..add('runs', runs))
        .toString();
  }
}

class JobsSummaryResponseBuilder
    implements Builder<JobsSummaryResponse, JobsSummaryResponseBuilder> {
  _$JobsSummaryResponse? _$v;

  PipelineCountsBuilder? _pipeline;
  PipelineCountsBuilder get pipeline =>
      _$this._pipeline ??= PipelineCountsBuilder();
  set pipeline(PipelineCountsBuilder? pipeline) => _$this._pipeline = pipeline;

  PausedJobsStateBuilder? _paused;
  PausedJobsStateBuilder get paused =>
      _$this._paused ??= PausedJobsStateBuilder();
  set paused(PausedJobsStateBuilder? paused) => _$this._paused = paused;

  LatestJobRunsBuilder? _runs;
  LatestJobRunsBuilder get runs => _$this._runs ??= LatestJobRunsBuilder();
  set runs(LatestJobRunsBuilder? runs) => _$this._runs = runs;

  JobsSummaryResponseBuilder() {
    JobsSummaryResponse._defaults(this);
  }

  JobsSummaryResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _pipeline = $v.pipeline.toBuilder();
      _paused = $v.paused.toBuilder();
      _runs = $v.runs.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JobsSummaryResponse other) {
    _$v = other as _$JobsSummaryResponse;
  }

  @override
  void update(void Function(JobsSummaryResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JobsSummaryResponse build() => _build();

  _$JobsSummaryResponse _build() {
    _$JobsSummaryResponse _$result;
    try {
      _$result = _$v ??
          _$JobsSummaryResponse._(
            pipeline: pipeline.build(),
            paused: paused.build(),
            runs: runs.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'pipeline';
        pipeline.build();
        _$failedField = 'paused';
        paused.build();
        _$failedField = 'runs';
        runs.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'JobsSummaryResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
