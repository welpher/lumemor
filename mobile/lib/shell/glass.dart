import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';

/// The one glass recipe: the card colour at 94% over a 20px blur, no border.
/// The top bar and both capsules wear it (§7.2, 2026-11-27 / 2026-11-30).
class LumemorGlass extends StatelessWidget {
  const LumemorGlass({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
  });

  final Widget child;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: LumemorMetrics.glassBlur,
          sigmaY: LumemorMetrics.glassBlur,
        ),
        child: ColoredBox(
          color: colors.card.withValues(alpha: LumemorMetrics.glassOpacity),
          child: child,
        ),
      ),
    );
  }
}
