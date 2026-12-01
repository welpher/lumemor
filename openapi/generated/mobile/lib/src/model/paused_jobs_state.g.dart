// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paused_jobs_state.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PausedJobsState extends PausedJobsState {
  @override
  final bool thumbnail;
  @override
  final bool metadata;
  @override
  final bool transcode;
  @override
  final bool ml;
  @override
  final bool places;

  factory _$PausedJobsState([void Function(PausedJobsStateBuilder)? updates]) =>
      (PausedJobsStateBuilder()..update(updates))._build();

  _$PausedJobsState._(
      {required this.thumbnail,
      required this.metadata,
      required this.transcode,
      required this.ml,
      required this.places})
      : super._();
  @override
  PausedJobsState rebuild(void Function(PausedJobsStateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PausedJobsStateBuilder toBuilder() => PausedJobsStateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PausedJobsState &&
        thumbnail == other.thumbnail &&
        metadata == other.metadata &&
        transcode == other.transcode &&
        ml == other.ml &&
        places == other.places;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, thumbnail.hashCode);
    _$hash = $jc(_$hash, metadata.hashCode);
    _$hash = $jc(_$hash, transcode.hashCode);
    _$hash = $jc(_$hash, ml.hashCode);
    _$hash = $jc(_$hash, places.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PausedJobsState')
          ..add('thumbnail', thumbnail)
          ..add('metadata', metadata)
          ..add('transcode', transcode)
          ..add('ml', ml)
          ..add('places', places))
        .toString();
  }
}

class PausedJobsStateBuilder
    implements Builder<PausedJobsState, PausedJobsStateBuilder> {
  _$PausedJobsState? _$v;

  bool? _thumbnail;
  bool? get thumbnail => _$this._thumbnail;
  set thumbnail(bool? thumbnail) => _$this._thumbnail = thumbnail;

  bool? _metadata;
  bool? get metadata => _$this._metadata;
  set metadata(bool? metadata) => _$this._metadata = metadata;

  bool? _transcode;
  bool? get transcode => _$this._transcode;
  set transcode(bool? transcode) => _$this._transcode = transcode;

  bool? _ml;
  bool? get ml => _$this._ml;
  set ml(bool? ml) => _$this._ml = ml;

  bool? _places;
  bool? get places => _$this._places;
  set places(bool? places) => _$this._places = places;

  PausedJobsStateBuilder() {
    PausedJobsState._defaults(this);
  }

  PausedJobsStateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _thumbnail = $v.thumbnail;
      _metadata = $v.metadata;
      _transcode = $v.transcode;
      _ml = $v.ml;
      _places = $v.places;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PausedJobsState other) {
    _$v = other as _$PausedJobsState;
  }

  @override
  void update(void Function(PausedJobsStateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PausedJobsState build() => _build();

  _$PausedJobsState _build() {
    final _$result = _$v ??
        _$PausedJobsState._(
          thumbnail: BuiltValueNullFieldError.checkNotNull(
              thumbnail, r'PausedJobsState', 'thumbnail'),
          metadata: BuiltValueNullFieldError.checkNotNull(
              metadata, r'PausedJobsState', 'metadata'),
          transcode: BuiltValueNullFieldError.checkNotNull(
              transcode, r'PausedJobsState', 'transcode'),
          ml: BuiltValueNullFieldError.checkNotNull(
              ml, r'PausedJobsState', 'ml'),
          places: BuiltValueNullFieldError.checkNotNull(
              places, r'PausedJobsState', 'places'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
