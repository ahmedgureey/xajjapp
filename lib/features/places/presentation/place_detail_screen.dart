import 'package:flutter/material.dart';

import '../../../core/content/content_repository.dart';
import '../../../core/content/content_types.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/not_found_screen.dart';
import '../../../shared/widgets/widgets.dart';
import '../geo.dart';
import '../places_models.dart';
import '../places_repository.dart';
import 'place_widgets.dart';

/// Masjid al-Haram and Masjid an-Nabawi, for the "distance from" row.
const GeoPoint _haram = GeoPoint(21.42251, 39.82621);
const GeoPoint _nabawi = GeoPoint(24.46723, 39.61117);

/// P06 Place details: photo with the name, a summary card, an information
/// card, then titled sections with paragraphs and bullet points.
///
/// The photo, name and information card (location, type, distance) are
/// geography and always shown. The summary and sections are shown only
/// when the record passes the publication policy (approved in production).
class PlaceDetailScreen extends StatelessWidget {
  const PlaceDetailScreen({super.key, required this.placeId});

  final String placeId;

  @override
  Widget build(BuildContext context) {
    return PlacesBuilder(
      builder: (context, data, content) {
        final Place? place = data.place(placeId);
        if (place == null) return const NotFoundScreen();
        return _Detail(place: place, content: content);
      },
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.place, required this.content});

  final Place place;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final bool textOk = placeTextVisible(place, content.policy);
    String? pick(LocalizedText v) => v.pick(locale);
    final String? summary = textOk ? pick(place.summary) : null;
    final List<PlaceSection> sections = textOk ? place.sections : const [];

    // Information rows (derived from the data, no claims).
    final String city = l10n.cityName(place.city);
    final String? area = place.area;
    final bool inSubArea =
        area != null && area != PlaceCity.makkah.wire && area != 'madinah';
    final (GeoPoint ref, String refLabel) = place.city == PlaceCity.makkah
        ? (_haram, l10n.placesInfoFromHaram)
        : (_nabawi, l10n.placesInfoFromNabawi);
    final double fromRef = Geo.distanceM(ref, place.point);
    final List<(String, String)> info = [
      (
        l10n.placesInfoLocation,
        inSubArea
            ? '${l10n.mapAreaName(area)}${locale == 'ar' ? '، ' : ', '}$city'
            : city,
      ),
      (
        l10n.placesInfoType,
        place.categories.map(l10n.categoryName).join(' · '),
      ),
      if (fromRef > 400)
        (refLabel, l10n.placesDistance(l10n.distanceValue(fromRef))),
    ];

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.xs),
      child: Text(text, style: t.labelLarge!.copyWith(color: p.primaryText)),
    );

    final PlaceImage? img = place.image;
    return AppScrollPage(
      screenId: 'P06',
      title: place.name(locale),
      children: [
        _Hero(place: place, locale: locale),
        if (img != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs),
            child: Text(
              l10n.placesPhotoCredit(img.author, img.license),
              key: const ValueKey('place-photo-credit'),
              style: t.labelSmall!.copyWith(color: p.textSecondary),
            ),
          ),
        if (summary != null) ...[
          label(l10n.placesSummary),
          AppSurface(
            key: const ValueKey('place-summary'),
            child: Text(summary, style: t.bodyLarge!.copyWith(height: 1.6)),
          ),
        ],
        label(l10n.placesInfo),
        AppSurface(
          key: const ValueKey('place-info'),
          child: Column(
            children: [
              for (int i = 0; i < info.length; i++) ...[
                if (i > 0) Divider(height: AppSpacing.lg, color: p.border),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(info[i].$1, style: t.titleSmall),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      flex: 3,
                      child: Text(
                        info[i].$2,
                        textAlign: TextAlign.end,
                        style: t.bodyMedium!.copyWith(color: p.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        for (final (int i, PlaceSection s) in sections.indexed)
          if (pick(s.title) case final String title)
            Padding(
              key: ValueKey('place-section-$i'),
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: t.titleLarge),
                  for (final LocalizedText para in s.paragraphs)
                    if (pick(para) case final String text)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Text(
                          text,
                          style: t.bodyLarge!.copyWith(
                            height: 1.6,
                            color: p.textSecondary,
                          ),
                        ),
                      ),
                  for (final LocalizedText b in s.bullets)
                    if (pick(b) case final String text)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          top: AppSpacing.sm,
                          start: AppSpacing.xs,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 9),
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: p.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                text,
                                style: t.bodyLarge!.copyWith(height: 1.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
      ],
    );
  }
}

/// Photo with the place name over a dark gradient (or the plain tile when
/// no licensed photo exists).
class _Hero extends StatelessWidget {
  const _Hero({required this.place, required this.locale});

  final Place place;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: AppRadius.lgAll,
      child: Stack(
        children: [
          PlaceImageView(place: place, height: 230, radius: BorderRadius.zero),
          if (place.image != null)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.65),
                    ],
                    stops: const [0.45, 1],
                  ),
                ),
              ),
            ),
          if (place.image != null)
            PositionedDirectional(
              start: AppSpacing.md,
              end: AppSpacing.md,
              bottom: AppSpacing.md,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name(locale),
                    style: t.headlineSmall!.copyWith(color: Colors.white),
                  ),
                  if (locale != 'ar')
                    Text(
                      place.arabicName,
                      textDirection: TextDirection.rtl,
                      style: t.titleMedium!.copyWith(color: Colors.white70),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
