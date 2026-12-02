import 'dart:async';

import 'package:lumemor/core/session.dart';
import 'package:lumemor/pairing/discovery.dart';
import 'package:lumemor/pairing/pairing_models.dart';
import 'package:lumemor/pairing/qr_scanner_view.dart';
import 'package:material_ui/material_ui.dart';

/// Discovery in widget tests: the scripted instances arrive as soon as the
/// pass starts (or never, for the scanning/empty states).
class FakeDiscovery implements InstanceDiscovery {
  FakeDiscovery({this.found = const [], this.never = false});

  /// What one pass reports, in order.
  final List<DiscoveredInstance> found;

  /// A pass that reports nothing and stays open -- the scanning state.
  final bool never;

  int passes = 0;

  @override
  Stream<DiscoveredInstance> discover() {
    passes += 1;
    if (never) return const Stream<DiscoveredInstance>.empty();
    return Stream<DiscoveredInstance>.fromIterable(found);
  }
}

/// One instance as the mDNS record would carry it.
DiscoveredInstance sampleInstance({
  String origin = 'http://192.168.1.8:8244',
  String? name = 'The Lin family',
  String? version = '0.1.0',
}) {
  return DiscoveredInstance(
    address: InstanceAddress.parse(origin)!,
    name: name,
    version: version,
  );
}

/// The camera in widget tests: a button that reports [payload] as the next
/// scanned code, so the QR path is exercised without a plugin.
Widget fakeQrScannerView(
  BuildContext context, {
  required QrCodeCallback onCode,
  required Widget unavailable,
}) {
  return ColoredBox(
    color: const Color(0xFF000000),
    child: Center(
      child: TextButton(
        key: const ValueKey('fake-scan'),
        onPressed: () => onCode(fakeQrPayload),
        child: const Text('scan'),
      ),
    ),
  );
}

/// The payload the fake camera reports.
const String fakeQrPayload =
    'lumemor://pair?url=http%3A%2F%2F192.168.1.8%3A8244&token=one-time';
