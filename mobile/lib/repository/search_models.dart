import 'package:flutter/foundation.dart';

import 'timeline_models.dart';

/// The media family a search narrows to: the contract's `kinds` filter.
///
/// §7.10's filter row is All / Photos / Videos (the people, place and time
/// selectors were withdrawn on 2026-12-01 until their pickers are drawn), so
/// these are the only three values the surface can send.
enum SearchKind { all, photos, videos }

/// One page of `GET /search`: the wall's items plus the cursor the contract
/// carries exactly when another page follows.
@immutable
class SearchPageData {
  const SearchPageData({required this.items, this.nextCursor});

  final List<PhotoAsset> items;
  final String? nextCursor;

  bool get hasMore => nextCursor != null;
}

/// The key of one search: the typed query, the kind filter and the locale the
/// places facet would join at. Two requests with the same three values read
/// the same page, so the provider caches on this value.
@immutable
class SearchRequest {
  const SearchRequest({
    this.query = '',
    this.kind = SearchKind.all,
    this.locale = 'en',
  });

  final String query;
  final SearchKind kind;
  final String locale;

  /// The contract takes no text path below two characters: that request is
  /// the pure filter browse (the recent wall the empty state shows).
  bool get isBrowse => query.trim().length < 2;

  SearchRequest withQuery(String value) =>
      SearchRequest(query: value, kind: kind, locale: locale);

  SearchRequest withKind(SearchKind value) =>
      SearchRequest(query: query, kind: value, locale: locale);

  @override
  bool operator ==(Object other) =>
      other is SearchRequest &&
      other.query == query &&
      other.kind == kind &&
      other.locale == locale;

  @override
  int get hashCode => Object.hash(query, kind, locale);

  @override
  String toString() => 'SearchRequest($query, ${kind.name}, $locale)';
}
