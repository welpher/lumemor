// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_probe_response_progress.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelProbeResponseProgress extends ModelProbeResponseProgress {
  @override
  final int done;
  @override
  final int total;

  factory _$ModelProbeResponseProgress(
          [void Function(ModelProbeResponseProgressBuilder)? updates]) =>
      (ModelProbeResponseProgressBuilder()..update(updates))._build();

  _$ModelProbeResponseProgress._({required this.done, required this.total})
      : super._();
  @override
  ModelProbeResponseProgress rebuild(
          void Function(ModelProbeResponseProgressBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelProbeResponseProgressBuilder toBuilder() =>
      ModelProbeResponseProgressBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelProbeResponseProgress &&
        done == other.done &&
        total == other.total;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, done.hashCode);
    _$hash = $jc(_$hash, total.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelProbeResponseProgress')
          ..add('done', done)
          ..add('total', total))
        .toString();
  }
}

class ModelProbeResponseProgressBuilder
    implements
        Builder<ModelProbeResponseProgress, ModelProbeResponseProgressBuilder> {
  _$ModelProbeResponseProgress? _$v;

  int? _done;
  int? get done => _$this._done;
  set done(int? done) => _$this._done = done;

  int? _total;
  int? get total => _$this._total;
  set total(int? total) => _$this._total = total;

  ModelProbeResponseProgressBuilder() {
    ModelProbeResponseProgress._defaults(this);
  }

  ModelProbeResponseProgressBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _done = $v.done;
      _total = $v.total;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelProbeResponseProgress other) {
    _$v = other as _$ModelProbeResponseProgress;
  }

  @override
  void update(void Function(ModelProbeResponseProgressBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelProbeResponseProgress build() => _build();

  _$ModelProbeResponseProgress _build() {
    final _$result = _$v ??
        _$ModelProbeResponseProgress._(
          done: BuiltValueNullFieldError.checkNotNull(
              done, r'ModelProbeResponseProgress', 'done'),
          total: BuiltValueNullFieldError.checkNotNull(
              total, r'ModelProbeResponseProgress', 'total'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
