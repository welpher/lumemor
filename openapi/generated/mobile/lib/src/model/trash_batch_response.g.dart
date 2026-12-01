// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trash_batch_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TrashBatchResponse extends TrashBatchResponse {
  @override
  final int affected;
  @override
  final BuiltList<String> missing;

  factory _$TrashBatchResponse(
          [void Function(TrashBatchResponseBuilder)? updates]) =>
      (TrashBatchResponseBuilder()..update(updates))._build();

  _$TrashBatchResponse._({required this.affected, required this.missing})
      : super._();
  @override
  TrashBatchResponse rebuild(
          void Function(TrashBatchResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TrashBatchResponseBuilder toBuilder() =>
      TrashBatchResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TrashBatchResponse &&
        affected == other.affected &&
        missing == other.missing;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, affected.hashCode);
    _$hash = $jc(_$hash, missing.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TrashBatchResponse')
          ..add('affected', affected)
          ..add('missing', missing))
        .toString();
  }
}

class TrashBatchResponseBuilder
    implements Builder<TrashBatchResponse, TrashBatchResponseBuilder> {
  _$TrashBatchResponse? _$v;

  int? _affected;
  int? get affected => _$this._affected;
  set affected(int? affected) => _$this._affected = affected;

  ListBuilder<String>? _missing;
  ListBuilder<String> get missing => _$this._missing ??= ListBuilder<String>();
  set missing(ListBuilder<String>? missing) => _$this._missing = missing;

  TrashBatchResponseBuilder() {
    TrashBatchResponse._defaults(this);
  }

  TrashBatchResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _affected = $v.affected;
      _missing = $v.missing.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TrashBatchResponse other) {
    _$v = other as _$TrashBatchResponse;
  }

  @override
  void update(void Function(TrashBatchResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TrashBatchResponse build() => _build();

  _$TrashBatchResponse _build() {
    _$TrashBatchResponse _$result;
    try {
      _$result = _$v ??
          _$TrashBatchResponse._(
            affected: BuiltValueNullFieldError.checkNotNull(
                affected, r'TrashBatchResponse', 'affected'),
            missing: missing.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'missing';
        missing.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TrashBatchResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
