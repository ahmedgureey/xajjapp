import 'package:flutter/material.dart';

import '../../core/constants/app_locales.dart';
import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';
import 'app_list_card.dart';

/// Language picker from the reference (selected row filled green).
///
/// Shows each language by its own name ("Soomaali", "English", "العربية")
/// and, underneath, its name in the current UI language. Choosing a row
/// calls [onSelected] at once; the app rebuilds in the new language
/// without a restart.
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({
    super.key,
    required this.selectedCode,
    required this.onSelected,
  });

  final String selectedCode;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final Locale locale in AppLocales.all)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _option(context, l10n, locale.languageCode),
          ),
      ],
    );
  }

  Widget _option(BuildContext context, AppLocalizations l10n, String code) {
    final String native = AppLocales.nativeNames[code]!;
    final String translated = translatedLanguageName(l10n, code);
    final bool selected = code == selectedCode;
    return AppListCard(
      key: ValueKey('locale-$code'),
      leading: _LanguageMark(code: code, selected: selected),
      title: native,
      titleLocale: Locale(code),
      subtitle: translated == native ? null : translated,
      selected: selected,
      showChevron: false,
      onTap: () => onSelected(code),
      isSingleChoice: true,
    );
  }
}

/// Name of the language [code] in the current UI language.
String translatedLanguageName(AppLocalizations l10n, String code) =>
    switch (code) {
      'so' => l10n.languageSomali,
      'en' => l10n.languageEnglish,
      'ar' => l10n.languageArabic,
      _ => code,
    };

/// Round mark with a short script sample, so the right language can be
/// found by shape even before the user can read the UI language.
class _LanguageMark extends StatelessWidget {
  const _LanguageMark({required this.code, required this.selected});

  final String code;
  final bool selected;

  static const Map<String, String> _marks = {'so': 'So', 'en': 'En', 'ar': 'ع'};

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return ExcludeSemantics(
      child: Container(
        width: AppSizes.stepBadge,
        height: AppSizes.stepBadge,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? p.onPrimary : p.goldContainer,
        ),
        child: Text(
          _marks[code] ?? code,
          locale: Locale(code),
          textScaler: TextScaler.noScaling,
          style: Theme.of(context).textTheme.labelLarge!
              .copyWith(color: selected ? p.primary : p.onGoldContainer),
        ),
      ),
    );
  }
}
