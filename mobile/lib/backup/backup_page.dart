import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../core/i18n.dart';
import '../core/tokens.dart';
import '../repository/timeline_models.dart';
import '../repository/timeline_repository.dart';
import '../shell/bottom_sheet.dart';
import '../shell/pushed_page.dart';
import '../shell/state_view.dart';

/// The backup detail (§7.8): the state hero, then the range/cleanup/conflict
/// rows a phone can honestly offer today.
///
/// NO BACKUP ENDPOINT YET: the snapshot comes from the timeline repository --
/// the same dev-session seam the timeline's backup entry reads -- and
/// `LUMEMOR_BACKUP_STATE` flips the five-state card for a device walk-through.
/// The README records this; nothing here invents an API.
class LumemorBackupPage extends ConsumerWidget {
  const LumemorBackupPage({super.key, this.backLabel});

  /// The pushed page's back label: the timeline entry says "back to the
  /// timeline", the me card says "close" (there is no generic back key yet).
  final String? backLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(timelineProvider);
    return LumemorPushedPage(
      title: context.t('mobile_backup_entry'),
      backLabel: backLabel ?? context.t('common_close'),
      child: async.when(
        loading: () =>
            LumemorStateView.loading(body: context.t('timeline_loading')),
        error: (error, stack) => LumemorStateView.error(
          body: context.t('internal'),
          action: TextButton(
            onPressed: () => ref.invalidate(timelineProvider),
            child: Text(context.t('action_retry')),
          ),
        ),
        data: (data) => _BackupBody(snapshot: data.backup),
      ),
    );
  }
}

class _BackupBody extends StatelessWidget {
  const _BackupBody({required this.snapshot});

  final BackupSnapshot snapshot;

  void _later(BuildContext context, String titleKey) {
    showLumemorSheet<void>(
      context,
      title: context.t(titleKey),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: Text(
          context.t('nav_coming_later'),
          style: LumemorType.caption.copyWith(color: context.colors.textSoft),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _BackupHero(snapshot: snapshot),
        const SizedBox(height: 16),
        _Group(
          children: [
            _BackupRow(
              icon: Icons.photo_album_outlined,
              label: context.t('mobile_backup_scope'),
              onTap: () => _later(context, 'mobile_backup_scope'),
            ),
            _BackupRow(
              icon: Icons.upload_file_outlined,
              label: context.t('mobile_backup_cleanup'),
              onTap: () => _later(context, 'mobile_backup_cleanup'),
            ),
            if (snapshot.conflictCount > 0)
              _BackupRow(
                icon: Icons.swap_horiz_rounded,
                label: context.t('mobile_backup_conflict', {
                  'n': snapshot.conflictCount,
                }),
                value: context.t('mobile_trash_days', {
                  'n': snapshot.conflictTrashDays,
                }),
                onTap: () => _later(context, 'mobile_backup_conflict'),
              ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

/// The five-state hero: title, count, the batch line, the bar, one sentence.
/// The bar's colour and fill are DERIVED from the phase, not five pictures.
class _BackupHero extends StatelessWidget {
  const _BackupHero({required this.snapshot});

  final BackupSnapshot snapshot;

  String _stateKey() => switch (snapshot.phase) {
    BackupPhase.done => 'mobile_backup_done',
    BackupPhase.running => 'mobile_backup_running',
    BackupPhase.waitingWifi => 'mobile_backup_waiting_wifi',
    BackupPhase.failed => 'mobile_backup_failed',
    BackupPhase.paused => 'mobile_backup_paused',
  };

  Color _barColor(LumemorColors colors) => switch (snapshot.phase) {
    BackupPhase.done => colors.success,
    BackupPhase.running => colors.accent,
    BackupPhase.waitingWifi => colors.warning,
    BackupPhase.failed => colors.danger,
    BackupPhase.paused => colors.textFaint,
  };

  String _detail(BuildContext context) {
    final parts = <String>[];
    switch (snapshot.phase) {
      case BackupPhase.done:
        if (snapshot.bytes > 0) parts.add(formatBytes(context, snapshot.bytes));
        if (snapshot.lastBackupAt != null) {
          parts.add(formatDateTime(context, snapshot.lastBackupAt!));
        }
      case BackupPhase.running:
        if (snapshot.totalCount > 0) {
          parts.add(
            '${formatInt(context, snapshot.backedUpCount)} / '
            '${formatInt(context, snapshot.totalCount)}',
          );
        }
      case BackupPhase.waitingWifi:
        final remaining = snapshot.totalCount - snapshot.backedUpCount;
        if (remaining > 0) {
          parts.add(context.t('albums_photo_count', {'count': remaining}));
        }
      case BackupPhase.failed:
        break;
      case BackupPhase.paused:
        if (snapshot.bytes > 0) parts.add(formatBytes(context, snapshot.bytes));
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final detail = _detail(context);
    final state = snapshot.phase == BackupPhase.failed
        ? context.t(_stateKey(), {'n': snapshot.failedCount})
        : context.t(_stateKey());
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.card,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(LumemorRadii.card),
        boxShadow: LumemorShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: colors.accentSoft,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.cloud_upload_outlined,
                  size: 19,
                  color: colors.accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  state,
                  style: LumemorType.barAction.copyWith(color: colors.textSoft),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            context.t('albums_photo_count', {'count': snapshot.backedUpCount}),
            style: _heroCountStyle(context),
          ),
          if (detail.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              detail,
              style: LumemorType.caption.copyWith(
                fontSize: 13,
                color: colors.textSoft,
              ),
            ),
          ],
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(LumemorRadii.pill),
            child: SizedBox(
              height: 5,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ColoredBox(
                      color: colors.text.withValues(alpha: .09),
                    ),
                  ),
                  Positioned.fill(
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: snapshot.progress,
                      child: ColoredBox(color: _barColor(colors)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

TextStyle _heroCountStyle(BuildContext context) => TextStyle(
  fontFamily: LumemorType.displayFamily,
  fontSize: 26,
  fontWeight: FontWeight.w800,
  height: 1.15,
  color: context.colors.text,
);

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(LumemorRadii.card),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: 16,
                color: colors.border,
              ),
            children[index],
          ],
        ],
      ),
    );
  }
}

class _BackupRow extends StatelessWidget {
  const _BackupRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
  });

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: value == null ? label : '$label · $value',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              const SizedBox(width: 14),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: colors.accentSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 17, color: colors.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: LumemorType.bodyFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: colors.text,
                  ),
                ),
              ),
              if (value != null)
                Text(
                  value!,
                  style: TextStyle(
                    fontFamily: LumemorType.bodyFamily,
                    fontSize: 14,
                    color: colors.textFaint,
                  ),
                ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: colors.textFaint.withValues(alpha: .7),
              ),
              const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }
}
