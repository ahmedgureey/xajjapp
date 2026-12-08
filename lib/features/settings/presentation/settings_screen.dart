import 'package:flutter/material.dart';

import '../../../core/constants/app_locales.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/settings_controller.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/placeholder_screen.dart';

/// S28 placeholder (Phase 02). Language and theme switches are real,
/// so localisation, RTL and dark mode can be tested. Final UI in Phase 09.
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
        return PlaceholderScreen(
          screenId: 'S28',
          title: l10n.settingsTitle,
          children: [
            _SectionHeader(l10n.settingsLanguage),
            for (final Locale locale in AppLocales.all)
              _ChoiceTile(
                key: ValueKey('locale-${locale.languageCode}'),
                label: AppLocales.nativeNames[locale.languageCode]!,
                selected: settings.locale.languageCode == locale.languageCode,
                onTap: () => settings.setLocale(locale.languageCode),
              ),
            _SectionHeader(l10n.settingsTheme),
            for (final MapEntry<ThemeMode, String> entry in themeLabels.entries)
              _ChoiceTile(
                key: ValueKey('theme-${entry.key.name}'),
                label: entry.value,
                selected: settings.themeMode == entry.key,
                onTap: () => settings.setThemeMode(entry.key),
              ),
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 4),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      selected: selected,
      trailing: selected ? const Icon(Icons.check) : null,
      onTap: onTap,
    );
  }
}
