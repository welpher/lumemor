import 'package:test/test.dart';
import 'package:lumemor_api/lumemor_api.dart';

// tests for UpdateCheckResponse
void main() {
  final instance = UpdateCheckResponseBuilder();
  // TODO add properties to the builder and call build()

  group(UpdateCheckResponse, () {
    // Whether a check runs at all: both switches -- the settings switch and the deployment's own -- are open (neither one is off) for `true`; either one off answers `false`. 
    // bool enabled
    test('to test the property `enabled`', () async {
      // TODO
    });

    // Whether the deployment's own switch is off (`LUMEMOR_UPDATE_CHECK_DISABLED` is set). The admin setting cannot turn the check back on while it is: the face says why the check is off, and the form does not offer a switch that has no effect. 
    // bool deploymentDisabled
    test('to test the property `deploymentDisabled`', () async {
      // TODO
    });

    // UpdateCheckStatus status
    test('to test the property `status`', () async {
      // TODO
    });

    // The running server version -- the build's version string, verbatim (development builds report `dev`, which the comparison cannot rank; such an instance stays `unknown`). 
    // String currentVersion
    test('to test the property `currentVersion`', () async {
      // TODO
    });

    // The newest tag the feed named, verbatim including its `v` prefix, or null when no probe has succeeded yet. 
    // String latestVersion
    test('to test the property `latestVersion`', () async {
      // TODO
    });

    // When the last probe completed, successful or not; null before the first probe. The settings face renders it as the quiet \"last checked\" line when a probe failed. 
    // DateTime checkedAt
    test('to test the property `checkedAt`', () async {
      // TODO
    });

  });
}
