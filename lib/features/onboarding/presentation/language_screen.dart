import 'package:flutter/material.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/state/settings_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/placeholder_screen.dart';
import '../../../shared/widgets/widgets.dart';

/// S02 placeholder with the working language picker (Phase 04).
/// The full onboarding flow comes in Phase 05. See docs/SCREEN_FLOW.md.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsController settings = AppScope.of(context).settings;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => PlaceholderScreen(
        screenId: 'S02',
        title: context.l10n.screenLanguage,
        children: [
          Text(
            context.l10n.languageSelectorHint,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          LanguageSelector(
            selectedCode: settings.locale.languageCode,
            onSelected: settings.setLocale,
          ),
        ],
      ),
    );
  }
}
