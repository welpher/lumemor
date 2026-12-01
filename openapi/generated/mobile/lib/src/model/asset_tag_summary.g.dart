// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_tag_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssetTagSummary extends AssetTagSummary {
  @override
  final String id;
  @override
  final String name;

  factory _$AssetTagSummary([void Function(AssetTagSummaryBuilder)? updates]) =>
      (AssetTagSummaryBuilder()..update(updates))._build();

  _$AssetTagSummary._({required this.id, required this.name}) : super._();
  @override
  AssetTagSummary rebuild(void Function(AssetTagSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetTagSummaryBuilder toBuilder() => AssetTagSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetTagSummary && id == other.id && name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetTagSummary')
          ..add('id', id)
          ..add('name', name))
        .toString();
  }
}

class AssetTagSummaryBuilder
    implements Builder<AssetTagSummary, AssetTagSummaryBuilder> {
  _$AssetTagSummary? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  AssetTagSummaryBuilder() {
    AssetTagSummary._defaults(this);
  }

  AssetTagSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetTagSummary other) {
    _$v = other as _$AssetTagSummary;
  }

  @override
  void update(void Function(AssetTagSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetTagSummary build() => _build();

  _$AssetTagSummary _build() {
    final _$result = _$v ??
        _$AssetTagSummary._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'AssetTagSummary', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'AssetTagSummary', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
