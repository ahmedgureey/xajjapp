import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_info.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/settings_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// The data actions of Settings → Data management, in screen order.
enum DataAction { search, bookmarks, checklist, learning, ritual, preferences }

/// S28 Settings (Phase 16): language, appearance and about. Every change applies at once and is saved
/// on the device.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppServices app = AppScope.of(context);
    return ListenableBuilder(
      listenable: app.settings,
      builder: (context, _) {
        final AppLocalizations l10n = context.l10n;
        final SettingsController settings = app.settings;
        return AppScrollPage(
          screenId: 'S28',
          title: l10n.settingsTitle,
          children: [
            SectionHeader(title: l10n.settingsLanguage),
            LanguageSelector(
              selectedCode: settings.locale.languageCode,
              onSelected: settings.setLocale,
            ),
            SectionHeader(title: l10n.settingsAppearance),
            _ThemeChoices(settings: settings),
            SectionHeader(title: l10n.settingsAboutSection),
            const _AboutLinks(),
          ],
        );
      },
    );
  }
}

/// A small heading inside a section ("Midabka").
class _SubHeading extends StatelessWidget {
  const _SubHeading(this.text, this.icon);

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Semantics(
        header: true,
        child: Row(
          children: [
            Icon(icon, color: context.palette.goldText, size: AppSizes.iconMd),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(text, style: Theme.of(context).textTheme.titleSmall),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeChoices extends StatelessWidget {
  const _ThemeChoices({required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final Map<ThemeMode, (String, IconData)> options = {
      ThemeMode.light: (l10n.themeLight, Icons.light_mode_outlined),
      ThemeMode.dark: (l10n.themeDark, AppIcons.theme),
      ThemeMode.system: (l10n.themeSystem, AppIcons.phone),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SubHeading(l10n.settingsThemeTitle, AppIcons.theme),
        for (final MapEntry<ThemeMode, (String, IconData)> o
            in options.entries) ...[
          AppListCard(
            key: ValueKey('theme-${o.key.name}'),
            leading: Icon(o.value.$2),
            title: o.value.$1,
            selected: settings.themeMode == o.key,
            isSingleChoice: true,
            showChevron: false,
            onTap: () => settings.setThemeMode(o.key),
          ),
          const ListGap(),
        ],
      ],
    );
  }
}

class _AboutLinks extends StatelessWidget {
  const _AboutLinks();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final List<(String, IconData, String, VoidCallback)> links = [
      (
        'settings-about',
        AppIcons.about,
        l10n.screenAbout,
        () => context.push(AppRoutes.about),
      ),
      (
        'settings-privacy',
        AppIcons.privacy,
        l10n.screenPrivacy,
        () => context.push(AppRoutes.privacy),
      ),
      (
        'settings-licenses',
        AppIcons.licenses,
        l10n.aboutLicenses,
        () => showLicensePage(
          context: context,
          applicationName: l10n.appTitle,
          applicationVersion: AppInfo.version,
        ),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (String key, IconData icon, String title, VoidCallback tap)
            in links) ...[
          AppListCard(
            key: ValueKey(key),
            leading: Icon(icon),
            title: title,
            onTap: tap,
          ),
          const ListGap(),
        ],
        if (!kReleaseMode)
          AppListCard(
            key: const ValueKey('design-system-link'),
            leading: const Icon(Icons.palette_outlined),
            title: l10n.designSystemTitle,
            onTap: () => context.push(AppRoutes.designSystem),
          ),
      ],
    );
  }
}
