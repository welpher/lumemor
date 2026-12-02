import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../backup/backup_page.dart';
import '../core/i18n.dart';
import '../repository/timeline_models.dart';
import '../repository/timeline_repository.dart';
import '../search/search_page.dart';
import '../shell/top_bar.dart';

/// The timeline's top-bar actions (§7.3): search on the left, the backup
/// entry as the rightmost key.
///
/// One widget for both containers: the phone sets it in the top bar, the
/// tablet's tab strip sets it at the strip's right (§7.17). The keys, their
/// order, their names and what they open are therefore the same at every
/// width by construction, not by two copies agreeing.
class LumemorTimelineActions extends ConsumerWidget {
  const LumemorTimelineActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(timelineProvider).value;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LumemorIconButton(
          icon: Icons.search_rounded,
          semanticLabel: context.t('nav_search'),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  LumemorSearchPage(backLabel: context.t('search_back')),
            ),
          ),
        ),
        LumemorBackupEntry(
          phase: data?.backup.phase ?? BackupPhase.done,
          failedCount: data?.backup.failedCount ?? 0,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  LumemorBackupPage(backLabel: context.t('search_back')),
            ),
          ),
        ),
      ],
    );
  }
}
