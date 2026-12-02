import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';

/// One chip of the search surface (§7.10): a filter word above the wall, or a
/// suggestion word on the empty query.
///
/// The pill is the sample's 32px control on a light ground, and its chosen
/// face is `accent-soft` -- the filter chips keep the light face deliberately
/// (the solid accent pill is navigation's, §7.2), because several filters can
/// be on at once. The touch slot stays the standard 44 even though the pill
/// is shorter: the row is dense, the target is not.
class LumemorSearchChip extends StatelessWidget {
  const LumemorSearchChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: LumemorMetrics.tapTarget,
          child: Center(
            widthFactor: 1,
            child: Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: selected ? colors.accentSoft : colors.card,
                borderRadius: BorderRadius.circular(LumemorRadii.pill),
                border: Border.all(
                  color: selected ? colors.accentSoft : colors.border,
                ),
              ),
              child: Text(
                label,
                style: LumemorType.barAction.copyWith(
                  fontSize: 13,
                  height: 1,
                  color: selected ? colors.accentSoftText : colors.textSoft,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
