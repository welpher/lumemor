import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';

/// The deterministic stand-ins for media while the thumbnail is absent
/// (pre-ready rows and the golden fixtures). The stops are the sample's own
/// pairings, all from the palette.
LinearGradient placeholderGradientFor(String id) {
  final index = id.hashCode.abs() % _gradients.length;
  return _gradients[index];
}

final List<LinearGradient> _gradients = [
  const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [LumemorPalette.blue300, LumemorPalette.blue700],
  ),
  const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [LumemorPalette.sun, LumemorPalette.ember],
  ),
  const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [LumemorPalette.teal, LumemorPalette.navy900],
  ),
  const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [LumemorPalette.blue100, LumemorPalette.blue600],
  ),
  const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [LumemorPalette.gold600, LumemorPalette.sun],
  ),
  const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [LumemorPalette.navy700, LumemorPalette.teal],
  ),
];

/// The memory card's ground: the sample's three faces.
LinearGradient memoryGradientFor(String id) =>
    _gradients[id.hashCode.abs() % 3 * 2];
