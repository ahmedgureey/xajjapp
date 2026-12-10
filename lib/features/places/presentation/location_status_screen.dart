import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../location_service.dart';
import 'place_widgets.dart';

/// P15 Location permission and GPS status.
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
