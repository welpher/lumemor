// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_wall_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumWallResponse extends AlbumWallResponse {
  @override
  final BuiltList<AlbumSummary> albums;

  factory _$AlbumWallResponse(
          [void Function(AlbumWallResponseBuilder)? updates]) =>
      (AlbumWallResponseBuilder()..update(updates))._build();

  _$AlbumWallResponse._({required this.albums}) : super._();
  @override
  AlbumWallResponse rebuild(void Function(AlbumWallResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumWallResponseBuilder toBuilder() =>
      AlbumWallResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumWallResponse && albums == other.albums;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, albums.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumWallResponse')
          ..add('albums', albums))
        .toString();
  }
}

class AlbumWallResponseBuilder
    implements Builder<AlbumWallResponse, AlbumWallResponseBuilder> {
  _$AlbumWallResponse? _$v;

  ListBuilder<AlbumSummary>? _albums;
  ListBuilder<AlbumSummary> get albums =>
      _$this._albums ??= ListBuilder<AlbumSummary>();
  set albums(ListBuilder<AlbumSummary>? albums) => _$this._albums = albums;

  AlbumWallResponseBuilder() {
    AlbumWallResponse._defaults(this);
  }

  AlbumWallResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _albums = $v.albums.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumWallResponse other) {
    _$v = other as _$AlbumWallResponse;
  }

  @override
  void update(void Function(AlbumWallResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumWallResponse build() => _build();

  _$AlbumWallResponse _build() {
    _$AlbumWallResponse _$result;
    try {
      _$result = _$v ??
          _$AlbumWallResponse._(
            albums: albums.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'albums';
        albums.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AlbumWallResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
