// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_timeline_preference_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumTimelinePreferenceResponse
    extends AlbumTimelinePreferenceResponse {
  @override
  final String albumId;
  @override
  final bool inTimeline;

  factory _$AlbumTimelinePreferenceResponse(
          [void Function(AlbumTimelinePreferenceResponseBuilder)? updates]) =>
      (AlbumTimelinePreferenceResponseBuilder()..update(updates))._build();

  _$AlbumTimelinePreferenceResponse._(
      {required this.albumId, required this.inTimeline})
      : super._();
  @override
  AlbumTimelinePreferenceResponse rebuild(
          void Function(AlbumTimelinePreferenceResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumTimelinePreferenceResponseBuilder toBuilder() =>
      AlbumTimelinePreferenceResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumTimelinePreferenceResponse &&
        albumId == other.albumId &&
        inTimeline == other.inTimeline;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, albumId.hashCode);
    _$hash = $jc(_$hash, inTimeline.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumTimelinePreferenceResponse')
          ..add('albumId', albumId)
          ..add('inTimeline', inTimeline))
        .toString();
  }
}

class AlbumTimelinePreferenceResponseBuilder
    implements
        Builder<AlbumTimelinePreferenceResponse,
            AlbumTimelinePreferenceResponseBuilder> {
  _$AlbumTimelinePreferenceResponse? _$v;

  String? _albumId;
  String? get albumId => _$this._albumId;
  set albumId(String? albumId) => _$this._albumId = albumId;

  bool? _inTimeline;
  bool? get inTimeline => _$this._inTimeline;
  set inTimeline(bool? inTimeline) => _$this._inTimeline = inTimeline;

  AlbumTimelinePreferenceResponseBuilder() {
    AlbumTimelinePreferenceResponse._defaults(this);
  }

  AlbumTimelinePreferenceResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _albumId = $v.albumId;
      _inTimeline = $v.inTimeline;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumTimelinePreferenceResponse other) {
    _$v = other as _$AlbumTimelinePreferenceResponse;
  }

  @override
  void update(void Function(AlbumTimelinePreferenceResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumTimelinePreferenceResponse build() => _build();

  _$AlbumTimelinePreferenceResponse _build() {
    final _$result = _$v ??
        _$AlbumTimelinePreferenceResponse._(
          albumId: BuiltValueNullFieldError.checkNotNull(
              albumId, r'AlbumTimelinePreferenceResponse', 'albumId'),
          inTimeline: BuiltValueNullFieldError.checkNotNull(
              inTimeline, r'AlbumTimelinePreferenceResponse', 'inTimeline'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
