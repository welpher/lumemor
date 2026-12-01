// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'places_rerun_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PlacesRerunResponse extends PlacesRerunResponse {
  @override
  final String jobRunId;

  factory _$PlacesRerunResponse(
          [void Function(PlacesRerunResponseBuilder)? updates]) =>
      (PlacesRerunResponseBuilder()..update(updates))._build();

  _$PlacesRerunResponse._({required this.jobRunId}) : super._();
  @override
  PlacesRerunResponse rebuild(
          void Function(PlacesRerunResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlacesRerunResponseBuilder toBuilder() =>
      PlacesRerunResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlacesRerunResponse && jobRunId == other.jobRunId;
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
    return (newBuiltValueToStringHelper(r'PlacesRerunResponse')
          ..add('jobRunId', jobRunId))
        .toString();
  }
}

class PlacesRerunResponseBuilder
    implements Builder<PlacesRerunResponse, PlacesRerunResponseBuilder> {
  _$PlacesRerunResponse? _$v;

  String? _jobRunId;
  String? get jobRunId => _$this._jobRunId;
  set jobRunId(String? jobRunId) => _$this._jobRunId = jobRunId;

  PlacesRerunResponseBuilder() {
    PlacesRerunResponse._defaults(this);
  }

  PlacesRerunResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _jobRunId = $v.jobRunId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlacesRerunResponse other) {
    _$v = other as _$PlacesRerunResponse;
  }

  @override
  void update(void Function(PlacesRerunResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlacesRerunResponse build() => _build();

  _$PlacesRerunResponse _build() {
    final _$result = _$v ??
        _$PlacesRerunResponse._(
          jobRunId: BuiltValueNullFieldError.checkNotNull(
              jobRunId, r'PlacesRerunResponse', 'jobRunId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
