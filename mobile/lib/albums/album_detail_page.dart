import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/session.dart';
import '../core/tokens.dart';
import '../repository/albums_models.dart';
import '../repository/albums_repository.dart';
import '../repository/timeline_models.dart';
import '../repository/timeline_repository.dart';
import '../shell/adaptive.dart';
import '../shell/capsule_bar.dart';
import '../shell/glass.dart';
import '../shell/state_view.dart';
import '../shell/toast.dart';
import '../shell/top_bar.dart';
import '../timeline/photo_tile.dart';

/// One album's photos (§7.5): the title, the permission line underneath, the
/// wall, and the three photo actions (favorite / archive / trash).
///
/// The album itself is never the target: there is no overflow, no rename, no
/// cover picker and no remove-member action -- those live in the web app. The
/// batch actions move PHOTOS; the album container is untouched.
class LumemorAlbumDetailPage extends ConsumerStatefulWidget {
  const LumemorAlbumDetailPage({
    super.key,
    required this.album,
    this.pane = false,
  });

  /// The wall card this detail was opened from: the detail endpoint carries no
  /// owner attribution, so the permission line reads the card's.
  final AlbumSummaryData album;

  /// True when this detail is the right half of a ≥1024 two-pane (§7.17): the
  /// list it belongs to never left the screen, so the page draws no top bar
  /// of its own -- the header lives in the content (the title and the
  /// permission line above the wall), and "back" has nothing to push away.
  /// The content, the actions and their semantics are the same as the pushed
  /// page's. The selection bar still swaps in at the top while selecting.
  final bool pane;

  @override
  ConsumerState<LumemorAlbumDetailPage> createState() =>
      _LumemorAlbumDetailPageState();
}

class _LumemorAlbumDetailPageState
    extends ConsumerState<LumemorAlbumDetailPage> {
  final Set<String> _selected = {};

  bool get _selecting => _selected.isNotEmpty;

  String _title(BuildContext context) => widget.album.kind == AlbumKind.sync
      ? context.t('album_all_photos')
      : widget.album.title;

  void _startSelection(String id) {
    setState(() => _selected.add(id));
    HapticFeedback.lightImpact();
  }

  void _toggle(String id) {
    setState(() {
      if (!_selected.remove(id)) _selected.add(id);
    });
  }

  void _clearSelection() => setState(_selected.clear);

  Future<void> _runAction(String action) async {
    final ids = _selected.toList();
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
    _clearSelection();
    final message = switch (action) {
      'favorite' => context.t('mobile_favorite_done', {'count': ids.length}),
      'archive' => context.t('archive_done', {'count': ids.length}),
      'trash' => context.t('mobile_trash_done', {'count': ids.length}),
      _ => null,
    };
    if (message != null) showLumemorToast(context, message);
    ref.invalidate(albumProvider(widget.album.id));
    ref.invalidate(albumsProvider);
    if (action != 'favorite') ref.invalidate(timelineProvider);
  }

  String _permissionLine(BuildContext context, int photoCount) {
    final parts = <String>[
      context.t('albums_photo_count', {'count': photoCount}),
      if (widget.album.ownerLabel != null)
        context.t('albums_shared_by', {'name': widget.album.ownerLabel}),
      if (widget.album.isReadOnly) context.t('shared_readonly_badge'),
      if (widget.album.isOutOfTimeline) context.t('albums_excluded_badge'),
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final detail = ref.watch(albumProvider(widget.album.id));
    final items = detail.value?.items ?? const <PhotoAsset>[];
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
                // The pane sits under the tab strip, which already consumed
                // the status bar inset; the phone's bar adds it itself.
                widget.pane
                    ? LumemorGlass(
                        child: SizedBox(
                          height: LumemorMetrics.topBarHeight,
                          child: LumemorSelectionRow(
                            count: _selected.length,
                            onCancel: _clearSelection,
                            onSelectAll: () => setState(
                              () => _selected.addAll(
                                items.map((item) => item.id),
                              ),
                            ),
                          ),
                        ),
                      )
                    : LumemorSelectionBar(
                        count: _selected.length,
                        onCancel: _clearSelection,
                        onSelectAll: () => setState(
                          () => _selected.addAll(items.map((item) => item.id)),
                        ),
                      )
              else if (!widget.pane)
                LumemorTopBar(
                  title: _title(context),
                  showTitle: true,
                  leading: LumemorIconButton(
                    icon: Icons.arrow_back_rounded,
                    semanticLabel: context.t('albums_back'),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              Expanded(
                child: detail.when(
                  loading: () => LumemorStateView.loading(
                    body: context.t('albums_detail_loading'),
                  ),
                  error: (error, stack) => LumemorStateView.error(
                    body: context.t('internal'),
                    action: TextButton(
                      onPressed: () =>
                          ref.invalidate(albumProvider(widget.album.id)),
                      child: Text(context.t('action_retry')),
                    ),
                  ),
                  data: (data) => CustomScrollView(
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
                              const SizedBox(height: 2),
                              Text(
                                _permissionLine(context, data.photoCount),
                                style: LumemorType.caption.copyWith(
                                  fontSize: 13,
                                  color: colors.textSoft,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (data.items.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: LumemorStateView.empty(
                            icon: Icons.photo_library_outlined,
                            title: context.t('albums_detail_empty_title'),
                            body: context.t('albums_detail_empty_body'),
                          ),
                        )
                      else
                        SliverLayoutBuilder(
                          builder: (context, constraints) {
                            // The wall's columns follow the room it was given:
                            // five in a 834 pane, five in an 854 two-pane
                            // column, seven on a 1194 timeline (§7.17).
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
                                  final asset = data.items[index];
                                  return LumemorPhotoTile(
                                    key: ValueKey(asset.id),
                                    asset: asset,
                                    selecting: _selecting,
                                    selected: _selected.contains(asset.id),
                                    imageHeaders: headers,
                                    onTap: () {
                                      if (_selecting) {
                                        _toggle(asset.id);
                                      }
                                      // The viewer is a later slice.
                                    },
                                    onLongPress: () =>
                                        _startSelection(asset.id),
                                  );
                                }, childCount: data.items.length),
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
                  enabled: _selected.isNotEmpty,
                  actions: [
                    LumemorCapsuleAction(
                      label: context.t('asset_favorite_label'),
                      icon: Icons.star_border_rounded,
                      onPressed: () => _runAction('favorite'),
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
                ),
              ),
            ),
        ],
      ),
    );
  }
}
