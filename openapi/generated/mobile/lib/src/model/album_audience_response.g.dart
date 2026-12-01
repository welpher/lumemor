// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_audience_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumAudienceResponse extends AlbumAudienceResponse {
  @override
  final String albumId;
  @override
  final BuiltList<AlbumShareEntry> audience;
  @override
  final BuiltList<String> granted;
  @override
  final BuiltList<String> revoked;
  @override
  final BuiltList<AlbumAudienceSkip> skipped;

  factory _$AlbumAudienceResponse(
          [void Function(AlbumAudienceResponseBuilder)? updates]) =>
      (AlbumAudienceResponseBuilder()..update(updates))._build();

  _$AlbumAudienceResponse._(
      {required this.albumId,
      required this.audience,
      required this.granted,
      required this.revoked,
      required this.skipped})
      : super._();
  @override
  AlbumAudienceResponse rebuild(
          void Function(AlbumAudienceResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumAudienceResponseBuilder toBuilder() =>
      AlbumAudienceResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumAudienceResponse &&
        albumId == other.albumId &&
        audience == other.audience &&
        granted == other.granted &&
        revoked == other.revoked &&
        skipped == other.skipped;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, albumId.hashCode);
    _$hash = $jc(_$hash, audience.hashCode);
    _$hash = $jc(_$hash, granted.hashCode);
    _$hash = $jc(_$hash, revoked.hashCode);
    _$hash = $jc(_$hash, skipped.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumAudienceResponse')
          ..add('albumId', albumId)
          ..add('audience', audience)
          ..add('granted', granted)
          ..add('revoked', revoked)
          ..add('skipped', skipped))
        .toString();
  }
}

class AlbumAudienceResponseBuilder
    implements Builder<AlbumAudienceResponse, AlbumAudienceResponseBuilder> {
  _$AlbumAudienceResponse? _$v;

  String? _albumId;
  String? get albumId => _$this._albumId;
  set albumId(String? albumId) => _$this._albumId = albumId;

  ListBuilder<AlbumShareEntry>? _audience;
  ListBuilder<AlbumShareEntry> get audience =>
      _$this._audience ??= ListBuilder<AlbumShareEntry>();
  set audience(ListBuilder<AlbumShareEntry>? audience) =>
      _$this._audience = audience;

  ListBuilder<String>? _granted;
  ListBuilder<String> get granted => _$this._granted ??= ListBuilder<String>();
  set granted(ListBuilder<String>? granted) => _$this._granted = granted;

  ListBuilder<String>? _revoked;
  ListBuilder<String> get revoked => _$this._revoked ??= ListBuilder<String>();
  set revoked(ListBuilder<String>? revoked) => _$this._revoked = revoked;

  ListBuilder<AlbumAudienceSkip>? _skipped;
  ListBuilder<AlbumAudienceSkip> get skipped =>
      _$this._skipped ??= ListBuilder<AlbumAudienceSkip>();
  set skipped(ListBuilder<AlbumAudienceSkip>? skipped) =>
      _$this._skipped = skipped;

  AlbumAudienceResponseBuilder() {
    AlbumAudienceResponse._defaults(this);
  }

  AlbumAudienceResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _albumId = $v.albumId;
      _audience = $v.audience.toBuilder();
      _granted = $v.granted.toBuilder();
      _revoked = $v.revoked.toBuilder();
      _skipped = $v.skipped.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumAudienceResponse other) {
    _$v = other as _$AlbumAudienceResponse;
  }

  @override
  void update(void Function(AlbumAudienceResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumAudienceResponse build() => _build();

  _$AlbumAudienceResponse _build() {
    _$AlbumAudienceResponse _$result;
    try {
      _$result = _$v ??
          _$AlbumAudienceResponse._(
            albumId: BuiltValueNullFieldError.checkNotNull(
                albumId, r'AlbumAudienceResponse', 'albumId'),
            audience: audience.build(),
            granted: granted.build(),
            revoked: revoked.build(),
            skipped: skipped.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'audience';
        audience.build();
        _$failedField = 'granted';
        granted.build();
        _$failedField = 'revoked';
        revoked.build();
        _$failedField = 'skipped';
        skipped.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AlbumAudienceResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
