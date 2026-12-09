import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';

/// S30d Privacy policy: plain facts, each true of the current build
/// (docs/PRIVACY_POLICY.md): bundled content, no account, no network
/// calls, analytics, ads or location, data kept on the device
/// (shared_preferences) and removable in Settings.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final List<(String, IconData, String, String)> facts = [
      (
        'offline',
        AppIcons.offline,
        l10n.privacyOfflineTitle,
        l10n.privacyOfflineBody,
      ),
      (
        'account',
        AppIcons.account,
        l10n.privacyNoAccountTitle,
        l10n.privacyNoAccountBody,
      ),
      (
        'tracking',
        AppIcons.privacy,
        l10n.privacyNoTrackingTitle,
        l10n.privacyNoTrackingBody,
      ),
      ('ads', AppIcons.privacy, l10n.privacyNoAdsTitle, l10n.privacyNoAdsBody),
      (
        'location',
        AppIcons.location,
        l10n.privacyNoLocationTitle,
        l10n.privacyNoLocationBody,
      ),
      (
        'stored',
        AppIcons.phone,
        l10n.privacyStoredTitle,
        l10n.privacyStoredBody,
      ),
      (
        'delete',
        AppIcons.delete,
        l10n.privacyDeleteTitle,
        l10n.privacyDeleteBody,
      ),
      (
        'changes',
        AppIcons.info,
        l10n.privacyChangesTitle,
        l10n.privacyChangesBody,
      ),
    ];
    return AppScrollPage(
      screenId: 'S30d',
      title: l10n.screenPrivacy,
      children: [
        Text(l10n.privacyIntro, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.md),
        for (final (String id, IconData icon, String title, String body)
            in facts) ...[
          AppListCard(
            key: ValueKey('privacy-$id'),
            leading: Icon(icon),
            title: title,
            description: body,
            showChevron: false,
          ),
          const ListGap(),
        ],
      ],
    );
  }
}
