import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';

/// S30d Privacy: plain facts about how the app handles data. Each line is
/// true of the current build: bundled content, no account, no network
/// calls or analytics, settings kept on the device (shared_preferences).
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final List<(IconData, String, String)> facts = [
      (AppIcons.offline, l10n.privacyOfflineTitle, l10n.privacyOfflineBody),
      (AppIcons.account, l10n.privacyNoAccountTitle, l10n.privacyNoAccountBody),
      (
        AppIcons.privacy,
        l10n.privacyNoTrackingTitle,
        l10n.privacyNoTrackingBody,
      ),
      (AppIcons.phone, l10n.privacyLocalTitle, l10n.privacyLocalBody),
    ];
    return AppScrollPage(
      screenId: 'S30d',
      title: l10n.screenPrivacy,
      children: [
        for (final (IconData icon, String title, String body) in facts) ...[
          AppListCard(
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
