import 'package:flutter/foundation.dart';

/// One timeline tile: the visible fields the wall needs.
@immutable
class PhotoAsset {
  const PhotoAsset({
    required this.id,
    required this.takenAt,
    this.isLivePhoto = false,
    this.isFavorite = false,
    this.isVideo = false,
    this.liveVideoId,
    this.thumbnailUrl,
  });

  final String id;
  final DateTime takenAt;
  final bool isLivePhoto;

  /// The caller's own favorite state (`TimelineItem.isFavorite`): the viewer's
  /// heart starts from it, never from a guess.
  final bool isFavorite;

  /// A standalone video: its tile shows the poster and the viewer plays the
  /// transcoded stream. A Live Photo is an image with a motion, not this.
  final bool isVideo;

  /// The Live Photo's component row (`TimelineItem.livePhotoVideoId`): the id
  /// whose stream plays the motion. The tile already carries it, so the viewer
  /// can play before its detail read lands.
  final String? liveVideoId;

  /// Absolute thumbnail URL the bearer token is attached to; null keeps the
  /// token placeholder visible (the golden fixtures and the pre-ready case).
  final String? thumbnailUrl;
}

/// One memory card of the timeline's carousel.
@immutable
class MemorySummary {
  const MemorySummary({
    required this.id,
    required this.title,
    required this.photoCount,
    this.thumbnailUrl,
  });

  final String id;
  final String title;
  final int photoCount;
  final String? thumbnailUrl;
}

/// The five backup tiers (§7.7/§7.8): done is quiet, running is accent,
/// waiting for Wi-Fi is warning, failed is danger, paused is the off switch.
enum BackupPhase { done, running, waitingWifi, failed, paused }

@immutable
class BackupSnapshot {
  const BackupSnapshot({
    this.phase = BackupPhase.done,
    this.failedCount = 0,
    this.backedUpCount = 0,
    this.totalCount = 0,
    this.bytes = 0,
    this.lastBackupAt,
    this.conflictCount = 0,
    this.conflictTrashDays = 0,
  });

  final BackupPhase phase;

  /// The one number the failed sentence needs (`<n> photos didn't upload`).
  final int failedCount;

  /// The last backup's counts, as the backup page's hero reads them. Until a
  /// backup engine exists these are seeded by the dev session (see README);
  /// the card is real, the numbers are the seam's.
  final int backedUpCount;
  final int totalCount;
  final int bytes;
  final DateTime? lastBackupAt;

  /// The duplicate-in-trash count the backup page reports, with the trash
  /// retention the row's value reads (`mobile_trash_days`); zero hides the row.
  final int conflictCount;
  final int conflictTrashDays;

  /// The hero's progress bar: full when done, empty when paused, and the
  /// finished share of the batch while running. A snapshot with no total is
  /// either complete (done) or has nothing to show (the other states).
  double get progress {
    if (totalCount <= 0) {
      return phase == BackupPhase.done || phase == BackupPhase.failed ? 1 : 0;
    }
    if (phase == BackupPhase.done) return 1;
    if (phase == BackupPhase.failed) return 1;
    if (phase == BackupPhase.paused || phase == BackupPhase.waitingWifi) {
      return 0;
    }
    return (backedUpCount / totalCount).clamp(0, 1);
  }
}

@immutable
class TimelineData {
  const TimelineData({
    required this.assets,
    required this.memories,
    required this.backup,
  });

  final List<PhotoAsset> assets;
  final List<MemorySummary> memories;
  final BackupSnapshot backup;

  List<MonthGroup> get months => groupTimeline(assets);
}

@immutable
class DayGroup {
  const DayGroup({required this.day, required this.assets});

  final DateTime day;
  final List<PhotoAsset> assets;
}

@immutable
class MonthGroup {
  const MonthGroup({
    required this.month,
    required this.days,
    required this.count,
  });

  final DateTime month;
  final List<DayGroup> days;
  final int count;
}

/// Groups descending assets into month → day buckets, preserving the order.
List<MonthGroup> groupTimeline(List<PhotoAsset> assets) {
  final sorted = [...assets]
    ..sort((a, b) {
      final byTime = b.takenAt.compareTo(a.takenAt);
      return byTime != 0 ? byTime : b.id.compareTo(a.id);
    });

  final months = <_MonthBuilder>[];
  for (final asset in sorted) {
    final local = asset.takenAt.toLocal();
    final month = DateTime(local.year, local.month);
    final day = DateTime(local.year, local.month, local.day);
    if (months.isEmpty || months.last.month != month) {
      months.add(_MonthBuilder(month));
    }
    final monthBuilder = months.last;
    if (monthBuilder.days.isEmpty || monthBuilder.days.last.day != day) {
      monthBuilder.days.add(_DayBuilder(day));
    }
    monthBuilder.days.last.assets.add(asset);
  }

  return [
    for (final month in months)
      MonthGroup(
        month: month.month,
        count: month.days.fold(0, (sum, day) => sum + day.assets.length),
        days: [
          for (final day in month.days)
            DayGroup(day: day.day, assets: List.unmodifiable(day.assets)),
        ],
      ),
  ];
}

class _MonthBuilder {
  _MonthBuilder(this.month);

  final DateTime month;
  final List<_DayBuilder> days = [];
}

class _DayBuilder {
  _DayBuilder(this.day);

  final DateTime day;
  final List<PhotoAsset> assets = [];
}
