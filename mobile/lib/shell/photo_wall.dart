import 'package:material_ui/material_ui.dart';

import '../core/i18n.dart';
import '../core/tokens.dart';
import '../repository/timeline_models.dart';
import '../timeline/gradients.dart';
import '../timeline/live_badge.dart';
import 'adaptive.dart';

/// A read-only wall tile: the same square, the same 2px seam and the same type
/// marks as the timeline's tile, without the selection gesture.
///
/// The search results and a city's wall are depths, not selection surfaces
/// (§7.4 puts selection on the timeline and the album detail), so a tap opens
/// the viewer and a long press does nothing. The marks stay: a Live Photo and
/// a video are different media, and the wall must say so.
class LumemorWallTile extends StatelessWidget {
  const LumemorWallTile({
    super.key,
    required this.asset,
    required this.imageHeaders,
    required this.onTap,
  });

  final PhotoAsset asset;
  final Map<String, String> imageHeaders;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _Subject(asset: asset, headers: imageHeaders),
            if (asset.isLivePhoto)
              Positioned(
                top: 6,
                right: 6,
                child: Semantics(
                  label: context.t('asset_live_photo_label'),
                  child: LumemorLiveBadge(color: colors.mediaInk),
                ),
              ),
            if (asset.isVideo)
              Positioned(
                left: 6,
                bottom: 6,
                child: Semantics(
                  label: context.t('asset_video_label'),
                  child: Icon(
                    Icons.play_circle_fill_rounded,
                    size: 18,
                    color: colors.mediaInk,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The wall's sliver: square columns, a 2px seam, the timeline's own grid (the
/// search and city walls are the same wall). The column count follows the room
/// the wall was given -- three on a phone, five at 600-1023, six or seven from
/// 1024 (§7.17). A wall inside a narrow column counts its own column's width.
Widget lumemorWallSliver({
  required BuildContext context,
  required List<PhotoAsset> assets,
  required Map<String, String> imageHeaders,
  required void Function(int index) onTap,
}) {
  return SliverLayoutBuilder(
    builder: (context, constraints) {
      final columns = lumemorTileColumns(constraints.crossAxisExtent);
      return SliverPadding(
        padding: const EdgeInsets.symmetric(
          horizontal: LumemorMetrics.tileEdge,
        ),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: LumemorMetrics.tileSeam,
            crossAxisSpacing: LumemorMetrics.tileSeam,
            childAspectRatio: 1,
          ),
          delegate: SliverChildBuilderDelegate((context, index) {
            final asset = assets[index];
            return LumemorWallTile(
              key: ValueKey(asset.id),
              asset: asset,
              imageHeaders: imageHeaders,
              onTap: () => onTap(index),
            );
          }, childCount: assets.length),
        ),
      );
    },
  );
}

class _Subject extends StatelessWidget {
  const _Subject({required this.asset, required this.headers});

  final PhotoAsset asset;
  final Map<String, String> headers;

  @override
  Widget build(BuildContext context) {
    final gradient = DecoratedBox(
      decoration: BoxDecoration(gradient: placeholderGradientFor(asset.id)),
    );
    final url = asset.thumbnailUrl;
    if (url == null) return gradient;
    return Image.network(
      url,
      headers: headers,
      fit: BoxFit.cover,
      cacheWidth: 300,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, wasSync) =>
          frame == null && !wasSync ? gradient : child,
      errorBuilder: (context, error, stack) => gradient,
    );
  }
}
