// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trash_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TrashResponse extends TrashResponse {
  @override
  final BuiltList<TrashItem> items;
  @override
  final int retentionDays;

  factory _$TrashResponse([void Function(TrashResponseBuilder)? updates]) =>
      (TrashResponseBuilder()..update(updates))._build();

  _$TrashResponse._({required this.items, required this.retentionDays})
      : super._();
  @override
  TrashResponse rebuild(void Function(TrashResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TrashResponseBuilder toBuilder() => TrashResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TrashResponse &&
        items == other.items &&
        retentionDays == other.retentionDays;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, retentionDays.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TrashResponse')
          ..add('items', items)
          ..add('retentionDays', retentionDays))
        .toString();
  }
}

class TrashResponseBuilder
    implements Builder<TrashResponse, TrashResponseBuilder> {
  _$TrashResponse? _$v;

  ListBuilder<TrashItem>? _items;
  ListBuilder<TrashItem> get items =>
      _$this._items ??= ListBuilder<TrashItem>();
  set items(ListBuilder<TrashItem>? items) => _$this._items = items;

  int? _retentionDays;
  int? get retentionDays => _$this._retentionDays;
  set retentionDays(int? retentionDays) =>
      _$this._retentionDays = retentionDays;

  TrashResponseBuilder() {
    TrashResponse._defaults(this);
  }

  TrashResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _retentionDays = $v.retentionDays;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TrashResponse other) {
    _$v = other as _$TrashResponse;
  }

  @override
  void update(void Function(TrashResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TrashResponse build() => _build();

  _$TrashResponse _build() {
    _$TrashResponse _$result;
    try {
      _$result = _$v ??
          _$TrashResponse._(
            items: items.build(),
            retentionDays: BuiltValueNullFieldError.checkNotNull(
                retentionDays, r'TrashResponse', 'retentionDays'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TrashResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
