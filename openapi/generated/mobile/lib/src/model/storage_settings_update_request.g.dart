// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'storage_settings_update_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StorageSettingsUpdateRequest extends StorageSettingsUpdateRequest {
  @override
  final String template;

  factory _$StorageSettingsUpdateRequest(
          [void Function(StorageSettingsUpdateRequestBuilder)? updates]) =>
      (StorageSettingsUpdateRequestBuilder()..update(updates))._build();

  _$StorageSettingsUpdateRequest._({required this.template}) : super._();
  @override
  StorageSettingsUpdateRequest rebuild(
          void Function(StorageSettingsUpdateRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StorageSettingsUpdateRequestBuilder toBuilder() =>
      StorageSettingsUpdateRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StorageSettingsUpdateRequest && template == other.template;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, template.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StorageSettingsUpdateRequest')
          ..add('template', template))
        .toString();
  }
}

class StorageSettingsUpdateRequestBuilder
    implements
        Builder<StorageSettingsUpdateRequest,
            StorageSettingsUpdateRequestBuilder> {
  _$StorageSettingsUpdateRequest? _$v;

  String? _template;
  String? get template => _$this._template;
  set template(String? template) => _$this._template = template;

  StorageSettingsUpdateRequestBuilder() {
    StorageSettingsUpdateRequest._defaults(this);
  }

  StorageSettingsUpdateRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _template = $v.template;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StorageSettingsUpdateRequest other) {
    _$v = other as _$StorageSettingsUpdateRequest;
  }

  @override
  void update(void Function(StorageSettingsUpdateRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StorageSettingsUpdateRequest build() => _build();

  _$StorageSettingsUpdateRequest _build() {
    final _$result = _$v ??
        _$StorageSettingsUpdateRequest._(
          template: BuiltValueNullFieldError.checkNotNull(
              template, r'StorageSettingsUpdateRequest', 'template'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
