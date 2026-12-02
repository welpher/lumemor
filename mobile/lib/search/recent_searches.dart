import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The searches this app session has run, newest first: the empty query's
/// "Recent" group (§7.10).
///
/// Session state, not a stored history: no contract operation keeps a search
/// log, and a local store would be a second source of truth the design has not
/// asked for. A query folds away any entry it is a longer or shorter form of
/// ("bea" then "beach" leaves one row), so the field's debounce does not pile
/// intermediate words up.
class RecentSearches extends Notifier<List<String>> {
  RecentSearches([this._seed = const []]);

  /// The test/golden seam: a run can start with rows in the group.
  final List<String> _seed;

  /// How many rows the group keeps; more is a history, not a shortcut.
  static const int limit = 6;

  /// The contract's own browse boundary: a shorter query is not a search, so
  /// it is not a recent search either.
  static const int minLength = 2;

  @override
  List<String> build() => _seed;

  void add(String query) {
    final value = query.trim();
    if (value.length < RecentSearches.minLength) return;
    if (state.isNotEmpty && state.first == value) return;
    final next = <String>[
      value,
      for (final entry in state)
        if (!entry.startsWith(value) && !value.startsWith(entry)) entry,
    ];
    state = List.unmodifiable(next.take(RecentSearches.limit));
  }
}

final recentSearchesProvider = NotifierProvider<RecentSearches, List<String>>(
  RecentSearches.new,
);
