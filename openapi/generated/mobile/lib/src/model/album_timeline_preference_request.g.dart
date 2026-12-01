// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_timeline_preference_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumTimelinePreferenceRequest extends AlbumTimelinePreferenceRequest {
  @override
  final bool? inTimeline;

  factory _$AlbumTimelinePreferenceRequest(
          [void Function(AlbumTimelinePreferenceRequestBuilder)? updates]) =>
      (AlbumTimelinePreferenceRequestBuilder()..update(updates))._build();

  _$AlbumTimelinePreferenceRequest._({this.inTimeline}) : super._();
  @override
  AlbumTimelinePreferenceRequest rebuild(
          void Function(AlbumTimelinePreferenceRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumTimelinePreferenceRequestBuilder toBuilder() =>
      AlbumTimelinePreferenceRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumTimelinePreferenceRequest &&
        inTimeline == other.inTimeline;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, inTimeline.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumTimelinePreferenceRequest')
          ..add('inTimeline', inTimeline))
        .toString();
  }
}

class AlbumTimelinePreferenceRequestBuilder
    implements
        Builder<AlbumTimelinePreferenceRequest,
            AlbumTimelinePreferenceRequestBuilder> {
  _$AlbumTimelinePreferenceRequest? _$v;

  bool? _inTimeline;
  bool? get inTimeline => _$this._inTimeline;
  set inTimeline(bool? inTimeline) => _$this._inTimeline = inTimeline;

  AlbumTimelinePreferenceRequestBuilder() {
    AlbumTimelinePreferenceRequest._defaults(this);
  }

  AlbumTimelinePreferenceRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _inTimeline = $v.inTimeline;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumTimelinePreferenceRequest other) {
    _$v = other as _$AlbumTimelinePreferenceRequest;
  }

  @override
  void update(void Function(AlbumTimelinePreferenceRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumTimelinePreferenceRequest build() => _build();

  _$AlbumTimelinePreferenceRequest _build() {
    final _$result = _$v ??
        _$AlbumTimelinePreferenceRequest._(
          inTimeline: inTimeline,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
