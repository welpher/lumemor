import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../albums/albums_page.dart';
import '../core/i18n.dart';
import '../core/tokens.dart';
import '../me/me_page.dart';
import '../people/people_page.dart';
import '../repository/timeline_repository.dart';
import '../timeline/selection.dart';
import '../viewer/favorite_state.dart';
import '../timeline/header_actions.dart';
import '../timeline/timeline_page.dart';
import 'adaptive.dart';
import 'adaptive_scaffold.dart';
import 'bottom_sheet.dart';
import 'capsule_bar.dart';
import 'tab_strip.dart';
import 'toast.dart';
import 'top_bar.dart';

/// The four-tab shell: an IndexedStack of tab pages under the navigation.
///
/// The navigation is the phone's floating capsule, or -- from 600 up -- the
/// tablet's top strip (§7.17). While selecting, the tabs give way in the same
/// place: the capsule becomes the action capsule on the phone, the strip
/// becomes the selection row on a tablet. The two tab bars are mutually
/// exclusive at every width (§7.4).
class LumemorShell extends ConsumerStatefulWidget {
  const LumemorShell({super.key});

  @override
  ConsumerState<LumemorShell> createState() => _LumemorShellState();
}

class _LumemorShellState extends ConsumerState<LumemorShell> {
  int _index = 0;

  Future<void> _runSelectionAction(String action) async {
    final ids = ref.read(selectionProvider).toList();
    if (ids.isEmpty) return;
    final repository = ref.read(timelineRepositoryProvider);
    try {
      switch (action) {
        case 'favorite':
          await repository.favorite(ids);
        case 'archive':
          await repository.archive(ids);
        case 'trash':
          await repository.trash(ids);
      }
    } catch (_) {
      if (mounted) showLumemorToast(context, context.t('internal'));
      return;
    }
    if (!mounted) return;
    ref.read(selectionProvider.notifier).clear();
    if (action == 'favorite') {
      // The timeline payload still carries the old flags; the session's
      // own edits are what the viewer seeds from, so the bar's favourite
      // must record them too (see viewer/favorite_state.dart).
      final overrides = ref.read(favoriteOverridesProvider.notifier);
      for (final id in ids) {
        overrides.set(id, true);
      }
    }
    final message = switch (action) {
      'favorite' => context.t('mobile_favorite_done', {'count': ids.length}),
      'archive' => context.t('archive_done', {'count': ids.length}),
      'trash' => context.t('mobile_trash_done', {'count': ids.length}),
      _ => null,
    };
    if (message != null) showLumemorToast(context, message);
    if (action != 'favorite') ref.invalidate(timelineProvider);
  }

  /// The fourth action has no defined contents in this slice (the remaining
  /// selection actions arrive with the later surfaces). A sheet that says so
  /// is the honest control; a dead button would not be.
  void _showMore() {
    showLumemorSheet<void>(
      context,
      title: context.t('action_more'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: Text(
          context.t('nav_coming_later'),
          style: LumemorType.caption.copyWith(color: context.colors.textSoft),
        ),
      ),
    );
  }

  void _selectAll() {
    final ids =
        ref.read(timelineProvider).value?.assets.map((asset) => asset.id) ??
        const <String>[];
    ref.read(selectionProvider.notifier).selectAll(ids);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final layout = LumemorLayout.of(context);
    final selected = ref.watch(selectionProvider);
    final selecting = selected.isNotEmpty;
    final bottomInset =
        LumemorMetrics.capsuleEdge +
        MediaQuery.viewPaddingOf(context).bottom +
        LumemorMetrics.homeStrip;

    final tabs = [
      LumemorTab(
        label: context.t('nav_timeline'),
        icon: Icons.photo_library_outlined,
        selectedIcon: Icons.photo_library,
      ),
      LumemorTab(
        label: context.t('nav_albums'),
        icon: Icons.photo_album_outlined,
        selectedIcon: Icons.photo_album,
      ),
      LumemorTab(
        label: context.t('nav_people'),
        icon: Icons.people_outline,
        selectedIcon: Icons.people,
      ),
      LumemorTab(
        label: context.t('nav_me'),
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
      ),
    ];

    final pages = [
      const LumemorTimelinePage(),
      const LumemorAlbumsPage(),
      const LumemorPeoplePage(),
      const LumemorMePage(),
    ];

    final actions = [
      LumemorCapsuleAction(
        label: context.t('asset_favorite_label'),
        icon: Icons.star_border_rounded,
        onPressed: () => _runSelectionAction('favorite'),
      ),
      LumemorCapsuleAction(
        label: context.t('asset_archive'),
        icon: Icons.archive_outlined,
        onPressed: () => _runSelectionAction('archive'),
      ),
      LumemorCapsuleAction(
        label: context.t('nav_trash'),
        icon: Icons.delete_outline_rounded,
        danger: true,
        onPressed: () => _runSelectionAction('trash'),
      ),
      LumemorCapsuleAction(
        label: context.t('action_more'),
        icon: Icons.more_horiz_rounded,
        onPressed: _showMore,
      ),
    ];

    // The navigation's one face: the four tabs, or the selection's words.
    final navigation = selecting
        ? LumemorSelectionRow(
            count: selected.length,
            onCancel: () => ref.read(selectionProvider.notifier).clear(),
            onSelectAll: _selectAll,
          )
        : LumemorTabStrip(
            tabs: tabs,
            selectedIndex: _index,
            onSelected: (index) => setState(() => _index = index),
            // The timeline alone carries actions; the other tabs have none to
            // carry (§7.3, §7.5, §7.6, §7.7).
            trailing: _index == 0 ? const [LumemorTimelineActions()] : const [],
          );

    // The phone's floating bar: the tab capsule, or the actions in its exact
    // place. A tablet keeps the action capsule (the selection's verbs do not
    // change with the container) and nothing when nothing is selected.
    final floatingBar = (!layout.isPhone && !selecting)
        ? null
        : Positioned(
            left: LumemorMetrics.capsuleInset,
            right: LumemorMetrics.capsuleInset,
            bottom: bottomInset,
            child: AnimatedSwitcher(
              duration: LumemorMotion.base,
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeOut,
              child: selecting
                  ? DecoratedBox(
                      key: const ValueKey('selection-actions'),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(LumemorRadii.pill),
                        boxShadow: LumemorShadows.capsule,
                      ),
                      child: LumemorActionCapsule(
                        actions: actions,
                        enabled: selected.isNotEmpty,
                      ),
                    )
                  : DecoratedBox(
                      key: const ValueKey('tabs'),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(LumemorRadii.pill),
                        boxShadow: LumemorShadows.capsule,
                      ),
                      child: LumemorCapsule(
                        tabs: tabs,
                        selectedIndex: _index,
                        onSelected: (index) => setState(() => _index = index),
                      ),
                    ),
            ),
          );

    return Scaffold(
      backgroundColor: colors.page,
      body: LumemorAdaptiveScaffold(
        pages: IndexedStack(index: _index, children: pages),
        tabBar: LumemorTopStrip(child: navigation),
        bottomBar: floatingBar,
      ),
    );
  }
}
