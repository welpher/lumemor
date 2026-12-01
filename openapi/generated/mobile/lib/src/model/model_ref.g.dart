// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'model_ref.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ModelRef extends ModelRef {
  @override
  final String id;
  @override
  final ModelSlot slot;

  factory _$ModelRef([void Function(ModelRefBuilder)? updates]) =>
      (ModelRefBuilder()..update(updates))._build();

  _$ModelRef._({required this.id, required this.slot}) : super._();
  @override
  ModelRef rebuild(void Function(ModelRefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ModelRefBuilder toBuilder() => ModelRefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ModelRef && id == other.id && slot == other.slot;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, slot.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ModelRef')
          ..add('id', id)
          ..add('slot', slot))
        .toString();
  }
}

class ModelRefBuilder implements Builder<ModelRef, ModelRefBuilder> {
  _$ModelRef? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ModelSlot? _slot;
  ModelSlot? get slot => _$this._slot;
  set slot(ModelSlot? slot) => _$this._slot = slot;

  ModelRefBuilder() {
    ModelRef._defaults(this);
  }

  ModelRefBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _slot = $v.slot;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ModelRef other) {
    _$v = other as _$ModelRef;
  }

  @override
  void update(void Function(ModelRefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ModelRef build() => _build();

  _$ModelRef _build() {
    final _$result = _$v ??
        _$ModelRef._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'ModelRef', 'id'),
          slot:
              BuiltValueNullFieldError.checkNotNull(slot, r'ModelRef', 'slot'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
