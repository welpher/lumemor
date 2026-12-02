/// The app's own version, mirroring `pubspec.yaml`'s `version` (the
/// major.minor.patch part before the build number).
///
/// The pairing flow compares an instance's major version with this one to
/// decide whether to show the "the instance is newer than the app" hint.
/// Reading the build number would need a `package_info` plugin for a single
/// comparison, so the constant is declared here and kept in step by hand.
const String appVersion = '0.1.0';

/// The leading numeric component of a version string (`v1.2.3` -> 1), or null
/// when the string carries none.
int? majorVersion(String? version) {
  if (version == null) return null;
  final match = RegExp(r'^\s*v?(\d+)').firstMatch(version);
  return match == null ? null : int.tryParse(match.group(1)!);
}

/// True when [instanceVersion]'s major component is above the app's: the
/// instance was built for a newer app and the phone should update. An
/// undecidable pair (either side has no number) is never "newer", so the
/// hint stays silent rather than guessing.
bool instanceVersionIsNewer(
  String? instanceVersion, {
  String app = appVersion,
}) {
  final instance = majorVersion(instanceVersion);
  final own = majorVersion(app);
  if (instance == null || own == null) return false;
  return instance > own;
}
