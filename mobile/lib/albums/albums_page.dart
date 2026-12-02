import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/session.dart';
import '../core/tokens.dart';
import '../repository/albums_models.dart';
import '../repository/albums_repository.dart';
import '../shell/adaptive.dart';
import '../shell/state_view.dart';
import '../shell/top_bar.dart';
import '../shell/two_pane.dart';
import 'album_cover.dart';
import 'album_detail_page.dart';

/// The albums tab (§7.5): two-column 4:3 covers in two groups -- My albums and
/// Shared with me. A shared card names its owner; a viewer's card is marked
/// Read-only; an own directory album excluded from the timeline is marked Not
/// in timeline.
///
/// From 1024 up the same albums and the same detail become two panes (§7.17):
/// the list on the left, the chosen album on the right, and the photo wall
/// inside it. The album detail is the same widget in both containers; only the
/// back key differs, because in a pane the list never left.
///
/// READ-ONLY BY DESIGN: the app never creates, edits, covers, shares or
/// removes an album; there is no `+`, no overflow and no remove-member action.
class LumemorAlbumsPage extends ConsumerStatefulWidget {
  const LumemorAlbumsPage({super.key});

  @override
  ConsumerState<LumemorAlbumsPage> createState() => _LumemorAlbumsPageState();
}

class _LumemorAlbumsPageState extends ConsumerState<LumemorAlbumsPage> {
  final ValueNotifier<bool> _collapsed = ValueNotifier(false);

  /// The row the right pane is showing. It survives a tab switch (the shell
  /// keeps the page mounted), so returning to Albums returns to the album
  /// that was open.
  String? _selectedId;

  @override
  void dispose() {
    _collapsed.dispose();
    super.dispose();
  }

  void _openAlbum(AlbumSummaryData album) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LumemorAlbumDetailPage(album: album),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final albums = ref.watch(albumsProvider);
    final headers = ref.watch(thumbnailHeadersProvider);
    final layout = LumemorLayout.of(context);

    return Column(
      children: [
        // A tablet's navigation is the shell's top strip (§7.17); the page
        // adds no second bar.
        if (!layout.isTablet)
          ValueListenableBuilder<bool>(
            valueListenable: _collapsed,
            builder: (context, collapsed, child) => LumemorTopBar(
              title: context.t('nav_albums'),
              showTitle: collapsed,
            ),
          ),
        Expanded(
          child: layout.isWide
              ? _panes(context, albums, headers)
              : _stacked(context, albums, headers),
        ),
      ],
    );
  }

  /// < 1024: the large title over the cover wall (the phone's shape).
  Widget _stacked(
    BuildContext context,
    AsyncValue<List<AlbumSummaryData>> albums,
    Map<String, String> headers,
  ) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.depth == 0) {
          _collapsed.value =
              notification.metrics.pixels > LumemorMetrics.collapseThreshold;
        }
        return false;
      },
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: LumemorLargeTitle(title: context.t('nav_albums')),
          ),
          ...switch (albums) {
            AsyncData(:final value) => _content(context, value, headers),
            AsyncError() => [
              SliverFillRemaining(
                hasScrollBody: false,
                child: LumemorStateView.error(
                  body: context.t('internal'),
                  action: TextButton(
                    onPressed: () => ref.invalidate(albumsProvider),
                    child: Text(context.t('action_retry')),
                  ),
                ),
              ),
            ],
            _ => [
              SliverFillRemaining(
                hasScrollBody: false,
                child: LumemorStateView.loading(
                  body: context.t('albums_loading'),
                ),
              ),
            ],
          },
        ],
      ),
    );
  }

  /// ≥1024: the list and the chosen album side by side (§7.17's two-pane).
  Widget _panes(
    BuildContext context,
    AsyncValue<List<AlbumSummaryData>> albums,
    Map<String, String> headers,
  ) {
    final data = albums.value;
    if (data == null) {
      return albums.hasError
          ? LumemorStateView.error(
              body: context.t('internal'),
              action: TextButton(
                onPressed: () => ref.invalidate(albumsProvider),
                child: Text(context.t('action_retry')),
              ),
            )
          : LumemorStateView.loading(body: context.t('albums_loading'));
    }
    if (data.isEmpty) {
      return LumemorStateView.empty(
        icon: Icons.photo_album_outlined,
        title: context.t('albums_empty_title'),
        body: context.t('mobile_albums_empty_body'),
      );
    }

    AlbumSummaryData? selected;
    for (final album in data) {
      if (album.id == _selectedId) selected = album;
    }

    final own = [
      for (final album in data)
        if (album.role == AlbumRole.owner) album,
    ];
    final shared = [
      for (final album in data)
        if (album.role == AlbumRole.viewer) album,
    ];

    return PopScope(
      // The pane is not a pushed route: the system back hands the detail
      // back to the list (the phone's back pops to the same place), and only
      // an empty selection leaves the tab (§7.17: the back behaviour does
      // not change with the container).
      canPop: _selectedId == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        setState(() => _selectedId = null);
      },
      child: LumemorTwoPane(
        list: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LumemorPaneHeader(title: context.t('nav_albums')),
            Expanded(
              child: ListView(
                children: [
                  if (own.isNotEmpty) ...[
                    _PaneGroupLabel(label: context.t('albums_own_section')),
                    for (final album in own)
                      _AlbumRow(
                        album: album,
                        imageHeaders: headers,
                        selected: album.id == _selectedId,
                        onTap: () => setState(() => _selectedId = album.id),
                      ),
                  ],
                  if (shared.isNotEmpty) ...[
                    _PaneGroupLabel(label: context.t('albums_shared_section')),
                    for (final album in shared)
                      _AlbumRow(
                        album: album,
                        imageHeaders: headers,
                        selected: album.id == _selectedId,
                        onTap: () => setState(() => _selectedId = album.id),
                      ),
                  ],
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
        detail: selected == null
            ? null
            : LumemorAlbumDetailPage(
                key: ValueKey(selected.id),
                album: selected,
                pane: true,
              ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    List<AlbumSummaryData> albums,
    Map<String, String> headers,
  ) {
    if (albums.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: LumemorStateView.empty(
            icon: Icons.photo_album_outlined,
            title: context.t('albums_empty_title'),
            body: context.t('mobile_albums_empty_body'),
          ),
        ),
      ];
    }

    final own = [
      for (final album in albums)
        if (album.role == AlbumRole.owner) album,
    ];
    final shared = [
      for (final album in albums)
        if (album.role == AlbumRole.viewer) album,
    ];

    return [
      if (own.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: _SectionTitle(label: context.t('albums_own_section')),
        ),
        _grid(context, own, headers),
      ],
      if (shared.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: _SectionTitle(
            label: context.t('albums_shared_section'),
            topSpace: own.isEmpty ? 0 : 24,
          ),
        ),
        _grid(context, shared, headers),
      ],
      const SliverToBoxAdapter(
        child: SizedBox(height: LumemorMetrics.contentBottomSpace),
      ),
    ];
  }

  Widget _grid(
    BuildContext context,
    List<AlbumSummaryData> albums,
    Map<String, String> headers,
  ) {
    const inset = LumemorMetrics.albumGridInset;
    const gap = LumemorMetrics.albumGridGap;
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        // The column count comes from the room the wall was given: two on a
        // phone, more as the container widens (§7.17's second discipline).
        final columns = lumemorAlbumColumns(constraints.crossAxisExtent);
        final cellWidth = math.max(
          0.0,
          (constraints.crossAxisExtent - inset * 2 - gap * (columns - 1)) /
              columns,
        );
        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(inset, 0, inset, 0),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 20,
              crossAxisSpacing: gap,
              mainAxisExtent: cellWidth * 3 / 4 + 58,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final album = albums[index];
              return _AlbumCard(
                album: album,
                imageHeaders: headers,
                onTap: () => _openAlbum(album),
              );
            }, childCount: albums.length),
          ),
        );
      },
    );
  }
}

/// A two-pane list's group heading: the phone's section title, at the list's
/// own inset.
class _PaneGroupLabel extends StatelessWidget {
  const _PaneGroupLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Text(
        label,
        style: LumemorType.caption.copyWith(
          fontWeight: FontWeight.w600,
          color: context.colors.textFaint,
        ),
      ),
    );
  }
}

/// One album in the two-pane list: a square cover, the name and the facts the
/// card carries, on the selected row's accent-soft ground.
class _AlbumRow extends StatelessWidget {
  const _AlbumRow({
    required this.album,
    required this.imageHeaders,
    required this.selected,
    required this.onTap,
  });

  final AlbumSummaryData album;
  final Map<String, String> imageHeaders;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = album.kind == AlbumKind.sync
        ? context.t('album_all_photos')
        : album.title;
    final parts = <String>[
      context.t('albums_photo_count', {'count': album.photoCount}),
      if (album.ownerLabel != null)
        context.t('albums_shared_by', {'name': album.ownerLabel}),
      if (album.isOutOfTimeline) context.t('albums_excluded_badge'),
      if (album.isReadOnly) context.t('shared_readonly_badge'),
    ];
    return LumemorPaneRow(
      leading: LumemorAlbumCover(
        seed: album.id,
        url: album.coverUrl,
        imageHeaders: imageHeaders,
        size: LumemorMetrics.rowAvatar,
      ),
      title: title,
      meta: parts.join(' · '),
      selected: selected,
      onTap: onTap,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label, this.topSpace = 4});

  final String label;
  final double topSpace;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, topSpace, 16, 10),
      child: Text(
        label,
        style: LumemorType.sectionTitle.copyWith(color: context.colors.text),
      ),
    );
  }
}

class _AlbumCard extends StatelessWidget {
  const _AlbumCard({
    required this.album,
    required this.imageHeaders,
    required this.onTap,
  });

  final AlbumSummaryData album;
  final Map<String, String> imageHeaders;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final title = album.kind == AlbumKind.sync
        ? context.t('album_all_photos')
        : album.title;
    final meta = _metaLine(context);
    return Semantics(
      button: true,
      label: meta.isEmpty ? title : '$title · $meta',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LumemorRadii.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                LumemorAlbumCover(
                  seed: album.id,
                  url: album.coverUrl,
                  imageHeaders: imageHeaders,
                ),
                if (album.isOutOfTimeline)
                  const Positioned(
                    top: 8,
                    left: 8,
                    child: _CoverBadge(keyName: 'albums_excluded_badge'),
                  ),
                if (album.isReadOnly)
                  const Positioned(
                    top: 8,
                    right: 8,
                    child: _CoverBadge(keyName: 'shared_readonly_badge'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: LumemorType.bodyFamily,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.2,
                color: colors.text,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              meta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: LumemorType.bodyFamily,
                fontSize: 12.5,
                height: 1.3,
                color: colors.textFaint,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _metaLine(BuildContext context) {
    final parts = <String>[
      context.t('albums_photo_count', {'count': album.photoCount}),
      if (album.ownerLabel != null)
        context.t('albums_shared_by', {'name': album.ownerLabel}),
    ];
    return parts.join(' · ');
  }
}

/// The small dark pill on a cover: "Not in timeline" or "Read-only".
class _CoverBadge extends StatelessWidget {
  const _CoverBadge({required this.keyName});

  final String keyName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: LumemorPalette.night.withValues(alpha: .65),
        borderRadius: BorderRadius.circular(LumemorRadii.pill),
      ),
      child: Text(
        context.t(keyName),
        style: const TextStyle(
          fontFamily: LumemorType.bodyFamily,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: LumemorPalette.creamText,
        ),
      ),
    );
  }
}
