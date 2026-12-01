import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';
import 'glass.dart';

@immutable
class LumemorTab {
  const LumemorTab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// The floating bottom capsule (§7.2, 2026-11-27): 14px off the layout, 999
/// radius, card at 94% over a 20px blur, the selected tab on an accent pill,
/// labels always kept, the home strip left below it.
class LumemorCapsule extends StatelessWidget {
  const LumemorCapsule({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<LumemorTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return LumemorGlass(
      borderRadius: BorderRadius.circular(LumemorRadii.pill),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (var index = 0; index < tabs.length; index++)
              Expanded(
                child: _CapsuleTab(
                  tab: tabs[index],
                  selected: index == selectedIndex,
                  onTap: () => onSelected(index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CapsuleTab extends StatelessWidget {
  const _CapsuleTab({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final LumemorTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = selected ? colors.accentOn : colors.textFaint;
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LumemorRadii.pill),
        child: AnimatedContainer(
          duration: LumemorMotion.base,
          curve: Curves.easeOut,
          height: 50,
          decoration: BoxDecoration(
            color: selected ? colors.accent : LumemorPalette.transparent,
            borderRadius: BorderRadius.circular(LumemorRadii.pill),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? tab.selectedIcon : tab.icon,
                size: 24,
                color: foreground,
              ),
              const SizedBox(height: 2),
              Text(
                tab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LumemorType.tabLabel.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The selection actions, in the tab capsule's exact place and material
/// (§7.4). The tab capsule steps aside; this one rises.
class LumemorActionCapsule extends StatelessWidget {
  const LumemorActionCapsule({
    super.key,
    required this.actions,
    required this.enabled,
  });

  final List<LumemorCapsuleAction> actions;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return LumemorGlass(
      borderRadius: BorderRadius.circular(LumemorRadii.pill),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final action in actions)
              Expanded(
                child: _ActionItem(action: action, enabled: enabled),
              ),
          ],
        ),
      ),
    );
  }
}

@immutable
class LumemorCapsuleAction {
  const LumemorCapsuleAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.danger = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool danger;
}

class _ActionItem extends StatelessWidget {
  const _ActionItem({required this.action, required this.enabled});

  final LumemorCapsuleAction action;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = action.danger ? colors.dangerText : colors.textSoft;
    final foreground = enabled ? color : color.withValues(alpha: .4);
    return Semantics(
      button: true,
      enabled: enabled,
      label: action.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: enabled ? action.onPressed : null,
        borderRadius: BorderRadius.circular(LumemorRadii.pill),
        child: SizedBox(
          height: 50,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(action.icon, size: 23, color: foreground),
              const SizedBox(height: 3),
              Text(
                action.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LumemorType.actionLabel.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
