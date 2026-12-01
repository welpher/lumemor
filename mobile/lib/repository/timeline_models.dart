import 'package:flutter/foundation.dart';

/// One timeline tile: the visible fields the wall needs.
@immutable
class PhotoAsset {
  const PhotoAsset({
    required this.id,
    required this.takenAt,
    this.isLivePhoto = false,
    this.thumbnailUrl,
  });

  final String id;
  final DateTime takenAt;
  final bool isLivePhoto;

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

/// The four backup tiers the top-bar entry reports (§7.3): done is quiet,
/// running is accent, waiting for Wi-Fi is warning, failed is danger.
enum BackupPhase { done, running, waitingWifi, failed }

@immutable
class BackupSnapshot {
  const BackupSnapshot({this.phase = BackupPhase.done, this.failedCount = 0});

  final BackupPhase phase;
  final int failedCount;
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
