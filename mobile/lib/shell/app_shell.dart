import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/tokens.dart';
import '../repository/timeline_repository.dart';
import '../timeline/selection.dart';
import '../timeline/timeline_page.dart';
import 'capsule_bar.dart';
import 'placeholder_tab.dart';
import 'toast.dart';

/// The four-tab shell: an IndexedStack of tab pages with the floating
/// capsule over it. While selecting, the tab capsule gives way to the action
/// capsule in the same place (§7.4).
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
    switch (action) {
      case 'archive':
        showLumemorToast(
          context,
          context.t('archive_done', {'count': ids.length}),
        );
        ref.invalidate(timelineProvider);
      case 'trash':
        showLumemorToast(context, context.t('viewer_trashed_done'));
        ref.invalidate(timelineProvider);
      // No favorite echo in the current i18n files: the sentence's key is
      // missing and this slice does not invent copy (reported to the owner).
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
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
      // The design's `nav_me` key does not exist in the i18n files yet; the
      // settings surface's own key is the closest existing label (reported).
      LumemorTab(
        label: context.t('settings_title'),
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
      ),
    ];

    final pages = [
      const LumemorTimelinePage(),
      LumemorPlaceholderTab(
        title: context.t('nav_albums'),
        icon: Icons.photo_album_outlined,
      ),
      LumemorPlaceholderTab(
        title: context.t('nav_people'),
        icon: Icons.people_outline,
      ),
      LumemorPlaceholderTab(
        title: context.t('settings_title'),
        icon: Icons.person_outline,
      ),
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
    ];

    return Scaffold(
      backgroundColor: colors.page,
      body: Stack(
        children: [
          Positioned.fill(
            child: IndexedStack(index: _index, children: pages),
          ),
          Positioned(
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
          ),
        ],
      ),
    );
  }
}
