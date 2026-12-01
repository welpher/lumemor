// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tag_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TagSummary extends TagSummary {
  @override
  final String id;
  @override
  final String name;
  @override
  final int assetCount;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  factory _$TagSummary([void Function(TagSummaryBuilder)? updates]) =>
      (TagSummaryBuilder()..update(updates))._build();

  _$TagSummary._(
      {required this.id,
      required this.name,
      required this.assetCount,
      required this.createdAt,
      required this.updatedAt})
      : super._();
  @override
  TagSummary rebuild(void Function(TagSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TagSummaryBuilder toBuilder() => TagSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TagSummary &&
        id == other.id &&
        name == other.name &&
        assetCount == other.assetCount &&
        createdAt == other.createdAt &&
        updatedAt == other.updatedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, assetCount.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TagSummary')
          ..add('id', id)
          ..add('name', name)
          ..add('assetCount', assetCount)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt))
        .toString();
  }
}

class TagSummaryBuilder implements Builder<TagSummary, TagSummaryBuilder> {
  _$TagSummary? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  int? _assetCount;
  int? get assetCount => _$this._assetCount;
  set assetCount(int? assetCount) => _$this._assetCount = assetCount;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  TagSummaryBuilder() {
    TagSummary._defaults(this);
  }

  TagSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _assetCount = $v.assetCount;
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TagSummary other) {
    _$v = other as _$TagSummary;
  }

  @override
  void update(void Function(TagSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TagSummary build() => _build();

  _$TagSummary _build() {
    final _$result = _$v ??
        _$TagSummary._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'TagSummary', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'TagSummary', 'name'),
          assetCount: BuiltValueNullFieldError.checkNotNull(
              assetCount, r'TagSummary', 'assetCount'),
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'TagSummary', 'createdAt'),
          updatedAt: BuiltValueNullFieldError.checkNotNull(
              updatedAt, r'TagSummary', 'updatedAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
