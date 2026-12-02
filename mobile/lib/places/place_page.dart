import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/session.dart';
import '../core/tokens.dart';
import '../repository/places_models.dart';
import '../repository/places_repository.dart';
import '../shell/photo_wall.dart';
import '../shell/pushed_page.dart';
import '../shell/state_view.dart';
import '../viewer/viewer_page.dart';

/// One city's wall (§7.11's row → detail): the header line the contract can
/// carry (country code, capture span, the caller's count) over the same photo
/// wall the rest of the app uses.
///
/// No actions on the top bar: this is a filtered view, not a container
/// (§7.38's web shape, kept across the media).
class LumemorPlacePage extends ConsumerWidget {
  const LumemorPlacePage({super.key, required this.city});

  final PlaceCity city;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final request = CityWallRequest(
      placeId: city.placeId,
      locale: context.i18n.locale,
    );
    final wall = ref.watch(cityWallProvider(request));
    final headers = ref.watch(thumbnailHeadersProvider);
    final span = city.yearFrom == city.yearTo
        ? '${city.yearFrom}'
        : context.t('places_year_range', {
            'from': city.yearFrom,
            'to': city.yearTo,
          });
    final meta = [
      context.t('places_card_span', {'country': city.country, 'years': span}),
      context.t('places_photo_count', {'count': city.assetCount}),
    ].join(' · ');

    return LumemorPushedPage(
      title: city.name,
      child: wall.when(
        loading: () =>
            LumemorStateView.loading(body: context.t('place_loading')),
        error: (error, stack) => LumemorStateView.error(
          body: context.t('internal'),
          action: TextButton(
            onPressed: () => ref.invalidate(cityWallProvider(request)),
            child: Text(context.t('action_retry')),
          ),
        ),
        data: (assets) => CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      city.name,
                      style: LumemorType.largeTitle.copyWith(
                        color: colors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      meta,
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
                  title: context.t('place_empty_title'),
                  body: context.t('place_empty_body'),
                ),
              )
            else
              lumemorWallSliver(
                context: context,
                assets: assets,
                imageHeaders: headers,
                onTap: (index) => LumemorViewerPage.open(
                  context,
                  assets: assets,
                  index: index,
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
