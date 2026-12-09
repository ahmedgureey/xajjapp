import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import '../location_service.dart';
import '../places_controller.dart';
import '../places_models.dart';
import 'offline_map.dart';
import 'place_widgets.dart';
import 'places_browse_screen.dart' show PlaceMiniCard;

/// Centre of each bundled area (a landmark inside its extract).
const Map<String, GeoPoint> _areaCenters = {
  'makkah': GeoPoint(21.4225, 39.8262),
  'mina': GeoPoint(21.4133, 39.8933),
  'muzdalifah': GeoPoint(21.3833, 39.9361),
  'arafat': GeoPoint(21.3549, 39.9841),
  'madinah': GeoPoint(24.4672, 39.6112),
};

/// P07 Offline map of Makkah, Mina, Muzdalifah, Arafat or Madinah:
/// streets from OpenStreetMap, place and service markers, the user's
/// position and accuracy circle. Works with no network.
class PlacesMapScreen extends StatefulWidget {
  const PlacesMapScreen({super.key, this.area, this.focus});

  final String? area;

  /// Place id, `svc:<service id>` or `hotel` to centre on and select.
  final String? focus;

  @override
  State<PlacesMapScreen> createState() => _PlacesMapScreenState();
}

class _PlacesMapScreenState extends State<PlacesMapScreen> {
  late String _area = _areaCenters.containsKey(widget.area)
      ? widget.area!
      : 'makkah';
  late final String _initialArea = _area;
  late String? _selected = widget.focus;
  bool _showServices = false;
  ServiceType? _serviceType;

  @override
  void initState() {
    super.initState();
    if (widget.focus?.startsWith('svc:') ?? false) _showServices = true;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    final AppServices app = AppScope.of(context);
    return PlacesBuilder(
      builder: (context, data, content) => LocationScope(
        builder: (context, location) {
          final LocationFix? fix = location.fix;
          final PlaceCity city = _area == 'madinah'
              ? PlaceCity.madinah
              : PlaceCity.makkah;
          final SavedHotel? hotel = app.places.hotel;
          final List<MapPin> pins = [
            for (final Place p in data.places)
              if (p.city == city) placePin(p, locale),
            if (_showServices)
              for (final ServicePoint s in data.services)
                if (s.area == _area &&
                    (_serviceType == null || s.type == _serviceType))
                  servicePin(s, l10n.serviceName(s, locale)),
            if (hotel != null)
              MapPin(
                id: 'hotel',
                point: hotel.point,
                icon: Icons.hotel,
                label: hotel.name,
                gold: true,
              ),
          ];
          final MapPin? focusPin = pins
              .where(
                (p) => p.id == widget.focus || 'svc:${p.id}' == widget.focus,
              )
              .firstOrNull;
          final bool focusHere = focusPin != null && _area == _initialArea;
          final GeoPoint center = focusHere
              ? focusPin.point
              : _areaCenters[_area]!;
          final String? selId = _selected?.replaceFirst('svc:', '');
          final Place? selPlace = selId == null ? null : data.place(selId);
          final ServicePoint? selService = selId == null
              ? null
              : data.service(selId);
          final bool outside =
              fix != null && !_nearArea(fix.point, _areaCenters[_area]!);

          return Scaffold(
            key: const ValueKey('screen-P07'),
            appBar: AppTopBar(title: l10n.mapTitle),
            body: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.sm,
                      AppSpacing.xs,
                      AppSpacing.sm,
                      0,
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: FilterChips(
                        keyPrefix: 'map-area',
                        ids: _areaCenters.keys.toList(),
                        selected: _area,
                        labelOf: l10n.mapAreaName,
                        onSelected: (a) => setState(() {
                          _area = a;
                          _selected = null;
                        }),
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    child: Row(
                      children: [
                        FilterChip(
                          key: const ValueKey('map-services-toggle'),
                          avatar: const Icon(
                            Icons.local_hospital_outlined,
                            size: 18,
                          ),
                          label: Text(l10n.mapShowServices),
                          selected: _showServices,
                          onSelected: (v) => setState(() => _showServices = v),
                        ),
                        if (_showServices)
                          for (final ServiceType t in ServiceType.values)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: AppSpacing.xxs,
                              ),
                              child: ChoiceChip(
                                key: ValueKey('map-svc-${t.wire}'),
                                avatar: Icon(serviceIcon(t), size: 18),
                                label: Text(l10n.serviceType(t.wire)),
                                selected: _serviceType == t,
                                onSelected: (v) =>
                                    setState(() => _serviceType = v ? t : null),
                              ),
                            ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: OfflineMap(
                      key: ValueKey('offline-map-$_area'),
                      areas: [_area],
                      pins: pins,
                      center: center,
                      zoom: focusHere ? 16 : 14,
                      fix: fix,
                      selectedId: selId,
                      onPinTap: (pin) => setState(() => _selected = pin.id),
                    ),
                  ),
                  // At most a third of the height, so the map stays usable
                  // with large text.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height / 3,
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (selPlace != null)
                            PlaceMiniCard(place: selPlace, fix: fix)
                          else if (selService != null)
                            _ServiceMiniCard(service: selService, fix: fix)
                          else if (_selected == 'hotel' && hotel != null)
                            AppListCard(
                              key: const ValueKey('map-hotel-card'),
                              leading: const Icon(Icons.hotel),
                              title: hotel.name,
                              onTap: () => context.push(
                                AppRoutes.placeDirections('hotel'),
                              ),
                            ),
                          if (outside) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              l10n.mapOutsideArea,
                              key: const ValueKey('map-outside'),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.mapOfflineWarning,
                            key: const ValueKey('map-warning'),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Rough "inside this area" test (about 15 km), good enough to tell a
  /// pilgrim their position is off this map.
  bool _nearArea(GeoPoint p, GeoPoint c) =>
      (p.lat - c.lat).abs() < 0.14 && (p.lng - c.lng).abs() < 0.15;
}

class _ServiceMiniCard extends StatelessWidget {
  const _ServiceMiniCard({required this.service, required this.fix});

  final ServicePoint service;
  final LocationFix? fix;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    return AppSurface(
      key: ValueKey('service-mini-${service.id}'),
      child: Row(
        children: [
          Icon(serviceIcon(service.type), color: context.palette.goldText),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.serviceName(service, locale),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(l10n.serviceType(service.type.wire)),
                DistanceLabel(target: service.point, fix: fix),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.placesDirections,
            onPressed: () =>
                context.push(AppRoutes.placeDirections('svc:${service.id}')),
            icon: const Icon(Icons.explore_outlined),
          ),
        ],
      ),
    );
  }
}
