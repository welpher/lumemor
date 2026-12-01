// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'remove_album_items_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RemoveAlbumItemsResponse extends RemoveAlbumItemsResponse {
  @override
  final int removed;
  @override
  final int skipped;

  factory _$RemoveAlbumItemsResponse(
          [void Function(RemoveAlbumItemsResponseBuilder)? updates]) =>
      (RemoveAlbumItemsResponseBuilder()..update(updates))._build();

  _$RemoveAlbumItemsResponse._({required this.removed, required this.skipped})
      : super._();
  @override
  RemoveAlbumItemsResponse rebuild(
          void Function(RemoveAlbumItemsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RemoveAlbumItemsResponseBuilder toBuilder() =>
      RemoveAlbumItemsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RemoveAlbumItemsResponse &&
        removed == other.removed &&
        skipped == other.skipped;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, removed.hashCode);
    _$hash = $jc(_$hash, skipped.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RemoveAlbumItemsResponse')
          ..add('removed', removed)
          ..add('skipped', skipped))
        .toString();
  }
}

class RemoveAlbumItemsResponseBuilder
    implements
        Builder<RemoveAlbumItemsResponse, RemoveAlbumItemsResponseBuilder> {
  _$RemoveAlbumItemsResponse? _$v;

  int? _removed;
  int? get removed => _$this._removed;
  set removed(int? removed) => _$this._removed = removed;

  int? _skipped;
  int? get skipped => _$this._skipped;
  set skipped(int? skipped) => _$this._skipped = skipped;

  RemoveAlbumItemsResponseBuilder() {
    RemoveAlbumItemsResponse._defaults(this);
  }

  RemoveAlbumItemsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _removed = $v.removed;
      _skipped = $v.skipped;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RemoveAlbumItemsResponse other) {
    _$v = other as _$RemoveAlbumItemsResponse;
  }

  @override
  void update(void Function(RemoveAlbumItemsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RemoveAlbumItemsResponse build() => _build();

  _$RemoveAlbumItemsResponse _build() {
    final _$result = _$v ??
        _$RemoveAlbumItemsResponse._(
          removed: BuiltValueNullFieldError.checkNotNull(
              removed, r'RemoveAlbumItemsResponse', 'removed'),
          skipped: BuiltValueNullFieldError.checkNotNull(
              skipped, r'RemoveAlbumItemsResponse', 'skipped'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
