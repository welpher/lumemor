import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';
import '../repository/places_models.dart';

/// The places heat map (§6/§7.11): the caller's own data, one warm ramp.
///
/// It answers "where have we spent these years" and nothing else: no points,
/// no labels, no legend, no popover, no tap -- the numbers and the photos live
/// in the city timeline below. The ramp is the brand's single warm hue
/// (sun → gold → ember), deliberately not a rainbow: the rainbow collapses
/// into one smear under colour-vision deficiency, and its colours are not
/// ours.
///
/// Two radial layers per city (a wide ember core and a tighter inner glow)
/// over a page/blue wash, blurred the way the sample's SVG is: the density
/// reads as light, not as boundaries.
class LumemorHeatMap extends StatelessWidget {
  const LumemorHeatMap({super.key, required this.cities});

  final List<PlaceCity> cities;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _HeatPainter(
        cities: cities,
        ground: lumemorMix(context.colors.page, LumemorPalette.blue300, .46),
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _HeatPainter extends CustomPainter {
  _HeatPainter({required this.cities, required this.ground});

  final List<PlaceCity> cities;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    if (cities.isEmpty || size.isEmpty) return;

    final bounds = _Bounds.of(cities);
    final maxCount = cities
        .map((city) => city.assetCount)
        .reduce(math.max)
        .toDouble();
    final base = math.min(size.width, size.height) * .17;
    final scale = math.min(size.width, size.height) / 390;

    for (final city in cities) {
      final center = bounds.project(city, size);
      final weight = maxCount <= 0
          ? 0.35
          : .35 + .65 * math.sqrt(city.assetCount / maxCount);
      final radius = base * weight;
      _paintGlow(
        canvas,
        center,
        radius,
        const [
          LumemorPalette.ember,
          LumemorPalette.ember,
          LumemorPalette.sun,
          LumemorPalette.sun,
        ],
        const [.7, .34, .2, 0],
        const [0, .48, .78, 1],
        blur: 7 * scale,
      );
      _paintGlow(
        canvas,
        center,
        radius * .62,
        const [
          LumemorPalette.ember,
          LumemorPalette.gold600,
          LumemorPalette.sun,
        ],
        const [.5, .26, 0],
        const [0, .55, 1],
        blur: 6 * scale,
      );
    }
  }

  void _paintGlow(
    Canvas canvas,
    Offset center,
    double radius,
    List<Color> colors,
    List<double> alphas,
    List<double> stops, {
    required double blur,
  }) {
    final shader = RadialGradient(
      colors: [
        for (var index = 0; index < colors.length; index++)
          colors[index].withValues(alpha: alphas[index]),
      ],
      stops: stops,
    ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = shader
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );
  }

  @override
  bool shouldRepaint(_HeatPainter oldDelegate) =>
      oldDelegate.cities != cities || oldDelegate.ground != ground;
}

/// The cities' geographic bounds, projected onto the canvas with a margin.
/// An equirectangular fit is right for a family instance's spread; a single
/// city would collapse the bounds to a point, so it lands centred.
class _Bounds {
  const _Bounds({
    required this.minLat,
    required this.maxLat,
    required this.minLon,
    required this.maxLon,
  });

  final double minLat;
  final double maxLat;
  final double minLon;
  final double maxLon;

  static _Bounds of(List<PlaceCity> cities) {
    var minLat = 90.0;
    var maxLat = -90.0;
    var minLon = 180.0;
    var maxLon = -180.0;
    for (final city in cities) {
      minLat = math.min(minLat, city.latitude);
      maxLat = math.max(maxLat, city.latitude);
      minLon = math.min(minLon, city.longitude);
      maxLon = math.max(maxLon, city.longitude);
    }
    return _Bounds(
      minLat: minLat,
      maxLat: maxLat,
      minLon: minLon,
      maxLon: maxLon,
    );
  }

  Offset project(PlaceCity city, Size size) {
    const margin = .16;
    final lonSpan = maxLon - minLon;
    final latSpan = maxLat - minLat;
    final x = lonSpan.abs() < .0001 ? .5 : (city.longitude - minLon) / lonSpan;
    final y = latSpan.abs() < .0001 ? .5 : (maxLat - city.latitude) / latSpan;
    return Offset(
      size.width * (margin + x * (1 - margin * 2)),
      size.height * (margin + y * (1 - margin * 2)),
    );
  }
}
