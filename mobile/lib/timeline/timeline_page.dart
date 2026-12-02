import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../backup/backup_page.dart';
import '../core/i18n.dart';
import '../core/session.dart';
import '../core/tokens.dart';
import '../repository/timeline_models.dart';
import '../repository/timeline_repository.dart';
import '../search/search_page.dart';
import '../shell/bottom_sheet.dart';
import '../shell/state_view.dart';
import '../shell/top_bar.dart';
import '../viewer/viewer_page.dart';
import 'date_scrubber.dart';
import 'memories_carousel.dart';
import 'month_section.dart';
import 'selection.dart';

/// The timeline tab: the large title, the memories strip, the month wall,
/// the right-edge scrubber and the selection top bar.
class LumemorTimelinePage extends ConsumerStatefulWidget {
  const LumemorTimelinePage({super.key});

  @override
  ConsumerState<LumemorTimelinePage> createState() =>
      _LumemorTimelinePageState();
}

class _LumemorTimelinePageState extends ConsumerState<LumemorTimelinePage> {
  final ScrollController _scroll = ScrollController();
  final ValueNotifier<bool> _collapsed = ValueNotifier(false);
  final Map<DateTime, GlobalKey> _monthKeys = {};

  @override
  void dispose() {
    _scroll.dispose();
    _collapsed.dispose();
    super.dispose();
  }

  void _onScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0) return;
    final collapsed =
        notification.metrics.pixels > LumemorMetrics.collapseThreshold;
    if (_collapsed.value != collapsed) _collapsed.value = collapsed;
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LumemorSearchPage(backLabel: context.t('search_back')),
      ),
    );
  }

  void _openBackup() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LumemorBackupPage(backLabel: context.t('search_back')),
      ),
    );
  }

  void _openMemory(MemorySummary memory) {
    showLumemorSheet<void>(
      context,
      title: memory.title,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: Text(
          context.t('nav_coming_later'),
          style: LumemorType.caption.copyWith(color: context.colors.textSoft),
        ),
      ),
    );
  }

  void _onLongPress(PhotoAsset asset) {
    final wasSelecting = ref.read(selectionProvider).isNotEmpty;
    ref.read(selectionProvider.notifier).include(asset.id);
    if (!wasSelecting) HapticFeedback.lightImpact();
  }

  void _onTap(PhotoAsset asset, {required bool selecting}) {
    if (selecting) {
      ref.read(selectionProvider.notifier).toggle(asset.id);
      return;
    }
    // The wall's own order (month → day → tile), so the viewer's counter and
    // its swipes walk what the eye walks.
    final months = ref.read(timelineProvider).value?.months ?? const [];
    final ordered = [
      for (final month in months)
        for (final day in month.days) ...day.assets,
    ];
    final index = ordered.indexWhere((item) => item.id == asset.id);
    LumemorViewerPage.open(
      context,
      assets: ordered.isEmpty ? [asset] : ordered,
      index: index < 0 ? 0 : index,
      backLabel: context.t('search_back'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(timelineProvider);
    final selectedIds = ref.watch(selectionProvider);
    final selecting = selectedIds.isNotEmpty;
    final data = async.value;
    final months = data?.months ?? const <MonthGroup>[];

    for (final month in months) {
      _monthKeys.putIfAbsent(month.month, GlobalKey.new);
    }
    final monthKeys = [for (final month in months) _monthKeys[month.month]!];
    final headers = ref.watch(thumbnailHeadersProvider);

    return Column(
      children: [
        if (selecting)
          LumemorSelectionBar(
            count: selectedIds.length,
            onCancel: () => ref.read(selectionProvider.notifier).clear(),
            onSelectAll: () {
              final ids = data?.assets.map((asset) => asset.id) ?? const [];
              ref.read(selectionProvider.notifier).selectAll(ids);
            },
          )
        else
          ValueListenableBuilder<bool>(
            valueListenable: _collapsed,
            builder: (context, collapsed, child) => LumemorTopBar(
              title: context.t('nav_timeline'),
              showTitle: collapsed,
              actions: [
                LumemorIconButton(
                  icon: Icons.search_rounded,
                  semanticLabel: context.t('nav_search'),
                  onPressed: _openSearch,
                ),
                LumemorBackupEntry(
                  phase: data?.backup.phase ?? BackupPhase.done,
                  failedCount: data?.backup.failedCount ?? 0,
                  onPressed: _openBackup,
                ),
              ],
            ),
          ),
        Expanded(
          child: Stack(
            children: [
              if (data == null && async.isLoading)
                LumemorStateView.loading(body: context.t('timeline_loading'))
              else if (data == null && async.hasError)
                LumemorStateView.error(
                  body: context.t('internal'),
                  action: TextButton(
                    onPressed: () => ref.invalidate(timelineProvider),
                    child: Text(context.t('action_retry')),
                  ),
                )
              else
                NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    _onScrollNotification(notification);
                    return false;
                  },
                  child: CustomScrollView(
                    controller: _scroll,
                    slivers: [
                      SliverToBoxAdapter(
                        child: LumemorLargeTitle(
                          title: context.t('nav_timeline'),
                        ),
                      ),
                      if (months.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: LumemorStateView.empty(
                            icon: Icons.photo_library_outlined,
                            title: context.t('timeline_empty_title'),
                            body: context.t('timeline_empty_body'),
                          ),
                        )
                      else ...[
                        if (data!.memories.isNotEmpty) ...[
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                              child: Text(
                                context.t('nav_memories'),
                                style: LumemorType.sectionTitle.copyWith(
                                  color: context.colors.text,
                                ),
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: LumemorMemoriesCarousel(
                                memories: data.memories,
                                imageHeaders: headers,
                                onTap: _openMemory,
                              ),
                            ),
                          ),
                        ],
                        for (var index = 0; index < months.length; index++)
                          SliverMainAxisGroup(
                            slivers: monthSlivers(
                              context: context,
                              month: months[index],
                              headerKey: monthKeys[index],
                              selecting: selecting,
                              selectedIds: selectedIds,
                              imageHeaders: headers,
                              onTap: (asset) =>
                                  _onTap(asset, selecting: selecting),
                              onLongPress: _onLongPress,
                            ),
                          ),
                        const SliverToBoxAdapter(
                          child: SizedBox(
                            height: LumemorMetrics.contentBottomSpace,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              if (months.isNotEmpty)
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final bottom =
                          LumemorMetrics.capsuleEdge +
                          MediaQuery.viewPaddingOf(context).bottom +
                          LumemorMetrics.homeStrip +
                          LumemorMetrics.capsuleHeight +
                          12;
                      final top = math.min(256.0, constraints.maxHeight * .42);
                      if (constraints.maxHeight - top - bottom < 120) {
                        return const SizedBox.shrink();
                      }
                      return Stack(
                        children: [
                          Positioned(
                            top: top,
                            bottom: bottom,
                            right: 0,
                            width: LumemorMetrics.scrubberWidth,
                            child: LumemorDateScrubber(
                              controller: _scroll,
                              months: months,
                              monthKeys: monthKeys,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
