// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trash_sweep_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TrashSweepResponse extends TrashSweepResponse {
  @override
  final int affected;

  factory _$TrashSweepResponse(
          [void Function(TrashSweepResponseBuilder)? updates]) =>
      (TrashSweepResponseBuilder()..update(updates))._build();

  _$TrashSweepResponse._({required this.affected}) : super._();
  @override
  TrashSweepResponse rebuild(
          void Function(TrashSweepResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TrashSweepResponseBuilder toBuilder() =>
      TrashSweepResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TrashSweepResponse && affected == other.affected;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, affected.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TrashSweepResponse')
          ..add('affected', affected))
        .toString();
  }
}

class TrashSweepResponseBuilder
    implements Builder<TrashSweepResponse, TrashSweepResponseBuilder> {
  _$TrashSweepResponse? _$v;

  int? _affected;
  int? get affected => _$this._affected;
  set affected(int? affected) => _$this._affected = affected;

  TrashSweepResponseBuilder() {
    TrashSweepResponse._defaults(this);
  }

  TrashSweepResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _affected = $v.affected;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TrashSweepResponse other) {
    _$v = other as _$TrashSweepResponse;
  }

  @override
  void update(void Function(TrashSweepResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TrashSweepResponse build() => _build();

  _$TrashSweepResponse _build() {
    final _$result = _$v ??
        _$TrashSweepResponse._(
          affected: BuiltValueNullFieldError.checkNotNull(
              affected, r'TrashSweepResponse', 'affected'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
