// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_place_ref.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssetPlaceRef extends AssetPlaceRef {
  @override
  final int placeId;
  @override
  final String name;

  factory _$AssetPlaceRef([void Function(AssetPlaceRefBuilder)? updates]) =>
      (AssetPlaceRefBuilder()..update(updates))._build();

  _$AssetPlaceRef._({required this.placeId, required this.name}) : super._();
  @override
  AssetPlaceRef rebuild(void Function(AssetPlaceRefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetPlaceRefBuilder toBuilder() => AssetPlaceRefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetPlaceRef &&
        placeId == other.placeId &&
        name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, placeId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetPlaceRef')
          ..add('placeId', placeId)
          ..add('name', name))
        .toString();
  }
}

class AssetPlaceRefBuilder
    implements Builder<AssetPlaceRef, AssetPlaceRefBuilder> {
  _$AssetPlaceRef? _$v;

  int? _placeId;
  int? get placeId => _$this._placeId;
  set placeId(int? placeId) => _$this._placeId = placeId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  AssetPlaceRefBuilder() {
    AssetPlaceRef._defaults(this);
  }

  AssetPlaceRefBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _placeId = $v.placeId;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetPlaceRef other) {
    _$v = other as _$AssetPlaceRef;
  }

  @override
  void update(void Function(AssetPlaceRefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetPlaceRef build() => _build();

  _$AssetPlaceRef _build() {
    final _$result = _$v ??
        _$AssetPlaceRef._(
          placeId: BuiltValueNullFieldError.checkNotNull(
              placeId, r'AssetPlaceRef', 'placeId'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'AssetPlaceRef', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
