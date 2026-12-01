// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_run_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$JobRunSummary extends JobRunSummary {
  @override
  final String id;
  @override
  final JobRunState state;
  @override
  final int total;
  @override
  final int done;
  @override
  final int failed;
  @override
  final DateTime? startedAt;
  @override
  final DateTime? finishedAt;

  factory _$JobRunSummary([void Function(JobRunSummaryBuilder)? updates]) =>
      (JobRunSummaryBuilder()..update(updates))._build();

  _$JobRunSummary._(
      {required this.id,
      required this.state,
      required this.total,
      required this.done,
      required this.failed,
      this.startedAt,
      this.finishedAt})
      : super._();
  @override
  JobRunSummary rebuild(void Function(JobRunSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JobRunSummaryBuilder toBuilder() => JobRunSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JobRunSummary &&
        id == other.id &&
        state == other.state &&
        total == other.total &&
        done == other.done &&
        failed == other.failed &&
        startedAt == other.startedAt &&
        finishedAt == other.finishedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jc(_$hash, total.hashCode);
    _$hash = $jc(_$hash, done.hashCode);
    _$hash = $jc(_$hash, failed.hashCode);
    _$hash = $jc(_$hash, startedAt.hashCode);
    _$hash = $jc(_$hash, finishedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JobRunSummary')
          ..add('id', id)
          ..add('state', state)
          ..add('total', total)
          ..add('done', done)
          ..add('failed', failed)
          ..add('startedAt', startedAt)
          ..add('finishedAt', finishedAt))
        .toString();
  }
}

class JobRunSummaryBuilder
    implements Builder<JobRunSummary, JobRunSummaryBuilder> {
  _$JobRunSummary? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  JobRunState? _state;
  JobRunState? get state => _$this._state;
  set state(JobRunState? state) => _$this._state = state;

  int? _total;
  int? get total => _$this._total;
  set total(int? total) => _$this._total = total;

  int? _done;
  int? get done => _$this._done;
  set done(int? done) => _$this._done = done;

  int? _failed;
  int? get failed => _$this._failed;
  set failed(int? failed) => _$this._failed = failed;

  DateTime? _startedAt;
  DateTime? get startedAt => _$this._startedAt;
  set startedAt(DateTime? startedAt) => _$this._startedAt = startedAt;

  DateTime? _finishedAt;
  DateTime? get finishedAt => _$this._finishedAt;
  set finishedAt(DateTime? finishedAt) => _$this._finishedAt = finishedAt;

  JobRunSummaryBuilder() {
    JobRunSummary._defaults(this);
  }

  JobRunSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _state = $v.state;
      _total = $v.total;
      _done = $v.done;
      _failed = $v.failed;
      _startedAt = $v.startedAt;
      _finishedAt = $v.finishedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JobRunSummary other) {
    _$v = other as _$JobRunSummary;
  }

  @override
  void update(void Function(JobRunSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JobRunSummary build() => _build();

  _$JobRunSummary _build() {
    final _$result = _$v ??
        _$JobRunSummary._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'JobRunSummary', 'id'),
          state: BuiltValueNullFieldError.checkNotNull(
              state, r'JobRunSummary', 'state'),
          total: BuiltValueNullFieldError.checkNotNull(
              total, r'JobRunSummary', 'total'),
          done: BuiltValueNullFieldError.checkNotNull(
              done, r'JobRunSummary', 'done'),
          failed: BuiltValueNullFieldError.checkNotNull(
              failed, r'JobRunSummary', 'failed'),
          startedAt: startedAt,
          finishedAt: finishedAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
