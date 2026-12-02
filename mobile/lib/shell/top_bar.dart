import 'package:material_ui/material_ui.dart';

import '../core/i18n.dart';
import '../core/tokens.dart';
import '../repository/timeline_models.dart';
import 'glass.dart';

/// The top bar: a full-width glass strip (not floating), bare icon buttons,
/// 44px hit boxes. Tab pages show the compact title only after the content
/// scrolls; pushed pages show it from the start (§7.2, 2026-11-30).
class LumemorTopBar extends StatelessWidget {
  const LumemorTopBar({
    super.key,
    required this.title,
    this.leading,
    this.actions = const [],
    this.showTitle = false,
    this.animateTitle = true,
  });

  final String title;
  final Widget? leading;
  final List<Widget> actions;

  /// True on a pushed page (the page name is the title); on a tab page this
  /// follows the scroll offset.
  final bool showTitle;

  final bool animateTitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final titleWidget = Semantics(
      header: true,
      child: Text(
        title,
        style: LumemorType.compactTitle.copyWith(color: colors.text),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );

    return LumemorGlass(
      child: Padding(
        padding: EdgeInsets.only(top: topInset),
        child: SizedBox(
          height: LumemorMetrics.topBarHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 64),
                  child: AnimatedOpacity(
                    opacity: showTitle ? 1 : 0,
                    duration: animateTitle ? LumemorMotion.fast : Duration.zero,
                    child: ExcludeSemantics(
                      excluding: !showTitle,
                      child: titleWidget,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  if (leading != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: leading!,
                    )
                  else
                    const SizedBox(width: 12),
                  const Spacer(),
                  ...actions,
                  const SizedBox(width: 8),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A bare icon button: no fill, no border, a 44px box (§7.2's 2026-11-30 pin).
class LumemorIconButton extends StatelessWidget {
  const LumemorIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.color,
    this.size = 22,
    this.child,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final Color? color;
  final double size;

  /// An overlay pinned over the icon (the backup status dot).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: SizedBox(
        width: LumemorMetrics.tapTarget,
        height: LumemorMetrics.tapTarget,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: IconButton(
                onPressed: onPressed,
                padding: EdgeInsets.zero,
                splashRadius: 22,
                constraints: const BoxConstraints.tightFor(
                  width: LumemorMetrics.tapTarget,
                  height: LumemorMetrics.tapTarget,
                ),
                tooltip: null,
                icon: Icon(
                  icon,
                  size: size,
                  color: enabled
                      ? (color ?? colors.text)
                      : colors.text.withValues(alpha: .4),
                ),
              ),
            ),
            if (child != null) Positioned(right: 9, top: 9, child: child!),
          ],
        ),
      ),
    );
  }
}

/// A 44px text action for the selection bar.
class LumemorBarTextButton extends StatelessWidget {
  const LumemorBarTextButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;

  /// Null renders the disabled face (the naming dialog's Save before a name
  /// is typed); the button box stays a 44px target either way.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: colors.accent,
        disabledForegroundColor: colors.text.withValues(alpha: .4),
        minimumSize: const Size(44, LumemorMetrics.tapTarget),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        tapTargetSize: MaterialTapTargetSize.padded,
        shape: const RoundedRectangleBorder(),
      ),
      child: Text(label, style: LumemorType.barAction),
    );
  }
}

/// The top bar while selecting: Cancel · N selected · Select all. The whole
/// bar swaps in place (§7.4).
class LumemorSelectionBar extends StatelessWidget {
  const LumemorSelectionBar({
    super.key,
    required this.count,
    required this.onCancel,
    required this.onSelectAll,
  });

  final int count;
  final VoidCallback onCancel;
  final VoidCallback onSelectAll;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.viewPaddingOf(context).top;
    return LumemorGlass(
      child: Padding(
        padding: EdgeInsets.only(top: topInset),
        child: SizedBox(
          height: LumemorMetrics.topBarHeight,
          child: LumemorSelectionRow(
            count: count,
            onCancel: onCancel,
            onSelectAll: onSelectAll,
          ),
        ),
      ),
    );
  }
}

/// The selection row itself, without its container: the phone sets it in the
/// top bar's place, the tablet's tab strip sets it in the strip's place
/// (§7.17). One set of words and one set of handlers, two containers.
class LumemorSelectionRow extends StatelessWidget {
  const LumemorSelectionRow({
    super.key,
    required this.count,
    required this.onCancel,
    required this.onSelectAll,
  });

  final int count;
  final VoidCallback onCancel;
  final VoidCallback onSelectAll;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        LumemorBarTextButton(
          label: context.t('mobile_select_cancel'),
          onPressed: onCancel,
        ),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              context.t('mobile_select_count', {'n': count}),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LumemorType.barAction.copyWith(color: colors.text),
            ),
          ),
        ),
        LumemorBarTextButton(
          label: context.t('mobile_select_all'),
          onPressed: onSelectAll,
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

/// The backup entry: a cloud with the four-tier dot (§7.3). Done is quiet.
class LumemorBackupEntry extends StatelessWidget {
  const LumemorBackupEntry({
    super.key,
    required this.phase,
    required this.failedCount,
    required this.onPressed,
  });

  final BackupPhase phase;
  final int failedCount;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dot = switch (phase) {
      BackupPhase.done => null,
      BackupPhase.running => colors.accent,
      BackupPhase.waitingWifi => colors.warning,
      BackupPhase.failed => colors.danger,
      BackupPhase.paused => colors.textFaint,
    };
    final stateKey = switch (phase) {
      BackupPhase.done => 'mobile_backup_done',
      BackupPhase.running => 'mobile_backup_running',
      BackupPhase.waitingWifi => 'mobile_backup_waiting_wifi',
      BackupPhase.failed => 'mobile_backup_failed',
      BackupPhase.paused => 'mobile_backup_paused',
    };
    final stateLabel = phase == BackupPhase.failed
        ? context.t(stateKey, {'n': failedCount})
        : context.t(stateKey);
    final label = '${context.t('mobile_backup_entry')} · $stateLabel';
    return LumemorIconButton(
      icon: Icons.cloud_upload_outlined,
      semanticLabel: label,
      onPressed: onPressed,
      child: dot == null
          ? null
          : Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dot,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: colors.card, spreadRadius: 2)],
              ),
            ),
    );
  }
}

/// A tab page's large title: 30 · 800, inside the scroll content (§7.2).
class LumemorLargeTitle extends StatelessWidget {
  const LumemorLargeTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Text(
        title,
        style: LumemorType.largeTitle.copyWith(color: context.colors.text),
      ),
    );
  }
}
