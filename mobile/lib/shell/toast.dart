import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';

/// The action echo (§7.4): a pill toast over the wall, above the capsule,
/// 2.6s. SnackBar supplies the accessible live region.
void showLumemorToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final colors = context.colors;
  final bottomInset =
      LumemorMetrics.capsuleEdge +
      MediaQuery.viewPaddingOf(context).bottom +
      LumemorMetrics.homeStrip +
      LumemorMetrics.capsuleHeight +
      12;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: LumemorType.bodyFamily,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: LumemorPalette.creamText,
          ),
        ),
        backgroundColor: colors.toast,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        duration: LumemorMotion.toast,
        margin: EdgeInsets.only(left: 24, right: 24, bottom: bottomInset),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(LumemorRadii.pill)),
        ),
      ),
    );
}
