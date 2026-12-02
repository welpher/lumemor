import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';
import 'adaptive.dart';

/// A panel over the page (§7.14 / §7.17). On the phone it is the bottom sheet:
/// a handle, a 48% night scrim, 240ms up, closes on the scrim, the system back
/// gesture and Escape, max height 86%. From 600 up the same title and the same
/// child become a 480-wide centred card -- one dispatcher, so no caller knows
/// which container it got.
Future<T?> showLumemorSheet<T>(
  BuildContext context, {
  required String title,
  required Widget child,
}) {
  if (LumemorLayout.of(context).panelsAreCards) {
    return showLumemorPanel<T>(context, title: title, child: child);
  }
  final colors = context.colors;
  final screenHeight = MediaQuery.sizeOf(context).height;
  final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: false,
    backgroundColor: colors.card,
    barrierColor: colors.scrim,
    elevation: 0,
    sheetAnimationStyle: const AnimationStyle(duration: LumemorMotion.sheet),
    constraints: BoxConstraints(
      maxHeight: screenHeight * LumemorMetrics.sheetMaxHeight,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(LumemorRadii.overlay),
      ),
    ),
    builder: (sheetContext) => CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(sheetContext).maybePop(),
      },
      child: Focus(
        autofocus: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 2),
            Center(
              child: Container(
                width: 36,
                height: 5,
                decoration: BoxDecoration(
                  color: colors.text.withValues(alpha: .22),
                  borderRadius: BorderRadius.circular(LumemorRadii.pill),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                title,
                style: LumemorType.panelTitle.copyWith(color: colors.text),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: 12 + bottomInset),
                child: child,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The ≥600 panel: a 480-wide card in the middle of the container over the
/// same 48% scrim. Its footer is the caller's own action row, so the primary
/// action stays at the card's bottom right wherever a caller puts one.
Future<T?> showLumemorPanel<T>(
  BuildContext context, {
  String? title,
  required Widget child,
  Key? cardKey,
  double maxHeightFactor = LumemorMetrics.panelMaxHeight,
  bool scrollable = true,
}) {
  final colors = context.colors;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel:
        title ?? MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: colors.scrim,
    transitionDuration: LumemorMotion.base,
    pageBuilder: (dialogContext, primary, secondary) => CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(dialogContext).maybePop(),
      },
      child: Focus(
        autofocus: true,
        // The keyboard takes its slice off the centring area too: a card
        // centred in the full screen would keep its lower edge (and the
        // caller's footer) under the keys.
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(dialogContext).bottom,
          ),
          child: Center(
            child: LumemorPanelCard(
              key: cardKey,
              title: title,
              maxHeightFactor: maxHeightFactor,
              scrollable: scrollable,
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

/// The card frame itself: card ground, the overlay radius and shadow, a
/// scrollable body. It carries the header when it is given a title; the
/// naming layer brings its own header and asks for the frame alone.
class LumemorPanelCard extends StatelessWidget {
  const LumemorPanelCard({
    super.key,
    this.title,
    required this.child,
    this.maxHeightFactor = LumemorMetrics.panelMaxHeight,
    this.scrollable = true,
  });

  final String? title;
  final Widget child;
  final double maxHeightFactor;

  /// Whether the frame scrolls the child itself. True for the ordinary
  /// panels (the frame owns the scroll); false for a child that brings its
  /// own pinned header and body scroll (the naming layer), so the header
  /// cannot scroll away -- the same shape the phone's sheet gives it.
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final insets = MediaQuery.viewInsetsOf(context);
    final padding = MediaQuery.viewPaddingOf(context);
    // The keyboard and the status bar shrink the room the card may take:
    // without this the card keeps its full-screen height and its lower
    // edge (and the caller's footer) sits under the keyboard.
    final available =
        MediaQuery.sizeOf(context).height - insets.bottom - padding.top;
    final heading = title;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: LumemorMetrics.panelWidth,
        maxHeight: available > 0
            ? available * maxHeightFactor
            : MediaQuery.sizeOf(context).height * maxHeightFactor,
      ),
      child: Material(
        color: colors.card,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LumemorRadii.overlay),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (heading != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                child: Text(
                  heading,
                  style: LumemorType.panelTitle.copyWith(color: colors.text),
                ),
              ),
            Flexible(
              child: scrollable
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: child,
                    )
                  : child,
            ),
          ],
        ),
      ),
    );
  }
}
