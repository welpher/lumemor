import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';
import 'adaptive.dart';

/// The one state mechanism (§7.14): a centered circle, one sentence, at most
/// one action. Empty, loading and error are the same shape.
///
/// The block is centred in whatever container it was given, and it never
/// stretches: on a tablet the circle grows to the sample's 88 and the sentence
/// stays at or under 34 characters (§7.17), so the block reads the same size
/// on a 390 phone and an 1194 tablet.
class LumemorStateView extends StatelessWidget {
  const LumemorStateView({
    super.key,
    required this.icon,
    this.title,
    required this.body,
    this.action,
    this.footnote,
    this.isLoading = false,
  });

  final IconData icon;
  final String? title;
  final String body;
  final Widget? action;

  /// One muted line under the action (web IA §7.33's card carries one; most
  /// states do not).
  final String? footnote;
  final bool isLoading;

  static LumemorStateView empty({
    required IconData icon,
    required String title,
    required String body,
  }) => LumemorStateView(icon: icon, title: title, body: body);

  static LumemorStateView loading({
    required String body,
    IconData icon = Icons.hourglass_empty_rounded,
  }) => LumemorStateView(icon: icon, body: body, isLoading: true);

  static LumemorStateView error({
    required String body,
    required Widget action,
  }) => LumemorStateView(
    icon: Icons.error_outline_rounded,
    body: body,
    action: action,
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tablet = LumemorLayout.of(context).isTablet;
    final circle = tablet
        ? LumemorMetrics.stateCircleWide
        : LumemorMetrics.stateCircle;
    final bodyWidth = tablet
        ? LumemorMetrics.stateBodyMaxWidthWide
        : LumemorMetrics.stateBodyMaxWidth;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 56),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              key: const ValueKey('state-circle'),
              width: circle,
              height: circle,
              decoration: BoxDecoration(
                color: colors.accentSoft.withValues(alpha: .55),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: isLoading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.textFaint,
                      ),
                    )
                  : Icon(icon, size: tablet ? 34 : 30, color: colors.textFaint),
            ),
            if (title != null) ...[
              const SizedBox(height: 14),
              Text(
                title!,
                textAlign: TextAlign.center,
                style: LumemorType.sectionTitle.copyWith(color: colors.text),
              ),
            ],
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: bodyWidth),
              child: Text(
                body,
                textAlign: TextAlign.center,
                style: LumemorType.caption.copyWith(
                  fontSize: 14,
                  color: colors.textSoft,
                ),
              ),
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
            if (footnote != null) ...[
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: bodyWidth),
                child: Text(
                  footnote!,
                  textAlign: TextAlign.center,
                  style: LumemorType.caption.copyWith(
                    fontSize: 12,
                    color: colors.textFaint,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
