import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';

/// The bottom sheet (§7.2/§7.14): a handle, a 48% night scrim, 240ms up,
/// closes on the scrim, the system back gesture and Escape, max height 86%.
/// Phone dialogs are sheets; there is no centered modal in this app.
Future<T?> showLumemorSheet<T>(
  BuildContext context, {
  required String title,
  required Widget child,
}) {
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
