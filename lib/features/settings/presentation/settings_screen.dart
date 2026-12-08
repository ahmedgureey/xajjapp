import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_locales.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/settings_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S28 placeholder. Language and theme switches work, so localisation,
/// RTL and dark mode can be tested. Final layout in Phase 09.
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
          ThemeMode.system: l10n.themeSystem,
          ThemeMode.light: l10n.themeLight,
          ThemeMode.dark: l10n.themeDark,
        };
        return Scaffold(
          appBar: AppTopBar(title: l10n.settingsTitle),
          body: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.screen,
              0,
              AppSpacing.screen,
              AppSpacing.xl,
            ),
            children: [
              Text(
                l10n.placeholderNotice('S28'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              SectionHeader(title: l10n.settingsLanguage),
              for (final Locale locale in AppLocales.all)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppListCard(
                    key: ValueKey('locale-${locale.languageCode}'),
                    leading: const Icon(AppIcons.language),
                    title: AppLocales.nativeNames[locale.languageCode]!,
                    selected:
                        settings.locale.languageCode == locale.languageCode,
                    onTap: () => settings.setLocale(locale.languageCode),
                  ),
                ),
              SectionHeader(title: l10n.settingsTheme),
              for (final MapEntry<ThemeMode, String> entry
                  in themeLabels.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppListCard(
                    key: ValueKey('theme-${entry.key.name}'),
                    leading: const Icon(AppIcons.theme),
                    title: entry.value,
                    selected: settings.themeMode == entry.key,
                    onTap: () => settings.setThemeMode(entry.key),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              AppListCard(
                leading: const Icon(AppIcons.about),
                title: 'About',
                onTap: () => context.push(AppRoutes.about),
              ),
              if (!kReleaseMode) ...[
                const SizedBox(height: AppSpacing.sm),
                AppListCard(
                  key: const ValueKey('design-system-link'),
                  leading: const Icon(Icons.palette_outlined),
                  title: l10n.designSystemTitle,
                  onTap: () => context.push(AppRoutes.designSystem),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
