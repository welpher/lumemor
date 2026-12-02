import 'package:material_ui/material_ui.dart';

import '../core/i18n.dart';
import '../core/tokens.dart';
import '../repository/places_models.dart';
import '../timeline/gradients.dart';

/// One city's facts as one line: the country and capture span the contract
/// carries, then the caller's photo count. The row, the two-pane list and the
/// city detail all print the same sentence.
String lumemorCityMeta(BuildContext context, PlaceCity city) {
  final span = city.yearFrom == city.yearTo
      ? '${city.yearFrom}'
      : context.t('places_year_range', {
          'from': city.yearFrom,
          'to': city.yearTo,
        });
  return [
    context.t('places_card_span', {'country': city.country, 'years': span}),
    context.t('places_photo_count', {'count': city.assetCount}),
  ].join(' · ');
}

/// One city of the places timeline (§7.11): a 2×2 mosaic of the place's own
/// cover candidates, the name, and the facts the contract carries -- the
/// country code, the capture span and the caller's photo count.
///
/// The whole row is the target (it pushes the city detail); the mosaic itself
/// is not a carousel and never a popover.
class LumemorCityRow extends StatelessWidget {
  const LumemorCityRow({
    super.key,
    required this.city,
    required this.imageHeaders,
    required this.onTap,
  });

  final PlaceCity city;
  final Map<String, String> imageHeaders;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            LumemorCityMosaic(city: city, headers: imageHeaders),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    city.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: LumemorType.bodyFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colors.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    lumemorCityMeta(context, city),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LumemorType.caption.copyWith(
                      fontSize: 12,
                      color: colors.textFaint,
                    ),
                  ),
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
    );
  }
}

/// The 2×2 cover mosaic: four of the place's own frames, the gradient
/// stand-in where a cover is absent.
class LumemorCityMosaic extends StatelessWidget {
  const LumemorCityMosaic({
    super.key,
    required this.city,
    required this.headers,
  });

  final PlaceCity city;
  final Map<String, String> headers;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const size = LumemorMetrics.placeMosaicSize;
    final cell = (size - LumemorMetrics.placeMosaicGap) / 2;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          children: [
            for (var index = 0; index < 4; index++)
              Positioned(
                left: (index % 2) * (cell + LumemorMetrics.placeMosaicGap),
                top: (index ~/ 2) * (cell + LumemorMetrics.placeMosaicGap),
                width: cell,
                height: cell,
                child: ColoredBox(
                  color: colors.accentSoft.withValues(alpha: .5),
                  child:
                      index < city.coverUrls.length &&
                          city.coverUrls[index] != null
                      ? Image.network(
                          city.coverUrls[index]!,
                          headers: headers,
                          fit: BoxFit.cover,
                          cacheWidth: 120,
                          frameBuilder: (context, child, frame, wasSync) =>
                              frame == null && !wasSync
                              ? DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: placeholderGradientFor(
                                      '${city.placeId}-$index',
                                    ),
                                  ),
                                )
                              : child,
                          errorBuilder: (context, error, stack) => DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: placeholderGradientFor(
                                '${city.placeId}-$index',
                              ),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
