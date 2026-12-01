// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_list_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelListResponse extends ModelListResponse {
  @override
  final BuiltList<ModelResponse> models;
  @override
  final JobRunResponse download;
  @override
  final BuiltList<SlotStateResponse> slots;
  @override
  final BuiltList<ModelCatalogEntry> official;

  factory _$ModelListResponse(
          [void Function(ModelListResponseBuilder)? updates]) =>
      (ModelListResponseBuilder()..update(updates))._build();

  _$ModelListResponse._(
      {required this.models,
      required this.download,
      required this.slots,
      required this.official})
      : super._();
  @override
  ModelListResponse rebuild(void Function(ModelListResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelListResponseBuilder toBuilder() =>
      ModelListResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelListResponse &&
        models == other.models &&
        download == other.download &&
        slots == other.slots &&
        official == other.official;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, models.hashCode);
    _$hash = $jc(_$hash, download.hashCode);
    _$hash = $jc(_$hash, slots.hashCode);
    _$hash = $jc(_$hash, official.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelListResponse')
          ..add('models', models)
          ..add('download', download)
          ..add('slots', slots)
          ..add('official', official))
        .toString();
  }
}

class ModelListResponseBuilder
    implements Builder<ModelListResponse, ModelListResponseBuilder> {
  _$ModelListResponse? _$v;

  ListBuilder<ModelResponse>? _models;
  ListBuilder<ModelResponse> get models =>
      _$this._models ??= ListBuilder<ModelResponse>();
  set models(ListBuilder<ModelResponse>? models) => _$this._models = models;

  JobRunResponseBuilder? _download;
  JobRunResponseBuilder get download =>
      _$this._download ??= JobRunResponseBuilder();
  set download(JobRunResponseBuilder? download) => _$this._download = download;

  ListBuilder<SlotStateResponse>? _slots;
  ListBuilder<SlotStateResponse> get slots =>
      _$this._slots ??= ListBuilder<SlotStateResponse>();
  set slots(ListBuilder<SlotStateResponse>? slots) => _$this._slots = slots;

  ListBuilder<ModelCatalogEntry>? _official;
  ListBuilder<ModelCatalogEntry> get official =>
      _$this._official ??= ListBuilder<ModelCatalogEntry>();
  set official(ListBuilder<ModelCatalogEntry>? official) =>
      _$this._official = official;

  ModelListResponseBuilder() {
    ModelListResponse._defaults(this);
  }

  ModelListResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _models = $v.models.toBuilder();
      _download = $v.download.toBuilder();
      _slots = $v.slots.toBuilder();
      _official = $v.official.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelListResponse other) {
    _$v = other as _$ModelListResponse;
  }

  @override
  void update(void Function(ModelListResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelListResponse build() => _build();

  _$ModelListResponse _build() {
    _$ModelListResponse _$result;
    try {
      _$result = _$v ??
          _$ModelListResponse._(
            models: models.build(),
            download: download.build(),
            slots: slots.build(),
            official: official.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'models';
        models.build();
        _$failedField = 'download';
        download.build();
        _$failedField = 'slots';
        slots.build();
        _$failedField = 'official';
        official.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ModelListResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
