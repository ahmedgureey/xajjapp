import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../location_service.dart';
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
/// streets from OpenStreetMap, place markers, the user's
/// position and accuracy circle. Works with no network.
class PlacesMapScreen extends StatefulWidget {
  const PlacesMapScreen({super.key, this.area, this.focus});

  final String? area;

  /// Place id to centre on and select.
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

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    return PlacesBuilder(
      builder: (context, data, content) => LocationScope(
        builder: (context, location) {
          final LocationFix? fix = location.fix;
          final PlaceCity city = _area == 'madinah'
              ? PlaceCity.madinah
              : PlaceCity.makkah;
          final List<MapPin> pins = [
            for (final Place p in data.places)
              if (p.city == city) placePin(p, locale),
          ];
          final MapPin? focusPin = pins
              .where((p) => p.id == widget.focus)
              .firstOrNull;
          final bool focusHere = focusPin != null && _area == _initialArea;
          final GeoPoint center = focusHere
              ? focusPin.point
              : _areaCenters[_area]!;
          final Place? selPlace = _selected == null
              ? null
              : data.place(_selected!);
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
                  Expanded(
                    child: OfflineMap(
                      key: ValueKey('offline-map-$_area'),
                      areas: [_area],
                      pins: pins,
                      center: center,
                      zoom: focusHere ? 16 : 14,
                      fix: fix,
                      selectedId: _selected,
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
                            PlaceMiniCard(place: selPlace, fix: fix),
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
