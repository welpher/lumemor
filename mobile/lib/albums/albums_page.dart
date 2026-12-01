import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/session.dart';
import '../core/tokens.dart';
import '../repository/albums_models.dart';
import '../repository/albums_repository.dart';
import '../shell/state_view.dart';
import '../shell/top_bar.dart';
import 'album_detail_page.dart';
import 'album_cover.dart';

/// The albums tab (§7.5): two-column 4:3 covers in two groups -- My albums and
/// Shared with me. A shared card names its owner; a viewer's card is marked
/// Read-only; an own directory album excluded from the timeline is marked Not
/// in timeline.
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

    return Column(
      children: [
        ValueListenableBuilder<bool>(
          valueListenable: _collapsed,
          builder: (context, collapsed, child) => LumemorTopBar(
            title: context.t('nav_albums'),
            showTitle: collapsed,
          ),
        ),
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.depth == 0) {
                _collapsed.value =
                    notification.metrics.pixels >
                    LumemorMetrics.collapseThreshold;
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
          ),
        ),
      ],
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
    const inset = 16.0;
    const gap = 12.0;
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final cellWidth = math.max(
          0.0,
          (constraints.crossAxisExtent - inset * 2 - gap) / 2,
        );
        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(inset, 0, inset, 0),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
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
