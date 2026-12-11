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
/// theme.
///
/// First launch (owner's request): no language picker. The app name shows
/// for [firstLaunchPause], then the app opens on Home in Somali (the
/// default; the language can be changed in Settings). A returning user
/// goes to Home right after the first frame, with no delay.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// How long the app name stays on screen on the very first launch.
  static const Duration firstLaunchPause = Duration(milliseconds: 1500);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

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
      if (services.settings.onboarded) {
        context.go(AppRoutes.home);
        return;
      }
      _timer = Timer(SplashScreen.firstLaunchPause, () {
        if (!mounted) return;
        unawaited(services.settings.completeOnboarding());
        context.go(AppRoutes.home);
      });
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
