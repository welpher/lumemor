import 'package:flutter/foundation.dart';

/// The people domain's shapes, read from the contract's people surface
/// (`GET /people`, `GET /people/unnamed`, `GET /people/{clusterId}`) and
/// mapped by `people_mapping.dart`.
///
/// THE MODEL ASYMMETRY the contract carries: a cluster's NAME is the caller's
/// private label (another account labels the same cluster independently),
/// while `photoCount` counts PHOTOS -- distinct visible assets -- never faces.
/// The unnamed list's `faceCount` is the other quantity: faces, not photos.

/// One named person of the caller's list.
@immutable
class NamedPerson {
  const NamedPerson({
    required this.clusterId,
    required this.name,
    required this.photoCount,
    this.thumbnailUrl,
  });

  final String clusterId;
  final String name;
  final int photoCount;

  /// The face crop the card renders; null keeps the gradient stand-in (the
  /// golden fixtures and an instance that answers no crop).
  final String? thumbnailUrl;
}

/// One unnamed face cluster of the caller's unnamed region.
@immutable
class UnnamedCluster {
  const UnnamedCluster({
    required this.clusterId,
    required this.faceCount,
    this.thumbnailUrl,
  });

  final String clusterId;

  /// The cluster's faces on caller-visible assets (faces, not photos).
  final int faceCount;
  final String? thumbnailUrl;
}

/// One keyset page of the unnamed region, with the region's whole count.
@immutable
class UnnamedPage {
  const UnnamedPage({
    required this.items,
    required this.totalCount,
    this.nextCursor,
  });

  final List<UnnamedCluster> items;

  /// The caller's whole unnamed region -- every page, not just this one.
  final int totalCount;
  final String? nextCursor;
}

/// One face of a cluster's detail.
@immutable
class ClusterFace {
  const ClusterFace({
    required this.id,
    required this.takenAt,
    this.thumbnailUrl,
  });

  final String id;
  final DateTime takenAt;
  final String? thumbnailUrl;
}

/// One face cluster's detail as the caller sees it.
@immutable
class ClusterDetail {
  const ClusterDetail({
    required this.clusterId,
    required this.photoCount,
    required this.faces,
    this.label,
  });

  final String clusterId;

  /// The caller's label, or null while the cluster is unnamed.
  final String? label;

  /// Distinct visible photos (not faces).
  final int photoCount;

  /// The faces on caller-visible assets, strongest score first.
  final List<ClusterFace> faces;

  /// The years the group's faces fall in, as the naming copy writes them
  /// ("2023–2025", or "2024" alone); null when the detail carries no face.
  String? get yearSpan => yearSpanLabel(faces.map((face) => face.takenAt));
}

/// A group that is no longer visible to the caller: the id is unknown, or the
/// cluster lost its last visible face (the contract answers both with the same
/// 404, anti-enumeration).
class PersonGoneException implements Exception {
  const PersonGoneException(this.clusterId);

  final String clusterId;

  @override
  String toString() => 'PersonGoneException($clusterId)';
}

/// The en dash the sample's year spans use (U+2013).
const String _yearRangeSeparator = '\u2013';

/// The span of years among [takenAt], lowest first: one year alone, otherwise
/// "2023–2025". Null when there is no timestamp to speak of.
///
/// The contract carries no pre-joined "common years" field on a cluster: the
/// detail's faces each name their asset's `takenAt`, and this is the span those
/// dates fall in -- the sample's own shape (its rows read "most often in
/// 2023–2025" and "most often in 2024").
String? yearSpanLabel(Iterable<DateTime> takenAt) {
  int? low;
  int? high;
  for (final time in takenAt) {
    final year = time.toLocal().year;
    if (low == null || year < low) low = year;
    if (high == null || year > high) high = year;
  }
  if (low == null || high == null) return null;
  return low == high ? '$low' : '$low$_yearRangeSeparator$high';
}

/// What saving a name does: create a person, or fold the group into one who
/// already has that name (§7.19 -- "a matching name merges, never a duplicate
/// person").
sealed class NamingIntent {
  const NamingIntent();
}

/// A name no existing person carries: saving labels the cluster (the contract
/// models a person as the caller's label on a cluster).
final class CreatePersonIntent extends NamingIntent {
  const CreatePersonIntent(this.name);

  final String name;
}

/// A name an existing person already carries: saving merges the group into
/// them instead.
final class MergeIntoPersonIntent extends NamingIntent {
  const MergeIntoPersonIntent(this.person);

  final NamedPerson person;
}

/// The intent of a typed name. Null while the field is empty (the save button
/// stays disabled). Matching is trimmed and case-insensitive; the contract
/// allows duplicate names, so the server's own order decides the first match.
NamingIntent? namingIntentFor(String typed, Iterable<NamedPerson> people) {
  final name = typed.trim();
  if (name.isEmpty) return null;
  final folded = name.toLowerCase();
  for (final person in people) {
    if (person.name.trim().toLowerCase() == folded) {
      return MergeIntoPersonIntent(person);
    }
  }
  return CreatePersonIntent(name);
}
