import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/session.dart';
import '../core/tokens.dart';
import '../repository/people_models.dart';
import '../repository/people_repository.dart';
import '../shell/top_bar.dart';
import 'face_avatar.dart';

/// The naming dialog (§7.19): a LAYER over the people tab, never a route.
///
/// On the phone it is a tall sheet (at most 92% of the screen) over the
/// people page, so the unnamed entry and the named grid stay in view and
/// dimmed behind it -- a naming task should not replace the page it belongs
/// to. From 600 up the same content is a 480-wide centred card (§7.17). The
/// width comes from the container, never from the device.
///
/// Resolves with the echo to toast, or null when the user cancelled.
Future<String?> showNamingDialog(
  BuildContext context, {
  required UnnamedCluster cluster,
}) {
  final wide =
      MediaQuery.sizeOf(context).width >= LumemorMetrics.tabletBreakpoint;
  return wide
      ? _showAsCard(context, cluster)
      : _showAsTallSheet(context, cluster);
}

Future<String?> _showAsTallSheet(BuildContext context, UnnamedCluster cluster) {
  final colors = context.colors;
  final screenHeight = MediaQuery.sizeOf(context).height;
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: false,
    backgroundColor: colors.card,
    barrierColor: colors.scrim,
    elevation: 0,
    sheetAnimationStyle: const AnimationStyle(duration: LumemorMotion.sheet),
    constraints: BoxConstraints(
      maxHeight: screenHeight * LumemorMetrics.namingSheetMaxHeight,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(LumemorRadii.overlay),
      ),
    ),
    builder: (sheetContext) => CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(sheetContext).maybePop(),
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 2),
          Center(
            child: Container(
              width: 36,
              height: 5,
              decoration: BoxDecoration(
                color: colors.text.withValues(alpha: .22),
                borderRadius: BorderRadius.circular(LumemorRadii.pill),
              ),
            ),
          ),
          const SizedBox(height: 7),
          LumemorNamingDialog(cluster: cluster, wide: false),
        ],
      ),
    ),
  );
}

Future<String?> _showAsCard(BuildContext context, UnnamedCluster cluster) {
  final colors = context.colors;
  final screenHeight = MediaQuery.sizeOf(context).height;
  return showGeneralDialog<String>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.t('mobile_name_title'),
    barrierColor: colors.scrim,
    transitionDuration: LumemorMotion.base,
    pageBuilder: (dialogContext, primary, secondary) => CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(dialogContext).maybePop(),
      },
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: LumemorMetrics.panelWidth,
            maxHeight: screenHeight * .9,
          ),
          child: Material(
            key: const ValueKey('naming-card'),
            color: colors.card,
            elevation: 0,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(LumemorRadii.overlay),
            ),
            child: LumemorNamingDialog(cluster: cluster, wide: true),
          ),
        ),
      ),
    ),
  );
}

/// One group, one person: the group is never split here. Typing a fresh name
/// labels the cluster (a new person); typing a name someone already carries --
/// or tapping their chip -- merges the group into them, and the layer says so
/// before saving.
class LumemorNamingDialog extends ConsumerStatefulWidget {
  const LumemorNamingDialog({
    super.key,
    required this.cluster,
    required this.wide,
  });

  final UnnamedCluster cluster;

  /// True inside the ≥600 card: the same header, without the sheet's
  /// safe-area tail.
  final bool wide;

  @override
  ConsumerState<LumemorNamingDialog> createState() =>
      _LumemorNamingDialogState();
}

class _LumemorNamingDialogState extends ConsumerState<LumemorNamingDialog> {
  final TextEditingController _name = TextEditingController();
  bool _saving = false;
  bool _failed = false;
  bool _closing = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// The group lost its last visible face (someone else handled it): close and
  /// let the caller echo it. The post-frame hop keeps the pop out of a build.
  void _closeGone() {
    if (_closing) return;
    final message = context.t('mobile_name_gone');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _close(message);
    });
  }

  /// Closes the layer exactly once: the gone notice can be raised both by the
  /// detail going 404 and by the write's own 404, and a second pop would take
  /// the page underneath with it.
  void _close([String? message]) {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).pop(message);
  }

  Future<bool> _groupIsGone() async {
    try {
      await ref
          .read(peopleRepositoryProvider)
          .clusterDetail(widget.cluster.clusterId);
      return false;
    } on PersonGoneException {
      return true;
    } catch (_) {
      // The check itself could not reach the instance: that is the ordinary
      // retry face, not "this group is gone".
      return false;
    }
  }

  void _refreshLists() {
    ref.invalidate(namedPeopleProvider);
    ref.invalidate(unnamedPeopleProvider);
    ref.invalidate(clusterDetailProvider);
  }

  void _fail() {
    setState(() {
      _saving = false;
      _failed = true;
    });
  }

  Future<void> _save() async {
    final typed = _name.text.trim();
    if (typed.isEmpty || _saving) return;

    setState(() {
      _saving = true;
      _failed = false;
    });

    final repository = ref.read(peopleRepositoryProvider);
    // The merge decision needs the named list; if it is still loading, wait
    // for it rather than label a duplicate under a name someone already has.
    List<NamedPerson> people;
    try {
      people = await ref.read(namedPeopleProvider.future);
    } catch (_) {
      people = const <NamedPerson>[];
    }
    if (!mounted) return;
    final intent = namingIntentFor(typed, people);
    if (intent == null) {
      setState(() => _saving = false);
      return;
    }

    try {
      switch (intent) {
        case CreatePersonIntent(name: final name):
          await repository.labelPerson(widget.cluster.clusterId, name);
        case MergeIntoPersonIntent(person: final person):
          await repository.mergePeople(
            sourceClusterId: widget.cluster.clusterId,
            targetClusterId: person.clusterId,
          );
      }
    } on PersonGoneException {
      final gone = await _groupIsGone();
      if (!mounted) return;
      _refreshLists();
      if (gone) {
        _close(context.t('mobile_name_gone'));
      } else {
        _fail();
      }
      return;
    } catch (_) {
      if (!mounted) return;
      _fail();
      return;
    }
    if (!mounted) return;
    final message = switch (intent) {
      CreatePersonIntent(name: final name) => context.t('mobile_name_done', {
        'name': name,
      }),
      MergeIntoPersonIntent(person: final person) => context.t(
        'mobile_name_merged',
        {'name': person.name},
      ),
    };
    _refreshLists();
    _close(message);
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(clusterDetailProvider(widget.cluster.clusterId));
    if (detail.error is PersonGoneException) _closeGone();

    final colors = context.colors;
    final people =
        ref.watch(namedPeopleProvider).value ?? const <NamedPerson>[];
    final intent = namingIntentFor(_name.text, people);
    final canSave = intent != null && !_saving;
    final bottom = widget.wide
        ? 16.0
        : 12 +
              MediaQuery.viewPaddingOf(context).bottom +
              MediaQuery.viewInsetsOf(context).bottom;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
          child: SizedBox(
            height: LumemorMetrics.topBarHeight,
            child: Row(
              children: [
                LumemorBarTextButton(
                  label: context.t('mobile_select_cancel'),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: Text(
                    context.t('mobile_name_title'),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LumemorType.compactTitle.copyWith(
                      color: colors.text,
                    ),
                  ),
                ),
                LumemorBarTextButton(
                  label: context.t(
                    _saving ? 'mobile_name_saving' : 'mobile_name_save',
                  ),
                  onPressed: canSave ? _save : null,
                ),
              ],
            ),
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: bottom),
            child: _Content(
              cluster: widget.cluster,
              detail: detail.value,
              intent: intent,
              people: people,
              name: _name,
              saving: _saving,
              failed: _failed,
              onChanged: (_) => setState(() => _failed = false),
              onChip: (person) {
                _name.text = person.name;
                _name.selection = TextSelection.collapsed(
                  offset: person.name.length,
                );
                setState(() => _failed = false);
              },
              onRetry: canSave ? _save : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({
    required this.cluster,
    required this.detail,
    required this.intent,
    required this.people,
    required this.name,
    required this.saving,
    required this.failed,
    required this.onChanged,
    required this.onChip,
    required this.onRetry,
  });

  final UnnamedCluster cluster;
  final ClusterDetail? detail;
  final NamingIntent? intent;
  final List<NamedPerson> people;
  final TextEditingController name;
  final bool saving;
  final bool failed;
  final ValueChanged<String> onChanged;
  final ValueChanged<NamedPerson> onChip;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final headers = ref.watch(thumbnailHeadersProvider);
    final detail = this.detail;
    final years = detail?.yearSpan;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
          child: Text(
            detail == null
                ? context.t('people_face_count', {'count': cluster.faceCount})
                : years == null
                ? context.t('mobile_unnamed_group', {'n': detail.photoCount})
                : context.t('mobile_name_meta', {
                    'n': detail.photoCount,
                    'years': years,
                  }),
            style: LumemorType.caption.copyWith(
              fontSize: 13,
              color: colors.textSoft,
            ),
          ),
        ),
        if (detail != null && detail.faces.isNotEmpty)
          SizedBox(
            height: LumemorMetrics.faceStripCircle + 12,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: detail.faces.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final face = detail.faces[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: LumemorFaceAvatar(
                    seed: face.id,
                    imageHeaders: headers,
                    url: face.thumbnailUrl,
                    size: LumemorMetrics.faceStripCircle,
                  ),
                );
              },
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
          child: Text(
            context.t('mobile_name_field'),
            style: LumemorType.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textFaint,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: name,
            autofocus: true,
            enabled: !saving,
            onChanged: onChanged,
            onSubmitted: (_) {
              if (onRetry != null) onRetry!();
            },
            textInputAction: TextInputAction.done,
            style: TextStyle(
              fontFamily: LumemorType.bodyFamily,
              fontSize: 16,
              color: colors.text,
            ),
            cursorColor: colors.accent,
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: colors.card,
              hintText: context.t('mobile_name_placeholder'),
              hintStyle: TextStyle(
                fontFamily: LumemorType.bodyFamily,
                fontSize: 16,
                color: colors.textFaint,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(LumemorRadii.control),
                borderSide: BorderSide(color: colors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(LumemorRadii.control),
                borderSide: BorderSide(color: colors.accent),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(LumemorRadii.control),
                borderSide: BorderSide(color: colors.border),
              ),
            ),
          ),
        ),
        if (intent case MergeIntoPersonIntent(person: final person))
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Semantics(
              liveRegion: true,
              child: Text(
                context.t('mobile_name_merge', {'name': person.name}),
                style: LumemorType.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.accent,
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            context.t('mobile_name_hint'),
            style: LumemorType.caption.copyWith(color: colors.textFaint),
          ),
        ),
        if (people.isNotEmpty)
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: people.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final person = people[index];
                final selected =
                    name.text.trim().toLowerCase() ==
                    person.name.trim().toLowerCase();
                return _NameChip(
                  label: person.name,
                  selected: selected,
                  onTap: saving ? null : () => onChip(person),
                );
              },
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            context.t('mobile_name_note'),
            style: LumemorType.caption.copyWith(
              fontSize: 11.5,
              color: colors.textFaint,
            ),
          ),
        ),
        if (failed)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.t('internal'),
                    style: LumemorType.caption.copyWith(
                      color: colors.dangerText,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onRetry,
                  child: Text(context.t('action_retry')),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// One existing person: tapping it fills the field with their name, and the
/// save then merges the group into them.
class _NameChip extends StatelessWidget {
  const _NameChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.accentSoft : colors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LumemorRadii.pill),
          side: BorderSide(color: selected ? colors.accentSoft : colors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: LumemorMetrics.tapTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            child: Text(
              label,
              style: LumemorType.barAction.copyWith(
                color: selected ? colors.accentSoftText : colors.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
