import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/session.dart';
import '../core/tokens.dart';
import '../repository/people_models.dart';
import '../repository/people_repository.dart';
import '../shell/pushed_page.dart';
import '../shell/state_view.dart';
import '../timeline/photo_tile.dart';
import 'face_avatar.dart';

/// The person detail (§7.6/§7.19): the person's circle and name over their
/// photo wall -- the same tile the timeline uses.
///
/// READ-ONLY BY DESIGN (§7.18): a named person has no avatar picker and no
/// rename on the phone; both live in the web app. The top bar carries the back
/// button and nothing else. The wall's tiles are the timeline's own; the
/// viewer (a tap) and wall selection arrive with later slices, exactly as they
/// do on the timeline, so the tile's gestures are inert here.
class LumemorPersonDetailPage extends ConsumerWidget {
  const LumemorPersonDetailPage({super.key, required this.person});

  final NamedPerson person;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final wall = ref.watch(personWallProvider(person.clusterId));
    final headers = ref.watch(thumbnailHeadersProvider);

    return LumemorPushedPage(
      title: person.name,
      backLabel: context.t('people_back'),
      child: wall.when(
        loading: () =>
            LumemorStateView.loading(body: context.t('people_loading')),
        error: (error, stack) => LumemorStateView.error(
          body: context.t('internal'),
          action: TextButton(
            onPressed: () =>
                ref.invalidate(personWallProvider(person.clusterId)),
            child: Text(context.t('action_retry')),
          ),
        ),
        data: (assets) => CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  children: [
                    LumemorFaceAvatar(
                      seed: person.clusterId,
                      imageHeaders: headers,
                      url: person.thumbnailUrl,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      person.name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: LumemorType.displayFamily,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.t('people_photo_count', {
                        'count': person.photoCount,
                      }),
                      style: LumemorType.caption.copyWith(
                        fontSize: 13,
                        color: colors.textSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (assets.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: LumemorStateView.empty(
                  icon: Icons.photo_library_outlined,
                  title: context.t('people_empty_title'),
                  body: context.t('people_empty'),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: LumemorMetrics.tileEdge,
                ),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: LumemorMetrics.tileColumns,
                    mainAxisSpacing: LumemorMetrics.tileSeam,
                    crossAxisSpacing: LumemorMetrics.tileSeam,
                    childAspectRatio: 1,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final asset = assets[index];
                    return LumemorPhotoTile(
                      key: ValueKey(asset.id),
                      asset: asset,
                      selecting: false,
                      selected: false,
                      imageHeaders: headers,
                      onTap: () {},
                      onLongPress: () {},
                    );
                  }, childCount: assets.length),
                ),
              ),
            const SliverToBoxAdapter(
              child: SizedBox(height: LumemorMetrics.contentBottomSpace),
            ),
          ],
        ),
      ),
    );
  }
}
