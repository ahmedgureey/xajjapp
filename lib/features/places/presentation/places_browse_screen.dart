import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_repository.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import '../location_service.dart';
import '../places_models.dart';
import 'offline_map.dart';
import 'place_widgets.dart';

/// P02 Makkah places and P03 Madinah places. The two chips switch between
/// the cities; the toggle shows the list or the offline map.
class PlacesBrowseScreen extends StatefulWidget {
  const PlacesBrowseScreen({super.key, this.city});

  final String? city;

  @override
  State<PlacesBrowseScreen> createState() => _PlacesBrowseScreenState();
}

class _PlacesBrowseScreenState extends State<PlacesBrowseScreen> {
  late PlaceCity _city = PlaceCity.parse(widget.city) ?? PlaceCity.makkah;
  bool _mapView = false;
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    return PlacesBuilder(
      builder: (context, data, content) => LocationScope(
        builder: (context, location) {
          final LocationFix? fix = location.fix;
          final List<Place> places = [
            for (final Place p in data.places)
              if (p.city == _city) p,
          ];
          final Widget header = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilterChips(
                keyPrefix: 'places-city',
                ids: [for (final PlaceCity c in PlaceCity.values) c.wire],
                selected: _city.wire,
                labelOf: (id) => PlaceCity.parse(id) == PlaceCity.madinah
                    ? l10n.placesCityFilterMadinah
                    : l10n.placesCityFilterMakkah,
                onSelected: (id) => setState(() {
                  _city = PlaceCity.parse(id)!;
                  _selected = null;
                }),
              ),
              const SizedBox(height: AppSpacing.sm),
              SegmentedButton<bool>(
                key: const ValueKey('places-view-toggle'),
                segments: [
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.view_list_outlined),
                    label: Text(l10n.placesListView),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.map_outlined),
                    label: Text(l10n.placesMapView),
                  ),
                ],
                selected: {_mapView},
                onSelectionChanged: (s) => setState(() => _mapView = s.first),
              ),
              if (_mapView) ...[
                const SizedBox(height: AppSpacing.sm),
                LocationBanner(location: location),
              ],
            ],
          );
          return Scaffold(
            key: ValueKey(
              'screen-${_city == PlaceCity.makkah ? 'P02' : 'P03'}',
            ),
            appBar: AppTopBar(title: l10n.cityName(_city)),
            body: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.maxContentWidth,
                  ),
                  // List: the header scrolls with the cards (large text
                  // fits). Map: the header scrolls in at most 40% of the
                  // height and the map takes the rest.
                  child: _mapView
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight:
                                    MediaQuery.sizeOf(context).height * 0.4,
                              ),
                              child: SingleChildScrollView(
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                  AppSpacing.screen,
                                  AppSpacing.xs,
                                  AppSpacing.screen,
                                  AppSpacing.sm,
                                ),
                                child: header,
                              ),
                            ),
                            Expanded(
                              child: _MapBody(
                                places: places,
                                city: _city,
                                fix: fix,
                                selected: _selected,
                                onSelect: (id) =>
                                    setState(() => _selected = id),
                                locale: locale,
                              ),
                            ),
                          ],
                        )
                      : PlaceList(
                          header: header,
                          places: places,
                          content: content,
                          fix: fix,
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Scrolling list of place cards with an optional header on top.
class PlaceList extends StatelessWidget {
  const PlaceList({
    super.key,
    required this.places,
    required this.content,
    required this.fix,
    this.header,
  });

  final Widget? header;
  final List<Place> places;
  final ContentSnapshot content;
  final LocationFix? fix;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey('places-list'),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screen,
        AppSpacing.xs,
        AppSpacing.screen,
        AppSpacing.xl,
      ),
      children: [
        if (header != null) ...[header!, const SizedBox(height: AppSpacing.sm)],
        if (places.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text(
              context.l10n.placesNoResults,
              key: const ValueKey('places-empty'),
              textAlign: TextAlign.center,
            ),
          ),
        for (final Place p in places) ...[
          PlaceCard(place: p, content: content, fix: fix),
          const ListGap(),
        ],
      ],
    );
  }
}

class _MapBody extends StatelessWidget {
  const _MapBody({
    required this.places,
    required this.city,
    required this.fix,
    required this.selected,
    required this.onSelect,
    required this.locale,
  });

  final List<Place> places;
  final PlaceCity city;
  final LocationFix? fix;
  final String? selected;
  final ValueChanged<String> onSelect;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final Place? sel = places.where((p) => p.id == selected).firstOrNull;
    final GeoPoint center = switch (city) {
      PlaceCity.madinah => const GeoPoint(24.4672, 39.6112),
      PlaceCity.makkah => const GeoPoint(21.4225, 39.8262),
    };
    return Column(
      children: [
        Expanded(
          child: OfflineMap(
            key: ValueKey('places-map-${city.wire}'),
            areas: areasFor(city),
            pins: [for (final Place p in places) placePin(p, locale)],
            center: center,
            zoom: 13,
            fix: fix,
            selectedId: selected,
            onPinTap: (pin) => onSelect(pin.id),
          ),
        ),
        if (sel != null)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: PlaceMiniCard(place: sel, fix: fix),
          ),
      ],
    );
  }
}

/// Compact card shown under the map for the tapped pin.
class PlaceMiniCard extends StatelessWidget {
  const PlaceMiniCard({super.key, required this.place, required this.fix});

  final Place place;
  final LocationFix? fix;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    return AppSurface(
      key: ValueKey('place-mini-${place.id}'),
      onTap: () => context.push(AppRoutes.place(place.id)),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: PlaceImageView(
              place: place,
              height: 64,
              radius: AppRadius.mdAll,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.name(locale),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                DistanceLabel(target: place.point, fix: fix),
              ],
            ),
          ),
          IconButton(
            key: ValueKey('place-mini-open-${place.id}'),
            tooltip: l10n.placesViewDetails,
            onPressed: () => context.push(AppRoutes.place(place.id)),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
