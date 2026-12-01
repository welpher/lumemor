// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pipeline_counts.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PipelineCounts extends PipelineCounts {
  @override
  final PipelineJobCounts thumbnail;
  @override
  final PipelineJobCounts metadata;
  @override
  final PipelineJobCounts transcode;
  @override
  final PipelineJobCounts faceDetect;
  @override
  final PipelineJobCounts faceRecognize;
  @override
  final PipelineJobCounts clipEmbed;
  @override
  final PipelineJobCounts ocr;

  factory _$PipelineCounts([void Function(PipelineCountsBuilder)? updates]) =>
      (PipelineCountsBuilder()..update(updates))._build();

  _$PipelineCounts._(
      {required this.thumbnail,
      required this.metadata,
      required this.transcode,
      required this.faceDetect,
      required this.faceRecognize,
      required this.clipEmbed,
      required this.ocr})
      : super._();
  @override
  PipelineCounts rebuild(void Function(PipelineCountsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PipelineCountsBuilder toBuilder() => PipelineCountsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PipelineCounts &&
        thumbnail == other.thumbnail &&
        metadata == other.metadata &&
        transcode == other.transcode &&
        faceDetect == other.faceDetect &&
        faceRecognize == other.faceRecognize &&
        clipEmbed == other.clipEmbed &&
        ocr == other.ocr;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, thumbnail.hashCode);
    _$hash = $jc(_$hash, metadata.hashCode);
    _$hash = $jc(_$hash, transcode.hashCode);
    _$hash = $jc(_$hash, faceDetect.hashCode);
    _$hash = $jc(_$hash, faceRecognize.hashCode);
    _$hash = $jc(_$hash, clipEmbed.hashCode);
    _$hash = $jc(_$hash, ocr.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PipelineCounts')
          ..add('thumbnail', thumbnail)
          ..add('metadata', metadata)
          ..add('transcode', transcode)
          ..add('faceDetect', faceDetect)
          ..add('faceRecognize', faceRecognize)
          ..add('clipEmbed', clipEmbed)
          ..add('ocr', ocr))
        .toString();
  }
}

class PipelineCountsBuilder
    implements Builder<PipelineCounts, PipelineCountsBuilder> {
  _$PipelineCounts? _$v;

  PipelineJobCountsBuilder? _thumbnail;
  PipelineJobCountsBuilder get thumbnail =>
      _$this._thumbnail ??= PipelineJobCountsBuilder();
  set thumbnail(PipelineJobCountsBuilder? thumbnail) =>
      _$this._thumbnail = thumbnail;

  PipelineJobCountsBuilder? _metadata;
  PipelineJobCountsBuilder get metadata =>
      _$this._metadata ??= PipelineJobCountsBuilder();
  set metadata(PipelineJobCountsBuilder? metadata) =>
      _$this._metadata = metadata;

  PipelineJobCountsBuilder? _transcode;
  PipelineJobCountsBuilder get transcode =>
      _$this._transcode ??= PipelineJobCountsBuilder();
  set transcode(PipelineJobCountsBuilder? transcode) =>
      _$this._transcode = transcode;

  PipelineJobCountsBuilder? _faceDetect;
  PipelineJobCountsBuilder get faceDetect =>
      _$this._faceDetect ??= PipelineJobCountsBuilder();
  set faceDetect(PipelineJobCountsBuilder? faceDetect) =>
      _$this._faceDetect = faceDetect;

  PipelineJobCountsBuilder? _faceRecognize;
  PipelineJobCountsBuilder get faceRecognize =>
      _$this._faceRecognize ??= PipelineJobCountsBuilder();
  set faceRecognize(PipelineJobCountsBuilder? faceRecognize) =>
      _$this._faceRecognize = faceRecognize;

  PipelineJobCountsBuilder? _clipEmbed;
  PipelineJobCountsBuilder get clipEmbed =>
      _$this._clipEmbed ??= PipelineJobCountsBuilder();
  set clipEmbed(PipelineJobCountsBuilder? clipEmbed) =>
      _$this._clipEmbed = clipEmbed;

  PipelineJobCountsBuilder? _ocr;
  PipelineJobCountsBuilder get ocr =>
      _$this._ocr ??= PipelineJobCountsBuilder();
  set ocr(PipelineJobCountsBuilder? ocr) => _$this._ocr = ocr;

  PipelineCountsBuilder() {
    PipelineCounts._defaults(this);
  }

  PipelineCountsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _thumbnail = $v.thumbnail.toBuilder();
      _metadata = $v.metadata.toBuilder();
      _transcode = $v.transcode.toBuilder();
      _faceDetect = $v.faceDetect.toBuilder();
      _faceRecognize = $v.faceRecognize.toBuilder();
      _clipEmbed = $v.clipEmbed.toBuilder();
      _ocr = $v.ocr.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PipelineCounts other) {
    _$v = other as _$PipelineCounts;
  }

  @override
  void update(void Function(PipelineCountsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PipelineCounts build() => _build();

  _$PipelineCounts _build() {
    _$PipelineCounts _$result;
    try {
      _$result = _$v ??
          _$PipelineCounts._(
            thumbnail: thumbnail.build(),
            metadata: metadata.build(),
            transcode: transcode.build(),
            faceDetect: faceDetect.build(),
            faceRecognize: faceRecognize.build(),
            clipEmbed: clipEmbed.build(),
            ocr: ocr.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'thumbnail';
        thumbnail.build();
        _$failedField = 'metadata';
        metadata.build();
        _$failedField = 'transcode';
        transcode.build();
        _$failedField = 'faceDetect';
        faceDetect.build();
        _$failedField = 'faceRecognize';
        faceRecognize.build();
        _$failedField = 'clipEmbed';
        clipEmbed.build();
        _$failedField = 'ocr';
        ocr.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PipelineCounts', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
