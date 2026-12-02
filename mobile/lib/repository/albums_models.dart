import 'package:flutter/foundation.dart';

import 'timeline_models.dart';

/// The album surfaces' plain models, mapped from the contract's
/// `AlbumSummary` / `AlbumDetail` by `api_client.dart`.
///
/// The contract splits the wall by `callerRole`, not by a separate array: an
/// `owner` card belongs to the caller's own group, a `viewer` card to the
/// shared group. The phone renders the two groups from that discriminator and
/// never invents a third.

enum AlbumKind { memory, directory, sync }

enum AlbumRole { owner, viewer }

/// One wall card (`AlbumSummary`).
@immutable
class AlbumSummaryData {
  const AlbumSummaryData({
    required this.id,
    required this.title,
    required this.kind,
    required this.role,
    required this.isShared,
    required this.coverAssetIds,
    required this.itemCount,
    required this.photoCount,
    required this.updatedAt,
    this.coverUrl,
    this.ownerName,
    this.ownerEmail,
    this.inTimeline,
  });

  final String id;

  /// The stored title. The sync card's stored title is the internal label
  /// (`Sync`); the card renders the localized `album_all_photos` instead.
  final String title;
  final AlbumKind kind;
  final AlbumRole role;
  final bool isShared;
  final List<String> coverAssetIds;

  /// The first cover frame's tile URL, resolved by the API client; null keeps
  /// the deterministic gradient stand-in.
  final String? coverUrl;
  final int itemCount;
  final int photoCount;
  final DateTime updatedAt;

  /// The owner attribution of a shared card; null on the caller's own cards.
  final String? ownerName;
  final String? ownerEmail;

  /// The caller's timeline preference; null on cards that cannot be excluded
  /// (own memories and the sync card).
  final bool? inTimeline;

  bool get isReadOnly => role == AlbumRole.viewer;

  /// A directory album the caller has excluded from the aggregated timeline.
  bool get isOutOfTimeline =>
      kind == AlbumKind.directory && inTimeline == false;

  String? get ownerLabel {
    final name = ownerName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final email = ownerEmail?.trim();
    return email != null && email.isNotEmpty ? email : null;
  }
}

/// One keyset page of an album's members (`AlbumDetail`), already turned into
/// the timeline's own tile shape.
@immutable
class AlbumDetailData {
  const AlbumDetailData({
    required this.id,
    required this.itemCount,
    required this.photoCount,
    required this.items,
    this.nextCursor,
  });

  final String id;
  final int itemCount;
  final int photoCount;
  final List<PhotoAsset> items;
  final String? nextCursor;
}

/// An album that is no longer visible to the caller: the id is unknown, the
/// album was deleted, or the share was withdrawn -- the contract answers all
/// three with the same 404 (anti-enumeration, web IA §7.33).
///
/// The memory player turns this into the "cannot open" face with no title and
/// no name; the album surfaces keep their generic failure line.
class AlbumGoneException implements Exception {
  const AlbumGoneException(this.albumId);

  final String albumId;

  @override
  String toString() => 'AlbumGoneException($albumId)';
}
