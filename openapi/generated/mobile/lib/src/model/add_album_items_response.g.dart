// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_album_items_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AddAlbumItemsResponse extends AddAlbumItemsResponse {
  @override
  final int added;
  @override
  final int skipped;

  factory _$AddAlbumItemsResponse(
          [void Function(AddAlbumItemsResponseBuilder)? updates]) =>
      (AddAlbumItemsResponseBuilder()..update(updates))._build();

  _$AddAlbumItemsResponse._({required this.added, required this.skipped})
      : super._();
  @override
  AddAlbumItemsResponse rebuild(
          void Function(AddAlbumItemsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AddAlbumItemsResponseBuilder toBuilder() =>
      AddAlbumItemsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AddAlbumItemsResponse &&
        added == other.added &&
        skipped == other.skipped;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, added.hashCode);
    _$hash = $jc(_$hash, skipped.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AddAlbumItemsResponse')
          ..add('added', added)
          ..add('skipped', skipped))
        .toString();
  }
}

class AddAlbumItemsResponseBuilder
    implements Builder<AddAlbumItemsResponse, AddAlbumItemsResponseBuilder> {
  _$AddAlbumItemsResponse? _$v;

  int? _added;
  int? get added => _$this._added;
  set added(int? added) => _$this._added = added;

  int? _skipped;
  int? get skipped => _$this._skipped;
  set skipped(int? skipped) => _$this._skipped = skipped;

  AddAlbumItemsResponseBuilder() {
    AddAlbumItemsResponse._defaults(this);
  }

  AddAlbumItemsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _added = $v.added;
      _skipped = $v.skipped;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AddAlbumItemsResponse other) {
    _$v = other as _$AddAlbumItemsResponse;
  }

  @override
  void update(void Function(AddAlbumItemsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AddAlbumItemsResponse build() => _build();

  _$AddAlbumItemsResponse _build() {
    final _$result = _$v ??
        _$AddAlbumItemsResponse._(
          added: BuiltValueNullFieldError.checkNotNull(
              added, r'AddAlbumItemsResponse', 'added'),
          skipped: BuiltValueNullFieldError.checkNotNull(
              skipped, r'AddAlbumItemsResponse', 'skipped'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
