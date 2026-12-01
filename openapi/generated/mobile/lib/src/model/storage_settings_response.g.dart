// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'storage_settings_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$StorageSettingsResponse extends StorageSettingsResponse {
  @override
  final String template;
  @override
  final String samplePath;
  @override
  final BuiltList<String> presets;

  factory _$StorageSettingsResponse(
          [void Function(StorageSettingsResponseBuilder)? updates]) =>
      (StorageSettingsResponseBuilder()..update(updates))._build();

  _$StorageSettingsResponse._(
      {required this.template, required this.samplePath, required this.presets})
      : super._();
  @override
  StorageSettingsResponse rebuild(
          void Function(StorageSettingsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  StorageSettingsResponseBuilder toBuilder() =>
      StorageSettingsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is StorageSettingsResponse &&
        template == other.template &&
        samplePath == other.samplePath &&
        presets == other.presets;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, template.hashCode);
    _$hash = $jc(_$hash, samplePath.hashCode);
    _$hash = $jc(_$hash, presets.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'StorageSettingsResponse')
          ..add('template', template)
          ..add('samplePath', samplePath)
          ..add('presets', presets))
        .toString();
  }
}

class StorageSettingsResponseBuilder
    implements
        Builder<StorageSettingsResponse, StorageSettingsResponseBuilder> {
  _$StorageSettingsResponse? _$v;

  String? _template;
  String? get template => _$this._template;
  set template(String? template) => _$this._template = template;

  String? _samplePath;
  String? get samplePath => _$this._samplePath;
  set samplePath(String? samplePath) => _$this._samplePath = samplePath;

  ListBuilder<String>? _presets;
  ListBuilder<String> get presets => _$this._presets ??= ListBuilder<String>();
  set presets(ListBuilder<String>? presets) => _$this._presets = presets;

  StorageSettingsResponseBuilder() {
    StorageSettingsResponse._defaults(this);
  }

  StorageSettingsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _template = $v.template;
      _samplePath = $v.samplePath;
      _presets = $v.presets.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(StorageSettingsResponse other) {
    _$v = other as _$StorageSettingsResponse;
  }

  @override
  void update(void Function(StorageSettingsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  StorageSettingsResponse build() => _build();

  _$StorageSettingsResponse _build() {
    _$StorageSettingsResponse _$result;
    try {
      _$result = _$v ??
          _$StorageSettingsResponse._(
            template: BuiltValueNullFieldError.checkNotNull(
                template, r'StorageSettingsResponse', 'template'),
            samplePath: BuiltValueNullFieldError.checkNotNull(
                samplePath, r'StorageSettingsResponse', 'samplePath'),
            presets: presets.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'presets';
        presets.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'StorageSettingsResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
