// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cluster_detail.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ClusterDetail extends ClusterDetail {
  @override
  final String clusterId;
  @override
  final PersonLabel? label;
  @override
  final Date? birthDate;
  @override
  final String? avatarFaceId;
  @override
  final int photoCount;
  @override
  final BuiltList<FaceDetail> faces;

  factory _$ClusterDetail([void Function(ClusterDetailBuilder)? updates]) =>
      (ClusterDetailBuilder()..update(updates))._build();

  _$ClusterDetail._(
      {required this.clusterId,
      this.label,
      this.birthDate,
      this.avatarFaceId,
      required this.photoCount,
      required this.faces})
      : super._();
  @override
  ClusterDetail rebuild(void Function(ClusterDetailBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ClusterDetailBuilder toBuilder() => ClusterDetailBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ClusterDetail &&
        clusterId == other.clusterId &&
        label == other.label &&
        birthDate == other.birthDate &&
        avatarFaceId == other.avatarFaceId &&
        photoCount == other.photoCount &&
        faces == other.faces;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clusterId.hashCode);
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jc(_$hash, birthDate.hashCode);
    _$hash = $jc(_$hash, avatarFaceId.hashCode);
    _$hash = $jc(_$hash, photoCount.hashCode);
    _$hash = $jc(_$hash, faces.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ClusterDetail')
          ..add('clusterId', clusterId)
          ..add('label', label)
          ..add('birthDate', birthDate)
          ..add('avatarFaceId', avatarFaceId)
          ..add('photoCount', photoCount)
          ..add('faces', faces))
        .toString();
  }
}

class ClusterDetailBuilder
    implements Builder<ClusterDetail, ClusterDetailBuilder> {
  _$ClusterDetail? _$v;

  String? _clusterId;
  String? get clusterId => _$this._clusterId;
  set clusterId(String? clusterId) => _$this._clusterId = clusterId;

  PersonLabelBuilder? _label;
  PersonLabelBuilder get label => _$this._label ??= PersonLabelBuilder();
  set label(PersonLabelBuilder? label) => _$this._label = label;

  Date? _birthDate;
  Date? get birthDate => _$this._birthDate;
  set birthDate(Date? birthDate) => _$this._birthDate = birthDate;

  String? _avatarFaceId;
  String? get avatarFaceId => _$this._avatarFaceId;
  set avatarFaceId(String? avatarFaceId) => _$this._avatarFaceId = avatarFaceId;

  int? _photoCount;
  int? get photoCount => _$this._photoCount;
  set photoCount(int? photoCount) => _$this._photoCount = photoCount;

  ListBuilder<FaceDetail>? _faces;
  ListBuilder<FaceDetail> get faces =>
      _$this._faces ??= ListBuilder<FaceDetail>();
  set faces(ListBuilder<FaceDetail>? faces) => _$this._faces = faces;

  ClusterDetailBuilder() {
    ClusterDetail._defaults(this);
  }

  ClusterDetailBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clusterId = $v.clusterId;
      _label = $v.label?.toBuilder();
      _birthDate = $v.birthDate;
      _avatarFaceId = $v.avatarFaceId;
      _photoCount = $v.photoCount;
      _faces = $v.faces.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ClusterDetail other) {
    _$v = other as _$ClusterDetail;
  }

  @override
  void update(void Function(ClusterDetailBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ClusterDetail build() => _build();

  _$ClusterDetail _build() {
    _$ClusterDetail _$result;
    try {
      _$result = _$v ??
          _$ClusterDetail._(
            clusterId: BuiltValueNullFieldError.checkNotNull(
                clusterId, r'ClusterDetail', 'clusterId'),
            label: _label?.build(),
            birthDate: birthDate,
            avatarFaceId: avatarFaceId,
            photoCount: BuiltValueNullFieldError.checkNotNull(
                photoCount, r'ClusterDetail', 'photoCount'),
            faces: faces.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'label';
        _label?.build();

        _$failedField = 'faces';
        faces.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ClusterDetail', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
