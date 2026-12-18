import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_repository.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import '../places_models.dart';
import '../places_repository.dart';
import '../places_search.dart';
import 'place_widgets.dart';

/// P01 Places to Visit: search at the top (results replace the page while
/// typing), then the Makkah and Madinah cards, the offline map and GPS.
class PlacesHomeScreen extends StatefulWidget {
  const PlacesHomeScreen({super.key});

  @override
  State<PlacesHomeScreen> createState() => _PlacesHomeScreenState();
}

class _PlacesHomeScreenState extends State<PlacesHomeScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return PlacesBuilder(
      builder: (context, data, content) {
        final AppLocalizations l10n = context.l10n;
        final bool searching = _query.trim().isNotEmpty;
        final List<Place> results = searching
            ? [
                for (final Place p in data.places)
                  if (placeMatches(p, _query) ||
                      (placeTextVisible(p, content.policy) &&
                          textMatchesAll(p.summary.values.values, _query)))
                    p,
              ]
            : const [];
        return AppScrollPage(
          screenId: 'P01',
          title: l10n.placesTitle,
          children: [
            // The intro card gives way to results while searching.
            if (!searching)
              PageHero(
                icon: AppIcons.location,
                text: l10n.pageHeroBody('places'),
              ),
            AppSearchField(
              key: const ValueKey('places-search'),
              hint: l10n.placesSearchHint,
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: AppSpacing.md),
            if (searching) ...[
              if (results.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Text(
                    l10n.placesNoResults,
                    key: const ValueKey('places-empty'),
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final Place p in results) ...[
                PlaceCard(place: p, content: content, fix: null, query: _query),
                const ListGap(),
              ],
            ] else ...[
              SectionHeader(title: l10n.placesCitiesSection),
              for (final PlaceCity city in PlaceCity.values) ...[
                _CityCard(city: city, data: data, content: content),
                const ListGap(),
              ],
              const SizedBox(height: AppSpacing.md),
              SectionHeader(title: l10n.placesToolsSection),
              AppListCard(
                key: const ValueKey('places-tool-location'),
                leading: const _IconBadge(Icons.my_location),
                title: l10n.locationTitle,
                onTap: () => context.push(AppRoutes.placesLocation),
              ),
            ],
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
    final int count = data.places.where((p) => p.city == city).length;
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
                        l10n.placesCityCount(count.toString()),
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
