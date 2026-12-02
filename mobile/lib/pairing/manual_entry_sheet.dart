import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/session.dart';
import '../shell/bottom_sheet.dart';
import 'pairing_repository.dart';
import 'pairing_widgets.dart';

/// The manual path (§7.12): a sheet with the instance's address and the port
/// the hint shows.
///
/// The sample draws two fields; one field takes `host` or `host:port`, because
/// the catalog has no label for a port ("port" is a word, and the catalog owns
/// the words). The sheet probes `GET /server/info` before it closes, so a
/// mistyped address fails where it was typed instead of after a password.
Future<InstanceAddress?> showManualEntrySheet(BuildContext context) {
  return showLumemorSheet<InstanceAddress>(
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
    try {
      await ref.read(pairingRepositoryProvider).probe(address);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error is PairingFailure
            ? pairingFailureMessage(context, error)
            : context.t('internal');
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(address);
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
            hint: '192.168.1.8:${InstanceAddress.defaultPort}',
            keyboardType: TextInputType.url,
            autofocus: true,
            enabled: !_busy,
            onSubmitted: (_) => _connect(),
          ),
          if (_error case final message?) ...[
            const SizedBox(height: 10),
            LumemorFormError(message: message),
          ],
          const SizedBox(height: 14),
          LumemorPrimaryButton(
            label: context.t('mobile_pair_connect'),
            busy: _busy,
            onPressed: _canConnect ? _connect : null,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
