// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rebuild_derivatives_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RebuildDerivativesResponse extends RebuildDerivativesResponse {
  @override
  final String jobRunId;

  factory _$RebuildDerivativesResponse(
          [void Function(RebuildDerivativesResponseBuilder)? updates]) =>
      (RebuildDerivativesResponseBuilder()..update(updates))._build();

  _$RebuildDerivativesResponse._({required this.jobRunId}) : super._();
  @override
  RebuildDerivativesResponse rebuild(
          void Function(RebuildDerivativesResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RebuildDerivativesResponseBuilder toBuilder() =>
      RebuildDerivativesResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RebuildDerivativesResponse && jobRunId == other.jobRunId;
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
    return (newBuiltValueToStringHelper(r'RebuildDerivativesResponse')
          ..add('jobRunId', jobRunId))
        .toString();
  }
}

class RebuildDerivativesResponseBuilder
    implements
        Builder<RebuildDerivativesResponse, RebuildDerivativesResponseBuilder> {
  _$RebuildDerivativesResponse? _$v;

  String? _jobRunId;
  String? get jobRunId => _$this._jobRunId;
  set jobRunId(String? jobRunId) => _$this._jobRunId = jobRunId;

  RebuildDerivativesResponseBuilder() {
    RebuildDerivativesResponse._defaults(this);
  }

  RebuildDerivativesResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _jobRunId = $v.jobRunId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RebuildDerivativesResponse other) {
    _$v = other as _$RebuildDerivativesResponse;
  }

  @override
  void update(void Function(RebuildDerivativesResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RebuildDerivativesResponse build() => _build();

  _$RebuildDerivativesResponse _build() {
    final _$result = _$v ??
        _$RebuildDerivativesResponse._(
          jobRunId: BuiltValueNullFieldError.checkNotNull(
              jobRunId, r'RebuildDerivativesResponse', 'jobRunId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
