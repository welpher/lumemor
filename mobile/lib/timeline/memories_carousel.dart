import 'package:material_ui/material_ui.dart';

import '../core/i18n.dart';
import '../core/tokens.dart';
import '../repository/timeline_models.dart';
import 'gradients.dart';

/// The memories strip: 246×148 cards, snapping one card at a time (§7.3).
class LumemorMemoriesCarousel extends StatefulWidget {
  const LumemorMemoriesCarousel({
    super.key,
    required this.memories,
    required this.imageHeaders,
    required this.onTap,
  });

  final List<MemorySummary> memories;
  final Map<String, String> imageHeaders;
  final ValueChanged<MemorySummary> onTap;

  @override
  State<LumemorMemoriesCarousel> createState() =>
      _LumemorMemoriesCarouselState();
}

class _LumemorMemoriesCarouselState extends State<LumemorMemoriesCarousel> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const extent =
        LumemorMetrics.memoryCardWidth + LumemorMetrics.memoryCardGap;
    return SizedBox(
      height: LumemorMetrics.memoryCardHeight,
      child: ListView.builder(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        itemExtent: extent,
        physics: _SnapPhysics(itemExtent: extent),
        padding: const EdgeInsets.only(left: 16),
        itemCount: widget.memories.length,
        itemBuilder: (context, index) {
          final memory = widget.memories[index];
          return Padding(
            padding: const EdgeInsets.only(right: LumemorMetrics.memoryCardGap),
            child: _MemoryCard(
              memory: memory,
              headers: widget.imageHeaders,
              onTap: () => widget.onTap(memory),
            ),
          );
        },
      ),
    );
  }
}

class _MemoryCard extends StatelessWidget {
  const _MemoryCard({
    required this.memory,
    required this.headers,
    required this.onTap,
  });

  final MemorySummary memory;
  final Map<String, String> headers;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gradient = DecoratedBox(
      decoration: BoxDecoration(gradient: memoryGradientFor(memory.id)),
    );
    final url = memory.thumbnailUrl;
    return Semantics(
      button: true,
      label: memory.title,
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(LumemorRadii.card),
          child: SizedBox(
            width: LumemorMetrics.memoryCardWidth,
            height: LumemorMetrics.memoryCardHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (url == null)
                  gradient
                else
                  Image.network(
                    url,
                    headers: headers,
                    fit: BoxFit.cover,
                    cacheWidth: 510,
                    gaplessPlayback: true,
                    frameBuilder: (context, child, frame, wasSync) =>
                        frame == null && !wasSync ? gradient : child,
                    errorBuilder: (context, error, stack) => gradient,
                  ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        LumemorPalette.night.withValues(alpha: 0),
                        LumemorPalette.night.withValues(alpha: .70),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        memory.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LumemorType.memoryTitle.copyWith(
                          color: LumemorPalette.creamText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.t('memories_photo_count', {
                          'count': memory.photoCount,
                        }),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LumemorType.memoryMeta.copyWith(
                          color: LumemorPalette.creamText.withValues(
                            alpha: .85,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Scroll physics that snap the strip to whole cards, with the fling
/// direction deciding the card. No overscroll bounce past the ends.
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics({required this.itemExtent, super.parent});

  final double itemExtent;

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) =>
      _SnapPhysics(itemExtent: itemExtent, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if (position.outOfRange) {
      return super.createBallisticSimulation(position, velocity);
    }
    final page = position.pixels / itemExtent;
    final target = velocity.abs() > 250
        ? (velocity > 0 ? page.floor() + 1 : page.ceil() - 1)
        : page.round();
    final snapped = (target * itemExtent).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((snapped - position.pixels).abs() < 0.5) return null;
    return ScrollSpringSimulation(spring, position.pixels, snapped, velocity);
  }
}
