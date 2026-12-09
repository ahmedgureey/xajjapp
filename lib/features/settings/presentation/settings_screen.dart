import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_info.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/counter_controller.dart';
import '../../../core/state/settings_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// The data actions of Settings → Data management, in screen order.
enum DataAction { search, bookmarks, checklist, learning, ritual, preferences }

/// S28 Settings (Phase 16): language, appearance, audio, accessibility,
/// data management and about. Every change applies at once and is saved
/// on the device.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppServices app = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([app.settings, app.counters]),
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
            const SizedBox(height: AppSpacing.md),
            _TextSizeChoices(settings: settings),
            SectionHeader(title: l10n.settingsAudio),
            _AudioSettings(settings: settings, counters: app.counters),
            SectionHeader(title: l10n.settingsAccessibility),
            _AccessibilitySettings(settings: settings),
            SectionHeader(title: l10n.settingsData),
            const _DataManagement(),
            SectionHeader(title: l10n.settingsAboutSection),
            const _AboutLinks(),
          ],
        );
      },
    );
  }
}

/// A small heading inside a section ("Midabka", "Cabbirka qoraalka").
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

class _TextSizeChoices extends StatelessWidget {
  const _TextSizeChoices({required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SubHeading(l10n.settingsTextSize, AppIcons.textSize),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Text(
            l10n.textSizeHint,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        for (final TextSizeOption size in TextSizeOption.values) ...[
          AppListCard(
            key: ValueKey('text-size-${size.name}'),
            leading: Icon(
              AppIcons.textSize,
              size: AppSizes.iconMd * (0.8 + (size.index * 0.15)),
            ),
            title: l10n.textSizeOption(size.name),
            selected: settings.textSize == size,
            isSingleChoice: true,
            showChevron: false,
            onTap: () => settings.setTextSize(size),
          ),
          const ListGap(),
        ],
        const _TextSizePreview(),
      ],
    );
  }
}

/// Live preview: the app's current text size in Somali (or the UI
/// language) and an Arabic sample with diacritics at religious-text size.
class _TextSizePreview extends StatelessWidget {
  const _TextSizePreview();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    return Container(
      key: const ValueKey('text-size-preview'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: p.evidenceBackground,
        border: Border.all(color: p.evidenceBorder),
        borderRadius: AppRadius.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.textSizePreviewTitle,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.textSizePreviewBody,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          ArabicText(l10n.textSizePreviewArabic),
        ],
      ),
    );
  }
}

/// A switch row with an icon, title and explanation (48 dp or taller).
class SettingsSwitch extends StatelessWidget {
  const SettingsSwitch({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Icon(icon, color: context.palette.goldText),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _AudioSettings extends StatelessWidget {
  const _AudioSettings({required this.settings, required this.counters});

  final SettingsController settings;
  final CounterController counters;

  static String speedText(BuildContext context, double speed) {
    final String n = speed == speed.roundToDouble()
        ? speed.toStringAsFixed(0)
        : speed.toString();
    return context.l10n.audioSpeedValue(n);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppSettings s = settings.settings;
    final int percent = (s.audioVolume * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SubHeading(l10n.audioDefaultSpeed, AppIcons.speed),
        Semantics(
          label: l10n.audioDefaultSpeed,
          child: AppSegmentedControl(
            key: const ValueKey('audio-speed'),
            labels: [
              for (final double v in AppSettings.audioSpeeds)
                speedText(context, v),
            ],
            selectedIndex: AppSettings.audioSpeeds.indexOf(s.audioSpeed),
            onChanged: (i) =>
                settings.setAudioSpeed(AppSettings.audioSpeeds[i]),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        SettingsSwitch(
          key: const ValueKey('audio-repeat'),
          icon: AppIcons.repeat,
          title: l10n.audioRepeatSetting,
          subtitle: l10n.audioRepeatHint,
          value: s.audioRepeat,
          onChanged: settings.setAudioRepeat,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(AppIcons.audio, color: context.palette.goldText),
          title: Text(l10n.audioVolumeSetting),
          subtitle: Text(l10n.audioVolumeHint),
          trailing: Text(
            l10n.audioVolumeValue(percent),
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
        Slider(
          key: const ValueKey('audio-volume'),
          value: s.audioVolume,
          divisions: 10,
          label: l10n.audioVolumeValue(percent),
          semanticFormatterCallback: (v) =>
              l10n.audioVolumeValue((v * 100).round()),
          onChanged: settings.setAudioVolume,
        ),
        InfoNote(text: l10n.audioNeverAutoplay),
        const SizedBox(height: AppSpacing.xs),
        SettingsSwitch(
          key: const ValueKey('counter-sound-setting'),
          icon: AppIcons.sound,
          title: l10n.counterSoundSetting,
          subtitle: l10n.counterSoundSettingHint,
          value: counters.sound,
          onChanged: counters.setSound,
        ),
        SettingsSwitch(
          key: const ValueKey('counter-vibrate-setting'),
          icon: AppIcons.vibration,
          title: l10n.counterVibrateSetting,
          subtitle: l10n.counterVibrateSettingHint,
          value: counters.vibrate,
          onChanged: counters.setVibrate,
        ),
      ],
    );
  }
}

class _AccessibilitySettings extends StatelessWidget {
  const _AccessibilitySettings({required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final bool systemMotion =
        MediaQuery.of(context).disableAnimations && !settings.reduceMotion;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSwitch(
          key: const ValueKey('a11y-large-text'),
          icon: AppIcons.textSize,
          title: l10n.a11yLargeText,
          subtitle: l10n.a11yLargeTextHint,
          value: settings.textSize.index >= TextSizeOption.large.index,
          onChanged: (on) => settings.setTextSize(
            on ? TextSizeOption.large : TextSizeOption.normal,
          ),
        ),
        SettingsSwitch(
          key: const ValueKey('a11y-high-contrast'),
          icon: AppIcons.contrast,
          title: l10n.a11yHighContrast,
          subtitle: l10n.a11yHighContrastHint,
          value: settings.highContrast,
          onChanged: settings.setHighContrast,
        ),
        SettingsSwitch(
          key: const ValueKey('a11y-reduce-motion'),
          icon: AppIcons.motion,
          title: l10n.a11yReduceMotion,
          subtitle: systemMotion
              ? l10n.a11ySystemMotionOn
              : l10n.a11yReduceMotionHint,
          value: settings.reduceMotion,
          onChanged: settings.setReduceMotion,
        ),
        SettingsSwitch(
          key: const ValueKey('a11y-readable'),
          icon: AppIcons.readable,
          title: l10n.a11yReadable,
          subtitle: l10n.a11yReadableHint,
          value: settings.readable,
          onChanged: settings.setReadable,
        ),
      ],
    );
  }
}

class _DataManagement extends StatelessWidget {
  const _DataManagement();

  static const Map<DataAction, IconData> _icons = {
    DataAction.search: AppIcons.history,
    DataAction.bookmarks: AppIcons.bookmark,
    DataAction.checklist: AppIcons.checklist,
    DataAction.learning: AppIcons.learn,
    DataAction.ritual: AppIcons.guided,
    DataAction.preferences: AppIcons.restore,
  };

  Future<void> _run(BuildContext context, DataAction action) async {
    final AppLocalizations l10n = context.l10n;
    final AppServices app = AppScope.of(context);
    final String name = action.name;
    final String body = action == DataAction.preferences
        ? l10n.dataActionBody(name)
        : '${l10n.dataActionBody(name)}\n\n${l10n.dataCannotUndo}';
    final bool ok = await showAppConfirmDialog(
      context,
      title: l10n.dataAction(name),
      message: body,
      confirmLabel: l10n.dataConfirm(name),
    );
    if (!ok) return;
    switch (action) {
      case DataAction.search:
        await app.searchHistory.clear();
      case DataAction.bookmarks:
        await app.bookmarks.clear();
      case DataAction.checklist:
        await app.checklist.reset();
      case DataAction.learning:
        await app.guide.resetAllLessons();
      case DataAction.ritual:
        await app.guide.resetAllSessions();
        await app.counters.resetAll();
      case DataAction.preferences:
        await app.settings.restoreDefaults();
        await app.counters.restoreFeedbackDefaults();
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.dataDone)));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoNote(text: l10n.dataContentKept),
        const SizedBox(height: AppSpacing.sm),
        for (final DataAction a in DataAction.values) ...[
          AppListCard(
            key: ValueKey('data-${a.name}'),
            leading: Icon(_icons[a]),
            title: l10n.dataAction(a.name),
            description: l10n.dataActionBody(a.name),
            showChevron: false,
            trailing: Icon(
              a == DataAction.preferences ? AppIcons.restore : AppIcons.delete,
              color: context.palette.error,
            ),
            onTap: () => _run(context, a),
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
        'settings-sources',
        AppIcons.sources,
        l10n.aboutSources,
        () => context.push(AppRoutes.sources),
      ),
      (
        'settings-verification',
        AppIcons.verification,
        l10n.aboutVerification,
        () => context.push(AppRoutes.reviewers),
      ),
      (
        'settings-privacy',
        AppIcons.privacy,
        l10n.screenPrivacy,
        () => context.push(AppRoutes.privacy),
      ),
      (
        'settings-acknowledgments',
        AppIcons.illustration,
        l10n.aboutAcknowledgments,
        () => context.push(AppRoutes.licences),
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
