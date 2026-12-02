import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../core/i18n.dart';
import '../core/tokens.dart';
import '../repository/timeline_models.dart';
import '../shell/adaptive.dart';
import 'date_labels.dart';
import 'photo_tile.dart';

const double _monthHeaderHeight = 42;

/// The month band's slivers: a pinned header, then one day label + grid per
/// day. The group keeps the header pinned only inside its own month (the
/// caller wraps these in a SliverMainAxisGroup).
List<Widget> monthSlivers({
  required BuildContext context,
  required MonthGroup month,
  required GlobalKey headerKey,
  required bool selecting,
  required Set<String> selectedIds,
  required Map<String, String> imageHeaders,
  required void Function(PhotoAsset asset) onTap,
  required void Function(PhotoAsset asset) onLongPress,
}) {
  return [
    SliverPersistentHeader(
      pinned: true,
      delegate: _MonthHeaderDelegate(
        child: LumemorMonthHeader(
          key: headerKey,
          month: month.month,
          count: month.count,
        ),
      ),
    ),
    for (final day in month.days) ...[
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
          child: Text(
            dayLabelFor(context, day.day),
            style: LumemorType.dayLabel.copyWith(
              color: context.colors.textSoft,
            ),
          ),
        ),
      ),
      SliverLayoutBuilder(
        builder: (context, constraints) {
          // The wall's columns are the container's business (§7.17): five at
          // 600-1023, six or seven from 1024, never a constant beside a width.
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
                final asset = day.assets[index];
                return LumemorPhotoTile(
                  key: ValueKey(asset.id),
                  asset: asset,
                  selecting: selecting,
                  selected: selectedIds.contains(asset.id),
                  imageHeaders: imageHeaders,
                  onTap: () => onTap(asset),
                  onLongPress: () => onLongPress(asset),
                );
              }, childCount: day.assets.length),
            ),
          );
        },
      ),
    ],
  ];
}

/// The sticky month band: 17/700 title, 12/500 count, page at 92% over an
/// 8px blur.
class LumemorMonthHeader extends StatelessWidget {
  const LumemorMonthHeader({
    super.key,
    required this.month,
    required this.count,
  });

  final DateTime month;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: ColoredBox(
          color: colors.page.withValues(alpha: .92),
          child: SizedBox(
            height: _monthHeaderHeight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: Text(
                      monthLabelFor(context, month),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LumemorType.sectionTitle.copyWith(
                        color: colors.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    context.t('albums_photo_count', {'count': count}),
                    style: LumemorType.monthCount.copyWith(
                      color: colors.textFaint,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthHeaderDelegate extends SliverPersistentHeaderDelegate {
  _MonthHeaderDelegate({required this.child});

  final Widget child;

  @override
  double get minExtent => _monthHeaderHeight;

  @override
  double get maxExtent => _monthHeaderHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => child;

  @override
  bool shouldRebuild(covariant _MonthHeaderDelegate oldDelegate) => true;
}
