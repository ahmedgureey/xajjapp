import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/app_info.dart';
import '../../../core/constants/app_locales.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/settings_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S28 Settings (owner's design, after Phase 07): grouped cards.
///
/// * Language: one card, a radio row per language in its own script.
/// * Appearance: "Screen colour" as a three-part switch: light, dark and
///   sepia ("Bunni"). Until one is chosen the app follows the phone, and
///   the matching light or dark choice shows as selected.
/// * Contact: WhatsApp number and email; a tap opens WhatsApp or the mail
///   app, or copies the value when no app can open it.
/// * About the app.
///
/// Privacy and the open-source licence list were removed at the owner's
/// request. Every change applies at once and is saved on the device.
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
            _GroupLabel(l10n.settingsLanguage),
            _LanguageCard(settings: settings),
            _GroupLabel(l10n.settingsAppearance),
            _AppearanceCard(settings: settings),
            const SizedBox(height: AppSpacing.lg),
            const _ContactCard(),
            const SizedBox(height: AppSpacing.md),
            AppListCard(
              key: const ValueKey('settings-about'),
              leading: const Icon(AppIcons.about),
              title: l10n.screenAbout,
              onTap: () => context.push(AppRoutes.about),
            ),
          ],
        );
      },
    );
  }
}

/// Small grey label above a card ("Luqadda", "Muuqaalka").
class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.xxs,
        top: AppSpacing.lg,
        bottom: AppSpacing.xs,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelLarge!
              .copyWith(color: context.palette.textSecondary),
        ),
      ),
    );
  }
}

/// White rounded card that holds a group.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return AppSurface(padding: padding, radius: AppRadius.xlAll, child: child);
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    const List<String> codes = ['so', 'ar', 'en'];
    final String current = settings.locale.languageCode;
    return _Card(
      child: Column(
        children: [
          for (int i = 0; i < codes.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: AppSpacing.md,
                endIndent: AppSpacing.md,
                color: p.border,
              ),
            _RadioRow(
              key: ValueKey('locale-${codes[i]}'),
              label: AppLocales.nativeNames[codes[i]]!,
              locale: Locale(codes[i]),
              style: t.titleMedium!.copyWith(
                color: codes[i] == current ? p.primaryText : p.textPrimary,
              ),
              selected: codes[i] == current,
              onTap: () => settings.setLocale(codes[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _RadioRow extends StatelessWidget {
  const _RadioRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.style,
    required this.locale,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final TextStyle style;
  final Locale locale;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.listItemMinHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  // Each name in its own script, all aligned to the start.
                  child: Text(label, locale: locale, style: style),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? p.primary : p.textSecondary,
                  size: AppSizes.iconLg,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard({required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    // Which choice is on: sepia, an explicit light/dark, or (by default)
    // the phone's own brightness.
    final String current = settings.sepia
        ? 'sepia'
        : switch (settings.themeMode) {
            ThemeMode.light => 'light',
            ThemeMode.dark => 'dark',
            ThemeMode.system =>
              MediaQuery.platformBrightnessOf(context) == Brightness.dark
                  ? 'dark'
                  : 'light',
          };
    final List<(String, String, IconData, VoidCallback)> options = [
      (
        'light',
        l10n.themeLight,
        Icons.light_mode_outlined,
        () => settings.setThemeMode(ThemeMode.light),
      ),
      (
        'dark',
        l10n.themeDark,
        Icons.dark_mode,
        () => settings.setThemeMode(ThemeMode.dark),
      ),
      ('sepia', l10n.themeSepia, Icons.menu_book, settings.setSepia),
    ];
    return _Card(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.settingsScreenColor, style: t.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          // A soft track with three equal choices; the chosen one is a
          // raised mint pill. Labels wrap instead of overflowing at large
          // text.
          Container(
            padding: const EdgeInsets.all(AppSpacing.xxs),
            decoration: BoxDecoration(
              color: p.surfaceMuted,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: p.border),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < options.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.xxs),
                    Expanded(
                      child: _Segment(
                        key: ValueKey('theme-${options[i].$1}'),
                        label: options[i].$2,
                        icon: options[i].$3,
                        selected: current == options[i].$1,
                        onTap: options[i].$4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final Color fg = selected ? p.primaryText : p.textSecondary;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: label,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? p.primaryContainer : Colors.transparent,
          borderRadius: AppRadius.mdAll,
          border: Border.all(
            color: selected
                ? p.primary.withValues(alpha: 0.35)
                : Colors.transparent,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: p.shadow,
                    blurRadius: 6,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: AppRadius.mdAll,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTouchTarget + AppSpacing.md,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xxs,
                  vertical: AppSpacing.xs,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: AppSizes.iconMd, color: fg),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelLarge!.copyWith(
                        color: fg,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Contact": WhatsApp and email of the app's owner. A tap opens WhatsApp
/// or the mail app.
class _ContactCard extends StatelessWidget {
  const _ContactCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    return _Card(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.settingsContact,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ContactRow(
            key: const ValueKey('contact-whatsapp'),
            icon: Icons.chat,
            iconColor: p.success,
            badge: p.successContainer,
            label: l10n.contactWhatsApp,
            value: AppInfo.contactWhatsApp,
            uri: AppInfo.whatsAppUri,
          ),
          const SizedBox(height: AppSpacing.xs),
          _ContactRow(
            key: const ValueKey('contact-email'),
            icon: Icons.mail_outline,
            iconColor: p.primary,
            badge: p.primaryContainer,
            label: l10n.contactEmail,
            value: AppInfo.contactEmail,
            uri: AppInfo.emailUri,
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.badge,
    required this.label,
    required this.value,
    required this.uri,
  });

  final IconData icon;
  final Color iconColor;
  final Color badge;
  final String label;
  final String value;

  /// Opened in WhatsApp or the mail app. If no app can open it, the value
  /// is copied instead.
  final Uri uri;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final AppLocalizations l10n = context.l10n;
    return Semantics(
      button: true,
      label: label,
      value: value,
      hint: l10n.contactOpenHint,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppRadius.lgAll,
        onTap: () async {
          bool opened = false;
          try {
            opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
          } on Exception {
            opened = false;
          }
          if (opened) return;
          await Clipboard.setData(ClipboardData(text: value));
          if (!context.mounted) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.contactCopied)));
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: badge,
                  borderRadius: AppRadius.lgAll,
                ),
                child: Icon(icon, color: iconColor, size: AppSizes.iconMd),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: t.bodyMedium!.copyWith(color: p.textSecondary),
                    ),
                    // Numbers and addresses always read left to right.
                    // One line: shrinks a little on narrow phones.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        value,
                        textDirection: TextDirection.ltr,
                        style: t.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
