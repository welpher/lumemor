import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';

/// The wide two-pane (§7.17): a fixed list column and the selected row's
/// detail beside it. Nothing is pushed -- the list never leaves the screen --
/// so "back" cannot take the detail away from the list it belongs to.
class LumemorTwoPane extends StatelessWidget {
  const LumemorTwoPane({super.key, required this.list, this.detail});

  final Widget list;

  /// The right column's content. Null until a row is chosen: a pane that has
  /// nothing to show says nothing rather than inventing a sentence.
  final Widget? detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: LumemorMetrics.paneListWidth,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.card,
              border: Border(right: BorderSide(color: colors.border)),
            ),
            child: list,
          ),
        ),
        Expanded(child: detail ?? const SizedBox.shrink()),
      ],
    );
  }
}

/// A two-pane list's heading: what the column holds, at the sheet title's
/// ramp (the sample's `t-h2`), with the same 16/20 insets as the rows.
class LumemorPaneHeader extends StatelessWidget {
  const LumemorPaneHeader({super.key, required this.title, this.meta});

  final String title;
  final String? meta;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LumemorType.panelTitle.copyWith(color: colors.text),
            ),
          ),
          if (meta != null) ...[
            const SizedBox(width: 8),
            Text(
              meta!,
              maxLines: 1,
              style: LumemorType.caption.copyWith(color: colors.textFaint),
            ),
          ],
        ],
      ),
    );
  }
}

/// One row of a two-pane list: a leading mark, the name, a fact, and -- when
/// the right column is showing it -- the accent-soft ground the sample gives
/// the selected row. The whole row is the target.
class LumemorPaneRow extends StatelessWidget {
  const LumemorPaneRow({
    super.key,
    required this.leading,
    required this.title,
    required this.selected,
    required this.onTap,
    this.meta,
  });

  final Widget leading;
  final String title;
  final String? meta;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = selected ? colors.accentSoftText : colors.text;
    final metaText = meta;
    return Semantics(
      button: true,
      selected: selected,
      label: metaText == null || metaText.isEmpty
          ? title
          : '$title · $metaText',
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.accentSoft : LumemorPalette.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                leading,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: LumemorType.bodyFamily,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: foreground,
                        ),
                      ),
                      if (metaText != null && metaText.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          metaText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: LumemorType.caption.copyWith(
                            fontSize: 12,
                            color: selected
                                ? colors.accentSoftText.withValues(alpha: .7)
                                : colors.textFaint,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (selected)
                  Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: colors.accentSoftText,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A reading surface's ceiling on ≥600 (§7.17): the backup page and the
/// settings column read at 640 in the middle of the container instead of
/// stretching a 16px margin across a metre of glass.
class LumemorReadingPane extends StatelessWidget {
  const LumemorReadingPane({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: LumemorMetrics.readingPaneWidth,
        ),
        child: child,
      ),
    );
  }
}
