import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/session.dart';
import '../core/tokens.dart';
import '../shell/bottom_sheet.dart';
import 'pairing_models.dart';
import 'pairing_repository.dart';
import 'pairing_widgets.dart';

/// What the manual sheet hands back: a probed address (with the instance's
/// version, when it answered), or the one failure the sheet cannot say inline
/// -- a changed certificate, which belongs to the full-screen red alert.
sealed class ManualEntryResult {
  const ManualEntryResult();
}

class ManualEntryConnected extends ManualEntryResult {
  const ManualEntryConnected(this.address, this.version);

  final InstanceAddress address;
  final String? version;
}

class ManualEntryChangedCertificate extends ManualEntryResult {
  const ManualEntryChangedCertificate();
}

/// The manual path (§7.12): a sheet with the instance's address and the port
/// the hint shows.
///
/// The sample draws two fields; one field takes `host` or `host:port`, because
/// the catalog has no label for a port ("port" is a word, and the catalog owns
/// the words). The sheet probes `GET /server/info` before it closes, so a
/// mistyped address fails where it was typed instead of after a password.
Future<ManualEntryResult?> showManualEntrySheet(BuildContext context) {
  return showLumemorSheet<ManualEntryResult>(
    context,
    title: context.t('mobile_pair_manual'),
    child: const _ManualEntryForm(),
  );
}

class _ManualEntryForm extends ConsumerStatefulWidget {
  const _ManualEntryForm();

  @override
  ConsumerState<_ManualEntryForm> createState() => _ManualEntryFormState();
}

class _ManualEntryFormState extends ConsumerState<_ManualEntryForm> {
  final TextEditingController _address = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _address.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  InstanceAddress? get _parsed => InstanceAddress.parse(_address.text);

  bool get _canConnect => !_busy && _parsed != null;

  Future<void> _connect() async {
    final address = _parsed;
    if (address == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final InstanceInfo info;
    try {
      info = await ref.read(pairingRepositoryProvider).probe(address);
    } on PairingFailure catch (error) {
      if (!mounted) return;
      if (error is ChangedCertificate) {
        // The red alert is full-screen; the sheet steps out of its way.
        Navigator.of(context).pop(const ManualEntryChangedCertificate());
        return;
      }
      setState(() {
        _busy = false;
        _error = pairingFailureMessage(context, error);
      });
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.t('internal');
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(ManualEntryConnected(address, info.version));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottomInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          LumemorPairingField(
            controller: _address,
            label: context.t('mobile_me_instance'),
            keyboardType: TextInputType.url,
            autofocus: true,
            enabled: !_busy,
            onSubmitted: (_) => _connect(),
          ),
          const SizedBox(height: 8),
          Text(
            context.t('mobile_pair_manual_hint'),
            style: LumemorType.caption.copyWith(
              fontSize: 12.5,
              color: context.colors.textFaint,
            ),
          ),
          if (_error case final message?) ...[
            const SizedBox(height: 10),
            LumemorFormError(message: message),
          ],
          const SizedBox(height: 14),
          LumemorPrimaryButton(
            label: context.t('mobile_pair_connect'),
            busy: _busy,
            busyLabel: context.t('mobile_pair_connecting'),
            onPressed: _canConnect ? _connect : null,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
