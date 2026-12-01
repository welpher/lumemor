// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'batch_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BatchResponse extends BatchResponse {
  @override
  final int affected;
  @override
  final BuiltList<String> missing;

  factory _$BatchResponse([void Function(BatchResponseBuilder)? updates]) =>
      (BatchResponseBuilder()..update(updates))._build();

  _$BatchResponse._({required this.affected, required this.missing})
      : super._();
  @override
  BatchResponse rebuild(void Function(BatchResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BatchResponseBuilder toBuilder() => BatchResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BatchResponse &&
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
    return (newBuiltValueToStringHelper(r'BatchResponse')
          ..add('affected', affected)
          ..add('missing', missing))
        .toString();
  }
}

class BatchResponseBuilder
    implements Builder<BatchResponse, BatchResponseBuilder> {
  _$BatchResponse? _$v;

  int? _affected;
  int? get affected => _$this._affected;
  set affected(int? affected) => _$this._affected = affected;

  ListBuilder<String>? _missing;
  ListBuilder<String> get missing => _$this._missing ??= ListBuilder<String>();
  set missing(ListBuilder<String>? missing) => _$this._missing = missing;

  BatchResponseBuilder() {
    BatchResponse._defaults(this);
  }

  BatchResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _affected = $v.affected;
      _missing = $v.missing.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BatchResponse other) {
    _$v = other as _$BatchResponse;
  }

  @override
  void update(void Function(BatchResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BatchResponse build() => _build();

  _$BatchResponse _build() {
    _$BatchResponse _$result;
    try {
      _$result = _$v ??
          _$BatchResponse._(
            affected: BuiltValueNullFieldError.checkNotNull(
                affected, r'BatchResponse', 'affected'),
            missing: missing.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'missing';
        missing.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'BatchResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
