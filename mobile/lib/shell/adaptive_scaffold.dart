import 'package:material_ui/material_ui.dart';

import 'adaptive.dart';

/// The container, not the app (§7.17): the same pages under the same four
/// tabs. On the phone the navigation is a floating capsule over the content;
/// from 600 up it is a strip above it. Which one is drawn comes from the
/// width this widget was given -- a [LayoutBuilder] on its own constraints,
/// never a device check.
class LumemorAdaptiveScaffold extends StatelessWidget {
  const LumemorAdaptiveScaffold({
    super.key,
    required this.pages,
    required this.tabBar,
    this.bottomBar,
  });

  /// The tab pages, stacked (the shell's IndexedStack).
  final Widget pages;

  /// The tablet's top strip, already wearing its glass and the right face
  /// (four tabs, or the selection row while selecting).
  final Widget tabBar;

  /// The phone's floating bar, already positioned: the tab capsule, or the
  /// selection's actions in its place. A tablet shows it only while
  /// selecting -- the actions did not become features of a wider screen.
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = LumemorLayout.ofWidth(constraints.maxWidth);
        if (!layout.tabsOnTop) {
          return Stack(
            children: [
              Positioned.fill(child: pages),
              ?bottomBar,
            ],
          );
        }
        return Stack(
          children: [
            Column(
              children: [
                tabBar,
                Expanded(child: pages),
              ],
            ),
            ?bottomBar,
          ],
        );
      },
    );
  }
}
