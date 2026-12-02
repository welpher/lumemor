import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';
import 'capsule_bar.dart';
import 'glass.dart';

/// The band the tablet's navigation and its page actions share: the same
/// glass as the phone's top bar, the top safe area, and a fixed height the
/// four tabs or the selection row sit inside (§7.17).
class LumemorTopStrip extends StatelessWidget {
  const LumemorTopStrip({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.viewPaddingOf(context).top;
    return LumemorGlass(
      child: Padding(
        padding: EdgeInsets.only(top: topInset),
        child: Container(
          height: LumemorMetrics.tabStripHeight,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.border)),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// The tablet's tabs (§7.17's navigation row): the phone's four tabs, in the
/// phone's order, at the top of the container -- the same names, the same
/// icons, the selected one on an accent pill. The page's own actions (the
/// timeline's search and backup entry) ride on the right, where the sample
/// puts them, so the tablet needs one strip and not two.
class LumemorTabStrip extends StatelessWidget {
  const LumemorTabStrip({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    this.trailing = const [],
  });

  final List<LumemorTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: LumemorMetrics.tabStripInset),
        for (var index = 0; index < tabs.length; index++) ...[
          if (index > 0) const SizedBox(width: LumemorMetrics.tabStripGap),
          _StripTab(
            tab: tabs[index],
            selected: index == selectedIndex,
            onTap: () => onSelected(index),
          ),
        ],
        const Spacer(),
        ...trailing,
        const SizedBox(width: 8),
      ],
    );
  }
}

class _StripTab extends StatelessWidget {
  const _StripTab({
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
    final foreground = selected ? colors.accentOn : colors.textSoft;
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('strip-tab-${tab.label}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(LumemorRadii.pill),
        child: Container(
          // The pill is 38 tall as the sample draws it; the tap target keeps
          // the phone's 44 (§7.17's invariant list).
          constraints: const BoxConstraints(
            minHeight: LumemorMetrics.tapTarget,
            minWidth: LumemorMetrics.tapTarget,
          ),
          alignment: Alignment.center,
          child: AnimatedContainer(
            duration: LumemorMotion.base,
            curve: Curves.easeOut,
            height: LumemorMetrics.tabStripItemHeight,
            padding: const EdgeInsets.symmetric(
              horizontal: LumemorMetrics.tabStripItemPadding,
            ),
            decoration: BoxDecoration(
              color: selected ? colors.accent : LumemorPalette.transparent,
              borderRadius: BorderRadius.circular(LumemorRadii.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? tab.selectedIcon : tab.icon,
                  size: 20,
                  color: foreground,
                ),
                const SizedBox(width: 8),
                Text(
                  tab.label,
                  maxLines: 1,
                  style: LumemorType.barAction.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
