// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot_state_response_progress.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SlotStateResponseProgress extends SlotStateResponseProgress {
  @override
  final int done;
  @override
  final int total;

  factory _$SlotStateResponseProgress(
          [void Function(SlotStateResponseProgressBuilder)? updates]) =>
      (SlotStateResponseProgressBuilder()..update(updates))._build();

  _$SlotStateResponseProgress._({required this.done, required this.total})
      : super._();
  @override
  SlotStateResponseProgress rebuild(
          void Function(SlotStateResponseProgressBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SlotStateResponseProgressBuilder toBuilder() =>
      SlotStateResponseProgressBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SlotStateResponseProgress &&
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
    return (newBuiltValueToStringHelper(r'SlotStateResponseProgress')
          ..add('done', done)
          ..add('total', total))
        .toString();
  }
}

class SlotStateResponseProgressBuilder
    implements
        Builder<SlotStateResponseProgress, SlotStateResponseProgressBuilder> {
  _$SlotStateResponseProgress? _$v;

  int? _done;
  int? get done => _$this._done;
  set done(int? done) => _$this._done = done;

  int? _total;
  int? get total => _$this._total;
  set total(int? total) => _$this._total = total;

  SlotStateResponseProgressBuilder() {
    SlotStateResponseProgress._defaults(this);
  }

  SlotStateResponseProgressBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _done = $v.done;
      _total = $v.total;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SlotStateResponseProgress other) {
    _$v = other as _$SlotStateResponseProgress;
  }

  @override
  void update(void Function(SlotStateResponseProgressBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SlotStateResponseProgress build() => _build();

  _$SlotStateResponseProgress _build() {
    final _$result = _$v ??
        _$SlotStateResponseProgress._(
          done: BuiltValueNullFieldError.checkNotNull(
              done, r'SlotStateResponseProgress', 'done'),
          total: BuiltValueNullFieldError.checkNotNull(
              total, r'SlotStateResponseProgress', 'total'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
