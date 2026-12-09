import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_repository.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import '../places_models.dart';
import '../places_repository.dart';
import 'place_widgets.dart';

/// P01 Places to Visit: the two city cards, then the maps and tools.
class PlacesHomeScreen extends StatelessWidget {
  const PlacesHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlacesBuilder(
      builder: (context, data, content) {
        final AppLocalizations l10n = context.l10n;
        final List<(String, IconData, String, String)> tools = [
          ('map', Icons.map_outlined, l10n.mapTitle, AppRoutes.placesMap()),
          (
            'services',
            Icons.local_hospital_outlined,
            l10n.placesCatServices,
            AppRoutes.placesServices,
          ),
          (
            'nearby',
            Icons.near_me_outlined,
            l10n.placesNearby,
            AppRoutes.placesNearby,
          ),
          (
            'hotel',
            Icons.hotel_outlined,
            l10n.hotelTitle,
            AppRoutes.placesHotel,
          ),
          (
            'search',
            Icons.search,
            l10n.placesSearchTitle,
            AppRoutes.placesSearch,
          ),
          (
            'categories',
            Icons.category_outlined,
            l10n.placesCategoriesTitle,
            AppRoutes.placesBrowse(),
          ),
          (
            'saved',
            Icons.bookmark_border,
            l10n.placesSaved,
            AppRoutes.placesSaved,
          ),
          (
            'visited',
            Icons.check_circle_outline,
            l10n.placesVisited,
            AppRoutes.placesVisited,
          ),
          (
            'location',
            Icons.my_location,
            l10n.locationTitle,
            AppRoutes.placesLocation,
          ),
        ];
        return AppScrollPage(
          screenId: 'P01',
          title: l10n.placesTitle,
          children: [
            SectionHeader(title: l10n.placesCitiesSection),
            for (final PlaceCity city in PlaceCity.values) ...[
              _CityCard(city: city, data: data, content: content),
              const ListGap(),
            ],
            const SizedBox(height: AppSpacing.md),
            SectionHeader(title: l10n.placesToolsSection),
            for (final (String id, IconData icon, String title, String route)
                in tools) ...[
              AppListCard(
                key: ValueKey('places-tool-$id'),
                leading: _IconBadge(icon),
                title: title,
                onTap: () => context.push(route),
              ),
              const ListGap(),
            ],
            const SizedBox(height: AppSpacing.sm),
            InfoNote(text: l10n.placesStraightLineNote),
          ],
        );
      },
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: p.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: p.onPrimaryContainer),
    );
  }
}

class _CityCard extends StatelessWidget {
  const _CityCard({
    required this.city,
    required this.data,
    required this.content,
  });

  final PlaceCity city;
  final PlacesData data;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final List<Place> places = [
      for (final Place p in data.places)
        if (p.city == city) p,
    ];
    final Place? cover = data.place(
      city == PlaceCity.makkah ? 'masjid_al_haram' : 'masjid_nabawi',
    );
    return AppSurface(
      key: ValueKey('places-city-${city.wire}'),
      padding: EdgeInsets.zero,
      onTap: () => context.push(AppRoutes.placesCity(city.wire)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (cover != null)
            PlaceImageView(
              place: cover,
              height: 140,
              radius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.lg),
              ),
            ),
          Padding(
            padding: AppSpacing.cardPadding,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.cityName(city), style: t.titleLarge),
                      Text(
                        l10n.placesCityCount(places.length.toString()),
                        style: t.bodyMedium!.copyWith(
                          color: context.palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
