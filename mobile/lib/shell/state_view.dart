import 'package:material_ui/material_ui.dart';

import '../core/tokens.dart';

/// The one state mechanism (§7.14): a centered 72 circle, one sentence, at
/// most one action. Empty, loading and error are the same shape.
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
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 56),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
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
                  : Icon(icon, size: 30, color: colors.textFaint),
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
              constraints: const BoxConstraints(maxWidth: 300),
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
                constraints: const BoxConstraints(maxWidth: 300),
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
