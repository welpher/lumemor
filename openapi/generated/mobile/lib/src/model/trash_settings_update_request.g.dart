// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trash_settings_update_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TrashSettingsUpdateRequest extends TrashSettingsUpdateRequest {
  @override
  final int retentionDays;

  factory _$TrashSettingsUpdateRequest(
          [void Function(TrashSettingsUpdateRequestBuilder)? updates]) =>
      (TrashSettingsUpdateRequestBuilder()..update(updates))._build();

  _$TrashSettingsUpdateRequest._({required this.retentionDays}) : super._();
  @override
  TrashSettingsUpdateRequest rebuild(
          void Function(TrashSettingsUpdateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TrashSettingsUpdateRequestBuilder toBuilder() =>
      TrashSettingsUpdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TrashSettingsUpdateRequest &&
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
    return (newBuiltValueToStringHelper(r'TrashSettingsUpdateRequest')
          ..add('retentionDays', retentionDays))
        .toString();
  }
}

class TrashSettingsUpdateRequestBuilder
    implements
        Builder<TrashSettingsUpdateRequest, TrashSettingsUpdateRequestBuilder> {
  _$TrashSettingsUpdateRequest? _$v;

  int? _retentionDays;
  int? get retentionDays => _$this._retentionDays;
  set retentionDays(int? retentionDays) =>
      _$this._retentionDays = retentionDays;

  TrashSettingsUpdateRequestBuilder() {
    TrashSettingsUpdateRequest._defaults(this);
  }

  TrashSettingsUpdateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _retentionDays = $v.retentionDays;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TrashSettingsUpdateRequest other) {
    _$v = other as _$TrashSettingsUpdateRequest;
  }

  @override
  void update(void Function(TrashSettingsUpdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TrashSettingsUpdateRequest build() => _build();

  _$TrashSettingsUpdateRequest _build() {
    final _$result = _$v ??
        _$TrashSettingsUpdateRequest._(
          retentionDays: BuiltValueNullFieldError.checkNotNull(
              retentionDays, r'TrashSettingsUpdateRequest', 'retentionDays'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
