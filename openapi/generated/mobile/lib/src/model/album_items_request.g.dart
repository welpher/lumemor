// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_items_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumItemsRequest extends AlbumItemsRequest {
  @override
  final BuiltList<String> assetIds;

  factory _$AlbumItemsRequest(
          [void Function(AlbumItemsRequestBuilder)? updates]) =>
      (AlbumItemsRequestBuilder()..update(updates))._build();

  _$AlbumItemsRequest._({required this.assetIds}) : super._();
  @override
  AlbumItemsRequest rebuild(void Function(AlbumItemsRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumItemsRequestBuilder toBuilder() =>
      AlbumItemsRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumItemsRequest && assetIds == other.assetIds;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assetIds.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumItemsRequest')
          ..add('assetIds', assetIds))
        .toString();
  }
}

class AlbumItemsRequestBuilder
    implements Builder<AlbumItemsRequest, AlbumItemsRequestBuilder> {
  _$AlbumItemsRequest? _$v;

  ListBuilder<String>? _assetIds;
  ListBuilder<String> get assetIds =>
      _$this._assetIds ??= ListBuilder<String>();
  set assetIds(ListBuilder<String>? assetIds) => _$this._assetIds = assetIds;

  AlbumItemsRequestBuilder() {
    AlbumItemsRequest._defaults(this);
  }

  AlbumItemsRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assetIds = $v.assetIds.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumItemsRequest other) {
    _$v = other as _$AlbumItemsRequest;
  }

  @override
  void update(void Function(AlbumItemsRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumItemsRequest build() => _build();

  _$AlbumItemsRequest _build() {
    _$AlbumItemsRequest _$result;
    try {
      _$result = _$v ??
          _$AlbumItemsRequest._(
            assetIds: assetIds.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'assetIds';
        assetIds.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AlbumItemsRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
