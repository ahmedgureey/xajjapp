import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/state/settings_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S28 Settings. Language and theme (Light / Dark / System) work and are
/// saved. Text size and audio are shown as "Coming soon" (Phase 16).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsController settings = AppScope.of(context).settings;
    final AppLocalizations l10n = context.l10n;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final Map<ThemeMode, String> themeLabels = {
          ThemeMode.light: l10n.themeLight,
          ThemeMode.dark: l10n.themeDark,
          ThemeMode.system: l10n.themeSystem,
        };
        return AppScrollPage(
          screenId: 'S28',
          title: l10n.settingsTitle,
          children: [
            SectionHeader(title: l10n.settingsLanguage),
            LanguageSelector(
              selectedCode: settings.locale.languageCode,
              onSelected: settings.setLocale,
            ),
            SectionHeader(title: l10n.settingsTheme),
            for (final MapEntry<ThemeMode, String> entry
                in themeLabels.entries) ...[
              AppListCard(
                key: ValueKey('theme-${entry.key.name}'),
                leading: const Icon(AppIcons.theme),
                title: entry.value,
                selected: settings.themeMode == entry.key,
                isSingleChoice: true,
                showChevron: false,
                onTap: () => settings.setThemeMode(entry.key),
              ),
              const ListGap(),
            ],
            const SizedBox(height: AppSpacing.sm),
            AppListCard(
              key: const ValueKey('settings-text-size'),
              leading: const Icon(AppIcons.textSize),
              title: l10n.settingsTextSize,
              badge: const ComingSoonBadge(),
            ),
            const ListGap(),
            AppListCard(
              key: const ValueKey('settings-audio'),
              leading: const Icon(AppIcons.audio),
              title: l10n.settingsAudio,
              badge: const ComingSoonBadge(),
            ),
            SectionHeader(title: l10n.settingsInfo),
            AppListCard(
              key: const ValueKey('settings-about'),
              leading: const Icon(AppIcons.about),
              title: l10n.screenAbout,
              onTap: () => context.push(AppRoutes.about),
            ),
            const ListGap(),
            AppListCard(
              key: const ValueKey('settings-privacy'),
              leading: const Icon(AppIcons.privacy),
              title: l10n.screenPrivacy,
              onTap: () => context.push(AppRoutes.privacy),
            ),
            if (!kReleaseMode) ...[
              const ListGap(),
              AppListCard(
                key: const ValueKey('design-system-link'),
                leading: const Icon(Icons.palette_outlined),
                title: l10n.designSystemTitle,
                onTap: () => context.push(AppRoutes.designSystem),
              ),
            ],
          ],
        );
      },
    );
  }
}
