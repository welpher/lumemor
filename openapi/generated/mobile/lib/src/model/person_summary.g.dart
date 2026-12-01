// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'person_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PersonSummary extends PersonSummary {
  @override
  final String clusterId;
  @override
  final String name;
  @override
  final int photoCount;
  @override
  final String representativeFaceId;
  @override
  final String thumbnail;

  factory _$PersonSummary([void Function(PersonSummaryBuilder)? updates]) =>
      (PersonSummaryBuilder()..update(updates))._build();

  _$PersonSummary._(
      {required this.clusterId,
      required this.name,
      required this.photoCount,
      required this.representativeFaceId,
      required this.thumbnail})
      : super._();
  @override
  PersonSummary rebuild(void Function(PersonSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PersonSummaryBuilder toBuilder() => PersonSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PersonSummary &&
        clusterId == other.clusterId &&
        name == other.name &&
        photoCount == other.photoCount &&
        representativeFaceId == other.representativeFaceId &&
        thumbnail == other.thumbnail;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clusterId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, photoCount.hashCode);
    _$hash = $jc(_$hash, representativeFaceId.hashCode);
    _$hash = $jc(_$hash, thumbnail.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PersonSummary')
          ..add('clusterId', clusterId)
          ..add('name', name)
          ..add('photoCount', photoCount)
          ..add('representativeFaceId', representativeFaceId)
          ..add('thumbnail', thumbnail))
        .toString();
  }
}

class PersonSummaryBuilder
    implements Builder<PersonSummary, PersonSummaryBuilder> {
  _$PersonSummary? _$v;

  String? _clusterId;
  String? get clusterId => _$this._clusterId;
  set clusterId(String? clusterId) => _$this._clusterId = clusterId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  int? _photoCount;
  int? get photoCount => _$this._photoCount;
  set photoCount(int? photoCount) => _$this._photoCount = photoCount;

  String? _representativeFaceId;
  String? get representativeFaceId => _$this._representativeFaceId;
  set representativeFaceId(String? representativeFaceId) =>
      _$this._representativeFaceId = representativeFaceId;

  String? _thumbnail;
  String? get thumbnail => _$this._thumbnail;
  set thumbnail(String? thumbnail) => _$this._thumbnail = thumbnail;

  PersonSummaryBuilder() {
    PersonSummary._defaults(this);
  }

  PersonSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clusterId = $v.clusterId;
      _name = $v.name;
      _photoCount = $v.photoCount;
      _representativeFaceId = $v.representativeFaceId;
      _thumbnail = $v.thumbnail;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PersonSummary other) {
    _$v = other as _$PersonSummary;
  }

  @override
  void update(void Function(PersonSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PersonSummary build() => _build();

  _$PersonSummary _build() {
    final _$result = _$v ??
        _$PersonSummary._(
          clusterId: BuiltValueNullFieldError.checkNotNull(
              clusterId, r'PersonSummary', 'clusterId'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'PersonSummary', 'name'),
          photoCount: BuiltValueNullFieldError.checkNotNull(
              photoCount, r'PersonSummary', 'photoCount'),
          representativeFaceId: BuiltValueNullFieldError.checkNotNull(
              representativeFaceId, r'PersonSummary', 'representativeFaceId'),
          thumbnail: BuiltValueNullFieldError.checkNotNull(
              thumbnail, r'PersonSummary', 'thumbnail'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
