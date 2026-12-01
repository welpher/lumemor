// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kind_facet_count.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$KindFacetCount extends KindFacetCount {
  @override
  final MediaKind kind;
  @override
  final int assetCount;

  factory _$KindFacetCount([void Function(KindFacetCountBuilder)? updates]) =>
      (KindFacetCountBuilder()..update(updates))._build();

  _$KindFacetCount._({required this.kind, required this.assetCount})
      : super._();
  @override
  KindFacetCount rebuild(void Function(KindFacetCountBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  KindFacetCountBuilder toBuilder() => KindFacetCountBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is KindFacetCount &&
        kind == other.kind &&
        assetCount == other.assetCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, assetCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'KindFacetCount')
          ..add('kind', kind)
          ..add('assetCount', assetCount))
        .toString();
  }
}

class KindFacetCountBuilder
    implements Builder<KindFacetCount, KindFacetCountBuilder> {
  _$KindFacetCount? _$v;

  MediaKind? _kind;
  MediaKind? get kind => _$this._kind;
  set kind(MediaKind? kind) => _$this._kind = kind;

  int? _assetCount;
  int? get assetCount => _$this._assetCount;
  set assetCount(int? assetCount) => _$this._assetCount = assetCount;

  KindFacetCountBuilder() {
    KindFacetCount._defaults(this);
  }

  KindFacetCountBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _kind = $v.kind;
      _assetCount = $v.assetCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(KindFacetCount other) {
    _$v = other as _$KindFacetCount;
  }

  @override
  void update(void Function(KindFacetCountBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  KindFacetCount build() => _build();

  _$KindFacetCount _build() {
    final _$result = _$v ??
        _$KindFacetCount._(
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'KindFacetCount', 'kind'),
          assetCount: BuiltValueNullFieldError.checkNotNull(
              assetCount, r'KindFacetCount', 'assetCount'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
