// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_run_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$JobRunResponse extends JobRunResponse {
  @override
  final String id;
  @override
  final JobRunKind kind;
  @override
  final JobRunState state;
  @override
  final String? subject;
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

  factory _$JobRunResponse([void Function(JobRunResponseBuilder)? updates]) =>
      (JobRunResponseBuilder()..update(updates))._build();

  _$JobRunResponse._(
      {required this.id,
      required this.kind,
      required this.state,
      this.subject,
      required this.total,
      required this.done,
      required this.failed,
      this.startedAt,
      this.finishedAt})
      : super._();
  @override
  JobRunResponse rebuild(void Function(JobRunResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JobRunResponseBuilder toBuilder() => JobRunResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JobRunResponse &&
        id == other.id &&
        kind == other.kind &&
        state == other.state &&
        subject == other.subject &&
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
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jc(_$hash, subject.hashCode);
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
    return (newBuiltValueToStringHelper(r'JobRunResponse')
          ..add('id', id)
          ..add('kind', kind)
          ..add('state', state)
          ..add('subject', subject)
          ..add('total', total)
          ..add('done', done)
          ..add('failed', failed)
          ..add('startedAt', startedAt)
          ..add('finishedAt', finishedAt))
        .toString();
  }
}

class JobRunResponseBuilder
    implements Builder<JobRunResponse, JobRunResponseBuilder> {
  _$JobRunResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  JobRunKind? _kind;
  JobRunKind? get kind => _$this._kind;
  set kind(JobRunKind? kind) => _$this._kind = kind;

  JobRunState? _state;
  JobRunState? get state => _$this._state;
  set state(JobRunState? state) => _$this._state = state;

  String? _subject;
  String? get subject => _$this._subject;
  set subject(String? subject) => _$this._subject = subject;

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

  JobRunResponseBuilder() {
    JobRunResponse._defaults(this);
  }

  JobRunResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _kind = $v.kind;
      _state = $v.state;
      _subject = $v.subject;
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
  void replace(JobRunResponse other) {
    _$v = other as _$JobRunResponse;
  }

  @override
  void update(void Function(JobRunResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JobRunResponse build() => _build();

  _$JobRunResponse _build() {
    final _$result = _$v ??
        _$JobRunResponse._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'JobRunResponse', 'id'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'JobRunResponse', 'kind'),
          state: BuiltValueNullFieldError.checkNotNull(
              state, r'JobRunResponse', 'state'),
          subject: subject,
          total: BuiltValueNullFieldError.checkNotNull(
              total, r'JobRunResponse', 'total'),
          done: BuiltValueNullFieldError.checkNotNull(
              done, r'JobRunResponse', 'done'),
          failed: BuiltValueNullFieldError.checkNotNull(
              failed, r'JobRunResponse', 'failed'),
          startedAt: startedAt,
          finishedAt: finishedAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
