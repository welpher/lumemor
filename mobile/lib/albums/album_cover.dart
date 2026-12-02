import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';
import '../timeline/gradients.dart';

/// An album cover: the first frame of the server's collage source, with the
/// deterministic gradient stand-in when the thumbnail is absent (the golden
/// fixtures and a pre-ready row).
///
/// The card's cover is 4:3 at the card's width; a two-pane row's cover is the
/// square [size] the row asks for (§7.17), the same picture in a smaller box.
class LumemorAlbumCover extends StatelessWidget {
  const LumemorAlbumCover({
    super.key,
    required this.seed,
    required this.url,
    required this.imageHeaders,
    this.size,
  });

  final String seed;
  final String? url;
  final Map<String, String> imageHeaders;

  /// A square cover of this side, for a list row. Null keeps the 4:3 cover.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final gradient = DecoratedBox(
      decoration: BoxDecoration(gradient: placeholderGradientFor(seed)),
    );
    final url = this.url;
    final image = url == null
        ? gradient
        : Image.network(
            url,
            headers: imageHeaders,
            fit: BoxFit.cover,
            cacheWidth: 480,
            gaplessPlayback: true,
            frameBuilder: (context, child, frame, wasSync) =>
                frame == null && !wasSync ? gradient : child,
            errorBuilder: (context, error, stack) => gradient,
          );
    final side = size;
    if (side != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(LumemorRadii.control - 4),
        child: SizedBox(width: side, height: side, child: image),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(LumemorRadii.card),
      child: AspectRatio(aspectRatio: 4 / 3, child: image),
    );
  }
}
