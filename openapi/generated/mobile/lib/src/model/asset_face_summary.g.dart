// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_face_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssetFaceSummary extends AssetFaceSummary {
  @override
  final String id;
  @override
  final double score;
  @override
  final String thumbnail;
  @override
  final FaceBbox bbox;
  @override
  final String? clusterId;
  @override
  final PersonLabel? label;
  @override
  final Date? birthDate;

  factory _$AssetFaceSummary(
          [void Function(AssetFaceSummaryBuilder)? updates]) =>
      (AssetFaceSummaryBuilder()..update(updates))._build();

  _$AssetFaceSummary._(
      {required this.id,
      required this.score,
      required this.thumbnail,
      required this.bbox,
      this.clusterId,
      this.label,
      this.birthDate})
      : super._();
  @override
  AssetFaceSummary rebuild(void Function(AssetFaceSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetFaceSummaryBuilder toBuilder() =>
      AssetFaceSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetFaceSummary &&
        id == other.id &&
        score == other.score &&
        thumbnail == other.thumbnail &&
        bbox == other.bbox &&
        clusterId == other.clusterId &&
        label == other.label &&
        birthDate == other.birthDate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, score.hashCode);
    _$hash = $jc(_$hash, thumbnail.hashCode);
    _$hash = $jc(_$hash, bbox.hashCode);
    _$hash = $jc(_$hash, clusterId.hashCode);
    _$hash = $jc(_$hash, label.hashCode);
    _$hash = $jc(_$hash, birthDate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetFaceSummary')
          ..add('id', id)
          ..add('score', score)
          ..add('thumbnail', thumbnail)
          ..add('bbox', bbox)
          ..add('clusterId', clusterId)
          ..add('label', label)
          ..add('birthDate', birthDate))
        .toString();
  }
}

class AssetFaceSummaryBuilder
    implements Builder<AssetFaceSummary, AssetFaceSummaryBuilder> {
  _$AssetFaceSummary? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  double? _score;
  double? get score => _$this._score;
  set score(double? score) => _$this._score = score;

  String? _thumbnail;
  String? get thumbnail => _$this._thumbnail;
  set thumbnail(String? thumbnail) => _$this._thumbnail = thumbnail;

  FaceBboxBuilder? _bbox;
  FaceBboxBuilder get bbox => _$this._bbox ??= FaceBboxBuilder();
  set bbox(FaceBboxBuilder? bbox) => _$this._bbox = bbox;

  String? _clusterId;
  String? get clusterId => _$this._clusterId;
  set clusterId(String? clusterId) => _$this._clusterId = clusterId;

  PersonLabelBuilder? _label;
  PersonLabelBuilder get label => _$this._label ??= PersonLabelBuilder();
  set label(PersonLabelBuilder? label) => _$this._label = label;

  Date? _birthDate;
  Date? get birthDate => _$this._birthDate;
  set birthDate(Date? birthDate) => _$this._birthDate = birthDate;

  AssetFaceSummaryBuilder() {
    AssetFaceSummary._defaults(this);
  }

  AssetFaceSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _score = $v.score;
      _thumbnail = $v.thumbnail;
      _bbox = $v.bbox.toBuilder();
      _clusterId = $v.clusterId;
      _label = $v.label?.toBuilder();
      _birthDate = $v.birthDate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetFaceSummary other) {
    _$v = other as _$AssetFaceSummary;
  }

  @override
  void update(void Function(AssetFaceSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetFaceSummary build() => _build();

  _$AssetFaceSummary _build() {
    _$AssetFaceSummary _$result;
    try {
      _$result = _$v ??
          _$AssetFaceSummary._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'AssetFaceSummary', 'id'),
            score: BuiltValueNullFieldError.checkNotNull(
                score, r'AssetFaceSummary', 'score'),
            thumbnail: BuiltValueNullFieldError.checkNotNull(
                thumbnail, r'AssetFaceSummary', 'thumbnail'),
            bbox: bbox.build(),
            clusterId: clusterId,
            label: _label?.build(),
            birthDate: birthDate,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'bbox';
        bbox.build();

        _$failedField = 'label';
        _label?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AssetFaceSummary', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
