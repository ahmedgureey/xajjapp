import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/config/app_info.dart';
import '../../../core/data/asset_paths.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S30 About: name, purpose, app and content version, the real
/// verification state, and links to sources, privacy and credits.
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
        Center(
          child: ExcludeSemantics(
            child: KaabaIcon(size: 72, bandColor: context.palette.gold),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          header: true,
          child: Text(
            l10n.appTitle,
            key: const ValueKey('about-name'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.aboutAppBody,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.md),
        AppListCard(
          key: const ValueKey('about-version'),
          leading: const Icon(AppIcons.info),
          title: l10n.aboutAppVersion('${AppInfo.version}+${AppInfo.build}'),
          showChevron: false,
        ),
        const ListGap(),
        FutureBuilder<Map<String, Object?>>(
          future: manifest,
          builder: (context, snapshot) {
            final Object? version = snapshot.data?['contentVersion'];
            return AppListCard(
              key: const ValueKey('about-content-version'),
              leading: const Icon(AppIcons.sources),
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
          key: const ValueKey('about-verification'),
          leading: const Icon(AppIcons.verification),
          title: l10n.aboutVerification,
          description: l10n.verifyStatusBody,
          onTap: () => context.push(AppRoutes.reviewers),
        ),
        const ListGap(),
        AppListCard(
          leading: const Icon(AppIcons.sources),
          title: l10n.aboutSources,
          onTap: () => context.push(AppRoutes.sources),
        ),
        const ListGap(),
        AppListCard(
          leading: const Icon(AppIcons.privacy),
          title: l10n.screenPrivacy,
          onTap: () => context.push(AppRoutes.privacy),
        ),
        const ListGap(),
        AppListCard(
          leading: const Icon(AppIcons.illustration),
          title: l10n.aboutAcknowledgments,
          onTap: () => context.push(AppRoutes.licences),
        ),
      ],
    );
  }
}
