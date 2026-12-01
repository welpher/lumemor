// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pipeline_job_counts.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PipelineJobCounts extends PipelineJobCounts {
  @override
  final int waiting;
  @override
  final int active;
  @override
  final int failed;

  factory _$PipelineJobCounts(
          [void Function(PipelineJobCountsBuilder)? updates]) =>
      (PipelineJobCountsBuilder()..update(updates))._build();

  _$PipelineJobCounts._(
      {required this.waiting, required this.active, required this.failed})
      : super._();
  @override
  PipelineJobCounts rebuild(void Function(PipelineJobCountsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PipelineJobCountsBuilder toBuilder() =>
      PipelineJobCountsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PipelineJobCounts &&
        waiting == other.waiting &&
        active == other.active &&
        failed == other.failed;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, waiting.hashCode);
    _$hash = $jc(_$hash, active.hashCode);
    _$hash = $jc(_$hash, failed.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PipelineJobCounts')
          ..add('waiting', waiting)
          ..add('active', active)
          ..add('failed', failed))
        .toString();
  }
}

class PipelineJobCountsBuilder
    implements Builder<PipelineJobCounts, PipelineJobCountsBuilder> {
  _$PipelineJobCounts? _$v;

  int? _waiting;
  int? get waiting => _$this._waiting;
  set waiting(int? waiting) => _$this._waiting = waiting;

  int? _active;
  int? get active => _$this._active;
  set active(int? active) => _$this._active = active;

  int? _failed;
  int? get failed => _$this._failed;
  set failed(int? failed) => _$this._failed = failed;

  PipelineJobCountsBuilder() {
    PipelineJobCounts._defaults(this);
  }

  PipelineJobCountsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _waiting = $v.waiting;
      _active = $v.active;
      _failed = $v.failed;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PipelineJobCounts other) {
    _$v = other as _$PipelineJobCounts;
  }

  @override
  void update(void Function(PipelineJobCountsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PipelineJobCounts build() => _build();

  _$PipelineJobCounts _build() {
    final _$result = _$v ??
        _$PipelineJobCounts._(
          waiting: BuiltValueNullFieldError.checkNotNull(
              waiting, r'PipelineJobCounts', 'waiting'),
          active: BuiltValueNullFieldError.checkNotNull(
              active, r'PipelineJobCounts', 'active'),
          failed: BuiltValueNullFieldError.checkNotNull(
              failed, r'PipelineJobCounts', 'failed'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
