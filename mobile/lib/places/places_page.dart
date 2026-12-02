import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n.dart';
import '../core/session.dart';
import '../core/tokens.dart';
import '../repository/places_models.dart';
import '../repository/places_repository.dart';
import '../shell/pushed_page.dart';
import '../shell/state_view.dart';
import '../shell/top_bar.dart';
import 'city_row.dart';
import 'heat_map.dart';
import 'map_tiles.dart';
import 'place_page.dart';

/// The places surface (§7.11): the heat map over the city timeline, and the
/// same cities as a plain list when the top bar's key switches faces.
///
/// The map is NOT clickable and opens no panel: there are no objects on it.
/// The photos and the numbers are the rows below, and a row pushes that city's
/// wall. The icon in the top bar flips to the list -- a reading that does not
/// depend on a map engine, which is also why the tile degradation line belongs
/// to the map face only.
class LumemorPlacesPage extends ConsumerStatefulWidget {
  const LumemorPlacesPage({super.key, this.backLabel});

  final String? backLabel;

  @override
  ConsumerState<LumemorPlacesPage> createState() => _LumemorPlacesPageState();
}

class _LumemorPlacesPageState extends ConsumerState<LumemorPlacesPage> {
  bool _showList = false;

  void _openCity(PlaceCity city) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LumemorPlacePage(city: city)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(placeCitiesProvider(context.i18n.locale));
    return LumemorPushedPage(
      title: context.t('nav_places'),
      backLabel: widget.backLabel,
      actions: [
        LumemorIconButton(
          icon: _showList
              ? Icons.map_outlined
              : Icons.format_list_bulleted_rounded,
          semanticLabel: _showList
              ? context.t('mobile_places_map')
              : context.t('mobile_places_list'),
          onPressed: () => setState(() => _showList = !_showList),
        ),
      ],
      child: async.when(
        loading: () =>
            LumemorStateView.loading(body: context.t('places_loading')),
        error: (error, stack) => LumemorStateView.error(
          body: context.t('internal'),
          action: TextButton(
            onPressed: () =>
                ref.invalidate(placeCitiesProvider(context.i18n.locale)),
            child: Text(context.t('action_retry')),
          ),
        ),
        data: (cities) => cities.isEmpty
            ? LumemorStateView.empty(
                icon: Icons.place_outlined,
                title: context.t('places_empty_title'),
                body: context.t('places_empty_body'),
              )
            : _content(context, cities),
      ),
    );
  }

  Widget _content(BuildContext context, List<PlaceCity> cities) {
    final colors = context.colors;
    final headers = ref.watch(thumbnailHeadersProvider);
    final overview = PlacesOverview.of(cities);
    final screen = MediaQuery.sizeOf(context).height;
    final tiles = ref.watch(mapTilesProvider);
    final heatHeight = (screen * LumemorMetrics.placesHeatHeight).clamp(
      220.0,
      380.0,
    );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Text(
              context.t('places_map_summary', {
                'cities': overview.cities,
                'photos': overview.photos,
                'countries': overview.countries,
              }),
              style: LumemorType.caption.copyWith(
                fontSize: 13,
                color: colors.textSoft,
              ),
            ),
          ),
        ),
        if (!_showList)
          SliverToBoxAdapter(
            child: SizedBox(
              height: heatHeight,
              child: Stack(
                children: [
                  Positioned.fill(child: LumemorHeatMap(cities: cities)),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.card.withValues(alpha: .85),
                        borderRadius: BorderRadius.circular(LumemorRadii.pill),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        child: Text(
                          context.t('places_bar_count', {
                            'count': overview.cities,
                          }),
                          style: LumemorType.caption.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: colors.textSoft,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (!_showList && tiles == MapTilesState.unavailable)
          const SliverToBoxAdapter(child: _TilesUnavailableLine()),
        SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final city = cities[index];
            return LumemorCityRow(
              key: ValueKey(city.placeId),
              city: city,
              imageHeaders: headers,
              onTap: () => _openCity(city),
            );
          }, childCount: cities.length),
        ),
        const SliverToBoxAdapter(
          child: SizedBox(height: LumemorMetrics.contentBottomSpace),
        ),
      ],
    );
  }
}

/// The honest degradation line (§7.11): the base layer is missing, the heat is
/// not. It sits under the map it explains, and never on the list face -- that
/// reading needs no tiles at all.
class _TilesUnavailableLine extends StatelessWidget {
  const _TilesUnavailableLine();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              Icons.layers_clear_rounded,
              size: 15,
              color: colors.textFaint,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              context.t('mobile_map_tiles_unavailable'),
              style: LumemorType.caption.copyWith(color: colors.textSoft),
            ),
          ),
        ],
      ),
    );
  }
}
