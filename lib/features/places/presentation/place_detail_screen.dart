import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_repository.dart';
import '../../../core/content/content_types.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/not_found_screen.dart';
import '../../../shared/widgets/widgets.dart';
import '../location_service.dart';
import '../places_models.dart';
import '../places_repository.dart';
import 'place_widgets.dart';

/// P06 Place details. Name, photo, location and actions are always
/// shown; history, significance, guidance and references only when the
/// record passes the publication policy (approved in production).
class PlaceDetailScreen extends StatelessWidget {
  const PlaceDetailScreen({super.key, required this.placeId});

  final String placeId;

  @override
  Widget build(BuildContext context) {
    return PlacesBuilder(
      builder: (context, data, content) {
        final Place? place = data.place(placeId);
        if (place == null) return const NotFoundScreen();
        return LocationScope(
          builder: (context, location) =>
              _Detail(place: place, content: content, location: location),
        );
      },
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({
    required this.place,
    required this.content,
    required this.location,
  });

  final Place place;
  final ContentSnapshot content;
  final LocationController location;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final AppServices app = AppScope.of(context);
    final bool textOk = placeTextVisible(place, content.policy);
    String? txt(LocalizedText v) => textOk ? v.pick(locale) : null;
    final String? summary = txt(place.summary);
    final String? history = txt(place.history);
    final String? significance = txt(place.significance);
    final String? access = txt(place.accessibility);
    final List<PlaceGuidance> guidance = textOk ? place.guidance : const [];
    final List<PlaceReference> refs = textOk ? place.references : const [];

    Widget section(String title, List<Widget> children, {Key? key}) => Padding(
      key: key,
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: title),
          ...children,
        ],
      ),
    );

    Future<void> copyLocation() async {
      final String text =
          '${place.name(locale)}\n${place.arabicName}\n'
          '${place.point.lat.toStringAsFixed(6)}, ${place.point.lng.toStringAsFixed(6)}';
      await Clipboard.setData(ClipboardData(text: text));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.placesShareCopied)));
    }

    final PlaceImage? img = place.image;
    return AppScrollPage(
      screenId: 'P06',
      title: place.name(locale),
      children: [
        PlaceImageView(place: place, height: 220),
        if (img != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs),
            child: Text(
              l10n.placesPhotoCredit(img.author, img.license),
              key: const ValueKey('place-photo-credit'),
              style: t.labelSmall!.copyWith(color: p.textSecondary),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        Text(place.name(locale), style: t.headlineSmall),
        if (locale != 'ar')
          Text(
            place.arabicName,
            textDirection: TextDirection.rtl,
            style: t.titleMedium!.copyWith(color: p.textSecondary),
          ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            Chip(
              avatar: const Icon(Icons.location_city, size: 18),
              label: Text(l10n.cityName(place.city)),
            ),
            for (final PlaceCategory c in place.categories)
              Chip(
                avatar: Icon(categoryIcon(c), size: 18),
                label: Text(l10n.categoryName(c)),
              ),
          ],
        ),
        if (textOk) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.visitClassName(place.visitClass),
            key: const ValueKey('place-class'),
            style: t.labelLarge!.copyWith(color: p.primaryText),
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        DistanceLabel(target: place.point, fix: location.fix),
        const SizedBox(height: AppSpacing.sm),
        ListenableBuilder(
          listenable: app.places,
          builder: (context, _) {
            final bool saved = app.places.isSaved(place.id);
            final bool planned = app.places.isPlanned(place.id);
            final bool visited = app.places.isVisited(place.id);
            return Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                FilledButton.tonalIcon(
                  key: const ValueKey('place-view-map'),
                  onPressed: () => context.push(
                    AppRoutes.placesMap(
                      area: place.area ?? place.city.wire,
                      focus: place.id,
                    ),
                  ),
                  icon: const Icon(Icons.map_outlined),
                  label: Text(l10n.placesViewOnMap),
                ),
                FilledButton.tonalIcon(
                  key: const ValueKey('place-directions'),
                  onPressed: () =>
                      context.push(AppRoutes.placeDirections(place.id)),
                  icon: const Icon(Icons.explore_outlined),
                  label: Text(l10n.placesDirections),
                ),
                FilledButton.tonalIcon(
                  key: const ValueKey('place-save'),
                  onPressed: () => app.places.toggleSaved(place.id),
                  icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                  label: Text(saved ? l10n.placesUnsave : l10n.placesSave),
                ),
                FilledButton.tonalIcon(
                  key: const ValueKey('place-share'),
                  onPressed: copyLocation,
                  icon: const Icon(Icons.copy_outlined),
                  label: Text(l10n.placesShare),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('place-plan'),
                  onPressed: () => app.places.togglePlan(place.id),
                  icon: Icon(
                    planned ? Icons.playlist_add_check : Icons.playlist_add,
                  ),
                  label: Text(
                    planned ? l10n.placesRemovePlan : l10n.placesAddPlan,
                  ),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('place-visited'),
                  onPressed: () => app.places.toggleVisited(place.id),
                  icon: Icon(
                    visited ? Icons.check_circle : Icons.check_circle_outline,
                  ),
                  label: Text(
                    visited ? l10n.placesUnmarkVisited : l10n.placesMarkVisited,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.placesVisitNote,
          style: t.bodySmall!.copyWith(color: p.textSecondary),
        ),
        if (summary != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            summary,
            key: const ValueKey('place-summary'),
            style: t.bodyLarge,
          ),
        ],
        if (textOk && place.noSpecialWorship) ...[
          const SizedBox(height: AppSpacing.sm),
          InfoNote(
            key: const ValueKey('place-no-special'),
            text: '${l10n.placesNoSpecialWorship} ${l10n.placesNotRequired}',
          ),
        ],
        if (history != null)
          section(l10n.placesSectionHistory, [
            Text(history, style: t.bodyLarge),
          ], key: const ValueKey('place-history')),
        if (significance != null)
          section(l10n.placesSectionSignificance, [
            Text(significance, style: t.bodyLarge),
          ], key: const ValueKey('place-significance')),
        if (guidance.isNotEmpty)
          section(l10n.placesSectionGuidance, [
            for (final GuidanceKind k in GuidanceKind.values)
              if (guidance.any((g) => g.kind == k)) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(l10n.guidanceName(k), style: t.titleSmall),
                for (final PlaceGuidance g in guidance.where(
                  (g) => g.kind == k,
                ))
                  if (g.text.pick(locale) case final String s)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: AppSpacing.xs,
                        top: AppSpacing.xxs,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('•  '),
                          Expanded(child: Text(s, style: t.bodyMedium)),
                        ],
                      ),
                    ),
              ],
          ], key: const ValueKey('place-guidance')),
        if (refs.isNotEmpty)
          section(l10n.placesSectionReferences, [
            for (final PlaceReference r in refs)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(
                      child: Text(l10n.referenceText(r), style: t.bodyMedium),
                    ),
                  ],
                ),
              ),
          ], key: const ValueKey('place-references')),
        if (access != null)
          section(l10n.placesSectionAccess, [
            Text(access, style: t.bodyMedium),
          ]),
        section(l10n.placesSectionLocation, [
          SelectableText(
            l10n.placesCoordinates(
              '${place.point.lat.toStringAsFixed(5)}, ${place.point.lng.toStringAsFixed(5)}',
            ),
            style: t.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.placesCoordSource,
            style: t.bodySmall!.copyWith(color: p.textSecondary),
          ),
          const SizedBox(height: AppSpacing.sm),
          InfoNote(text: l10n.placesStraightLineNote),
        ]),
      ],
    );
  }
}
