import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/i18n.dart';
import '../core/session.dart';
import '../core/session_controller.dart';
import '../core/tokens.dart';
import 'pairing_models.dart';
import 'pairing_repository.dart';

/// The clock the countdown reads. Production is the wall clock; a widget test
/// overrides it with a scripted one, so an expiry lands on a known tick rather
/// than racing the test runner.
final pairingClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// The one live pairing code this app has minted, kept in memory only.
///
/// §7.12's 2026-12-03 pin: reopening the sheet inside the server's window
/// reuses the token instead of spending another of the ten the instance allows
/// per UTC day. The token is a credential (security §2), so this cache is
/// process memory and nothing else -- no store, no file, no log. A restart
/// loses it, which is the intended outcome.
class PairingInviteCache {
  PairingInviteCache({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  PairingInvite? _invite;

  /// The instance the cached token was minted for. One install holds one
  /// instance (§7.12: no multi-server), so this guard only fires after a
  /// sign-out-then-re-pair, where the old code is worthless anyway.
  InstanceAddress? _address;

  /// The live invite for [address], or null. An expired one (or one minted for
  /// another instance) is dropped here rather than handed out: the sheet's
  /// expiry face only ever follows a code that was on screen.
  PairingInvite? take(InstanceAddress address) {
    final invite = _invite;
    if (invite == null || _address != address) {
      _invite = null;
      _address = null;
      return null;
    }
    if (!invite.isLiveAt(_now())) {
      _invite = null;
      _address = null;
      return null;
    }
    return invite;
  }

  void keep(PairingInvite invite, InstanceAddress address) {
    _invite = invite;
    _address = address;
  }

  void clear() {
    _invite = null;
    _address = null;
  }
}

final pairingInviteCacheProvider = Provider<PairingInviteCache>((ref) {
  // The same clock the sheet counts down with, so "is this token still live"
  // has one answer in one place.
  return PairingInviteCache(now: ref.watch(pairingClockProvider));
});

/// The five faces of the pair-a-new-device sheet (§7.12's 2026-12-03 pin).
/// They swap in place -- the sheet never closes to change its mind.
enum PairInviteFace { loading, ready, expired, error, limited }

/// 「我的 → 配对新设备」: the code THIS phone shows so another device of the same
/// account can sign in (§7.12's 2026-12-03 pin; §7.18's "same account, not a
/// family invitation").
///
/// It mints through `POST /auth/pairing/token`, draws the answer as a QR code
/// built by [PairingCode.payload] -- the same constructor the first-run
/// `redeem` reads -- and counts down from the server's own `expiresAt`.
///
/// No dead controls: `ready` and `limited` have no action, because a refresh
/// tap there either wastes the code's life or burns the day's budget. Only
/// `expired` (refresh) and `error` (retry) mint again.
class PairInviteSheet extends ConsumerStatefulWidget {
  const PairInviteSheet({super.key});

  @override
  ConsumerState<PairInviteSheet> createState() => _PairInviteSheetState();
}

class _PairInviteSheetState extends ConsumerState<PairInviteSheet>
    with WidgetsBindingObserver {
  PairInviteFace _face = PairInviteFace.loading;
  PairingInvite? _invite;
  Timer? _ticker;

  /// Bumped on every mint so a slow answer cannot overwrite a newer face (the
  /// user may have closed and reopened, or refreshed, while it was in flight).
  int _generation = 0;

  DateTime _now() => ref.read(pairingClockProvider)();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _open();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  /// A background/foreground round trip: the timer may have been throttled, so
  /// the face is recomputed from `expiresAt` the moment the app returns.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (_invite == null) return;
    _tick();
  }

  InstanceAddress? get _address {
    final session = ref.read(sessionControllerProvider).session;
    if (!session.hasInstance) return null;
    return InstanceAddress.parse(session.baseUrl);
  }

  /// Reuse a live code, or mint one. The reuse is the budget's friend: a
  /// second open inside five minutes costs the instance nothing.
  void _open() {
    final cached = _cachedLive();
    if (cached != null) {
      setState(() {
        _invite = cached;
        _face = PairInviteFace.ready;
      });
      _startTicker();
      return;
    }
    _mint();
  }

  PairingInvite? _cachedLive() {
    final address = _address;
    if (address == null) return null;
    return ref.read(pairingInviteCacheProvider).take(address);
  }

  Future<void> _mint() async {
    final address = _address;
    final generation = ++_generation;
    _ticker?.cancel();
    setState(() {
      _invite = null;
      _face = PairInviteFace.loading;
    });
    ref.read(pairingInviteCacheProvider).clear();
    if (address == null) {
      setState(() => _face = PairInviteFace.error);
      return;
    }
    try {
      final invite = await ref
          .read(pairingRepositoryProvider)
          .createInvite(address: address);
      if (!mounted || generation != _generation) return;
      ref.read(pairingInviteCacheProvider).keep(invite, address);
      setState(() {
        _invite = invite;
        _face = invite.isLiveAt(_now())
            ? PairInviteFace.ready
            : PairInviteFace.expired;
      });
      if (_face == PairInviteFace.ready) _startTicker();
    } on RateLimited {
      // The day's budget is spent. Nothing here retries: closing is the only
      // honest action, and §7.12 says so.
      if (!mounted || generation != _generation) return;
      setState(() {
        _invite = null;
        _face = PairInviteFace.limited;
      });
    } on PairingFailure {
      if (!mounted || generation != _generation) return;
      setState(() {
        _invite = null;
        _face = PairInviteFace.error;
      });
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  /// Every tick recomputes the remaining life from the server's `expiresAt`.
  /// The local clock is read, never decremented, so a throttled or paused
  /// timer cannot drift the countdown.
  void _tick() {
    final invite = _invite;
    if (!mounted || invite == null || _face != PairInviteFace.ready) return;
    if (!invite.isLiveAt(_now())) {
      _ticker?.cancel();
      ref.read(pairingInviteCacheProvider).clear();
      setState(() {
        _invite = null;
        _face = PairInviteFace.expired;
      });
      return;
    }
    setState(() {});
  }

  /// `m:ss` from the server's deadline. Rounded up, so the last partial second
  /// still reads one second rather than zero.
  String _remaining(DateTime expiresAt) {
    final seconds = expiresAt.difference(_now()).inMilliseconds / 1000;
    final total = seconds <= 0 ? 0 : seconds.ceil();
    return '${total ~/ 60}:${(total % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.t('mobile_pair_invite_body'),
            style: LumemorType.caption.copyWith(color: colors.textFaint),
          ),
          const SizedBox(height: 12),
          switch (_face) {
            PairInviteFace.loading => const _FaceBox(child: _LoadingFace()),
            PairInviteFace.ready => _ReadyFace(
              invite: _invite!,
              address: _address!,
              remaining: _remaining(_invite!.expiresAt),
            ),
            PairInviteFace.expired => _FaceBox(
              child: _MessageFace(
                icon: Icons.schedule_rounded,
                iconColor: colors.textFaint,
                message: context.t('mobile_pair_invite_expired'),
                title: true,
                action: _RefreshButton(
                  label: context.t('mobile_pair_invite_refresh'),
                  onPressed: _mint,
                ),
              ),
            ),
            PairInviteFace.error => _FaceBox(
              child: _MessageFace(
                icon: Icons.warning_amber_rounded,
                iconColor: colors.warningText,
                message: context.t('mobile_pair_invite_error'),
                action: _RefreshButton(
                  label: context.t('action_retry'),
                  onPressed: _mint,
                ),
              ),
            ),
            PairInviteFace.limited => _FaceBox(
              child: _MessageFace(
                icon: Icons.info_outline_rounded,
                iconColor: colors.textFaint,
                message: context.t('mobile_pair_invite_limited'),
              ),
            ),
          },
        ],
      ),
    );
  }
}

/// The state block every non-ready face sits in: the sample's 196-tall card on
/// the page ground, one icon, one sentence, at most one action.
class _FaceBox extends StatelessWidget {
  const _FaceBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: 196),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: colors.page,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(LumemorRadii.card),
      ),
      child: Center(child: child),
    );
  }
}

class _LoadingFace extends StatelessWidget {
  const _LoadingFace();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colors.accentSoft,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: Text(
            context.t('mobile_pair_invite_loading'),
            textAlign: TextAlign.center,
            style: LumemorType.caption.copyWith(
              fontSize: 13,
              color: colors.textFaint,
            ),
          ),
        ),
      ],
    );
  }
}

class _MessageFace extends StatelessWidget {
  const _MessageFace({
    required this.icon,
    required this.iconColor,
    required this.message,
    this.title = false,
    this.action,
  });

  final IconData icon;
  final Color iconColor;
  final String message;

  /// Whether the sentence is the face's heading (the expired face) rather than
  /// body copy (the error and limited faces).
  final bool title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 26, color: iconColor),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: Semantics(
            liveRegion: true,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: title
                  ? TextStyle(
                      fontFamily: LumemorType.bodyFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.text,
                    )
                  : LumemorType.caption.copyWith(
                      fontSize: 13,
                      color: colors.text,
                    ),
            ),
          ),
        ),
        if (action case final action?) ...[
          const SizedBox(height: 12),
          action,
        ],
      ],
    );
  }
}

class _RefreshButton extends StatelessWidget {
  const _RefreshButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: LumemorMetrics.tapTarget,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: colors.accentOn,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LumemorRadii.control),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        child: Text(
          label,
          style: LumemorType.barAction.copyWith(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// The code itself: the QR on white, the countdown, and the sentence that says
/// this code IS a sign-in.
class _ReadyFace extends StatelessWidget {
  const _ReadyFace({
    required this.invite,
    required this.address,
    required this.remaining,
  });

  final PairingInvite invite;
  final InstanceAddress address;
  final String remaining;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            // Not a theme role: a QR code is black on white in BOTH themes
            // (§7.12's 2026-12-03 pin). A tinted code is a code a scanner may
            // refuse, so the two colours here are the palette's fixed ones.
            color: LumemorPalette.surface,
            border: Border.all(color: colors.border),
            borderRadius: BorderRadius.circular(LumemorRadii.card),
          ),
          child: Semantics(
            image: true,
            label: context.t('mobile_pair_invite_qr_label'),
            excludeSemantics: true,
            child: PairInviteQr(payload: invite.codeFor(address).payload),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          context.t('mobile_pair_invite_expiry', {'time': remaining}),
          textAlign: TextAlign.center,
          style: LumemorType.caption.copyWith(
            color: colors.textFaint,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(
                Icons.lock_outline_rounded,
                size: 14,
                color: colors.textFaint,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                context.t('mobile_pair_invite_warning'),
                style: LumemorType.caption.copyWith(
                  fontSize: 11.5,
                  height: 1.35,
                  color: colors.textFaint,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The drawn code: black modules on the palette's white, with a four-module
/// quiet zone derived from the symbol's own module count.
///
/// [payload] is exposed so a test can prove the image carries exactly the
/// string [PairingCode.payload] builds -- the same string the first-run
/// `redeem` reads.
class PairInviteQr extends StatelessWidget {
  const PairInviteQr({super.key, required this.payload});

  final String payload;

  /// The sample's 168px square, inside the pin's 168-200 range.
  static const double size = 168;

  /// The quiet zone's width in modules (ISO/IEC 18004 asks for at least 4).
  static const int quietModules = 4;

  @override
  Widget build(BuildContext context) {
    final code = QrCode.fromData(
      data: payload,
      errorCorrectLevel: QrErrorCorrectLevel.M,
    );
    final quietZone = size / (code.moduleCount + quietModules * 2) * quietModules;
    return QrImageView.withQr(
      qr: code,
      size: size,
      padding: EdgeInsets.all(quietZone),
      backgroundColor: LumemorPalette.surface,
      eyeStyle: const QrEyeStyle(
        eyeShape: QrEyeShape.square,
        color: LumemorPalette.qrInk,
      ),
      dataModuleStyle: const QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: LumemorPalette.qrInk,
      ),
    );
  }
}