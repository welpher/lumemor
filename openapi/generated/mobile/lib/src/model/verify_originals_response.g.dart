// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_originals_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$VerifyOriginalsResponse extends VerifyOriginalsResponse {
  @override
  final String jobRunId;

  factory _$VerifyOriginalsResponse(
          [void Function(VerifyOriginalsResponseBuilder)? updates]) =>
      (VerifyOriginalsResponseBuilder()..update(updates))._build();

  _$VerifyOriginalsResponse._({required this.jobRunId}) : super._();
  @override
  VerifyOriginalsResponse rebuild(
          void Function(VerifyOriginalsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  VerifyOriginalsResponseBuilder toBuilder() =>
      VerifyOriginalsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is VerifyOriginalsResponse && jobRunId == other.jobRunId;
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
    return (newBuiltValueToStringHelper(r'VerifyOriginalsResponse')
          ..add('jobRunId', jobRunId))
        .toString();
  }
}

class VerifyOriginalsResponseBuilder
    implements
        Builder<VerifyOriginalsResponse, VerifyOriginalsResponseBuilder> {
  _$VerifyOriginalsResponse? _$v;

  String? _jobRunId;
  String? get jobRunId => _$this._jobRunId;
  set jobRunId(String? jobRunId) => _$this._jobRunId = jobRunId;

  VerifyOriginalsResponseBuilder() {
    VerifyOriginalsResponse._defaults(this);
  }

  VerifyOriginalsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _jobRunId = $v.jobRunId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(VerifyOriginalsResponse other) {
    _$v = other as _$VerifyOriginalsResponse;
  }

  @override
  void update(void Function(VerifyOriginalsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  VerifyOriginalsResponse build() => _build();

  _$VerifyOriginalsResponse _build() {
    final _$result = _$v ??
        _$VerifyOriginalsResponse._(
          jobRunId: BuiltValueNullFieldError.checkNotNull(
              jobRunId, r'VerifyOriginalsResponse', 'jobRunId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
