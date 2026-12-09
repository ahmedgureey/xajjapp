import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S01 Splash: logo and app name on the brand green, matching the native
/// launch screen.
///
/// Language and theme are already restored before `runApp` (see
/// `bootstrap`), so the first frame is drawn in the user's language and
/// theme. No delay is added: right after the first frame the app moves on
/// to the language screen (first launch) or Home.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final AppServices services = AppScope.of(context);
      // Deferred until the first frame is drawn (Phase 18): warm the Home
      // artwork and start loading the content in the background, so the
      // first guide or search opens without a loading frame.
      AssetSvgIcon.precacheHome(context);
      unawaited(services.content.load());
      final bool onboarded = services.settings.onboarded;
      context.go(onboarded ? AppRoutes.home : AppRoutes.onboardingLanguage);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Scaffold(
      key: const ValueKey('screen-S01'),
      backgroundColor: AppColors.green700,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              KaabaIcon(size: 96, bandColor: p.gold),
              const SizedBox(height: AppSpacing.lg),
              Text(
                context.l10n.appTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium!
                    .copyWith(color: AppColors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
