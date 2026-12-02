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

/// One row of `GET /trash` before the app turns its dates into a countdown.
@immutable
class TrashRecord {
  const TrashRecord({required this.asset, required this.deletedAt});

  final PhotoAsset asset;
  final DateTime deletedAt;
}

/// The trash endpoint's answer: the rows plus the instance's retention
/// setting, the one number both the subtitle and every badge derive from.
@immutable
class TrashSnapshot {
  const TrashSnapshot({required this.records, required this.retentionDays});

  final List<TrashRecord> records;
  final int retentionDays;
}

/// Whole days left before an asset trashed at [deletedAt] expires under a
/// [retentionDays] window, counted up (a photo trashed moments ago with the
/// default 30 shows 30) and never below 1 -- the pin's floor (§7.20).
int trashDaysLeft({
  required DateTime deletedAt,
  required int retentionDays,
  required DateTime now,
}) {
  final expiry = deletedAt.add(Duration(days: retentionDays));
  final seconds = expiry.difference(now).inSeconds;
  final days = (seconds / Duration.secondsPerDay).ceil();
  return days < 1 ? 1 : days;
}
