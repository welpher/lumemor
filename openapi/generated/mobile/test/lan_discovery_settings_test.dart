import 'package:test/test.dart';
import 'package:lumemor_api/lumemor_api.dart';

// tests for LanDiscoverySettings
void main() {
  final instance = LanDiscoverySettingsBuilder();
  // TODO add properties to the builder and call build()

  group(LanDiscoverySettings, () {
    // Whether the server announces itself on the local network over mDNS. `true` registers the `_lumemor._tcp` service and its TXT record (`version`, plus `scheme=https` on a TLS deployment); `false` withdraws it, immediately. The switch decides only whether the instance can be found -- the address, the QR code and already-paired devices are unaffected. 
    // bool enabled
    test('to test the property `enabled`', () async {
      // TODO
    });

  });
}
