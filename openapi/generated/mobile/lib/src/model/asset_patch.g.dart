// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_patch.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssetPatch extends AssetPatch {
  @override
  final String? description;
  @override
  final bool? isArchived;
  @override
  final DateTime? takenAt;
  @override
  final double? latitude;
  @override
  final double? longitude;

  factory _$AssetPatch([void Function(AssetPatchBuilder)? updates]) =>
      (AssetPatchBuilder()..update(updates))._build();

  _$AssetPatch._(
      {this.description,
      this.isArchived,
      this.takenAt,
      this.latitude,
      this.longitude})
      : super._();
  @override
  AssetPatch rebuild(void Function(AssetPatchBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetPatchBuilder toBuilder() => AssetPatchBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetPatch &&
        description == other.description &&
        isArchived == other.isArchived &&
        takenAt == other.takenAt &&
        latitude == other.latitude &&
        longitude == other.longitude;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, isArchived.hashCode);
    _$hash = $jc(_$hash, takenAt.hashCode);
    _$hash = $jc(_$hash, latitude.hashCode);
    _$hash = $jc(_$hash, longitude.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetPatch')
          ..add('description', description)
          ..add('isArchived', isArchived)
          ..add('takenAt', takenAt)
          ..add('latitude', latitude)
          ..add('longitude', longitude))
        .toString();
  }
}

class AssetPatchBuilder implements Builder<AssetPatch, AssetPatchBuilder> {
  _$AssetPatch? _$v;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  bool? _isArchived;
  bool? get isArchived => _$this._isArchived;
  set isArchived(bool? isArchived) => _$this._isArchived = isArchived;

  DateTime? _takenAt;
  DateTime? get takenAt => _$this._takenAt;
  set takenAt(DateTime? takenAt) => _$this._takenAt = takenAt;

  double? _latitude;
  double? get latitude => _$this._latitude;
  set latitude(double? latitude) => _$this._latitude = latitude;

  double? _longitude;
  double? get longitude => _$this._longitude;
  set longitude(double? longitude) => _$this._longitude = longitude;

  AssetPatchBuilder() {
    AssetPatch._defaults(this);
  }

  AssetPatchBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _description = $v.description;
      _isArchived = $v.isArchived;
      _takenAt = $v.takenAt;
      _latitude = $v.latitude;
      _longitude = $v.longitude;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetPatch other) {
    _$v = other as _$AssetPatch;
  }

  @override
  void update(void Function(AssetPatchBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetPatch build() => _build();

  _$AssetPatch _build() {
    final _$result = _$v ??
        _$AssetPatch._(
          description: description,
          isArchived: isArchived,
          takenAt: takenAt,
          latitude: latitude,
          longitude: longitude,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
