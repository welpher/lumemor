import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/tokens.dart';
import '../repository/timeline_repository.dart';
import '../timeline/selection.dart';
import '../timeline/timeline_page.dart';
import 'bottom_sheet.dart';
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
      LumemorTab(
        label: context.t('nav_me'),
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
        title: context.t('nav_me'),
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
      LumemorCapsuleAction(
        label: context.t('action_more'),
        icon: Icons.more_horiz_rounded,
        onPressed: _showMore,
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
