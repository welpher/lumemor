import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/session.dart';
import '../core/tokens.dart';
import '../repository/search_models.dart';
import '../repository/search_repository.dart';
import '../shell/glass.dart';
import '../shell/photo_wall.dart';
import '../shell/state_view.dart';
import '../shell/top_bar.dart';
import '../viewer/viewer_page.dart';
import 'recent_searches.dart';
import 'search_chip.dart';

/// The search surface (§7.10): a pushed page with no tab bar, entered from the
/// timeline's magnifier, focused on entry.
///
/// One field takes words and meaning at once -- the contract's `GET /search`
/// runs the substring and semantic paths and merges them, so the app never
/// chooses a mode. The results are the wall itself, three columns, the same
/// tile the timeline uses, with the filter chips and the count line pinned
/// over it. An empty query is the two suggestion groups -- this session's
/// recent searches, then the family's own tag vocabulary -- over the recent
/// photos, with the line that says so.
class LumemorSearchPage extends ConsumerStatefulWidget {
  const LumemorSearchPage({super.key, this.backLabel});

  /// The back button's name: "back to the timeline" from the timeline.
  final String? backLabel;

  @override
  ConsumerState<LumemorSearchPage> createState() => _LumemorSearchPageState();
}

class _LumemorSearchPageState extends ConsumerState<LumemorSearchPage> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  SearchKind _kind = SearchKind.all;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Typing drives the same request the submit does, after a short pause: a
  /// keystroke must not be one search.
  void _onChanged(String value) {
    _debounce?.cancel();
    if (value.trim() == _query.trim()) return;
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _adopt(value);
    });
  }

  void _onSubmitted(String value) {
    _debounce?.cancel();
    _adopt(value);
  }

  /// One place for "this is now the query": the browse boundary clears the
  /// kind filter (a filter with nothing to filter is a dead state), and a real
  /// query joins this session's recent searches.
  void _adopt(String value) {
    final request = SearchRequest(query: value);
    if (!request.isBrowse) {
      ref.read(recentSearchesProvider.notifier).add(value);
    }
    setState(() {
      _query = value;
      if (request.isBrowse) _kind = SearchKind.all;
    });
  }

  /// A suggestion chip (a recent search or a tag) is the query itself.
  void _runSuggestion(String value) {
    _debounce?.cancel();
    _controller.text = value;
    _controller.selection = TextSelection.collapsed(offset: value.length);
    _adopt(value);
  }

  String _kindLabel(SearchKind kind) => switch (kind) {
    SearchKind.all => context.t('mobile_search_filter_all'),
    SearchKind.photos => context.t('mobile_search_filter_photos'),
    SearchKind.videos => context.t('asset_video_label'),
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final request = SearchRequest(
      query: _query,
      kind: _kind,
      locale: context.i18n.locale,
    );

    return Scaffold(
      backgroundColor: colors.page,
      body: Column(
        children: [
          LumemorGlass(
            child: Padding(
              padding: EdgeInsets.only(top: topInset),
              child: SizedBox(
                height: LumemorMetrics.topBarHeight,
                child: Row(
                  children: [
                    const SizedBox(width: 4),
                    LumemorIconButton(
                      icon: Icons.arrow_back_rounded,
                      semanticLabel:
                          widget.backLabel ?? context.t('action_back'),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 4),
                    Expanded(child: _field(context)),
                    const SizedBox(width: 12),
                  ],
                ),
              ),
            ),
          ),
          Expanded(child: _results(context, request)),
        ],
      ),
    );
  }

  Widget _field(BuildContext context) {
    final colors = context.colors;
    return TextField(
      controller: _controller,
      autofocus: true,
      textInputAction: TextInputAction.search,
      onChanged: _onChanged,
      onSubmitted: _onSubmitted,
      style: TextStyle(
        fontFamily: LumemorType.bodyFamily,
        fontSize: 16,
        color: colors.text,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: colors.card,
        hintText: context.t('search_query_placeholder'),
        hintStyle: TextStyle(
          fontFamily: LumemorType.bodyFamily,
          fontSize: 16,
          color: colors.textFaint,
        ),
        prefixIcon: Icon(
          Icons.search_rounded,
          size: 18,
          color: colors.textFaint,
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 36),
        contentPadding: const EdgeInsets.symmetric(vertical: 9),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LumemorRadii.control),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LumemorRadii.control),
          borderSide: BorderSide(color: colors.accent),
        ),
      ),
    );
  }

  Widget _results(BuildContext context, SearchRequest request) {
    final async = ref.watch(searchResultsProvider(request));
    final page = async.value;
    final countLine = page == null
        ? ''
        : page.hasMore
        ? context.t('search_match_count_so_far', {'count': page.items.length})
        : request.isBrowse
        ? context.t('search_browse_count', {'count': page.items.length})
        : context.t('search_match_count', {'count': page.items.length});

    return CustomScrollView(
      slivers: [
        if (request.isBrowse)
          ..._browseIntro(
            context,
            hasRecentPhotos: page != null && page.items.isNotEmpty,
          )
        else
          _header(context, request, countLine),
        ..._body(context, request, async),
      ],
    );
  }

  /// What sits under the (pinned) header: the state faces, or the wall. The
  /// header stays either way -- changing a filter must not take the filter
  /// away while the next page loads.
  List<Widget> _body(
    BuildContext context,
    SearchRequest request,
    AsyncValue<SearchPageData> async,
  ) {
    final page = async.value;
    if (page == null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: async.hasError
              ? LumemorStateView.error(
                  body: context.t('internal'),
                  action: TextButton(
                    onPressed: () =>
                        ref.invalidate(searchResultsProvider(request)),
                    child: Text(context.t('action_retry')),
                  ),
                )
              : LumemorStateView.loading(body: context.t('search_loading')),
        ),
      ];
    }

    if (page.items.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          // Nothing to be recent about: the library's own empty words, not a
          // "no matches" line for a query nobody typed.
          child: request.isBrowse
              ? LumemorStateView.empty(
                  icon: Icons.photo_library_outlined,
                  title: context.t('timeline_empty_title'),
                  body: context.t('timeline_empty_body'),
                )
              : LumemorStateView.empty(
                  icon: Icons.search_off_rounded,
                  title: context.t('search_empty_title'),
                  body: context.t('search_empty_body'),
                ),
        ),
      ];
    }

    final headers = ref.watch(thumbnailHeadersProvider);
    return [
      lumemorWallSliver(
        context: context,
        assets: page.items,
        imageHeaders: headers,
        onTap: (index) =>
            LumemorViewerPage.open(context, assets: page.items, index: index),
      ),
      const SliverToBoxAdapter(
        child: SizedBox(height: LumemorMetrics.contentBottomSpace),
      ),
    ];
  }

  /// The empty query's two groups (§7.10) and the line that explains the wall
  /// below them. A group with no rows is not drawn: a heading with nothing
  /// under it is a dead control pretending to be a shortcut. The line goes
  /// with the wall -- an empty library gets the library's own words instead.
  List<Widget> _browseIntro(
    BuildContext context, {
    required bool hasRecentPhotos,
  }) {
    final colors = context.colors;
    final recents = ref.watch(recentSearchesProvider);
    // A failed vocabulary read is silence, not an error face: the wall below
    // is the surface, the chips are a shortcut.
    final vocabulary =
        ref.watch(searchSuggestionsProvider).value ?? const <String>[];
    final lowerRecents = {for (final word in recents) word.toLowerCase()};
    // One word appears once: a tag the session already searched is the Recent
    // row's, and two identical chips would be one control twice.
    final suggestions = [
      for (final word in vocabulary)
        if (!lowerRecents.contains(word.toLowerCase())) word,
    ];

    return [
      if (recents.isNotEmpty)
        _SuggestionGroup(
          label: context.t('mobile_search_recent'),
          words: recents,
          onTap: _runSuggestion,
        ),
      if (suggestions.isNotEmpty)
        _SuggestionGroup(
          label: context.t('mobile_search_by_meaning'),
          words: suggestions.take(RecentSearches.limit).toList(),
          onTap: _runSuggestion,
        ),
      if (hasRecentPhotos)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Text(
              context.t('search_browse_hint'),
              style: TextStyle(
                fontFamily: LumemorType.bodyFamily,
                fontSize: 12.5,
                color: colors.textFaint,
              ),
            ),
          ),
        ),
    ];
  }

  /// The kind chips and the count line, one pinned block (§7.10: "the chips
  /// and the title row pin together -- scrolling the photos does not lose the
  /// context").
  Widget _header(
    BuildContext context,
    SearchRequest request,
    String countLine,
  ) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _HeaderDelegate(
        background: context.colors.page,
        chips: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final kind in SearchKind.values) ...[
              if (kind != SearchKind.values.first) const SizedBox(width: 10),
              LumemorSearchChip(
                label: _kindLabel(kind),
                selected: request.kind == kind,
                onTap: () => setState(() => _kind = kind),
              ),
            ],
          ],
        ),
        countLine: Text(
          countLine,
          style: TextStyle(
            fontFamily: LumemorType.displayFamily,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: context.colors.text,
          ),
        ),
      ),
    );
  }
}

/// One heading and its chips: the recent searches, or the tag vocabulary.
class _SuggestionGroup extends StatelessWidget {
  const _SuggestionGroup({
    required this.label,
    required this.words,
    required this.onTap,
  });

  final String label;
  final List<String> words;
  final void Function(String word) onTap;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: LumemorType.bodyFamily,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: context.colors.textFaint,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final word in words)
                  LumemorSearchChip(
                    label: word,
                    selected: false,
                    onTap: () => onTap(word),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The pinned block: one 44px chip row, then the 44px count row.
class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  _HeaderDelegate({
    required this.background,
    required this.chips,
    required this.countLine,
  });

  final Color background;
  final Widget chips;
  final Widget countLine;

  static const double _rowHeight = LumemorMetrics.tapTarget;

  @override
  double get minExtent => _rowHeight * 2;

  @override
  double get maxExtent => _rowHeight * 2;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return ColoredBox(
      color: background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _rowHeight,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: chips,
            ),
          ),
          SizedBox(
            height: _rowHeight,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: countLine,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _HeaderDelegate oldDelegate) => true;
}
