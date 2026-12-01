// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'camera_facet_count.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CameraFacetCount extends CameraFacetCount {
  @override
  final String id;
  @override
  final String? make;
  @override
  final String? model;
  @override
  final int assetCount;

  factory _$CameraFacetCount(
          [void Function(CameraFacetCountBuilder)? updates]) =>
      (CameraFacetCountBuilder()..update(updates))._build();

  _$CameraFacetCount._(
      {required this.id, this.make, this.model, required this.assetCount})
      : super._();
  @override
  CameraFacetCount rebuild(void Function(CameraFacetCountBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CameraFacetCountBuilder toBuilder() =>
      CameraFacetCountBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CameraFacetCount &&
        id == other.id &&
        make == other.make &&
        model == other.model &&
        assetCount == other.assetCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, make.hashCode);
    _$hash = $jc(_$hash, model.hashCode);
    _$hash = $jc(_$hash, assetCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CameraFacetCount')
          ..add('id', id)
          ..add('make', make)
          ..add('model', model)
          ..add('assetCount', assetCount))
        .toString();
  }
}

class CameraFacetCountBuilder
    implements Builder<CameraFacetCount, CameraFacetCountBuilder> {
  _$CameraFacetCount? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _make;
  String? get make => _$this._make;
  set make(String? make) => _$this._make = make;

  String? _model;
  String? get model => _$this._model;
  set model(String? model) => _$this._model = model;

  int? _assetCount;
  int? get assetCount => _$this._assetCount;
  set assetCount(int? assetCount) => _$this._assetCount = assetCount;

  CameraFacetCountBuilder() {
    CameraFacetCount._defaults(this);
  }

  CameraFacetCountBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _make = $v.make;
      _model = $v.model;
      _assetCount = $v.assetCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CameraFacetCount other) {
    _$v = other as _$CameraFacetCount;
  }

  @override
  void update(void Function(CameraFacetCountBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CameraFacetCount build() => _build();

  _$CameraFacetCount _build() {
    final _$result = _$v ??
        _$CameraFacetCount._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'CameraFacetCount', 'id'),
          make: make,
          model: model,
          assetCount: BuiltValueNullFieldError.checkNotNull(
              assetCount, r'CameraFacetCount', 'assetCount'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
