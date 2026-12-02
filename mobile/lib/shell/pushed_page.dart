import 'package:material_ui/material_ui.dart';

import '../core/i18n.dart';
import 'top_bar.dart';

/// A pushed page: back, a centered page name, at most two bare icon actions,
/// no tab bar (§7.2).
///
/// The same page is also the right half of a ≥1024 two-pane (§7.17): [pane]
/// drops the whole top bar. The list it belongs to never left the screen and
/// the page's own content already carries its header, so a second strip would
/// only repeat it.
class LumemorPushedPage extends StatelessWidget {
  const LumemorPushedPage({
    super.key,
    required this.title,
    required this.child,
    this.pane = false,
    this.backLabel,
    this.actions = const [],
  }) : assert(actions.length <= 2, 'a pushed page carries at most two actions');

  final String title;
  final Widget child;

  /// True when this page is a pane's detail rather than a pushed route.
  final bool pane;

  /// The back button's accessible name: the generic `action_back` unless the
  /// page knows where it came from ("back to the timeline").
  final String? backLabel;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    if (pane) {
      assert(actions.isEmpty, 'a pane carries no top-bar actions');
      return Scaffold(body: child);
    }
    return Scaffold(
      body: Column(
        children: [
          LumemorTopBar(
            title: title,
            showTitle: true,
            leading: LumemorIconButton(
              icon: Icons.arrow_back_rounded,
              semanticLabel: backLabel ?? context.t('action_back'),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            actions: actions,
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}
