import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumemor/core/app_version.dart';

/// The version comparison behind the pairing hint (§7.12): an instance whose
/// major version is above the app's asks for an app update; anything it
/// cannot decide stays silent.
void main() {
  test('the major-version comparison only calls a newer instance newer', () {
    expect(instanceVersionIsNewer('1.0.0'), isTrue);
    expect(instanceVersionIsNewer('v2.3.4'), isTrue);
    expect(instanceVersionIsNewer('0.9.9'), isFalse);
    expect(instanceVersionIsNewer('0.1.0'), isFalse);
    expect(instanceVersionIsNewer(null), isFalse);
    expect(instanceVersionIsNewer('dev'), isFalse);
  });

  test('the app version mirrors pubspec', () {
    // The constant is kept in step by hand (reading the build number would
    // need a plugin for one comparison); this asserts the hand stayed honest.
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final declared = RegExp(
      r'^version:\s*([0-9][^\s+]*)',
      multiLine: true,
    ).firstMatch(pubspec)?.group(1);
    expect(declared, appVersion);
  });
}
