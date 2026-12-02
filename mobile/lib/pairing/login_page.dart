import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_version.dart';
import '../core/i18n.dart';
import '../core/session.dart';
import '../core/session_controller.dart';
import '../core/session_store.dart';
import '../core/tokens.dart';
import '../shell/top_bar.dart';
import 'pairing_repository.dart';
import 'pairing_widgets.dart';

/// The login face of the first run (§2: "任一路径 → 登录页（地址已带好）→
/// 账密").
///
/// It is the same screen for a fresh pair, a sign-out and an expired
/// credential; only the notice line differs. Every sentence is the catalog's
/// desktop login family (`login_*`), so the phone's sign-in says what the web's
/// sign-in says.
class LumemorLoginView extends ConsumerStatefulWidget {
  const LumemorLoginView({
    super.key,
    required this.address,
    required this.onBack,
    this.instanceName,
    this.instanceVersion,
    this.onChangedCertificate,
  });

  /// The address the previous step resolved; shown, never typed again.
  final InstanceAddress address;

  /// Back out of the login (a wrong instance, or nothing remembered yet).
  final VoidCallback onBack;

  /// Discovery's friendly name, when the code came from a card.
  final String? instanceName;

  /// The instance's build version, when a card or the manual probe carried
  /// it; the major-version hint compares it with the app's own.
  final String? instanceVersion;

  /// A changed HTTPS certificate is not an inline error: the flow swaps in
  /// the full-screen red alert (security §2).
  final VoidCallback? onChangedCertificate;

  @override
  ConsumerState<LumemorLoginView> createState() => _LumemorLoginViewState();
}

class _LumemorLoginViewState extends ConsumerState<LumemorLoginView> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _busy = false;
  String? _error;

  /// The one-time HTTP notice: shown once per instance, remembered by the
  /// session store's per-origin flag.
  bool _httpNotice = false;

  @override
  void initState() {
    super.initState();
    // The submit button follows both fields' content.
    _email.addListener(_refresh);
    _password.addListener(_refresh);
    if (!widget.address.isSecure) _showHttpNoticeOnce();
  }

  Future<void> _showHttpNoticeOnce() async {
    final store = ref.read(sessionStoreProvider);
    if (await store.hasSeenHttpNotice(widget.address.origin)) return;
    if (!mounted) return;
    // Show first, remember second: a burst of navigation that disposes this
    // face leaves the notice unspent, which is the harmless repeat -- the
    // reverse order could consume it without anyone reading it.
    setState(() => _httpNotice = true);
    await store.markHttpNoticeSeen(widget.address.origin);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      !_busy && _email.text.trim().isNotEmpty && _password.text.isNotEmpty;

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final session = await ref
          .read(pairingRepositoryProvider)
          .signIn(
            address: widget.address,
            email: _email.text.trim(),
            password: _password.text,
          );
      if (!mounted) return;
      // The root widget follows the session, so this view is on its way out.
      await ref.read(sessionControllerProvider.notifier).signedIn(session);
    } catch (error) {
      if (!mounted) return;
      if (error is ChangedCertificate) {
        widget.onChangedCertificate?.call();
        return;
      }
      setState(() {
        _busy = false;
        _error = error is PairingFailure
            ? pairingFailureMessage(context, error)
            : context.t('internal');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final expired = ref.watch(sessionExpiredProvider);
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(top: topInset, left: 2),
          child: Align(
            alignment: Alignment.centerLeft,
            child: LumemorIconButton(
              icon: Icons.arrow_back_rounded,
              semanticLabel: context.t('action_back'),
              onPressed: _busy ? null : widget.onBack,
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.t('login_title'),
                  style: LumemorType.largeTitle.copyWith(color: colors.text),
                ),
                const SizedBox(height: 6),
                Text(
                  context.t('login_description'),
                  style: LumemorType.caption.copyWith(
                    fontSize: 14,
                    color: colors.textSoft,
                  ),
                ),
                const SizedBox(height: 10),
                _InstanceLine(
                  name: widget.instanceName,
                  address: widget.address.origin,
                ),
                if (expired) ...[
                  const SizedBox(height: 16),
                  _Notice(text: context.t('login_expired_notice')),
                ],
                if (_httpNotice) ...[
                  const SizedBox(height: 12),
                  _Notice(text: context.t('mobile_pair_http_notice')),
                ],
                if (instanceVersionIsNewer(widget.instanceVersion)) ...[
                  const SizedBox(height: 12),
                  _Notice(text: context.t('mobile_pair_version_newer')),
                ],
                const SizedBox(height: 20),
                LumemorPairingField(
                  controller: _email,
                  label: context.t('login_email'),
                  keyboardType: TextInputType.emailAddress,
                  autofocus: true,
                  enabled: !_busy,
                  onSubmitted: (_) => FocusScope.of(context).nextFocus(),
                ),
                const SizedBox(height: 12),
                LumemorPairingField(
                  controller: _password,
                  label: context.t('login_password'),
                  obscureText: true,
                  enabled: !_busy,
                  onSubmitted: (_) => _submit(),
                ),
                if (_error case final message?) ...[
                  const SizedBox(height: 12),
                  LumemorFormError(message: message),
                ],
                const SizedBox(height: 20),
                LumemorPrimaryButton(
                  label: context.t('login_submit'),
                  busy: _busy,
                  busyLabel: context.t('mobile_pair_connecting'),
                  onPressed: _canSubmit ? _submit : null,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The instance the credentials go to: its discovered name when there is one,
/// its address always (that is the fact the user can verify).
class _InstanceLine extends StatelessWidget {
  const _InstanceLine({required this.name, required this.address});

  final String? name;
  final String address;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.accentSoft.withValues(alpha: .55),
        borderRadius: BorderRadius.circular(LumemorRadii.control),
      ),
      child: Row(
        children: [
          Icon(Icons.dns_outlined, size: 18, color: colors.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (name != null && name!.isNotEmpty)
                  Text(
                    name!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: LumemorType.bodyFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.accentSoftText,
                    ),
                  ),
                Text(
                  address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LumemorType.caption.copyWith(
                    fontSize: 12.5,
                    color: colors.textSoft,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The expired-credential line: a warning wash, not an error dialog -- the
/// screen it sits on already is the thing to do about it.
class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.warning.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(LumemorRadii.control),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: colors.warningText),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: LumemorType.caption.copyWith(
                fontSize: 13,
                color: colors.warningText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
