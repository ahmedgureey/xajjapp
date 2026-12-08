import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/state/settings_controller.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S02 Choose language (first launch). The choice applies at once and is
/// saved; "Continue" marks onboarding done and opens Home, so the next
/// launch goes straight to Home.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsController settings = AppScope.of(context).settings;
    final TextTheme t = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => AppScrollPage(
        screenId: 'S02',
        title: context.l10n.screenLanguage,
        children: [
          Center(child: KaabaIcon(size: 72, bandColor: context.palette.gold)),
          const SizedBox(height: AppSpacing.md),
          Text(
            context.l10n.languageSelectorHint,
            textAlign: TextAlign.center,
            style: t.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.lg),
          LanguageSelector(
            selectedCode: settings.locale.languageCode,
            onSelected: settings.setLocale,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            key: const ValueKey('onboarding-continue'),
            label: context.l10n.onboardingContinue,
            onPressed: () async {
              await settings.completeOnboarding();
              if (context.mounted) context.go(AppRoutes.home);
            },
          ),
        ],
      ),
    );
  }
}
