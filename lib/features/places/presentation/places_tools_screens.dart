import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/not_found_screen.dart';
import '../../../shared/widgets/widgets.dart';
import '../geo.dart';
import '../location_service.dart';
import '../places_controller.dart';
import '../places_models.dart';
import 'place_widgets.dart';

// ---------------------------------------------------------------------------
// P09 Essential services
// ---------------------------------------------------------------------------

/// Hospitals, clinics, pharmacies, wudu areas, restrooms, Zamzam points,
/// transport and emergency services from the bundled OpenStreetMap
/// extract, nearest first when a location is known. Never claims that a
/// facility is open.
class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  static const int _page = 40;
  PlaceCity _city = PlaceCity.makkah;
  String _type = 'all';
  int _shown = _page;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    return PlacesBuilder(
      builder: (context, data, content) => LocationScope(
        builder: (context, location) {
          final LocationFix? fix = location.fix;
          final List<ServicePoint> all = [
            for (final ServicePoint s in data.services)
              if (s.city == _city && (_type == 'all' || s.type.wire == _type))
                s,
          ];
          if (fix != null) {
            all.sort(
              (a, b) => Geo.distanceM(
                fix.point,
                a.point,
              ).compareTo(Geo.distanceM(fix.point, b.point)),
            );
          } else {
            all.sort((a, b) => a.type.index.compareTo(b.type.index));
          }
          final List<ServicePoint> shown = all.take(_shown).toList();
          return AppScrollPage(
            screenId: 'P09',
            title: l10n.placesCatServices,
            children: [
              InfoNote(
                text: l10n.servicesLastVerified(data.servicesDate ?? '—'),
              ),
              const SizedBox(height: AppSpacing.sm),
              SegmentedButton<PlaceCity>(
                key: const ValueKey('services-city'),
                segments: [
                  for (final PlaceCity c in PlaceCity.values)
                    ButtonSegment(value: c, label: Text(l10n.cityName(c))),
                ],
                selected: {_city},
                onSelectionChanged: (s) => setState(() {
                  _city = s.first;
                  _shown = _page;
                }),
              ),
              const SizedBox(height: AppSpacing.sm),
              FilterChips(
                keyPrefix: 'services-type',
                ids: [
                  'all',
                  for (final ServiceType t in ServiceType.values) t.wire,
                ],
                selected: _type,
                labelOf: (id) =>
                    id == 'all' ? l10n.servicesAll : l10n.serviceType(id),
                onSelected: (id) => setState(() {
                  _type = id;
                  _shown = _page;
                }),
              ),
              const SizedBox(height: AppSpacing.sm),
              LocationBanner(location: location),
              const SizedBox(height: AppSpacing.sm),
              if (fix != null)
                Text(
                  l10n.servicesNearestFirst,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              Text(
                l10n.servicesShowing(
                  shown.length.toString(),
                  all.length.toString(),
                ),
                key: const ValueKey('services-count'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              for (final ServicePoint s in shown) ...[
                _ServiceTile(service: s, fix: fix, locale: locale),
                const ListGap(),
              ],
              if (shown.length < all.length)
                AppButton.secondary(
                  key: const ValueKey('services-more'),
                  label: l10n.servicesShowMore,
                  onPressed: () => setState(() => _shown += _page),
                ),
              const SizedBox(height: AppSpacing.sm),
              InfoNote(text: l10n.placesStraightLineNote),
            ],
          );
        },
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.service,
    required this.fix,
    required this.locale,
  });

  final ServicePoint service;
  final LocationFix? fix;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String gender = service.gender == null
        ? ''
        : l10n.servicesGender(service.gender!);
    final List<String> sub = [
      l10n.serviceType(service.type.wire),
      if (gender.isNotEmpty) gender,
      if (fix != null)
        l10n.placesDistance(
          l10n.distanceValue(Geo.distanceM(fix!.point, service.point)),
        ),
    ];
    return AppListCard(
      key: ValueKey('service-${service.id}'),
      leading: Icon(serviceIcon(service.type), color: context.palette.goldText),
      title: l10n.serviceName(service, locale),
      subtitle: sub.join(' · '),
      showChevron: false,
      trailing: IconButton(
        tooltip: l10n.placesViewOnMap,
        onPressed: () => context.push(
          AppRoutes.placesMap(
            area: service.area ?? service.city.wire,
            focus: 'svc:${service.id}',
          ),
        ),
        icon: const Icon(Icons.map_outlined),
      ),
      onTap: () => context.push(AppRoutes.placeDirections('svc:${service.id}')),
    );
  }
}

// ---------------------------------------------------------------------------
// P10 Direction and straight-line distance
// ---------------------------------------------------------------------------

/// Arrow (bearing from true north) and straight-line distance from the
/// current position to a place, a service or the saved hotel. Not a
/// route.
class DirectionsScreen extends StatelessWidget {
  const DirectionsScreen({super.key, required this.target});

  /// Place id, `svc:<id>` or `hotel`.
  final String target;

  @override
  Widget build(BuildContext context) {
    return PlacesBuilder(
      builder: (context, data, content) {
        final AppServices app = AppScope.of(context);
        final String locale = Localizations.localeOf(context).languageCode;
        final AppLocalizations l10n = context.l10n;
        final (String, GeoPoint, String?)? t = switch (target) {
          'hotel' => switch (app.places.hotel) {
            final SavedHotel h => (h.name, h.point, null),
            null => null,
          },
          final String s when s.startsWith('svc:') => switch (data.service(
            s.substring(4),
          )) {
            final ServicePoint sp => (
              l10n.serviceName(sp, locale),
              sp.point,
              AppRoutes.placesMap(
                area: sp.area ?? sp.city.wire,
                focus: 'svc:${sp.id}',
              ),
            ),
            null => null,
          },
          _ => switch (data.place(target)) {
            final Place p => (
              p.name(locale),
              p.point,
              AppRoutes.placesMap(area: p.area ?? p.city.wire, focus: p.id),
            ),
            null => null,
          },
        };
        if (t == null) return const NotFoundScreen();
        final (String name, GeoPoint point, String? mapRoute) = t;
        return LocationScope(
          builder: (context, location) => _DirectionsBody(
            name: name,
            point: point,
            mapRoute: mapRoute ?? AppRoutes.placesMap(focus: 'hotel'),
            location: location,
          ),
        );
      },
    );
  }
}

class _DirectionsBody extends StatelessWidget {
  const _DirectionsBody({
    required this.name,
    required this.point,
    required this.mapRoute,
    required this.location,
  });

  final String name;
  final GeoPoint point;
  final String mapRoute;
  final LocationController location;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme t = Theme.of(context).textTheme;
    final LocationFix? fix = location.fix;
    final double? dist = fix == null ? null : Geo.distanceM(fix.point, point);
    final double? bearing = fix == null
        ? null
        : Geo.bearingDeg(fix.point, point);
    return AppScrollPage(
      screenId: 'P10',
      title: l10n.directionsTitle,
      children: [
        Text(l10n.directionsTo(name), style: t.titleLarge),
        Text(l10n.directionsFrom, style: t.bodyMedium),
        const SizedBox(height: AppSpacing.sm),
        LocationBanner(location: location),
        const SizedBox(height: AppSpacing.lg),
        if (dist == null || bearing == null)
          InfoNote(text: l10n.directionsNeedLocation)
        else ...[
          Center(
            child: BearingArrow(
              key: const ValueKey('directions-arrow'),
              bearing: bearing,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: Text(
              l10n.placesDistance(l10n.distanceValue(dist)),
              key: const ValueKey('directions-distance'),
              style: t.headlineSmall,
              textAlign: TextAlign.center,
            ),
          ),
          Center(
            child: Text(
              l10n.directionsBearing(
                bearing.round().toString(),
                l10n.compassPoint(Geo.compassPoint(bearing)),
              ),
              key: const ValueKey('directions-bearing'),
              style: t.titleMedium,
            ),
          ),
          if (dist < 40) ...[
            const SizedBox(height: AppSpacing.xs),
            Center(child: Text(l10n.directionsNear)),
          ],
          if (fix != null && fix.accuracyM > 50) ...[
            const SizedBox(height: AppSpacing.xs),
            InfoNote(text: l10n.locationAccuracyLow),
          ],
          const SizedBox(height: AppSpacing.md),
          InfoNote(text: l10n.directionsArrowNote),
        ],
        const SizedBox(height: AppSpacing.sm),
        InfoNote(text: l10n.directionsNoRoute),
        const SizedBox(height: AppSpacing.sm),
        InfoNote(text: l10n.mapOfflineWarning),
        const SizedBox(height: AppSpacing.md),
        AppButton.secondary(
          key: const ValueKey('directions-map'),
          label: l10n.placesViewOnMap,
          icon: Icons.map_outlined,
          onPressed: () => context.push(mapRoute),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// P11 Find My Hotel, P12 save/edit hotel
// ---------------------------------------------------------------------------

class HotelScreen extends StatelessWidget {
  const HotelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppServices app = AppScope.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    return LocationScope(
      builder: (context, location) => ListenableBuilder(
        listenable: app.places,
        builder: (context, _) {
          final SavedHotel? h = app.places.hotel;
          final LocationFix? fix = location.fix;
          return AppScrollPage(
            screenId: 'P11',
            title: l10n.hotelTitle,
            children: [
              if (h == null) ...[
                Text(l10n.hotelNone, key: const ValueKey('hotel-none')),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  key: const ValueKey('hotel-add'),
                  label: l10n.hotelAdd,
                  icon: Icons.add_location_alt_outlined,
                  onPressed: () => context.push(AppRoutes.placesHotelEdit),
                ),
              ] else ...[
                AppSurface(
                  key: const ValueKey('hotel-card'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.hotel, color: context.palette.goldText),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(child: Text(h.name, style: t.titleLarge)),
                        ],
                      ),
                      if (h.note.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(h.note, style: t.bodyMedium),
                      ],
                      const SizedBox(height: AppSpacing.xs),
                      SelectableText(
                        l10n.placesCoordinates(
                          '${h.point.lat.toStringAsFixed(5)}, ${h.point.lng.toStringAsFixed(5)}',
                        ),
                        style: t.bodySmall,
                      ),
                      if (fix != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        DistanceLabel(target: h.point, fix: fix),
                        Text(
                          l10n.directionsBearing(
                            Geo.bearingDeg(
                              fix.point,
                              h.point,
                            ).round().toString(),
                            l10n.compassPoint(
                              Geo.compassPoint(
                                Geo.bearingDeg(fix.point, h.point),
                              ),
                            ),
                          ),
                          style: t.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  key: const ValueKey('hotel-directions'),
                  label: l10n.placesDirections,
                  icon: Icons.explore_outlined,
                  onPressed: () =>
                      context.push(AppRoutes.placeDirections('hotel')),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton.secondary(
                  key: const ValueKey('hotel-map'),
                  label: l10n.placesViewOnMap,
                  icon: Icons.map_outlined,
                  onPressed: () => context.push(
                    AppRoutes.placesMap(
                      area: h.point.lat > 23 ? 'madinah' : 'makkah',
                      focus: 'hotel',
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton.secondary(
                  key: const ValueKey('hotel-edit'),
                  label: l10n.hotelEdit,
                  icon: Icons.edit_outlined,
                  onPressed: () => context.push(AppRoutes.placesHotelEdit),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton.neutral(
                  key: const ValueKey('hotel-remove'),
                  label: l10n.hotelRemove,
                  icon: Icons.delete_outline,
                  onPressed: () async {
                    final bool ok = await showAppConfirmDialog(
                      context,
                      title: l10n.hotelRemove,
                      message: l10n.hotelRemoveConfirm,
                      confirmLabel: l10n.hotelRemove,
                    );
                    if (ok) await app.places.removeHotel();
                  },
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              LocationBanner(location: location),
              const SizedBox(height: AppSpacing.sm),
              InfoNote(text: l10n.hotelLocalOnly),
            ],
          );
        },
      ),
    );
  }
}

class HotelEditScreen extends StatefulWidget {
  const HotelEditScreen({super.key});

  @override
  State<HotelEditScreen> createState() => _HotelEditScreenState();
}

class _HotelEditScreenState extends State<HotelEditScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _note;
  late final TextEditingController _lat;
  late final TextEditingController _lng;
  bool _fromGps = false;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _init = true;
    final SavedHotel? h = AppScope.of(context).places.hotel;
    _name = TextEditingController(text: h?.name ?? '');
    _note = TextEditingController(text: h?.note ?? '');
    _lat = TextEditingController(text: h?.point.lat.toStringAsFixed(6) ?? '');
    _lng = TextEditingController(text: h?.point.lng.toStringAsFixed(6) ?? '');
    _fromGps = h?.fromGps ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    _lat.dispose();
    _lng.dispose();
    super.dispose();
  }

  static double? _parse(String v, double limit) {
    final double? d = double.tryParse(v.trim().replaceAll(',', '.'));
    return d != null && d.abs() <= limit ? d : null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final AppLocalizations l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    await AppScope.of(context).places.saveHotel(
      SavedHotel(
        name: _name.text.trim(),
        note: _note.text.trim(),
        point: GeoPoint(_parse(_lat.text, 90)!, _parse(_lng.text, 180)!),
        savedAt: DateTime.now(),
        fromGps: _fromGps,
      ),
    );
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(l10n.hotelSaved)));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return LocationScope(
      builder: (context, location) {
        final LocationFix? fix = location.fix;
        return Form(
          key: _form,
          child: AppScrollPage(
            screenId: 'P12',
            title: l10n.hotelSaveTitle,
            children: [
              TextFormField(
                key: const ValueKey('hotel-name'),
                controller: _name,
                decoration: InputDecoration(labelText: l10n.hotelName),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? l10n.hotelNameRequired : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                key: const ValueKey('hotel-note'),
                controller: _note,
                decoration: InputDecoration(labelText: l10n.hotelNote),
              ),
              const SizedBox(height: AppSpacing.md),
              LocationBanner(location: location),
              const SizedBox(height: AppSpacing.sm),
              AppButton.secondary(
                key: const ValueKey('hotel-use-gps'),
                label: l10n.hotelUseGps,
                icon: Icons.my_location,
                onPressed: fix == null
                    ? null
                    : () => setState(() {
                        _lat.text = fix.point.lat.toStringAsFixed(6);
                        _lng.text = fix.point.lng.toStringAsFixed(6);
                        _fromGps = true;
                      }),
              ),
              if (_fromGps && fix != null) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(l10n.hotelGpsUsed(fix.accuracyM.round().toString())),
              ],
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const ValueKey('hotel-lat'),
                      controller: _lat,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: InputDecoration(labelText: l10n.hotelLat),
                      onChanged: (_) => _fromGps = false,
                      validator: (v) => _parse(v ?? '', 90) == null
                          ? l10n.hotelInvalidCoords
                          : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextFormField(
                      key: const ValueKey('hotel-lng'),
                      controller: _lng,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: InputDecoration(labelText: l10n.hotelLng),
                      onChanged: (_) => _fromGps = false,
                      validator: (v) => _parse(v ?? '', 180) == null
                          ? l10n.hotelInvalidCoords
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                key: const ValueKey('hotel-save'),
                label: l10n.placesSave,
                icon: Icons.save_outlined,
                onPressed: _save,
              ),
              const SizedBox(height: AppSpacing.sm),
              InfoNote(text: l10n.hotelLocalOnly),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// P13 Saved places (with my list to visit), P14 Visited places
// ---------------------------------------------------------------------------

class SavedPlacesScreen extends StatelessWidget {
  const SavedPlacesScreen({super.key, required this.visited});

  final bool visited;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppServices app = AppScope.of(context);
    return PlacesBuilder(
      builder: (context, data, content) => LocationScope(
        builder: (context, location) => ListenableBuilder(
          listenable: app.places,
          builder: (context, _) {
            List<Place> pick(Set<String> ids) => [
              for (final Place p in data.places)
                if (ids.contains(p.id)) p,
            ];
            Widget list(List<Place> places, String empty, String key) => Column(
              key: ValueKey(key),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (places.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text(empty, textAlign: TextAlign.center),
                  ),
                for (final Place p in places) ...[
                  PlaceCard(place: p, content: content, fix: location.fix),
                  const ListGap(),
                ],
              ],
            );
            return AppScrollPage(
              screenId: visited ? 'P14' : 'P13',
              title: visited ? l10n.placesVisited : l10n.placesSaved,
              children: visited
                  ? [
                      list(
                        pick(app.places.visited),
                        l10n.placesEmptyVisited,
                        'visited-list',
                      ),
                      InfoNote(text: l10n.placesVisitNote),
                    ]
                  : [
                      list(
                        pick(app.places.saved),
                        l10n.placesEmptySaved,
                        'saved-list',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SectionHeader(title: l10n.placesPlan),
                      list(
                        pick(app.places.plan),
                        l10n.placesEmptySaved,
                        'plan-list',
                      ),
                    ],
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// P15 Location permission and GPS status
// ---------------------------------------------------------------------------

class LocationStatusScreen extends StatelessWidget {
  const LocationStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return LocationScope(
      builder: (context, location) {
        final LocationFix? fix = location.fix;
        return AppScrollPage(
          screenId: 'P15',
          title: l10n.locationTitle,
          children: [
            LocationBanner(location: location),
            if (fix != null) ...[
              const SizedBox(height: AppSpacing.sm),
              SelectableText(
                l10n.placesCoordinates(
                  '${fix.point.lat.toStringAsFixed(5)}, ${fix.point.lng.toStringAsFixed(5)}',
                ),
                key: const ValueKey('location-coords'),
              ),
              if (fix.accuracyM > 50) InfoNote(text: l10n.locationAccuracyLow),
            ],
            const SizedBox(height: AppSpacing.md),
            InfoNote(text: l10n.locationPrivacy),
            const SizedBox(height: AppSpacing.sm),
            InfoNote(text: l10n.locationOffline),
            const SizedBox(height: AppSpacing.sm),
            InfoNote(text: l10n.locationBrowseWithout),
            const SizedBox(height: AppSpacing.md),
            AppButton.secondary(
              key: const ValueKey('location-refresh'),
              label: l10n.retry,
              icon: Icons.refresh,
              onPressed: location.refresh,
            ),
          ],
        );
      },
    );
  }
}
