import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/session.dart';
import '../core/session_controller.dart';
import '../core/tokens.dart';
import '../shell/state_view.dart';
import 'discovery.dart';
import 'login_page.dart';
import 'manual_entry_sheet.dart';
import 'pairing_models.dart';
import 'pairing_repository.dart';
import 'pairing_widgets.dart';
import 'qr_scan_page.dart';

/// The discovery window (§7.12 / §2: "同一个 Wi-Fi 下的实例会在两秒内出现").
const Duration discoveryWindow = Duration(seconds: 2);

enum _Step { scanning, found, empty, error, tofu, login }

/// The app's first-run path (§7.12): automatic discovery first, the QR code
/// and the manual address below it, then the login face.
///
/// It is the root screen while the phone holds no credential. A remembered
/// instance (sign-out, an expired session) starts on the login face instead:
/// re-typing an address the phone already knows would be busywork.
class LumemorPairingFlow extends ConsumerStatefulWidget {
  const LumemorPairingFlow({super.key});

  @override
  ConsumerState<LumemorPairingFlow> createState() => _LumemorPairingFlowState();
}

class _LumemorPairingFlowState extends ConsumerState<LumemorPairingFlow> {
  _Step _step = _Step.scanning;
  List<DiscoveredInstance> _instances = const [];
  int _selected = 0;
  String? _error;

  /// The instance the login face is for: a discovered card's or the remembered
  /// one's.
  InstanceAddress? _loginAddress;
  String? _loginName;
  String? _loginVersion;

  StreamSubscription<DiscoveredInstance>? _watch;
  Timer? _window;

  @override
  void initState() {
    super.initState();
    final session = ref.read(sessionControllerProvider).session;
    if (session.hasInstance) {
      // A remembered address: the credential is what is missing.
      _loginAddress = InstanceAddress.parse(session.baseUrl);
      _loginName = session.instanceName;
      _loginVersion = session.version;
      _step = _Step.login;
    } else {
      _startScan();
    }
  }

  @override
  void dispose() {
    _watch?.cancel();
    _window?.cancel();
    super.dispose();
  }

  void _startScan() {
    _watch?.cancel();
    _window?.cancel();
    setState(() {
      _step = _Step.scanning;
      _instances = const [];
      _selected = 0;
      _error = null;
      _loginAddress = null;
      _loginName = null;
      _loginVersion = null;
    });
    _watch = ref
        .read(discoveryProvider)
        .discover()
        .listen(
          (instance) {
            if (!mounted) return;
            setState(() {
              _instances = List.unmodifiable([..._instances, instance]);
              _step = _Step.found;
            });
          },
          onError: (Object error) {
            if (!mounted) return;
            setState(() {
              _step = _Step.error;
              _error = context.t('internal');
            });
          },
        );
    _window = Timer(discoveryWindow, () {
      if (!mounted || _step != _Step.scanning) return;
      // Nothing answered inside the window: the screen says so and offers the
      // rescan, exactly the state §2's empty sentence describes.
      setState(() => _step = _Step.empty);
    });
  }

  void _openLogin(InstanceAddress address, {String? name, String? version}) {
    _watch?.cancel();
    _window?.cancel();
    setState(() {
      _loginAddress = address;
      _loginName = name;
      _loginVersion = version;
      _step = _Step.login;
    });
  }

  /// A changed certificate stops the flow on the full-screen red alert
  /// (security §2); nothing here retries or re-pins.
  void _showTofuAlert() {
    _watch?.cancel();
    _window?.cancel();
    setState(() {
      _step = _Step.tofu;
      _error = null;
    });
  }

  /// The alert's only way out: back to discovery, with the suspect address
  /// forgotten so the login face cannot resume against it.
  void _leaveTofuAlert() {
    _loginAddress = null;
    _loginName = null;
    _loginVersion = null;
    _startScan();
  }

  void _leaveLogin() {
    // Back out of the login: a remembered instance is forgotten, so the flow
    // starts from discovery again; a discovered one simply returns there.
    final remembered = ref.read(sessionControllerProvider).session.hasInstance;
    if (remembered) {
      ref.read(sessionControllerProvider.notifier).forgetInstance();
      _loginAddress = null;
      _loginName = null;
    }
    _startScan();
  }

  void _fail(PairingFailure failure) {
    if (failure is ChangedCertificate) {
      _showTofuAlert();
      return;
    }
    setState(() {
      _step = _Step.error;
      _error = pairingFailureMessage(context, failure);
    });
  }

  Future<void> _scanCode() async {
    final failure = await Navigator.of(context).push<PairingFailure?>(
      MaterialPageRoute<PairingFailure?>(
        builder: (_) => const LumemorQrScanPage(),
        fullscreenDialog: true,
      ),
    );
    if (!mounted) return;
    if (failure != null) _fail(failure);
  }

  Future<void> _manualEntry() async {
    final result = await showManualEntrySheet(context);
    if (!mounted) return;
    switch (result) {
      case ManualEntryConnected(:final address, :final version):
        _openLogin(address, version: version);
      case ManualEntryChangedCertificate():
        _showTofuAlert();
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    if (_step == _Step.tofu) {
      return Scaffold(
        backgroundColor: colors.danger,
        body: SafeArea(child: _TofuAlert(onBack: _leaveTofuAlert)),
      );
    }

    if (_step == _Step.login) {
      final address = _loginAddress;
      if (address == null) {
        // Unreachable: the login step is only entered with an address. Fall
        // back to discovery rather than paint an empty form.
        WidgetsBinding.instance.addPostFrameCallback((_) => _startScan());
        return ColoredBox(color: colors.page, child: const SizedBox.expand());
      }
      return Scaffold(
        backgroundColor: colors.page,
        body: SafeArea(
          top: false,
          bottom: false,
          child: LumemorLoginView(
            address: address,
            instanceName: _loginName,
            instanceVersion: _loginVersion,
            onBack: _leaveLogin,
            onChangedCertificate: _showTofuAlert,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.page,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, topInset + 32, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t('app_name'),
                  style: TextStyle(
                    fontFamily: LumemorType.displayFamily,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.4,
                    color: colors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.t('mobile_pair_tagline'),
                  style: LumemorType.caption.copyWith(
                    fontSize: 13,
                    color: colors.textSoft,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: switch (_step) {
                _Step.scanning => const _ScanningView(),
                _Step.found => _FoundView(
                  instances: _instances,
                  selected: _selected,
                  onSelect: (index) => setState(() => _selected = index),
                  onConnect: () {
                    final instance = _instances[_selected];
                    _openLogin(
                      instance.address,
                      name: instance.name,
                      version: instance.version,
                    );
                  },
                  onRescan: _startScan,
                ),
                _Step.empty => _EmptyView(onRescan: _startScan),
                _Step.error => LumemorStateView.error(
                  body: _error ?? context.t('internal'),
                  action: TextButton(
                    onPressed: _startScan,
                    child: Text(context.t('action_retry')),
                  ),
                ),
                _Step.tofu => const SizedBox.shrink(),
                _Step.login => const SizedBox.shrink(),
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24, 12, 24, 16 + bottomInset),
            child: Column(
              children: [
                LumemorSecondaryButton(
                  label: context.t('mobile_pair_qr'),
                  icon: Icons.qr_code_scanner_rounded,
                  onPressed: _scanCode,
                ),
                const SizedBox(height: 8),
                LumemorSecondaryButton(
                  label: context.t('mobile_pair_manual'),
                  icon: Icons.public_rounded,
                  onPressed: _manualEntry,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The scanning state: the concentric ring and the two-second promise.
class _ScanningView extends StatelessWidget {
  const _ScanningView();

  @override
  Widget build(BuildContext context) {
    return const _Centered(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ScanRing(),
          SizedBox(height: 22),
          _Headline(key: ValueKey('pairing-scanning')),
        ],
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      children: [
        Text(
          context.t('mobile_pair_scanning'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: LumemorType.displayFamily,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          context.t('mobile_pair_scanning_hint'),
          textAlign: TextAlign.center,
          style: LumemorType.caption.copyWith(
            fontSize: 13,
            color: colors.textSoft,
          ),
        ),
      ],
    );
  }
}

/// 132px, three rings: the sample's `border-accent/25` disc, the inner
/// `accent/40` ring and the solid `accent-soft` core with the wifi glyph.
class _ScanRing extends StatelessWidget {
  const _ScanRing({this.dimmed = false});

  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = dimmed ? colors.textFaint : colors.accent;
    return SizedBox(
      width: 132,
      height: 132,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: accent.withValues(alpha: .25)),
            ),
          ),
          Positioned.fill(
            top: 26,
            bottom: 26,
            left: 26,
            right: 26,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: accent.withValues(alpha: .4)),
              ),
            ),
          ),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: dimmed
                  ? colors.accentSoft.withValues(alpha: .5)
                  : colors.accentSoft,
              shape: BoxShape.circle,
            ),
          ),
          Icon(Icons.wifi_rounded, size: 26, color: accent),
        ],
      ),
    );
  }
}

/// The found state: one card per instance (the design's single card when one
/// answers), the connect action and the rescan.
class _FoundView extends StatelessWidget {
  const _FoundView({
    required this.instances,
    required this.selected,
    required this.onSelect,
    required this.onConnect,
    required this.onRescan,
  });

  final List<DiscoveredInstance> instances;
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onConnect;
  final VoidCallback onRescan;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _Centered(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.t('mobile_pair_found'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: LumemorType.displayFamily,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: colors.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              context.t('mobile_pair_found_hint'),
              textAlign: TextAlign.center,
              style: LumemorType.caption.copyWith(
                fontSize: 13,
                color: colors.textSoft,
              ),
            ),
            const SizedBox(height: 18),
            for (var index = 0; index < instances.length; index++) ...[
              if (index > 0) const SizedBox(height: 8),
              _InstanceCard(
                instance: instances[index],
                selected: index == selected,
                onTap: () => onSelect(index),
              ),
            ],
            const SizedBox(height: 18),
            LumemorPrimaryButton(
              label: context.t('mobile_pair_connect'),
              onPressed: onConnect,
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: onRescan,
              child: Text(
                context.t('mobile_pair_rescan'),
                style: LumemorType.caption.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.accent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InstanceCard extends StatelessWidget {
  const _InstanceCard({
    required this.instance,
    required this.selected,
    required this.onTap,
  });

  final DiscoveredInstance instance;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: '${instance.title} · ${instance.detail}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LumemorRadii.card),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(LumemorRadii.card),
            border: Border.all(
              color: selected ? colors.accent : colors.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.accentSoft,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.layers_outlined,
                  size: 20,
                  color: colors.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      instance.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: LumemorType.bodyFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colors.text,
                      ),
                    ),
                    Text(
                      instance.detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LumemorType.caption.copyWith(
                        fontSize: 12,
                        color: colors.textFaint,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: colors.success.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(LumemorRadii.pill),
                  ),
                  child: Text(
                    context.t('mobile_pair_found_badge'),
                    style: LumemorType.caption.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: colors.success,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The window closed with nothing: the same ring, quiet, and the ways out.
class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.onRescan});

  final VoidCallback onRescan;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _Centered(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _ScanRing(dimmed: true),
          const SizedBox(height: 22),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              context.t('mobile_pair_empty'),
              textAlign: TextAlign.center,
              style: LumemorType.caption.copyWith(
                fontSize: 13,
                color: colors.textSoft,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onRescan,
            child: Text(
              context.t('mobile_pair_rescan'),
              style: LumemorType.caption.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The red full-screen alert (security §2): the pinned HTTPS fingerprint is
/// not the one this instance presented. The connection was already refused;
/// this face says why and offers only a way back -- no "continue anyway".
///
/// The ground is `danger` in both themes, and white on it is 3.2:1: the
/// sentence therefore reads as one large-text heading (21px bold clears AA at
/// 3:1) and the only action is the app's white secondary button, whose ink is
/// the `text` role (13.7:1 on its own ground).
class _TofuAlert extends StatelessWidget {
  const _TofuAlert({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final ink = context.colors.mediaInk;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.gpp_bad_rounded, size: 40, color: ink),
            const SizedBox(height: 18),
            Semantics(
              liveRegion: true,
              child: Text(
                context.t('mobile_pair_tofu_changed'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: LumemorType.displayFamily,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  height: 1.35,
                  color: ink,
                ),
              ),
            ),
            const SizedBox(height: 28),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: LumemorSecondaryButton(
                label: context.t('action_back'),
                icon: Icons.arrow_back_rounded,
                onPressed: onBack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: child,
      ),
    );
  }
}
