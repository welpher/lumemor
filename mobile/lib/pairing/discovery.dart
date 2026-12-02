import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nsd/nsd.dart' as nsd;

import '../core/session.dart';
import 'pairing_models.dart';

/// The service type the instance advertises (tech-stack §7: zeroconf,
/// `_lumemor._tcp.local.`, TXT carrying the instance name, the version and
/// optionally the scheme).
const String lumemorServiceType = '_lumemor._tcp';

/// The automatic discovery pass: §7.12's main path.
///
/// The client side of a contract the server does not serve yet -- the
/// implementation repository's server has no zeroconf advertisement, so on a
/// real network this pass currently ends empty and the manual/QR paths are
/// the ones that work. The seam exists so the day the server lands the
/// advertisement, the phone needs no change (README: the gap).
abstract interface class InstanceDiscovery {
  /// One live pass: instances arrive as they answer. Cancelling the
  /// subscription stops the browse.
  Stream<DiscoveredInstance> discover();
}

class NsdDiscovery implements InstanceDiscovery {
  @override
  Stream<DiscoveredInstance> discover() {
    final seen = <String>{};
    nsd.Discovery? browse;
    var stopped = false;
    late final StreamController<DiscoveredInstance> controller;

    Future<void> start() async {
      try {
        browse = await nsd.startDiscovery(lumemorServiceType);
      } catch (_) {
        // No mDNS on this host (a simulator without Bonjour, a permission
        // the OS withheld): the window simply ends empty, which is the same
        // screen a quiet network produces.
        await controller.close();
        return;
      }
      if (stopped) {
        await nsd.stopDiscovery(browse!);
        return;
      }
      browse!.addServiceListener((service, status) {
        if (status != nsd.ServiceStatus.found) return;
        final instance = discoveredInstance(service);
        if (instance == null) return;
        if (!seen.add(instance.address.origin)) return;
        controller.add(instance);
      });
    }

    controller = StreamController<DiscoveredInstance>(
      onListen: start,
      onCancel: () async {
        stopped = true;
        final discovery = browse;
        if (discovery != null) await nsd.stopDiscovery(discovery);
      },
    );
    return controller.stream;
  }
}

/// One TXT record as an instance card. Kept public for the tests: the mapping
/// (host fallback, TXT keys, the https opt-in) is the part worth pinning, and
/// it needs no socket.
@visibleForTesting
DiscoveredInstance? discoveredInstance(nsd.Service service) {
  final addresses = service.addresses;
  final fallback = (addresses == null || addresses.isEmpty)
      ? null
      : addresses.first.address;
  final host = (service.host == null || service.host!.isEmpty)
      ? fallback
      : service.host;
  if (host == null || host.isEmpty) return null;
  final txt = _txt(service.txt);
  final scheme = txt['scheme'] == 'https' ? 'https' : 'http';
  final address = InstanceAddress.fromParts(
    host: host,
    explicitPort: service.port,
    scheme: scheme,
  );
  if (address == null) return null;
  final name = txt['name'];
  return DiscoveredInstance(
    address: address,
    name: (name == null || name.isEmpty) ? service.name : name,
    version: txt['version'],
  );
}

Map<String, String> _txt(Map<String, dynamic>? raw) {
  if (raw == null) return const {};
  final out = <String, String>{};
  for (final entry in raw.entries) {
    final value = entry.value;
    if (value is Uint8List) {
      out[entry.key] = utf8.decode(value, allowMalformed: true);
    } else if (value is String) {
      out[entry.key] = value;
    }
  }
  return out;
}

/// The discovery the first-run screen uses; tests override it with a scripted
/// fake.
final discoveryProvider = Provider<InstanceDiscovery>((ref) => NsdDiscovery());
