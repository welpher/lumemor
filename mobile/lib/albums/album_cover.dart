import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';
import '../timeline/gradients.dart';

/// An album card's 4:3 cover: the first frame of the server's collage source,
/// with the deterministic gradient stand-in when the thumbnail is absent (the
/// golden fixtures and a pre-ready row).
class LumemorAlbumCover extends StatelessWidget {
  const LumemorAlbumCover({
    super.key,
    required this.seed,
    required this.url,
    required this.imageHeaders,
  });

  final String seed;
  final String? url;
  final Map<String, String> imageHeaders;

  @override
  Widget build(BuildContext context) {
    final gradient = DecoratedBox(
      decoration: BoxDecoration(gradient: placeholderGradientFor(seed)),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(LumemorRadii.card),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: url == null
            ? gradient
            : Image.network(
                url!,
                headers: imageHeaders,
                fit: BoxFit.cover,
                cacheWidth: 480,
                gaplessPlayback: true,
                frameBuilder: (context, child, frame, wasSync) =>
                    frame == null && !wasSync ? gradient : child,
                errorBuilder: (context, error, stack) => gradient,
              ),
      ),
    );
  }
}
