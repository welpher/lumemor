import 'package:material_ui/material_ui.dart';

import '../core/i18n.dart';
import '../core/tokens.dart';
import 'pairing_repository.dart';

/// The field the first-run sheets use: the naming dialog's own shape (filled
/// card, a 12-radius border, the accent on focus), so a form on the phone
/// looks like every other form on the phone.
class LumemorPairingField extends StatelessWidget {
  const LumemorPairingField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.keyboardType,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(LumemorRadii.control),
      borderSide: BorderSide(color: colors.border),
    );
    return TextField(
      controller: controller,
      enabled: enabled,
      autofocus: autofocus,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      onSubmitted: onSubmitted,
      style: TextStyle(
        fontFamily: LumemorType.bodyFamily,
        fontSize: 16,
        color: colors.text,
      ),
      cursorColor: colors.accent,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: colors.card,
        labelText: label,
        // The label floats from the start: the hint (the address shape, the
        // port) then stays visible instead of hiding behind the label.
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: TextStyle(
          fontFamily: LumemorType.bodyFamily,
          fontSize: 15,
          color: colors.textSoft,
        ),
        hintText: hint,
        hintStyle: TextStyle(
          fontFamily: LumemorType.bodyFamily,
          fontSize: 16,
          color: colors.textFaint,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LumemorRadii.control),
          borderSide: BorderSide(color: colors.accent),
        ),
        disabledBorder: border,
      ),
    );
  }
}

/// The full-width accent action: the sample's `连接` / `登录` button.
class LumemorPrimaryButton extends StatelessWidget {
  const LumemorPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.busyLabel,
  });

  final String label;

  /// Null renders the disabled face; a busy button stays disabled too, so a
  /// second tap cannot start a second request.
  final VoidCallback? onPressed;
  final bool busy;

  /// What the button says while [busy], beside a small spinner. The pairing
  /// forms pass the catalog's "Connecting…" line so the wait has words.
  final String? busyLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: 48,
      child: TextButton(
        onPressed: busy ? null : onPressed,
        style: TextButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: colors.accentOn,
          disabledBackgroundColor: colors.accent.withValues(alpha: .30),
          disabledForegroundColor: colors.text.withValues(alpha: .55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LumemorRadii.control),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        child: busy
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.accentOn,
                    ),
                  ),
                  if (busyLabel case final words?) ...[
                    const SizedBox(width: 8),
                    Text(
                      words,
                      style: LumemorType.barAction.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              )
            : Text(
                label,
                style: LumemorType.barAction.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}

/// A bordered full-width action: the pairing screen's two secondary paths
/// (the QR code and the manual address).
class LumemorSecondaryButton extends StatelessWidget {
  const LumemorSecondaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: 48,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: colors.card,
          foregroundColor: colors.text,
          side: BorderSide(color: colors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LumemorRadii.control),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 19),
            const SizedBox(width: 8),
            Text(
              label,
              style: LumemorType.barAction.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The one inline failure line a form shows under its fields.
class LumemorFormError extends StatelessWidget {
  const LumemorFormError({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: LumemorType.caption.copyWith(
          fontSize: 13,
          color: colors.dangerText,
        ),
      ),
    );
  }
}

/// The sentence a failed pairing attempt gets, from the catalog's own error
/// keys.
///
/// A changed HTTPS fingerprint is the full-screen red alert's own sentence
/// (the pairing flow switches to that face instead of showing this line), so
/// the string here is only a fallback; an unreachable address still has no
/// key of its own and reads as the generic failure line (README: the one
/// remaining gap on this surface).
String pairingFailureMessage(BuildContext context, PairingFailure failure) {
  return switch (failure) {
    InvalidCredentials() => context.t('auth_invalid_credentials'),
    RateLimited(retryAfter: final retry) when retry.inSeconds > 0 => context.t(
      'login_retry_in',
      {'seconds': retry.inSeconds},
    ),
    RateLimited() => context.t('auth_rate_limited'),
    PairingCodeRejected() => context.t('pairing_token_invalid'),
    ChangedCertificate() => context.t('mobile_pair_tofu_changed'),
    UnreachableInstance() => context.t('internal'),
    UnexpectedFailure() => context.t('internal'),
  };
}
