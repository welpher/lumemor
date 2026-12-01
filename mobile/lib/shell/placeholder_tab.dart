import 'package:material_ui/material_ui.dart';

import '../core/i18n.dart';
import '../core/tokens.dart';
import 'state_view.dart';
import 'top_bar.dart';

/// A tab this slice does not implement yet: the shell's large title and the
/// state face, so the tab still has somewhere to grow (a later slice owns
/// the real albums/people/me surfaces).
class LumemorPlaceholderTab extends StatefulWidget {
  const LumemorPlaceholderTab({
    super.key,
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  State<LumemorPlaceholderTab> createState() => _LumemorPlaceholderTabState();
}

class _LumemorPlaceholderTabState extends State<LumemorPlaceholderTab> {
  final ValueNotifier<bool> _collapsed = ValueNotifier(false);

  @override
  void dispose() {
    _collapsed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ValueListenableBuilder<bool>(
          valueListenable: _collapsed,
          builder: (context, collapsed, child) =>
              LumemorTopBar(title: widget.title, showTitle: collapsed),
        ),
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.depth == 0) {
                _collapsed.value =
                    notification.metrics.pixels >
                    LumemorMetrics.collapseThreshold;
              }
              return false;
            },
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: LumemorLargeTitle(title: widget.title),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: LumemorStateView(
                    icon: widget.icon,
                    body: context.t('nav_coming_later'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
