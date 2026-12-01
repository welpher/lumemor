import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';
import '../timeline/gradients.dart';

/// A face crop in a circle: the person card, an unnamed row's avatar, the
/// naming dialog's strip, the person detail's header.
///
/// The contract's thumbnails are face crops (`GET /api/v1/faces/{id}/thumbnail`);
/// when a crop is absent (the golden fixtures and the pre-ready case) the
/// deterministic palette gradient stands in, the same stand-in the wall uses.
class LumemorFaceAvatar extends StatelessWidget {
  const LumemorFaceAvatar({
    super.key,
    required this.seed,
    required this.imageHeaders,
    this.url,
    this.size = LumemorMetrics.personCircle,
  });

  /// The stable id the stand-in gradient derives from (the cluster or face id).
  final String seed;
  final Map<String, String> imageHeaders;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final gradient = DecoratedBox(
      decoration: BoxDecoration(gradient: placeholderGradientFor(seed)),
    );
    final url = this.url;
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: url == null
            ? gradient
            : Image.network(
                url,
                headers: imageHeaders,
                fit: BoxFit.cover,
                cacheWidth: (size * 2).round(),
                gaplessPlayback: true,
                frameBuilder: (context, child, frame, wasSync) =>
                    frame == null && !wasSync ? gradient : child,
                errorBuilder: (context, error, stack) => gradient,
              ),
      ),
    );
  }
}
