// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot_state_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SlotStateResponse extends SlotStateResponse {
  @override
  final ModelSlot slot;
  @override
  final SlotState state;
  @override
  final String? modelId;
  @override
  final SlotStateResponseSource? source_;
  @override
  final SlotStateResponseProgress? progress;

  factory _$SlotStateResponse(
          [void Function(SlotStateResponseBuilder)? updates]) =>
      (SlotStateResponseBuilder()..update(updates))._build();

  _$SlotStateResponse._(
      {required this.slot,
      required this.state,
      this.modelId,
      this.source_,
      this.progress})
      : super._();
  @override
  SlotStateResponse rebuild(void Function(SlotStateResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SlotStateResponseBuilder toBuilder() =>
      SlotStateResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SlotStateResponse &&
        slot == other.slot &&
        state == other.state &&
        modelId == other.modelId &&
        source_ == other.source_ &&
        progress == other.progress;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, slot.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jc(_$hash, modelId.hashCode);
    _$hash = $jc(_$hash, source_.hashCode);
    _$hash = $jc(_$hash, progress.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SlotStateResponse')
          ..add('slot', slot)
          ..add('state', state)
          ..add('modelId', modelId)
          ..add('source_', source_)
          ..add('progress', progress))
        .toString();
  }
}

class SlotStateResponseBuilder
    implements Builder<SlotStateResponse, SlotStateResponseBuilder> {
  _$SlotStateResponse? _$v;

  ModelSlot? _slot;
  ModelSlot? get slot => _$this._slot;
  set slot(ModelSlot? slot) => _$this._slot = slot;

  SlotState? _state;
  SlotState? get state => _$this._state;
  set state(SlotState? state) => _$this._state = state;

  String? _modelId;
  String? get modelId => _$this._modelId;
  set modelId(String? modelId) => _$this._modelId = modelId;

  SlotStateResponseSourceBuilder? _source_;
  SlotStateResponseSourceBuilder get source_ =>
      _$this._source_ ??= SlotStateResponseSourceBuilder();
  set source_(SlotStateResponseSourceBuilder? source_) =>
      _$this._source_ = source_;

  SlotStateResponseProgressBuilder? _progress;
  SlotStateResponseProgressBuilder get progress =>
      _$this._progress ??= SlotStateResponseProgressBuilder();
  set progress(SlotStateResponseProgressBuilder? progress) =>
      _$this._progress = progress;

  SlotStateResponseBuilder() {
    SlotStateResponse._defaults(this);
  }

  SlotStateResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _slot = $v.slot;
      _state = $v.state;
      _modelId = $v.modelId;
      _source_ = $v.source_?.toBuilder();
      _progress = $v.progress?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SlotStateResponse other) {
    _$v = other as _$SlotStateResponse;
  }

  @override
  void update(void Function(SlotStateResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SlotStateResponse build() => _build();

  _$SlotStateResponse _build() {
    _$SlotStateResponse _$result;
    try {
      _$result = _$v ??
          _$SlotStateResponse._(
            slot: BuiltValueNullFieldError.checkNotNull(
                slot, r'SlotStateResponse', 'slot'),
            state: BuiltValueNullFieldError.checkNotNull(
                state, r'SlotStateResponse', 'state'),
            modelId: modelId,
            source_: _source_?.build(),
            progress: _progress?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'source_';
        _source_?.build();
        _$failedField = 'progress';
        _progress?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SlotStateResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
