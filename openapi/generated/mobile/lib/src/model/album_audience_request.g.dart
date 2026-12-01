// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_audience_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumAudienceRequest extends AlbumAudienceRequest {
  @override
  final BuiltList<String> audience;

  factory _$AlbumAudienceRequest(
          [void Function(AlbumAudienceRequestBuilder)? updates]) =>
      (AlbumAudienceRequestBuilder()..update(updates))._build();

  _$AlbumAudienceRequest._({required this.audience}) : super._();
  @override
  AlbumAudienceRequest rebuild(
          void Function(AlbumAudienceRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumAudienceRequestBuilder toBuilder() =>
      AlbumAudienceRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumAudienceRequest && audience == other.audience;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, audience.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumAudienceRequest')
          ..add('audience', audience))
        .toString();
  }
}

class AlbumAudienceRequestBuilder
    implements Builder<AlbumAudienceRequest, AlbumAudienceRequestBuilder> {
  _$AlbumAudienceRequest? _$v;

  ListBuilder<String>? _audience;
  ListBuilder<String> get audience =>
      _$this._audience ??= ListBuilder<String>();
  set audience(ListBuilder<String>? audience) => _$this._audience = audience;

  AlbumAudienceRequestBuilder() {
    AlbumAudienceRequest._defaults(this);
  }

  AlbumAudienceRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _audience = $v.audience.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumAudienceRequest other) {
    _$v = other as _$AlbumAudienceRequest;
  }

  @override
  void update(void Function(AlbumAudienceRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumAudienceRequest build() => _build();

  _$AlbumAudienceRequest _build() {
    _$AlbumAudienceRequest _$result;
    try {
      _$result = _$v ??
          _$AlbumAudienceRequest._(
            audience: audience.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'audience';
        audience.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AlbumAudienceRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
