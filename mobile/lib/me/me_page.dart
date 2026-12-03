import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../backup/backup_page.dart';
import '../browse/browse_page.dart';
import '../core/format.dart';
import '../core/i18n.dart';
import '../core/session_controller.dart';
import '../core/theme_preference.dart';
import '../core/tokens.dart';
import '../places/places_page.dart';
import '../repository/me_models.dart';
import '../repository/me_repository.dart';
import '../repository/timeline_models.dart';
import '../repository/timeline_repository.dart';
import '../shell/adaptive.dart';
import '../shell/bottom_sheet.dart';
import '../shell/toast.dart';
import '../shell/top_bar.dart';
import '../shell/two_pane.dart';
import '../timeline/gradients.dart';

/// The "me" tab (§7.7): the backup card first -- the app's front door is the
/// question "are my photos safe?" -- then the account, the three device
/// preferences (appearance / language / signed-in devices) and the line that
/// says server management is not here.
///
/// READ-ONLY BY DESIGN (§7.18): no password change, no profile edit and no
/// admin surfaces on the phone. Device revocation stays: losing a phone is a
/// device fact, not server management.
class LumemorMePage extends ConsumerStatefulWidget {
  const LumemorMePage({super.key});

  @override
  ConsumerState<LumemorMePage> createState() => _LumemorMePageState();
}

class _LumemorMePageState extends ConsumerState<LumemorMePage> {
  final ValueNotifier<bool> _collapsed = ValueNotifier(false);

  @override
  void dispose() {
    _collapsed.dispose();
    super.dispose();
  }

  void _openBackup() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const LumemorBackupPage()));
  }

  void _openAccount(MeProfile profile) {
    showLumemorSheet<void>(
      context,
      title: context.t('account_menu'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            _InfoRow(
              icon: Icons.person_outline_rounded,
              label: context.t('settings_profile_name'),
              value: profile.name,
            ),
            _InfoRow(
              icon: Icons.alternate_email_rounded,
              label: context.t('settings_profile_email'),
              value: profile.email,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _openAppearance() {
    showLumemorSheet<void>(
      context,
      title: context.t('settings_appearance_title'),
      child: Consumer(
        builder: (context, ref, child) {
          final current = ref.watch(themePreferenceProvider);
          return Column(
            children: [
              for (final preference in ThemePreference.values)
                _ChoiceRow(
                  icon: switch (preference) {
                    ThemePreference.system => Icons.phone_iphone_rounded,
                    ThemePreference.light => Icons.light_mode_outlined,
                    ThemePreference.dark => Icons.dark_mode_outlined,
                  },
                  label: context.t(switch (preference) {
                    ThemePreference.system => 'theme_system',
                    ThemePreference.light => 'theme_light',
                    ThemePreference.dark => 'theme_dark',
                  }),
                  selected: preference == current,
                  onTap: () {
                    ref.read(themePreferenceProvider.notifier).set(preference);
                    Navigator.of(context).maybePop();
                  },
                ),
              const SizedBox(height: 8),
            ],
          );
        },
      ),
    );
  }

  void _openLanguage() {
    showLumemorSheet<void>(
      context,
      title: context.t('settings_appearance_locale'),
      child: Column(
        children: [
          _ChoiceRow(
            icon: Icons.language_rounded,
            label: context.t('meta_language_name'),
            selected: true,
            onTap: null,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              context.t('settings_appearance_note'),
              style: LumemorType.caption.copyWith(
                color: context.colors.textFaint,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openDevices() {
    showLumemorSheet<void>(
      context,
      title: context.t('settings_devices_title'),
      child: const _DevicesSheet(),
    );
  }

  /// A row whose surface arrives with a later slice: the sheet says so
  /// instead of the row pretending to work.
  void _later(String titleKey) {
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

  /// Sign-out (§7.7 / §7.18): the one row that ends the session. It asks
  /// first, says what signing out costs (the address stays, the credential
  /// does not), and paints the destructive button red.
  Future<void> _signOut() async {
    final confirmed = await showLumemorSheet<bool>(
      context,
      title: context.t('action_sign_out'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.t('mobile_sign_out_body'),
              style: LumemorType.caption.copyWith(
                fontSize: 13,
                height: 1.4,
                color: context.colors.textSoft,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 48,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  context.t('common_cancel'),
                  style: LumemorType.barAction.copyWith(
                    fontSize: 16,
                    color: context.colors.text,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(
                  backgroundColor: context.colors.danger.withValues(alpha: .12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(LumemorRadii.control),
                  ),
                ),
                child: Text(
                  context.t('action_sign_out'),
                  style: LumemorType.barAction.copyWith(
                    fontSize: 16,
                    color: context.colors.dangerText,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;
    await ref.read(sessionControllerProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final preference = ref.watch(themePreferenceProvider);
    final snapshot =
        ref.watch(timelineProvider).value?.backup ??
        const BackupSnapshot(phase: BackupPhase.paused);
    final profile = ref.watch(meProfileProvider).value;
    final instance = ref.watch(meInstanceProvider).value;

    return Column(
      children: [
        if (!LumemorLayout.of(context).isTablet)
          ValueListenableBuilder<bool>(
            valueListenable: _collapsed,
            builder: (context, collapsed, child) =>
                LumemorTopBar(title: context.t('nav_me'), showTitle: collapsed),
          ),
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.depth == 0) {
                _collapsed.value =
                    notification.metrics.pixels >
                    LumemorMetrics.collapseThreshold;
              }
              return false;
            },
            // A reading surface (§7.17): 640 wide in the middle of a tablet,
            // full width on the phone.
            child: LumemorReadingPane(
              child: ListView(
                padding: const EdgeInsets.only(
                  bottom: LumemorMetrics.contentBottomSpace,
                ),
                children: [
                  LumemorLargeTitle(title: context.t('nav_me')),
                  _BackupCard(snapshot: snapshot, onTap: _openBackup),
                  if (profile != null && profile.name.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _AccountRow(
                      profile: profile,
                      onTap: () => _openAccount(profile),
                    ),
                  ],
                  const SizedBox(height: 20),
                  // Browse (§7.7): the four lists the phone will own. Their
                  // counts are absent on purpose -- the contract's list
                  // responses carry no total, and paging to count would lie.
                  _GroupLabel(label: context.t('mobile_me_browse')),
                  _Group(
                    children: [
                      _SettingsRow(
                        icon: Icons.place_outlined,
                        label: context.t('nav_places'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LumemorPlacesPage(
                              backLabel: context.t('action_back'),
                            ),
                          ),
                        ),
                      ),
                      _SettingsRow(
                        icon: Icons.favorite_border_rounded,
                        label: context.t('nav_favorites'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const LumemorBrowsePage.favorites(),
                          ),
                        ),
                      ),
                      _SettingsRow(
                        icon: Icons.inventory_2_outlined,
                        label: context.t('nav_archived'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const LumemorBrowsePage.archived(),
                          ),
                        ),
                      ),
                      _SettingsRow(
                        icon: Icons.delete_outline_rounded,
                        label: context.t('nav_trash'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const LumemorBrowsePage.trash(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _GroupLabel(label: context.t('mobile_me_settings')),
                  _Group(
                    children: [
                      _SettingsRow(
                        icon: Icons.palette_outlined,
                        label: context.t('settings_appearance_title'),
                        value: context.t(switch (preference) {
                          ThemePreference.system => 'theme_system',
                          ThemePreference.light => 'theme_light',
                          ThemePreference.dark => 'theme_dark',
                        }),
                        onTap: _openAppearance,
                      ),
                      _SettingsRow(
                        icon: Icons.language_rounded,
                        label: context.t('settings_appearance_locale'),
                        value: context.t('meta_language_name'),
                        onTap: _openLanguage,
                      ),
                      _SettingsRow(
                        icon: Icons.devices_outlined,
                        label: context.t('settings_devices_title'),
                        onTap: _openDevices,
                      ),
                      // Pairing is a later slice (§7.12): the row exists, the
                      // sheet it opens says so rather than pretending.
                      _SettingsRow(
                        icon: Icons.qr_code_2_rounded,
                        label: context.t('mobile_me_pair_device'),
                        onTap: () => _later('mobile_me_pair_device'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // About (§7.7): the instance's address and its own version.
                  // Both are read, not invented -- the address is what the app
                  // was pointed at, the version is `GET /server/info`'s. A dash
                  // stands where an answer is missing.
                  _GroupLabel(label: context.t('mobile_me_about')),
                  _Group(
                    children: [
                      _SettingsRow(
                        icon: Icons.dns_outlined,
                        label: context.t('mobile_me_instance'),
                        value: instance == null || !instance.isConfigured
                            ? _absent
                            : instance.address,
                      ),
                      _SettingsRow(
                        icon: Icons.info_outline_rounded,
                        label: context.t('mobile_me_version'),
                        value: instance?.version ?? _absent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Sign-out is red and reads as a real row, but the app has no
                  // session store yet: the token is a build-time define. The
                  // sheet says so; the real action arrives with pairing.
                  _Group(
                    children: [
                      _SettingsRow(
                        icon: Icons.logout_rounded,
                        label: context.t('mobile_me_sign_out'),
                        danger: true,
                        onTap: _signOut,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      context.t('mobile_admin_web_only'),
                      textAlign: TextAlign.center,
                      style: LumemorType.caption.copyWith(
                        fontSize: 11.5,
                        color: colors.textFaint,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The stand-in for a value the app does not have (no paired instance, no
/// answer). It is punctuation, not copy, so it needs no key.
const String _absent = '—';

/// The backup card: the first thing on the page, in one of the five states.
class _BackupCard extends StatelessWidget {
  const _BackupCard({required this.snapshot, required this.onTap});

  final BackupSnapshot snapshot;
  final VoidCallback onTap;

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
        parts.add(
          context.t('albums_photo_count', {'count': snapshot.backedUpCount}),
        );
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
      case BackupPhase.paused:
        break;
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final title = snapshot.phase == BackupPhase.failed
        ? context.t(_stateKey(), {'n': snapshot.failedCount})
        : context.t(_stateKey());
    final detail = _detail(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Semantics(
        button: true,
        label: detail.isEmpty ? title : '$title · $detail',
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(LumemorRadii.card),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.card,
              border: Border.all(color: colors.border),
              borderRadius: BorderRadius.circular(LumemorRadii.card),
              boxShadow: LumemorShadows.card,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: colors.accentSoft,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.cloud_upload_outlined,
                        size: 21,
                        color: colors.accent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontFamily: LumemorType.bodyFamily,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                              color: colors.text,
                            ),
                          ),
                          if (detail.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              detail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: LumemorType.caption.copyWith(
                                color: colors.textFaint,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 19,
                      color: colors.textFaint,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(LumemorRadii.pill),
                  child: SizedBox(
                    height: 4,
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
          ),
        ),
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.profile, required this.onTap});

  final MeProfile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final role = profile.isAdmin
        ? context.t('admin_role_admin')
        : context.t('admin_role_user');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Semantics(
        button: true,
        label: '${profile.name} · ${profile.email} · $role',
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(LumemorRadii.card),
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: colors.card,
              border: Border.all(color: colors.border),
              borderRadius: BorderRadius.circular(LumemorRadii.card),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: placeholderGradientFor(profile.id),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: LumemorType.bodyFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: colors.text,
                        ),
                      ),
                      Text(
                        '${profile.email} · $role',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LumemorType.caption.copyWith(
                          color: colors.textFaint,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 19,
                  color: colors.textFaint,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: LumemorType.bodyFamily,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: context.colors.textFaint,
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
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
                  indent: 52,
                  color: colors.border,
                ),
              children[index],
            ],
          ],
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    this.onTap,
    this.value,
    this.danger = false,
  });

  final IconData icon;
  final String label;

  /// Null on an information row: it then carries no chevron and no ink, so
  /// nothing invites a tap that would do nothing.
  final VoidCallback? onTap;
  final String? value;

  /// The danger role: sign-out is the one row that ends something.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = danger ? colors.dangerText : colors.text;
    final row = SizedBox(
      height: 56,
      child: Row(
        children: [
          const SizedBox(width: 14),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: danger
                  ? colors.danger.withValues(alpha: .12)
                  : colors.accentSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 17,
              color: danger ? colors.dangerText : colors.accent,
            ),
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
                color: foreground,
              ),
            ),
          ),
          if (value != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Text(
                value!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: LumemorType.bodyFamily,
                  fontSize: 14,
                  color: colors.textFaint,
                ),
              ),
            ),
          if (onTap != null) ...[
            const SizedBox(width: 6),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: colors.textFaint.withValues(alpha: .7),
            ),
          ],
          const SizedBox(width: 12),
        ],
      ),
    );
    if (onTap == null) {
      return Semantics(
        label: value == null ? label : '$label · $value',
        excludeSemantics: true,
        child: row,
      );
    }
    return Semantics(
      button: true,
      label: value == null ? label : '$label · $value',
      excludeSemantics: true,
      child: InkWell(onTap: onTap, child: row),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: 56,
      child: Row(
        children: [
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: LumemorType.bodyFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: colors.text,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LumemorType.caption.copyWith(color: colors.textFaint),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Row(
            children: [
              const SizedBox(width: 16),
              Icon(icon, size: 20, color: colors.textSoft),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: LumemorType.bodyFamily,
                    fontSize: 16,
                    color: colors.text,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_rounded, size: 18, color: colors.accent),
              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _DevicesSheet extends ConsumerWidget {
  const _DevicesSheet();

  Future<void> _revoke(
    BuildContext context,
    WidgetRef ref,
    MeDevice device,
  ) async {
    try {
      await ref.read(meRepositoryProvider).revokeDevice(device.id);
    } catch (_) {
      if (context.mounted) showLumemorToast(context, context.t('internal'));
      return;
    }
    ref.invalidate(meDevicesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final devices = ref.watch(meDevicesProvider);
    return devices.when(
      loading: () => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          context.t('settings_devices_note'),
          style: LumemorType.caption.copyWith(color: colors.textFaint),
        ),
      ),
      error: (error, stack) => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          context.t('internal'),
          style: LumemorType.caption.copyWith(color: colors.textSoft),
        ),
      ),
      data: (rows) => Column(
        children: [
          for (final device in rows)
            SizedBox(
              height: 60,
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  Icon(
                    device.isWeb
                        ? Icons.desktop_mac_outlined
                        : Icons.phone_iphone_rounded,
                    size: 20,
                    color: colors.textSoft,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          device.name.isEmpty
                              ? context.t(
                                  device.isWeb
                                      ? 'settings_devices_kind_web'
                                      : 'settings_devices_kind_mobile',
                                )
                              : device.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: LumemorType.bodyFamily,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: colors.text,
                          ),
                        ),
                        Text(
                          device.isCurrent
                              ? context.t('settings_devices_current')
                              : formatDateTime(context, device.lastSeenAt),
                          style: LumemorType.caption.copyWith(
                            color: colors.textFaint,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (device.canRevoke)
                    TextButton(
                      onPressed: () => _revoke(context, ref, device),
                      child: Text(
                        context.t('settings_devices_revoke'),
                        style: TextStyle(color: colors.dangerText),
                      ),
                    ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              context.t('settings_devices_note'),
              style: LumemorType.caption.copyWith(color: colors.textFaint),
            ),
          ),
        ],
      ),
    );
  }
}
