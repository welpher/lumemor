// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SearchResponse extends SearchResponse {
  @override
  final BuiltList<TimelineItem> items;
  @override
  final String? nextCursor;
  @override
  final SearchFacets facets;

  factory _$SearchResponse([void Function(SearchResponseBuilder)? updates]) =>
      (SearchResponseBuilder()..update(updates))._build();

  _$SearchResponse._(
      {required this.items, this.nextCursor, required this.facets})
      : super._();
  @override
  SearchResponse rebuild(void Function(SearchResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SearchResponseBuilder toBuilder() => SearchResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SearchResponse &&
        items == other.items &&
        nextCursor == other.nextCursor &&
        facets == other.facets;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, nextCursor.hashCode);
    _$hash = $jc(_$hash, facets.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SearchResponse')
          ..add('items', items)
          ..add('nextCursor', nextCursor)
          ..add('facets', facets))
        .toString();
  }
}

class SearchResponseBuilder
    implements Builder<SearchResponse, SearchResponseBuilder> {
  _$SearchResponse? _$v;

  ListBuilder<TimelineItem>? _items;
  ListBuilder<TimelineItem> get items =>
      _$this._items ??= ListBuilder<TimelineItem>();
  set items(ListBuilder<TimelineItem>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  SearchFacetsBuilder? _facets;
  SearchFacetsBuilder get facets => _$this._facets ??= SearchFacetsBuilder();
  set facets(SearchFacetsBuilder? facets) => _$this._facets = facets;

  SearchResponseBuilder() {
    SearchResponse._defaults(this);
  }

  SearchResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _facets = $v.facets.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SearchResponse other) {
    _$v = other as _$SearchResponse;
  }

  @override
  void update(void Function(SearchResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SearchResponse build() => _build();

  _$SearchResponse _build() {
    _$SearchResponse _$result;
    try {
      _$result = _$v ??
          _$SearchResponse._(
            items: items.build(),
            nextCursor: nextCursor,
            facets: facets.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();

        _$failedField = 'facets';
        facets.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SearchResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
