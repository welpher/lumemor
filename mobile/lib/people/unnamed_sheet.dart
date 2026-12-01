import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/session.dart';
import '../core/tokens.dart';
import '../repository/people_models.dart';
import '../repository/people_repository.dart';
import '../shell/bottom_sheet.dart';
import '../shell/state_view.dart';
import 'face_avatar.dart';

/// The unnamed groups (§7.6): one row = one person's faces. The row carries
/// the group's crop, its photo count and the years it shows up in; tapping it
/// closes this list and hands the group back, so the page underneath can open
/// the naming layer over itself (§7.19: a layer, not a route).
Future<UnnamedCluster?> showUnnamedPeopleSheet(BuildContext context) {
  return showLumemorSheet<UnnamedCluster>(
    context,
    title: context.t('mobile_unnamed_title'),
    child: const _UnnamedPeopleBody(),
  );
}

class _UnnamedPeopleBody extends ConsumerWidget {
  const _UnnamedPeopleBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unnamed = ref.watch(unnamedPeopleProvider);
    final page = unnamed.value;

    if (page == null && unnamed.isLoading) {
      return LumemorStateView.loading(
        body: context.t('people_unnamed_loading'),
      );
    }
    if (page == null && unnamed.hasError) {
      return LumemorStateView.error(
        body: context.t('internal'),
        action: TextButton(
          onPressed: () => ref.invalidate(unnamedPeopleProvider),
          child: Text(context.t('action_retry')),
        ),
      );
    }
    if (page == null || page.items.isEmpty) {
      return LumemorStateView.empty(
        icon: Icons.face_retouching_natural_outlined,
        title: context.t('people_unnamed_empty_title'),
        body: context.t('people_unnamed_empty'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: Text(
            context.t('people_unnamed_count', {'count': page.totalCount}),
            style: LumemorType.caption.copyWith(
              color: context.colors.textFaint,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            context.t('mobile_unnamed_note'),
            style: LumemorType.caption.copyWith(
              color: context.colors.textFaint,
            ),
          ),
        ),
        for (final cluster in page.items)
          _UnnamedRow(key: ValueKey(cluster.clusterId), cluster: cluster),
      ],
    );
  }
}

/// One group's row. The list contract carries the face count and the crop but
/// not the photo count or the years, so those two come from the cluster
/// detail (one request per row, cached by the provider); until it lands the
/// row shows the list's own face count, which is still an honest number.
class _UnnamedRow extends ConsumerWidget {
  const _UnnamedRow({super.key, required this.cluster});

  final UnnamedCluster cluster;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final details = ref.watch(clusterDetailProvider(cluster.clusterId));
    final detail = details.value;
    final main = detail == null
        ? context.t('people_face_count', {'count': cluster.faceCount})
        : context.t('mobile_unnamed_group', {'n': detail.photoCount});
    final years = detail?.yearSpan;

    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => Navigator.of(context).pop(cluster),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: LumemorMetrics.rowAvatar + 8,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  LumemorFaceAvatar(
                    seed: cluster.clusterId,
                    imageHeaders: ref.watch(thumbnailHeadersProvider),
                    url: cluster.thumbnailUrl,
                    size: LumemorMetrics.rowAvatar,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          main,
                          style: LumemorType.barAction.copyWith(
                            color: colors.text,
                          ),
                        ),
                        if (years != null) ...[
                          const SizedBox(height: 1),
                          Text(
                            context.t('mobile_unnamed_years', {'years': years}),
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
                    size: 18,
                    color: colors.textFaint,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
