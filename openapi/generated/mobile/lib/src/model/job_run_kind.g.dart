// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_run_kind.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const JobRunKind _$modelDownload = const JobRunKind._('modelDownload');
const JobRunKind _$faceDetectRerun = const JobRunKind._('faceDetectRerun');
const JobRunKind _$faceRecognizeRerun =
    const JobRunKind._('faceRecognizeRerun');
const JobRunKind _$clipEmbedRerun = const JobRunKind._('clipEmbedRerun');
const JobRunKind _$ocrRerun = const JobRunKind._('ocrRerun');
const JobRunKind _$placesRerun = const JobRunKind._('placesRerun');
const JobRunKind _$albumRescan = const JobRunKind._('albumRescan');
const JobRunKind _$albumRescanAll = const JobRunKind._('albumRescanAll');
const JobRunKind _$rebuildDerivatives =
    const JobRunKind._('rebuildDerivatives');
const JobRunKind _$verifyOriginals = const JobRunKind._('verifyOriginals');

JobRunKind _$valueOf(String name) {
  switch (name) {
    case 'modelDownload':
      return _$modelDownload;
    case 'faceDetectRerun':
      return _$faceDetectRerun;
    case 'faceRecognizeRerun':
      return _$faceRecognizeRerun;
    case 'clipEmbedRerun':
      return _$clipEmbedRerun;
    case 'ocrRerun':
      return _$ocrRerun;
    case 'placesRerun':
      return _$placesRerun;
    case 'albumRescan':
      return _$albumRescan;
    case 'albumRescanAll':
      return _$albumRescanAll;
    case 'rebuildDerivatives':
      return _$rebuildDerivatives;
    case 'verifyOriginals':
      return _$verifyOriginals;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<JobRunKind> _$values = BuiltSet<JobRunKind>(const <JobRunKind>[
  _$modelDownload,
  _$faceDetectRerun,
  _$faceRecognizeRerun,
  _$clipEmbedRerun,
  _$ocrRerun,
  _$placesRerun,
  _$albumRescan,
  _$albumRescanAll,
  _$rebuildDerivatives,
  _$verifyOriginals,
]);

class _$JobRunKindMeta {
  const _$JobRunKindMeta();
  JobRunKind get modelDownload => _$modelDownload;
  JobRunKind get faceDetectRerun => _$faceDetectRerun;
  JobRunKind get faceRecognizeRerun => _$faceRecognizeRerun;
  JobRunKind get clipEmbedRerun => _$clipEmbedRerun;
  JobRunKind get ocrRerun => _$ocrRerun;
  JobRunKind get placesRerun => _$placesRerun;
  JobRunKind get albumRescan => _$albumRescan;
  JobRunKind get albumRescanAll => _$albumRescanAll;
  JobRunKind get rebuildDerivatives => _$rebuildDerivatives;
  JobRunKind get verifyOriginals => _$verifyOriginals;
  JobRunKind valueOf(String name) => _$valueOf(name);
  BuiltSet<JobRunKind> get values => _$values;
}

abstract class _$JobRunKindMixin {
  // ignore: non_constant_identifier_names
  _$JobRunKindMeta get JobRunKind => const _$JobRunKindMeta();
}

Serializer<JobRunKind> _$jobRunKindSerializer = _$JobRunKindSerializer();

class _$JobRunKindSerializer implements PrimitiveSerializer<JobRunKind> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'modelDownload': 'model_download',
    'faceDetectRerun': 'face_detect_rerun',
    'faceRecognizeRerun': 'face_recognize_rerun',
    'clipEmbedRerun': 'clip_embed_rerun',
    'ocrRerun': 'ocr_rerun',
    'placesRerun': 'places_rerun',
    'albumRescan': 'album_rescan',
    'albumRescanAll': 'album_rescan_all',
    'rebuildDerivatives': 'rebuild_derivatives',
    'verifyOriginals': 'verify_originals',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'model_download': 'modelDownload',
    'face_detect_rerun': 'faceDetectRerun',
    'face_recognize_rerun': 'faceRecognizeRerun',
    'clip_embed_rerun': 'clipEmbedRerun',
    'ocr_rerun': 'ocrRerun',
    'places_rerun': 'placesRerun',
    'album_rescan': 'albumRescan',
    'album_rescan_all': 'albumRescanAll',
    'rebuild_derivatives': 'rebuildDerivatives',
    'verify_originals': 'verifyOriginals',
  };

  @override
  final Iterable<Type> types = const <Type>[JobRunKind];
  @override
  final String wireName = 'JobRunKind';

  @override
  Object serialize(Serializers serializers, JobRunKind object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  JobRunKind deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      JobRunKind.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
