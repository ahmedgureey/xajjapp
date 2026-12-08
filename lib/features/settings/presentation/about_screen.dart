import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/data/asset_paths.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';

/// S30 About. Reads the bundled manifest (offline asset loading). Sources,
/// reviewers and licences are added in a later phase.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final Future<Map<String, Object?>> manifest = AppScope.of(context)
        .jsonLoader
        .loadObject(AssetPaths.manifest);
    return AppScrollPage(
      screenId: 'S30',
      title: l10n.screenAbout,
      children: [
        const SizedBox(height: AppSpacing.md),
        Center(child: KaabaIcon(size: 72, bandColor: context.palette.gold)),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.appTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.md),
        FutureBuilder<Map<String, Object?>>(
          future: manifest,
          builder: (context, snapshot) {
            final Object? version = snapshot.data?['contentVersion'];
            return AppListCard(
              leading: const Icon(AppIcons.info),
              title: snapshot.hasError
                  ? l10n.errorTitle
                  : l10n.aboutContentVersion(version is String ? version : '…'),
              subtitle: l10n.aboutContentChannel(AppConfig.contentChannel.name),
              showChevron: false,
            );
          },
        ),
        const ListGap(),
        AppListCard(
          leading: const Icon(AppIcons.offline),
          title: l10n.privacyOfflineTitle,
          description: l10n.privacyOfflineBody,
          showChevron: false,
        ),
        const SizedBox(height: AppSpacing.md),
        const PendingNotice.feature(),
      ],
    );
  }
}
