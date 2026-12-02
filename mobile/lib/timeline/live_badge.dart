import 'package:material_ui/material_ui.dart';

/// The Live Photo mark (§3.1/§7.3): a dashed ring with a solid centre, drawn
/// rather than iconified so it keeps the sample's proportions at any size.
///
/// It is a type mark, not a button: it never takes a tap and never joins the
/// selection gesture.
class LumemorLiveBadge extends StatelessWidget {
  const LumemorLiveBadge({super.key, required this.color, this.size = 15});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(size, size), painter: _LiveBadgePainter(color));
}

class _LiveBadgePainter extends CustomPainter {
  _LiveBadgePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    const segments = 8;
    const gap = 0.16;
    final radius = size.width / 2 - 0.8;
    for (var index = 0; index < segments; index++) {
      final start = index * (2 * 3.141592653589793 / segments) + gap;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        2 * 3.141592653589793 / segments - gap * 2,
        false,
        ring,
      );
    }
    canvas.drawCircle(center, size.width * 0.16, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LiveBadgePainter oldDelegate) =>
      oldDelegate.color != color;
}
