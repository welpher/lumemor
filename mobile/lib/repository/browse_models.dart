import 'package:flutter/foundation.dart';

import 'timeline_models.dart';

/// The three browse walls behind the me tab's Browse group (§7.20): the
/// caller's favorites, the archive, and the trash. One shape for all three --
/// the page skeleton, the wall and the selection are the same, only the
/// subtitle, the badge and the actions differ.
enum BrowseKind { favorites, archived, trash }

/// One tile of a browse wall. A trash tile carries the countdown the corner
/// badge renders; the other walls carry none.
@immutable
class BrowseItem {
  const BrowseItem({required this.asset, this.daysLeft});

  final PhotoAsset asset;

  /// Whole days until the expiry job removes a trashed asset. Null on the
  /// live walls (favorites, archive).
  final int? daysLeft;
}

/// One browse wall's page. [retentionDays] is the instance trash setting the
/// trash page's subtitle reads; null on the live walls.
@immutable
class BrowseData {
  const BrowseData({required this.items, this.retentionDays});

  final List<BrowseItem> items;
  final int? retentionDays;

  int get count => items.length;

  List<PhotoAsset> get assets => [for (final item in items) item.asset];
}

/// One row of `GET /trash` before the app turns it into a wall tile. The
/// countdown is the SERVER's `remainingDays`, never a client re-derivation
/// from the deletion time: the web reads the same field, so both surfaces
/// must say the same number (§7.20's 2026-12-02 correction).
@immutable
class TrashRecord {
  const TrashRecord({required this.asset, required this.remainingDays});

  final PhotoAsset asset;
  final int remainingDays;
}

/// The trash endpoint's answer: the rows plus the instance's retention
/// setting, the one number the subtitle reads; each row carries its own
/// countdown for the badge.
@immutable
class TrashSnapshot {
  const TrashSnapshot({required this.records, required this.retentionDays});

  final List<TrashRecord> records;
  final int retentionDays;
}

/// The badge's number: the row's `remainingDays`, floored at 1. Zero is the
/// expiry job's leaving-the-list edge, not something the wall renders.
int trashBadgeDays(int remainingDays) => remainingDays < 1 ? 1 : remainingDays;

/// One `GET /trash` answer as the wall reads it: the subtitle's day count is
/// the instance [TrashSnapshot.retentionDays], each badge is that row's
/// [TrashRecord.remainingDays] (floored at 1). No clock, no arithmetic.
BrowseData browseDataForTrash(TrashSnapshot snapshot) => BrowseData(
  retentionDays: snapshot.retentionDays,
  items: [
    for (final record in snapshot.records)
      BrowseItem(
        asset: record.asset,
        daysLeft: trashBadgeDays(record.remainingDays),
      ),
  ],
);
