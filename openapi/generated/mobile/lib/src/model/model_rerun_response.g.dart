// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_rerun_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelRerunResponse extends ModelRerunResponse {
  @override
  final String jobRunId;

  factory _$ModelRerunResponse(
          [void Function(ModelRerunResponseBuilder)? updates]) =>
      (ModelRerunResponseBuilder()..update(updates))._build();

  _$ModelRerunResponse._({required this.jobRunId}) : super._();
  @override
  ModelRerunResponse rebuild(
          void Function(ModelRerunResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelRerunResponseBuilder toBuilder() =>
      ModelRerunResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelRerunResponse && jobRunId == other.jobRunId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, jobRunId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelRerunResponse')
          ..add('jobRunId', jobRunId))
        .toString();
  }
}

class ModelRerunResponseBuilder
    implements Builder<ModelRerunResponse, ModelRerunResponseBuilder> {
  _$ModelRerunResponse? _$v;

  String? _jobRunId;
  String? get jobRunId => _$this._jobRunId;
  set jobRunId(String? jobRunId) => _$this._jobRunId = jobRunId;

  ModelRerunResponseBuilder() {
    ModelRerunResponse._defaults(this);
  }

  ModelRerunResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _jobRunId = $v.jobRunId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelRerunResponse other) {
    _$v = other as _$ModelRerunResponse;
  }

  @override
  void update(void Function(ModelRerunResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelRerunResponse build() => _build();

  _$ModelRerunResponse _build() {
    final _$result = _$v ??
        _$ModelRerunResponse._(
          jobRunId: BuiltValueNullFieldError.checkNotNull(
              jobRunId, r'ModelRerunResponse', 'jobRunId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
