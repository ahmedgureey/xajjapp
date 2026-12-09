import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../location_service.dart';
import '../places_models.dart';
import 'place_widgets.dart';

LatLng _ll(GeoPoint p) => LatLng(p.lat, p.lng);

/// A marker on the offline map.
class MapPin {
  const MapPin({
    required this.id,
    required this.point,
    required this.icon,
    required this.label,
    this.gold = false,
  });

  final String id;
  final GeoPoint point;
  final IconData icon;
  final String label;
  final bool gold;
}

/// Offline vector map: roads, street names and outlines drawn from the
/// bundled OpenStreetMap extracts. No tiles and no network.
class OfflineMap extends StatefulWidget {
  const OfflineMap({
    super.key,
    required this.areas,
    required this.pins,
    required this.center,
    this.zoom = 15,
    this.fix,
    this.selectedId,
    this.onPinTap,
    this.controller,
  });

  /// Bundled areas to draw (see PlacesRepository.mapAreas).
  final List<String> areas;
  final List<MapPin> pins;
  final GeoPoint center;
  final double zoom;
  final LocationFix? fix;
  final String? selectedId;
  final ValueChanged<MapPin>? onPinTap;
  final MapController? controller;

  @override
  State<OfflineMap> createState() => _OfflineMapState();
}

class _OfflineMapState extends State<OfflineMap> {
  late final MapController _controller = widget.controller ?? MapController();
  List<MapArea> _loaded = const [];
  late double _zoom = widget.zoom;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load();
  }

  @override
  void didUpdateWidget(OfflineMap old) {
    super.didUpdateWidget(old);
    if (old.areas.join() != widget.areas.join()) _load();
  }

  Future<void> _load() async {
    final repo = AppScope.of(context).placesData;
    final List<MapArea> areas = await Future.wait([
      for (final String a in widget.areas) repo.map(a),
    ]);
    if (mounted) setState(() => _loaded = areas);
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final AppLocalizations l10n = context.l10n;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final String locale = Localizations.localeOf(context).languageCode;
    final String labelLang = locale == 'ar' ? 'ar' : 'en';
    final Color bg = dark ? const Color(0xFF1B2420) : const Color(0xFFF4EFE3);
    final Color road = dark ? const Color(0xFF55615B) : const Color(0xFFFFFFFF);
    final Color roadEdge = dark
        ? const Color(0xFF39433E)
        : const Color(0xFFD9CFBA);
    final Color major = dark
        ? const Color(0xFF8C7A52)
        : const Color(0xFFE8C98A);

    final List<Polygon> polygons = [];
    final List<Polyline> lines = [];
    final List<Marker> labels = [];
    // Street-name candidates: (priority, name, position). Placed after the
    // loop, major roads first, one per screen cell and each name once per
    // neighbourhood, so names never pile up.
    final List<(int, String, LatLng)> candidates = [];
    for (final MapArea a in _loaded) {
      for (final MapFeature f in a.features) {
        final List<LatLng> pts = [for (final GeoPoint g in f.points) _ll(g)];
        if (pts.length < 2) continue;
        if (f.closed && pts.length > 2) {
          final Color fill = switch (f.kind) {
            'mosque' => p.primary.withValues(alpha: 0.28),
            'cemetery' => const Color(0xFF9DB59A).withValues(alpha: 0.45),
            _ => const Color(0xFFA9C79A).withValues(alpha: 0.35),
          };
          polygons.add(
            Polygon(
              points: pts,
              color: fill,
              borderColor: f.kind == 'mosque' ? p.primary : fill,
              borderStrokeWidth: f.kind == 'mosque' ? 1.2 : 0,
            ),
          );
          continue;
        }
        final (double w, Color c) = switch (f.kind) {
          'major' => (5.0, major),
          'medium' => (3.6, road),
          'path' => (1.6, road),
          _ => (2.4, road),
        };
        lines.add(
          Polyline(
            points: pts,
            strokeWidth: w,
            color: c,
            borderStrokeWidth: f.kind == 'path' ? 0 : 0.8,
            borderColor: roadEdge,
          ),
        );
        // Street names at closer zoom; major roads first.
        final String? name =
            f.names[labelLang] ?? f.names[labelLang == 'ar' ? 'en' : 'ar'];
        final bool show =
            name != null &&
            ((f.kind == 'major' && _zoom >= 14.5) ||
                (f.kind == 'medium' && _zoom >= 15.5) ||
                (_zoom >= 16.8));
        if (show) {
          candidates.add((
            switch (f.kind) {
              'major' => 0,
              'medium' => 1,
              _ => 2,
            },
            name,
            pts[pts.length ~/ 2],
          ));
        }
      }
    }

    // A label is ~150 px wide: that many pixels in degrees at this zoom.
    final double cellW = 150 * 360 / (256 * math.pow(2, _zoom));
    final double cellH = cellW / 4;
    final Set<String> usedCells = {};
    final Set<String> usedNames = {};
    candidates.sort((a, b) => a.$1.compareTo(b.$1));
    for (final (int _, String name, LatLng at) in candidates) {
      final String cell =
          '${(at.latitude / cellH).floor()}:${(at.longitude / cellW).floor()}';
      final String near =
          '$name@${(at.latitude / (cellW * 3)).floor()}:${(at.longitude / (cellW * 3)).floor()}';
      if (usedCells.contains(cell) || usedNames.contains(near)) continue;
      usedCells.add(cell);
      usedNames.add(near);
      labels.add(
        Marker(
          point: at,
          width: 140,
          height: 22,
          child: IgnorePointer(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: dark ? const Color(0xFFD8DDD9) : const Color(0xFF4A4238),
                shadows: [Shadow(color: bg, blurRadius: 3)],
              ),
            ),
          ),
        ),
      );
    }

    final List<Marker> pins = [
      for (final MapPin pin in widget.pins)
        Marker(
          key: ValueKey('map-pin-${pin.id}'),
          point: _ll(pin.point),
          width: 48,
          height: 48,
          alignment: Alignment.topCenter,
          child: Semantics(
            button: true,
            label: pin.label,
            child: GestureDetector(
              onTap: () => widget.onPinTap?.call(pin),
              child: _PinIcon(
                icon: pin.icon,
                gold: pin.gold,
                selected: pin.id == widget.selectedId,
              ),
            ),
          ),
        ),
    ];

    final LocationFix? fix = widget.fix;
    return Stack(
      children: [
        FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: _ll(widget.center),
            initialZoom: widget.zoom,
            minZoom: 11,
            maxZoom: 19,
            backgroundColor: bg,
            backgroundGridOptions: null,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            onPositionChanged: (MapCamera cam, bool _) {
              // Rebuild labels only when crossing a label threshold.
              final double z = cam.zoom;
              if ((z - _zoom).abs() >= 0.5) setState(() => _zoom = z);
            },
          ),
          children: [
            PolygonLayer(polygons: polygons),
            PolylineLayer(polylines: lines),
            MarkerLayer(markers: labels),
            if (fix != null)
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: _ll(fix.point),
                    radius: fix.accuracyM,
                    useRadiusInMeter: true,
                    color: const Color(0xFF2F7DE1).withValues(alpha: 0.15),
                    borderColor: const Color(0xFF2F7DE1).withValues(alpha: 0.5),
                    borderStrokeWidth: 1,
                  ),
                  CircleMarker(
                    point: _ll(fix.point),
                    radius: 7,
                    color: const Color(0xFF2F7DE1),
                    borderColor: Colors.white,
                    borderStrokeWidth: 2,
                  ),
                ],
              ),
            MarkerLayer(markers: pins),
          ],
        ),
        PositionedDirectional(
          end: AppSpacing.sm,
          top: AppSpacing.sm,
          child: Column(
            children: [
              _MapButton(
                key: const ValueKey('map-zoom-in'),
                icon: Icons.add,
                label: l10n.mapZoomIn,
                onTap: () => _controller.move(
                  _controller.camera.center,
                  (_controller.camera.zoom + 1).clamp(11, 19),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              _MapButton(
                key: const ValueKey('map-zoom-out'),
                icon: Icons.remove,
                label: l10n.mapZoomOut,
                onTap: () => _controller.move(
                  _controller.camera.center,
                  (_controller.camera.zoom - 1).clamp(11, 19),
                ),
              ),
              if (fix != null) ...[
                const SizedBox(height: AppSpacing.xs),
                _MapButton(
                  key: const ValueKey('map-my-location'),
                  icon: Icons.my_location,
                  label: l10n.mapMyLocation,
                  onTap: () => _controller.move(
                    _ll(fix.point),
                    _controller.camera.zoom < 16 ? 16 : _controller.camera.zoom,
                  ),
                ),
              ],
            ],
          ),
        ),
        PositionedDirectional(
          start: AppSpacing.xs,
          bottom: AppSpacing.xs,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: 2,
            ),
            color: bg.withValues(alpha: 0.8),
            child: Text(
              l10n.mapAttribution(
                _loaded.isEmpty ? '' : _loaded.first.dataDate,
              ),
              style: const TextStyle(fontSize: 10),
            ),
          ),
        ),
      ],
    );
  }
}

class _PinIcon extends StatelessWidget {
  const _PinIcon({
    required this.icon,
    required this.gold,
    required this.selected,
  });

  final IconData icon;
  final bool gold;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final Color c = gold ? p.gold : p.primary;
    final Color on = gold ? p.onGold : p.onPrimary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: selected ? 38 : 32,
          height: selected ? 38 : 32,
          decoration: BoxDecoration(
            color: c,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: selected ? 3 : 2),
            boxShadow: [BoxShadow(color: p.shadow, blurRadius: 4)],
          ),
          child: Icon(icon, size: selected ? 22 : 18, color: on),
        ),
        Container(width: 2, height: 8, color: c),
      ],
    );
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Material(
      color: p.surface,
      shape: const CircleBorder(),
      elevation: 2,
      child: IconButton(
        tooltip: label,
        onPressed: onTap,
        icon: Icon(icon, color: p.primaryText),
        constraints: const BoxConstraints.tightFor(
          width: AppSizes.minTouchTarget,
          height: AppSizes.minTouchTarget,
        ),
      ),
    );
  }
}

/// Map pin for a place.
MapPin placePin(Place place, String locale) => MapPin(
  id: place.id,
  point: place.point,
  icon: categoryIcon(place.categories.firstOrNull ?? PlaceCategory.historical),
  label: place.name(locale),
);

/// Map pin for a service point.
MapPin servicePin(ServicePoint s, String label) => MapPin(
  id: s.id,
  point: s.point,
  icon: serviceIcon(s.type),
  label: label,
  gold: true,
);

/// Areas drawn for a city.
List<String> areasFor(PlaceCity? city) => switch (city) {
  PlaceCity.madinah => const ['madinah'],
  PlaceCity.makkah => const ['makkah', 'mina', 'muzdalifah', 'arafat'],
  null => const ['makkah', 'mina', 'muzdalifah', 'arafat', 'madinah'],
};
