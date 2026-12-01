// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trash_settings_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TrashSettingsResponse extends TrashSettingsResponse {
  @override
  final int retentionDays;

  factory _$TrashSettingsResponse(
          [void Function(TrashSettingsResponseBuilder)? updates]) =>
      (TrashSettingsResponseBuilder()..update(updates))._build();

  _$TrashSettingsResponse._({required this.retentionDays}) : super._();
  @override
  TrashSettingsResponse rebuild(
          void Function(TrashSettingsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TrashSettingsResponseBuilder toBuilder() =>
      TrashSettingsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TrashSettingsResponse &&
        retentionDays == other.retentionDays;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, retentionDays.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TrashSettingsResponse')
          ..add('retentionDays', retentionDays))
        .toString();
  }
}

class TrashSettingsResponseBuilder
    implements Builder<TrashSettingsResponse, TrashSettingsResponseBuilder> {
  _$TrashSettingsResponse? _$v;

  int? _retentionDays;
  int? get retentionDays => _$this._retentionDays;
  set retentionDays(int? retentionDays) =>
      _$this._retentionDays = retentionDays;

  TrashSettingsResponseBuilder() {
    TrashSettingsResponse._defaults(this);
  }

  TrashSettingsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _retentionDays = $v.retentionDays;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TrashSettingsResponse other) {
    _$v = other as _$TrashSettingsResponse;
  }

  @override
  void update(void Function(TrashSettingsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TrashSettingsResponse build() => _build();

  _$TrashSettingsResponse _build() {
    final _$result = _$v ??
        _$TrashSettingsResponse._(
          retentionDays: BuiltValueNullFieldError.checkNotNull(
              retentionDays, r'TrashSettingsResponse', 'retentionDays'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
