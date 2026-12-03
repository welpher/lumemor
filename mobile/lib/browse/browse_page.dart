import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/session.dart';
import '../core/tokens.dart';
import '../repository/browse_models.dart';
import '../repository/browse_repository.dart';
import '../repository/timeline_models.dart';
import '../repository/timeline_repository.dart';
import '../shell/adaptive.dart';
import '../shell/capsule_bar.dart';
import '../shell/bottom_sheet.dart';
import '../shell/state_view.dart';
import '../shell/toast.dart';
import '../shell/top_bar.dart';
import '../timeline/photo_tile.dart';
import '../viewer/viewer_page.dart';

/// The browse walls behind the me tab (§7.20): favorites, the archive and the
/// trash share one skeleton -- back + title, the count subtitle, the timeline's
/// own tile wall, tap to the viewer, long-press to select, and an action
/// capsule in the tab bar's place. Only the subtitle, the tile badge and the
/// action set differ per wall.
///
/// There is no empty-page batch (no "empty the trash", no "restore all"):
/// those live in the web app (E38). The phone only chooses which photos stay.
class LumemorBrowsePage extends ConsumerStatefulWidget {
  const LumemorBrowsePage({super.key, required this.kind});

  const LumemorBrowsePage.favorites({super.key}) : kind = BrowseKind.favorites;

  const LumemorBrowsePage.archived({super.key}) : kind = BrowseKind.archived;

  const LumemorBrowsePage.trash({super.key}) : kind = BrowseKind.trash;

  final BrowseKind kind;

  @override
  ConsumerState<LumemorBrowsePage> createState() => _LumemorBrowsePageState();
}

class _LumemorBrowsePageState extends ConsumerState<LumemorBrowsePage> {
  final Set<String> _selected = {};
  bool _busy = false;

  bool get _selecting => _selected.isNotEmpty;

  String _title(BuildContext context) => switch (widget.kind) {
    BrowseKind.favorites => context.t('nav_favorites'),
    BrowseKind.archived => context.t('nav_archived'),
    BrowseKind.trash => context.t('nav_trash'),
  };

  String _loadingKey() => switch (widget.kind) {
    BrowseKind.favorites => 'favorites_loading',
    BrowseKind.archived => 'archive_loading',
    BrowseKind.trash => 'trash_loading',
  };

  void _startSelection(String id) {
    if (_selected.contains(id)) return;
    setState(() => _selected.add(id));
    HapticFeedback.lightImpact();
  }

  void _toggle(String id) {
    setState(() {
      if (!_selected.remove(id)) _selected.add(id);
    });
  }

  void _selectAll(Iterable<String> ids) =>
      setState(() => _selected.addAll(ids));

  void _clearSelection() => setState(_selected.clear);

  void _openViewer(List<PhotoAsset> assets, String id) {
    final index = assets.indexWhere((asset) => asset.id == id);
    LumemorViewerPage.open(
      context,
      assets: assets,
      index: index < 0 ? 0 : index,
      backLabel: context.t('action_back'),
    );
  }

  /// The sheet the permanent-delete arm always asks first (§7.18): the count,
  /// the cloud files, the one-way door. Cancel returns false and the caller
  /// makes no request.
  Future<bool> _confirmDelete(int count) async {
    final colors = context.colors;
    final confirmed = await showLumemorSheet<bool>(
      context,
      title: context.t('trash_batch_delete_title'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.t('trash_batch_delete_body', {'count': count}),
              style: LumemorType.caption.copyWith(
                fontSize: 13,
                color: colors.textSoft,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 48,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  context.t('common_cancel'),
                  style: LumemorType.barAction.copyWith(
                    fontSize: 16,
                    color: colors.text,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(
                  side: BorderSide(color: colors.danger),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(LumemorRadii.control),
                  ),
                ),
                child: Text(
                  context.t('trash_delete_confirm'),
                  style: LumemorType.barAction.copyWith(
                    fontSize: 16,
                    color: colors.dangerText,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return confirmed == true;
  }

  Future<void> _runAction(String action) async {
    final ids = _selected.toList();
    if (ids.isEmpty || _busy) return;
    if (action == 'delete' && !await _confirmDelete(ids.length)) return;
    if (!mounted) return;

    setState(() => _busy = true);
    final repository = ref.read(browseRepositoryProvider);
    try {
      switch (action) {
        case 'unfavorite':
          await repository.unfavorite(ids);
        case 'archive':
          await repository.archive(ids);
        case 'trash':
          await repository.trashAssets(ids);
        case 'unarchive':
          await repository.unarchive(ids);
        case 'restore':
          await repository.restore(ids);
        case 'delete':
          await repository.deletePermanently(ids);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        showLumemorToast(context, context.t('internal'));
      }
      return;
    }
    if (!mounted) return;

    setState(() {
      _busy = false;
      _selected.clear();
    });
    final count = ids.length;
    final message = switch (action) {
      'unfavorite' => context.t('mobile_unfavorite_done', {'n': count}),
      'archive' => context.t('archive_done', {'count': count}),
      'trash' => context.t('mobile_trash_done', {'count': count}),
      'unarchive' => context.t('unarchive_done', {'count': count}),
      'restore' => context.t('trash_batch_restore_done', {'count': count}),
      'delete' => context.t('trash_batch_delete_done', {'count': count}),
      _ => null,
    };
    if (message != null) showLumemorToast(context, message);
    _refresh();
  }

  /// Every wall re-reads after an action: the moved rows leave this page and
  /// may enter another one, and the timeline's own wall changed too.
  void _refresh() {
    for (final kind in BrowseKind.values) {
      ref.invalidate(browseProvider(kind));
    }
    ref.invalidate(timelineProvider);
  }

  String _subtitle(BuildContext context, BrowseData data) =>
      switch (widget.kind) {
        BrowseKind.favorites => context.t('mobile_favorites_sub', {
          'n': data.count,
        }),
        BrowseKind.archived => context.t('mobile_archived_sub', {
          'n': data.count,
        }),
        BrowseKind.trash => context.t('mobile_trash_sub', {
          'n': data.count,
          'days': data.retentionDays ?? 0,
        }),
      };

  String _emptyTitle(BuildContext context) => switch (widget.kind) {
    BrowseKind.favorites => context.t('favorites_empty_title'),
    BrowseKind.archived => context.t('archive_empty_title'),
    BrowseKind.trash => context.t('trash_empty_title'),
  };

  String _emptyBody(BuildContext context) => switch (widget.kind) {
    BrowseKind.favorites => context.t('favorites_empty_body'),
    BrowseKind.archived => context.t('archive_empty_body'),
    BrowseKind.trash => context.t('trash_empty_body'),
  };

  List<LumemorCapsuleAction> _actions(BuildContext context) {
    return switch (widget.kind) {
      BrowseKind.favorites => [
        LumemorCapsuleAction(
          label: context.t('action_unfavorite'),
          icon: Icons.star_outline_rounded,
          onPressed: () => _runAction('unfavorite'),
        ),
        LumemorCapsuleAction(
          label: context.t('asset_archive'),
          icon: Icons.archive_outlined,
          onPressed: () => _runAction('archive'),
        ),
        LumemorCapsuleAction(
          label: context.t('nav_trash'),
          icon: Icons.delete_outline_rounded,
          danger: true,
          onPressed: () => _runAction('trash'),
        ),
      ],
      BrowseKind.archived => [
        LumemorCapsuleAction(
          label: context.t('asset_unarchive'),
          icon: Icons.unarchive_outlined,
          onPressed: () => _runAction('unarchive'),
        ),
      ],
      BrowseKind.trash => [
        LumemorCapsuleAction(
          label: context.t('action_restore'),
          icon: Icons.restore_rounded,
          onPressed: () => _runAction('restore'),
        ),
        LumemorCapsuleAction(
          label: context.t('trash_delete_confirm'),
          icon: Icons.delete_forever_outlined,
          danger: true,
          onPressed: () => _runAction('delete'),
        ),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final async = ref.watch(browseProvider(widget.kind));
    final data = async.value;
    final assets = data?.assets ?? const <PhotoAsset>[];
    final items = data?.items ?? const <BrowseItem>[];
    final headers = ref.watch(thumbnailHeadersProvider);
    final bottomInset =
        LumemorMetrics.capsuleEdge +
        MediaQuery.viewPaddingOf(context).bottom +
        LumemorMetrics.homeStrip;

    return Scaffold(
      backgroundColor: colors.page,
      body: Stack(
        children: [
          Column(
            children: [
              if (_selecting)
                LumemorSelectionBar(
                  count: _selected.length,
                  onCancel: _clearSelection,
                  onSelectAll: () =>
                      _selectAll(assets.map((asset) => asset.id)),
                )
              else
                LumemorTopBar(
                  title: _title(context),
                  showTitle: true,
                  leading: LumemorIconButton(
                    icon: Icons.arrow_back_rounded,
                    semanticLabel: context.t('action_back'),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _title(context),
                              style: LumemorType.largeTitle.copyWith(
                                color: colors.text,
                              ),
                            ),
                            if (data != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                _subtitle(context, data),
                                style: LumemorType.caption.copyWith(
                                  fontSize: 13,
                                  color: colors.textSoft,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (data == null && async.isLoading)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: LumemorStateView.loading(
                          body: context.t(_loadingKey()),
                        ),
                      )
                    else if (data == null)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: LumemorStateView.error(
                          body: context.t('internal'),
                          action: TextButton(
                            onPressed: () =>
                                ref.invalidate(browseProvider(widget.kind)),
                            child: Text(context.t('action_retry')),
                          ),
                        ),
                      )
                    else if (items.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: LumemorStateView.empty(
                          icon: switch (widget.kind) {
                            BrowseKind.favorites => Icons.star_border_rounded,
                            BrowseKind.archived => Icons.archive_outlined,
                            BrowseKind.trash => Icons.delete_outline_rounded,
                          },
                          title: _emptyTitle(context),
                          body: _emptyBody(context),
                        ),
                      )
                    else
                      SliverLayoutBuilder(
                        builder: (context, constraints) {
                          // §7.17: the column count comes from the room, never
                          // from a device or a hard-coded width.
                          final columns = lumemorTileColumns(
                            constraints.crossAxisExtent,
                          );
                          return SliverPadding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: LumemorMetrics.tileEdge,
                            ),
                            sliver: SliverGrid(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    mainAxisSpacing: LumemorMetrics.tileSeam,
                                    crossAxisSpacing: LumemorMetrics.tileSeam,
                                    childAspectRatio: 1,
                                  ),
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                final item = items[index];
                                final asset = item.asset;
                                return LumemorPhotoTile(
                                  key: ValueKey(asset.id),
                                  asset: asset,
                                  selecting: _selecting,
                                  selected: _selected.contains(asset.id),
                                  imageHeaders: headers,
                                  badge: item.daysLeft == null
                                      ? null
                                      : context.t('mobile_trash_days', {
                                          'n': item.daysLeft,
                                        }),
                                  onTap: () {
                                    if (_selecting) {
                                      _toggle(asset.id);
                                    } else {
                                      _openViewer(assets, asset.id);
                                    }
                                  },
                                  onLongPress: () => _startSelection(asset.id),
                                );
                              }, childCount: items.length),
                            ),
                          );
                        },
                      ),
                    const SliverToBoxAdapter(
                      child: SizedBox(
                        height: LumemorMetrics.contentBottomSpace,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_selecting)
            Positioned(
              left: LumemorMetrics.capsuleInset,
              right: LumemorMetrics.capsuleInset,
              bottom: bottomInset,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(LumemorRadii.pill),
                  boxShadow: LumemorShadows.capsule,
                ),
                child: LumemorActionCapsule(
                  enabled: _selected.isNotEmpty && !_busy,
                  actions: _actions(context),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
