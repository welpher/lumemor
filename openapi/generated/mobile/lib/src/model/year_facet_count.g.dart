// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'year_facet_count.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$YearFacetCount extends YearFacetCount {
  @override
  final int year;
  @override
  final int assetCount;

  factory _$YearFacetCount([void Function(YearFacetCountBuilder)? updates]) =>
      (YearFacetCountBuilder()..update(updates))._build();

  _$YearFacetCount._({required this.year, required this.assetCount})
      : super._();
  @override
  YearFacetCount rebuild(void Function(YearFacetCountBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  YearFacetCountBuilder toBuilder() => YearFacetCountBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is YearFacetCount &&
        year == other.year &&
        assetCount == other.assetCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, year.hashCode);
    _$hash = $jc(_$hash, assetCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'YearFacetCount')
          ..add('year', year)
          ..add('assetCount', assetCount))
        .toString();
  }
}

class YearFacetCountBuilder
    implements Builder<YearFacetCount, YearFacetCountBuilder> {
  _$YearFacetCount? _$v;

  int? _year;
  int? get year => _$this._year;
  set year(int? year) => _$this._year = year;

  int? _assetCount;
  int? get assetCount => _$this._assetCount;
  set assetCount(int? assetCount) => _$this._assetCount = assetCount;

  YearFacetCountBuilder() {
    YearFacetCount._defaults(this);
  }

  YearFacetCountBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _year = $v.year;
      _assetCount = $v.assetCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(YearFacetCount other) {
    _$v = other as _$YearFacetCount;
  }

  @override
  void update(void Function(YearFacetCountBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  YearFacetCount build() => _build();

  _$YearFacetCount _build() {
    final _$result = _$v ??
        _$YearFacetCount._(
          year: BuiltValueNullFieldError.checkNotNull(
              year, r'YearFacetCount', 'year'),
          assetCount: BuiltValueNullFieldError.checkNotNull(
              assetCount, r'YearFacetCount', 'assetCount'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
