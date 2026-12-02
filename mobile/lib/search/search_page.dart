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

/// The search surface (§7.10): a pushed page with no tab bar, entered from the
/// timeline's magnifier, focused on entry.
///
/// One field takes words and meaning at once -- the contract's `GET /search`
/// runs the substring and semantic paths and merges them, so the app never
/// chooses a mode. The results are the wall itself, three columns, the same
/// tile the timeline uses. An empty query is the pure filter browse: the
/// recent photos, with the line that says so.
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
      if (mounted) setState(() => _query = value);
    });
  }

  void _onSubmitted(String value) {
    _debounce?.cancel();
    setState(() => _query = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final request = SearchRequest(query: _query, locale: context.i18n.locale);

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
    final styles = TextStyle(
      fontFamily: LumemorType.bodyFamily,
      fontSize: 12.5,
      color: context.colors.textFaint,
    );

    return async.when(
      loading: () =>
          LumemorStateView.loading(body: context.t('search_loading')),
      error: (error, stack) => LumemorStateView.error(
        body: context.t('internal'),
        action: TextButton(
          onPressed: () => ref.invalidate(searchResultsProvider(request)),
          child: Text(context.t('action_retry')),
        ),
      ),
      data: (page) {
        final headers = ref.watch(thumbnailHeadersProvider);
        if (page.items.isEmpty) {
          if (request.isBrowse) {
            // Nothing to be recent about: the library's own empty words, not
            // a "no matches" line for a query nobody typed.
            return LumemorStateView.empty(
              icon: Icons.photo_library_outlined,
              title: context.t('timeline_empty_title'),
              body: context.t('timeline_empty_body'),
            );
          }
          return LumemorStateView.empty(
            icon: Icons.search_off_rounded,
            title: context.t('search_empty_title'),
            body: context.t('search_empty_body'),
          );
        }
        final count = page.items.length;
        final countLine = page.hasMore
            ? context.t('search_match_count_so_far', {'count': count})
            : request.isBrowse
            ? context.t('search_browse_count', {'count': count})
            : context.t('search_match_count', {'count': count});
        return CustomScrollView(
          slivers: [
            if (request.isBrowse)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Text(context.t('search_browse_hint'), style: styles),
                ),
              )
            else
              SliverPersistentHeader(
                pinned: true,
                delegate: _CountHeader(
                  child: Text(
                    countLine,
                    style: TextStyle(
                      fontFamily: LumemorType.displayFamily,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: context.colors.text,
                    ),
                  ),
                ),
              ),
            lumemorWallSliver(
              context: context,
              assets: page.items,
              imageHeaders: headers,
              onTap: (index) => LumemorViewerPage.open(
                context,
                assets: page.items,
                index: index,
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: LumemorMetrics.contentBottomSpace),
            ),
          ],
        );
      },
    );
  }
}

class _CountHeader extends SliverPersistentHeaderDelegate {
  _CountHeader({required this.child});

  final Widget child;

  @override
  double get minExtent => 44;

  @override
  double get maxExtent => 44;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return ColoredBox(
      color: context.colors.page,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: child,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _CountHeader oldDelegate) => true;
}
