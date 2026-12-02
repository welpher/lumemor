import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/session_controller.dart';
import '../core/tokens.dart';
import '../shell/top_bar.dart';
import 'pairing_models.dart';
import 'pairing_repository.dart';
import 'qr_scanner_view.dart';

/// The camera face of the QR path (§7.12: "扫家人二维码", and §2: scanning IS
/// pairing -- the code carries the address and a one-time token).
///
/// Pops with the failure when the redemption fails (the first-run screen says
/// it), and with null on success -- the root widget follows the new session.
class LumemorQrScanPage extends ConsumerStatefulWidget {
  const LumemorQrScanPage({super.key});

  @override
  ConsumerState<LumemorQrScanPage> createState() => _LumemorQrScanPageState();
}

class _LumemorQrScanPageState extends ConsumerState<LumemorQrScanPage> {
  bool _busy = false;
  bool _invalid = false;

  Future<void> _onCode(String raw) async {
    if (_busy) return;
    final code = PairingCode.parse(raw);
    if (code == null) {
      // Not a pairing code at all: keep the camera up and say the code is not
      // ours (the catalog's own sentence for a code this app cannot use).
      setState(() => _invalid = true);
      return;
    }
    setState(() {
      _busy = true;
      _invalid = false;
    });
    try {
      final session = await ref
          .read(pairingRepositoryProvider)
          .redeem(address: code.address, code: code);
      if (!mounted) return;
      await ref.read(sessionControllerProvider.notifier).signedIn(session);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      Navigator.of(context)
          .pop(error is PairingFailure ? error : const UnexpectedFailure());
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final scanner = ref.watch(qrScannerViewProvider);

    return Scaffold(
      backgroundColor: LumemorPalette.night,
      body: Stack(
        fit: StackFit.expand,
        children: [
          scanner(
            context,
            onCode: _onCode,
            unavailable: _Unavailable(
              onBack: () => Navigator.of(context).maybePop(),
            ),
          ),
          IgnorePointer(
            child: Center(
              child: SizedBox(width: 240, height: 240, child: const _Frame()),
            ),
          ),
          Positioned(
            top: topInset + 4,
            left: 4,
            child: LumemorIconButton(
              icon: Icons.close_rounded,
              color: colors.mediaInk,
              semanticLabel: context.t('action_back'),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Positioned(
            left: 32,
            right: 32,
            bottom: 28 + bottomInset,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.t('mobile_pair_qr'),
                  textAlign: TextAlign.center,
                  style: LumemorType.caption.copyWith(
                    fontSize: 14,
                    color: colors.mediaInk,
                  ),
                ),
                if (_invalid) ...[
                  const SizedBox(height: 8),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      context.t('pairing_token_invalid'),
                      textAlign: TextAlign.center,
                      style: LumemorType.caption.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: LumemorPalette.sun,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The four corner brackets around the scan window (the sample's frame): the
/// chrome only, no numbers, no sentence.
class _Frame extends StatelessWidget {
  const _Frame();

  @override
  Widget build(BuildContext context) {
    final ink = LumemorPalette.creamText.withValues(alpha: .55);
    final length = 26.0;
    final stroke = BorderSide(color: ink, width: 3);
    Widget corner({
      required BorderSide top,
      required BorderSide left,
      required BorderSide bottom,
      required BorderSide right,
    }) {
      return DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: top, left: left, bottom: bottom, right: right),
        ),
      );
    }

    return Stack(
      children: [
        Positioned(
          left: 0,
          top: 0,
          child: SizedBox(
            width: length,
            height: length,
            child: corner(
              top: stroke,
              left: stroke,
              bottom: BorderSide.none,
              right: BorderSide.none,
            ),
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          child: SizedBox(
            width: length,
            height: length,
            child: corner(
              top: stroke,
              left: BorderSide.none,
              bottom: BorderSide.none,
              right: stroke,
            ),
          ),
        ),
        Positioned(
          left: 0,
          bottom: 0,
          child: SizedBox(
            width: length,
            height: length,
            child: corner(
              top: BorderSide.none,
              left: stroke,
              bottom: stroke,
              right: BorderSide.none,
            ),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: SizedBox(
            width: length,
            height: length,
            child: corner(
              top: BorderSide.none,
              left: BorderSide.none,
              bottom: stroke,
              right: stroke,
            ),
          ),
        ),
      ],
    );
  }
}

/// The camera did not start: say so with the catalog's generic failure line
/// and offer the way back. There is no "camera unavailable" sentence in the
/// catalog yet (README's key-gap list); a dead black screen would be worse
/// than the generic line.
class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: LumemorPalette.night,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.no_photography_outlined,
                  size: 30,
                  color: LumemorPalette.creamText.withValues(alpha: .6),
                ),
                const SizedBox(height: 12),
                Text(
                  context.t('internal'),
                  textAlign: TextAlign.center,
                  style: LumemorType.caption.copyWith(
                    fontSize: 14,
                    color: LumemorPalette.creamText,
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: onBack,
                  child: Text(
                    context.t('action_back'),
                    style: LumemorType.caption.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: LumemorPalette.blue300,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
