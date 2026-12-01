import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';

/// The row switch: 51×31, a 27px knob, `success` when on and the text at 18%
/// when off -- `ui/mobile/mobile.css`'s `.m-switch`, rebuilt on the tokens.
///
/// The switch is a control inside a row, never a row of its own: the label
/// and its one-line reason stay the tappable surface, so the two agree on
/// what turning it means. Material's `Switch` is not used (its palette is
/// not the app's).
class LumemorToggleSwitch extends StatelessWidget {
  const LumemorToggleSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.enabled = true,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String semanticLabel;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final track = value ? colors.success : colors.text.withValues(alpha: .18);
    return Semantics(
      toggled: value,
      enabled: enabled,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: enabled ? () => onChanged(!value) : null,
      child: SizedBox(
        width: 51,
        height: 31,
        child: Stack(
          children: [
            AnimatedContainer(
              duration: LumemorMotion.base,
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                color: enabled ? track : track.withValues(alpha: .5),
                borderRadius: BorderRadius.circular(LumemorRadii.pill),
              ),
            ),
            AnimatedPositioned(
              duration: LumemorMotion.base,
              curve: Curves.easeOut,
              top: 2,
              left: value ? 22 : 2,
              child: Container(
                width: 27,
                height: 27,
                decoration: BoxDecoration(
                  color: LumemorPalette.surface,
                  shape: BoxShape.circle,
                  boxShadow: LumemorShadows.switchKnob,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
