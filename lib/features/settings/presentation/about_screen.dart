import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_info.dart';
import '../../../core/data/asset_paths.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S30 About: app icon, name, purpose, app version and the sources.
/// Content version, verification, privacy and credits cards were removed at
/// the owner's request (their screens and data are kept).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S30',
      title: l10n.screenAbout,
      children: [
        const SizedBox(height: AppSpacing.md),
        Center(
          child: ExcludeSemantics(
            child: Image.asset(
              AssetPaths.appIcon,
              width: 96,
              height: 96,
              filterQuality: FilterQuality.medium,
            ),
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
        AppListCard(
          leading: const Icon(AppIcons.sources),
          title: l10n.aboutSources,
          onTap: () => context.push(AppRoutes.sources),
        ),
      ],
    );
  }
}
