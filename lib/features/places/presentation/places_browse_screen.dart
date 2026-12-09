import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_repository.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import '../geo.dart';
import '../location_service.dart';
import '../places_models.dart';
import '../places_repository.dart';
import 'offline_map.dart';
import 'place_widgets.dart';

/// Lower-cases and strips Arabic diacritics and Latin accents marks used
/// in transliteration, so "Qubaa", "quba" and "قُباء" all match.
String normalizeForSearch(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[ً-ٰٟـ]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي')
    .replaceAll(RegExp(r"['’ʿʾ\-]"), '')
    .replaceAll(RegExp('[āáà]'), 'a')
    .replaceAll(RegExp('[īí]'), 'i')
    .replaceAll(RegExp('[ūú]'), 'u');

/// True when [query] matches a name of [place] in any language.
bool placeMatches(Place place, String query) {
  final String q = normalizeForSearch(query.trim());
  if (q.isEmpty) return true;
  return place.names.values.values.any(
    (n) => normalizeForSearch(n).contains(q),
  );
}

/// P02/P03 city lists, P04 categories, P05 search and P08 nearby, with a
/// list/map toggle. Filters: all, the five categories, nearby, saved.
class PlacesBrowseScreen extends StatefulWidget {
  const PlacesBrowseScreen({super.key, this.city, this.category, this.mode});

  final String? city;
  final String? category;

  /// `search` (focus the search field), `nearby` or `saved`.
  final String? mode;

  @override
  State<PlacesBrowseScreen> createState() => _PlacesBrowseScreenState();
}

class _PlacesBrowseScreenState extends State<PlacesBrowseScreen> {
  static const String _all = 'all';
  static const String _nearby = 'nearby';
  static const String _saved = 'saved';
  static const String _services = 'services';

  late String _filter = switch (widget.mode) {
    'nearby' => _nearby,
    'saved' => _saved,
    _ => PlaceCategory.parse(widget.category)?.wire ?? _all,
  };
  String _query = '';
  bool _mapView = false;
  String? _selected;

  PlaceCity? get _city => PlaceCity.parse(widget.city);

  String _screenId() {
    if (widget.mode == 'search') return 'P05';
    if (widget.mode == 'nearby') return 'P08';
    return switch (_city) {
      PlaceCity.makkah => 'P02',
      PlaceCity.madinah => 'P03',
      null => 'P04',
    };
  }

  String _title(AppLocalizations l10n) {
    if (widget.mode == 'search') return l10n.placesSearchTitle;
    if (widget.mode == 'nearby') return l10n.placesNearby;
    final PlaceCity? c = _city;
    return c == null ? l10n.placesCategoriesTitle : l10n.cityName(c);
  }

  List<Place> _filtered(PlacesData data, LocationFix? fix) {
    final AppServices app = AppScope.of(context);
    final List<Place> list = [
      for (final Place p in data.places)
        if ((_city == null || p.city == _city) &&
            placeMatches(p, _query) &&
            switch (_filter) {
              _all || _nearby => true,
              _saved => app.places.isSaved(p.id),
              _ => p.categories.any((c) => c.wire == _filter),
            })
          p,
    ];
    if (_filter == _nearby && fix != null) {
      list.sort(
        (a, b) => Geo.distanceM(
          fix.point,
          a.point,
        ).compareTo(Geo.distanceM(fix.point, b.point)),
      );
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    return PlacesBuilder(
      builder: (context, data, content) => LocationScope(
        builder: (context, location) {
          final LocationFix? fix = location.fix;
          final List<Place> places = _filtered(data, fix);
          final List<String> filters = [
            _all,
            for (final PlaceCategory c in PlaceCategory.values) c.wire,
            _services,
            _nearby,
            _saved,
          ];
          String labelOf(String id) => switch (id) {
            _all => l10n.placesAll,
            _nearby => l10n.placesNearby,
            _saved => l10n.placesSaved,
            _services => l10n.placesCatServices,
            _ => l10n.categoryName(PlaceCategory.parse(id)!),
          };
          final Widget header = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSearchField(
                key: const ValueKey('places-search'),
                hint: l10n.placesSearchHint,
                autofocus: widget.mode == 'search',
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: FilterChips(
                  keyPrefix: 'places-filter',
                  ids: filters,
                  selected: _filter,
                  labelOf: labelOf,
                  onSelected: (id) {
                    if (id == _services) {
                      context.push(AppRoutes.placesServices);
                      return;
                    }
                    setState(() => _filter = id);
                  },
                ),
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
              if (_filter == _nearby || fix != null || _mapView) ...[
                const SizedBox(height: AppSpacing.sm),
                LocationBanner(location: location),
              ],
            ],
          );
          final Widget body = _mapView
              ? _MapBody(
                  places: places,
                  city: _city,
                  fix: fix,
                  selected: _selected,
                  content: content,
                  onSelect: (id) => setState(() => _selected = id),
                  locale: locale,
                )
              : _ListBody(
                  header: header,
                  places: places,
                  content: content,
                  fix: fix,
                  emptyText: _filter == _saved
                      ? l10n.placesEmptySaved
                      : l10n.placesNoResults,
                  showNearbyHint: _filter == _nearby && fix == null,
                );
          return Scaffold(
            key: ValueKey('screen-${_screenId()}'),
            appBar: AppTopBar(title: _title(l10n)),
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
                            Expanded(child: body),
                          ],
                        )
                      : body,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ListBody extends StatelessWidget {
  const _ListBody({
    required this.header,
    required this.places,
    required this.content,
    required this.fix,
    required this.emptyText,
    required this.showNearbyHint,
  });

  final Widget header;
  final List<Place> places;
  final ContentSnapshot content;
  final LocationFix? fix;
  final String emptyText;
  final bool showNearbyHint;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return ListView(
      key: const ValueKey('places-list'),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screen,
        AppSpacing.xs,
        AppSpacing.screen,
        AppSpacing.xl,
      ),
      children: [
        header,
        const SizedBox(height: AppSpacing.sm),
        if (showNearbyHint) ...[
          InfoNote(text: l10n.directionsNeedLocation),
          const ListGap(),
        ],
        if (places.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text(
              emptyText,
              key: const ValueKey('places-empty'),
              textAlign: TextAlign.center,
            ),
          ),
        for (final Place p in places) ...[
          PlaceCard(place: p, content: content, fix: fix),
          const ListGap(),
        ],
        if (fix != null && places.isNotEmpty)
          InfoNote(text: l10n.placesStraightLineNote),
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
    required this.content,
    required this.onSelect,
    required this.locale,
  });

  final List<Place> places;
  final PlaceCity? city;
  final LocationFix? fix;
  final String? selected;
  final ContentSnapshot content;
  final ValueChanged<String> onSelect;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final Place? sel = places.where((p) => p.id == selected).firstOrNull;
    final GeoPoint center = switch (city) {
      PlaceCity.madinah => const GeoPoint(24.4672, 39.6112),
      _ => const GeoPoint(21.4225, 39.8262),
    };
    return Column(
      children: [
        Expanded(
          child: OfflineMap(
            key: ValueKey('places-map-${city?.wire}'),
            areas: areasFor(city ?? PlaceCity.makkah),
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
      child: Row(
        children: [
          ClipRRect(
            borderRadius: AppRadius.mdAll,
            child: SizedBox(
              width: 64,
              height: 64,
              child: PlaceImageView(
                place: place,
                height: 64,
                radius: AppRadius.mdAll,
              ),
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
            tooltip: l10n.placesDirections,
            onPressed: () => context.push(AppRoutes.placeDirections(place.id)),
            icon: const Icon(Icons.explore_outlined),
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
