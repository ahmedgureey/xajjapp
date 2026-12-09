import 'dart:math' as math;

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

/// Labels for the place enums.
extension PlaceLabels on AppLocalizations {
  String cityName(PlaceCity c) => switch (c) {
    PlaceCity.makkah => placesCityMakkah,
    PlaceCity.madinah => placesCityMadinah,
  };

  String categoryName(PlaceCategory c) => switch (c) {
    PlaceCategory.mosque => placesCatMosque,
    PlaceCategory.historical => placesCatHistorical,
    PlaceCategory.ritual => placesCatRitual,
    PlaceCategory.miqat => placesCatMiqat,
    PlaceCategory.cemetery => placesCatCemetery,
  };

  String visitClassName(VisitClass v) => switch (v) {
    VisitClass.hajjRitual => placesClassRitual,
    VisitClass.sunnahVisit => placesClassSunnah,
    VisitClass.historical => placesClassHistorical,
    VisitClass.service => placesClassService,
  };

  String guidanceName(GuidanceKind k) => switch (k) {
    GuidanceKind.sunnah => placesGuidanceSunnah,
    GuidanceKind.etiquette => placesGuidanceEtiquette,
    GuidanceKind.mistake => placesGuidanceMistake,
    GuidanceKind.safety => placesGuidanceSafety,
  };

  /// "350 m" / "1.2 km" (straight line; callers add the label).
  String distanceValue(double metres) {
    final (num v, bool km) = Geo.rounded(metres);
    return km ? placesKm(v.toString()) : placesMeters(v.toString());
  }

  String referenceText(PlaceReference r) => switch (r.type) {
    'quran' => placesReferenceQuran(
      r.ayahEnd != null && r.ayahEnd != r.ayah
          ? '${r.surah}:${r.ayah}–${r.ayahEnd}'
          : '${r.surah}:${r.ayah}',
    ),
    'hadith' => placesReferenceHadith(
      placesCollectionName(r.collection ?? ''),
      r.number ?? '',
    ),
    _ => placesBookName(r.book ?? ''),
  };

  String serviceName(ServicePoint s, String locale) {
    final String? n = s.names.pick(locale == 'so' ? 'en' : locale);
    return n ?? servicesUnnamed(serviceType(s.type.wire));
  }
}

IconData serviceIcon(ServiceType t) => switch (t) {
  ServiceType.hospital => Icons.local_hospital_outlined,
  ServiceType.clinic => Icons.medical_services_outlined,
  ServiceType.pharmacy => Icons.local_pharmacy_outlined,
  ServiceType.wudu => Icons.water_drop_outlined,
  ServiceType.restroom => Icons.wc_outlined,
  ServiceType.zamzam => Icons.local_drink_outlined,
  ServiceType.bus => Icons.directions_bus_outlined,
  ServiceType.transport => Icons.train_outlined,
  ServiceType.emergency => Icons.emergency_outlined,
};

IconData categoryIcon(PlaceCategory c) => switch (c) {
  PlaceCategory.mosque => Icons.mosque_outlined,
  PlaceCategory.historical => Icons.history_edu_outlined,
  PlaceCategory.ritual => Icons.flag_outlined,
  PlaceCategory.miqat => Icons.where_to_vote_outlined,
  PlaceCategory.cemetery => Icons.park_outlined,
};

/// Loads places data and the content snapshot (for the publication
/// policy), then builds. Shows a spinner while loading.
class PlacesBuilder extends StatelessWidget {
  const PlacesBuilder({super.key, required this.builder});

  final Widget Function(
    BuildContext context,
    PlacesData data,
    ContentSnapshot content,
  )
  builder;

  @override
  Widget build(BuildContext context) {
    final AppServices app = AppScope.of(context);
    final PlacesData? d0 = app.placesData.loaded;
    final ContentSnapshot? c0 = app.content.loaded;
    if (d0 != null && c0 != null) return builder(context, d0, c0);
    return FutureBuilder<(PlacesData, ContentSnapshot)>(
      future: Future.wait([app.placesData.load(), app.content.load()])
          .then((l) => (l[0] as PlacesData, l[1] as ContentSnapshot)),
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(context.l10n.placesNoResults)),
          );
        }
        if (!snap.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return builder(context, snap.data!.$1, snap.data!.$2);
      },
    );
  }
}

/// Holds the shared location stream while this widget is on screen, so
/// GPS runs only while a place screen is open.
class LocationScope extends StatefulWidget {
  const LocationScope({super.key, required this.builder});

  final Widget Function(BuildContext context, LocationController location)
  builder;

  @override
  State<LocationScope> createState() => _LocationScopeState();
}

class _LocationScopeState extends State<LocationScope> {
  LocationController? _location;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_location == null) {
      _location = AppScope.of(context).location;
      _location!.acquire();
    }
  }

  @override
  void dispose() {
    _location?.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _location!,
    builder: (context, _) => widget.builder(context, _location!),
  );
}

/// Photo of a place with its credit, or a plain icon tile when no
/// licensed photo exists (never a generated image).
class PlaceImageView extends StatelessWidget {
  const PlaceImageView({
    super.key,
    required this.place,
    this.height = 160,
    this.radius = AppRadius.lgAll,
  });

  final Place place;
  final double height;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final PlaceImage? img = place.image;
    final Widget child = img == null
        ? Container(
            key: ValueKey('place-noimage-${place.id}'),
            color: p.primaryContainer,
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  categoryIcon(
                    place.categories.firstOrNull ?? PlaceCategory.historical,
                  ),
                  size: AppSizes.iconXl,
                  color: p.onPrimaryContainer,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  context.l10n.placesNoPhoto,
                  style: Theme.of(context).textTheme.labelSmall!
                      .copyWith(color: p.onPrimaryContainer),
                ),
              ],
            ),
          )
        : Image.asset(
            img.file,
            key: ValueKey('place-image-${place.id}'),
            fit: BoxFit.cover,
            cacheWidth: 900,
            semanticLabel: place.name(
              Localizations.localeOf(context).languageCode,
            ),
            errorBuilder: (_, _, _) => Container(color: p.surfaceMuted),
          );
    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(height: height, width: double.infinity, child: child),
    );
  }
}

/// "350 m · straight line" when a fix exists.
class DistanceLabel extends StatelessWidget {
  const DistanceLabel({super.key, required this.target, required this.fix});

  final GeoPoint target;
  final LocationFix? fix;

  @override
  Widget build(BuildContext context) {
    if (fix == null) return const SizedBox.shrink();
    final AppLocalizations l10n = context.l10n;
    final double d = Geo.distanceM(fix!.point, target);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.straighten,
          size: AppSizes.iconSm,
          color: context.palette.goldText,
        ),
        const SizedBox(width: AppSpacing.xxs),
        Flexible(
          child: Text(
            l10n.placesDistance(l10n.distanceValue(d)),
            style: Theme.of(context).textTheme.labelMedium!
                .copyWith(color: context.palette.goldText),
          ),
        ),
      ],
    );
  }
}

/// Listing card: photo, name, city, category, short text, distance and
/// three actions (save, details, directions).
class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.place,
    required this.content,
    required this.fix,
  });

  final Place place;
  final ContentSnapshot content;
  final LocationFix? fix;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final AppServices app = AppScope.of(context);
    final bool textOk = placeTextVisible(place, content.policy);
    final String? summary = textOk ? place.summary.pick(locale) : null;
    void open() => context.push(AppRoutes.place(place.id));
    return AppSurface(
      key: ValueKey('place-card-${place.id}'),
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: open,
        borderRadius: AppRadius.lgAll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PlaceImageView(
              place: place,
              height: 150,
              radius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.lg),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.name(locale), style: t.titleMedium),
                  if (locale != 'ar')
                    Text(
                      place.arabicName,
                      textDirection: TextDirection.rtl,
                      style: t.bodyMedium!.copyWith(color: p.textSecondary),
                    ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    '${l10n.cityName(place.city)} · ${place.categories.map(l10n.categoryName).join(' · ')}',
                    style: t.labelMedium!.copyWith(color: p.primaryText),
                  ),
                  if (summary != null) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodyMedium,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xxs),
                  DistanceLabel(target: place.point, fix: fix),
                ],
              ),
            ),
            ListenableBuilder(
              listenable: app.places,
              builder: (context, _) {
                final bool saved = app.places.isSaved(place.id);
                return OverflowBar(
                  alignment: MainAxisAlignment.start,
                  children: [
                    TextButton.icon(
                      key: ValueKey('place-save-${place.id}'),
                      onPressed: () => app.places.toggleSaved(place.id),
                      icon: Icon(
                        saved ? Icons.bookmark : Icons.bookmark_border,
                      ),
                      label: Text(saved ? l10n.placesUnsave : l10n.placesSave),
                    ),
                    TextButton.icon(
                      key: ValueKey('place-details-${place.id}'),
                      onPressed: open,
                      icon: const Icon(Icons.info_outline),
                      label: Text(l10n.placesViewDetails),
                    ),
                    TextButton.icon(
                      key: ValueKey('place-directions-${place.id}'),
                      onPressed: () =>
                          context.push(AppRoutes.placeDirections(place.id)),
                      icon: const Icon(Icons.explore_outlined),
                      label: Text(l10n.placesDirections),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// One-line location state with the action that fixes it. Never blocks
/// browsing.
class LocationBanner extends StatelessWidget {
  const LocationBanner({super.key, required this.location});

  final LocationController location;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final LocationFix? fix = location.fix;
    final (
      String text,
      String? action,
      VoidCallback? onAction,
    ) = switch (location.status) {
      LocationStatus.serviceOff => (
        l10n.locationStatusOff,
        l10n.locationTurnOn,
        location.openLocationSettings,
      ),
      LocationStatus.denied || LocationStatus.unknown => (
        l10n.locationStatusDenied,
        l10n.locationAllow,
        location.askPermission,
      ),
      LocationStatus.deniedForever => (
        l10n.locationStatusDeniedForever,
        l10n.locationOpenSettings,
        location.openAppSettings,
      ),
      LocationStatus.unsupported => (
        l10n.locationStatusUnsupported,
        null,
        null,
      ),
      LocationStatus.allowed =>
        fix == null
            ? (l10n.locationStatusWaiting, null, null)
            : !location.hasFreshFix
            ? (l10n.locationStatusStale, null, null)
            : (
                l10n.locationStatusReady(fix.accuracyM.round().toString()),
                null,
                null,
              ),
    };
    return Semantics(
      container: true,
      child: AppSurface(
        key: const ValueKey('location-banner'),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        // Action under the text, so large text sizes still fit.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  location.status == LocationStatus.allowed && fix != null
                      ? Icons.my_location
                      : Icons.location_disabled_outlined,
                  color: context.palette.primaryText,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                IconButton(
                  tooltip: l10n.locationTitle,
                  onPressed: () => context.push(AppRoutes.placesLocation),
                  icon: const Icon(Icons.info_outline),
                ),
              ],
            ),
            if (action != null)
              TextButton(
                key: const ValueKey('location-action'),
                onPressed: onAction,
                child: Text(action),
              ),
          ],
        ),
      ),
    );
  }
}

/// Arrow pointing along [bearing] (degrees from north), as on a map
/// with north up.
class BearingArrow extends StatelessWidget {
  const BearingArrow({super.key, required this.bearing, this.size = 96});

  final double bearing;
  final double size;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      width: size * 1.6,
      height: size * 1.6,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: p.primaryContainer,
        border: Border.all(color: p.border),
      ),
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: AppSpacing.xxs,
            child: Text(
              'N',
              style: Theme.of(context).textTheme.labelLarge!
                  .copyWith(color: p.primaryText),
            ),
          ),
          // Bearings are geographic, never mirrored in RTL.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Transform.rotate(
              angle: bearing * math.pi / 180,
              child: Icon(Icons.navigation, size: size, color: p.primary),
            ),
          ),
        ],
      ),
    );
  }
}
