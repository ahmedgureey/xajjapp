import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_locales.dart';
import 'core/state/app_scope.dart';
import 'core/state/settings_controller.dart';
import 'core/theme/design_tokens.dart';
import 'l10n/l10n.dart';
import 'navigation/app_router.dart';

class HagahaApp extends StatefulWidget {
  const HagahaApp({super.key, required this.services, this.initialLocation});

  final AppServices services;

  /// Defaults to Home (tests); `main` starts at the splash screen.
  final String? initialLocation;

  @override
  State<HagahaApp> createState() => _HagahaAppState();
}

class _HagahaAppState extends State<HagahaApp> {
  late final GoRouter _router = widget.initialLocation == null
      ? createAppRouter()
      : createAppRouter(initialLocation: widget.initialLocation!);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      services: widget.services,
      child: ListenableBuilder(
        listenable: widget.services.settings,
        builder: (context, _) {
          final AppSettings s = widget.services.settings.settings;
          ThemeData theme(Brightness b, {bool contrast = false}) => AppTheme.of(
            b,
            highContrast: contrast || s.highContrast,
            readable: s.readable,
            reduceMotion: s.reduceMotion,
            arabicScript: widget.services.settings.locale.languageCode == 'ar',
            sepia: s.sepia,
          );
          return MaterialApp.router(
            onGenerateTitle: (context) => context.l10n.appTitle,
            debugShowCheckedModeBanner: false,
            theme: theme(Brightness.light),
            darkTheme: theme(Brightness.dark),
            // Used when the phone's own high-contrast setting is on.
            highContrastTheme: theme(Brightness.light, contrast: true),
            highContrastDarkTheme: theme(Brightness.dark, contrast: true),
            themeMode: s.themeMode,
            themeAnimationDuration: s.reduceMotion
                ? Duration.zero
                : kThemeAnimationDuration,
            locale: widget.services.settings.locale,
            supportedLocales: AppLocales.all,
            localizationsDelegates: appLocalizationsDelegates,
            routerConfig: _router,
            builder: (context, child) =>
                AppMediaSettings(settings: s, child: child!),
          );
        },
      ),
    );
  }
}

/// Applies the text size and reduced-motion choices on top of the
/// phone's own settings (NFR-A11Y-06):
///
/// * text scale = system scale × the chosen size, capped at
///   [AppSizes.maxTextScale] so layouts stay usable;
/// * motion is reduced when the user or the system asks for it.
class AppMediaSettings extends StatelessWidget {
  const AppMediaSettings({
    super.key,
    required this.settings,
    required this.child,
  });

  final AppSettings settings;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final MediaQueryData mq = MediaQuery.of(context);
    final double scale = (mq.textScaler.scale(100) / 100).clamp(
      0.8,
      AppSizes.maxTextScale,
    );
    final bool reduce = settings.reduceMotion || mq.disableAnimations;
    Widget result = child;
    if (reduce && !settings.reduceMotion) {
      // The system setting alone: the theme still has transitions.
      result = Theme(
        data: Theme.of(context)
            .copyWith(pageTransitionsTheme: AppTheme.instantTransitions),
        child: result,
      );
    }
    return MediaQuery(
      data: mq.copyWith(
        textScaler: TextScaler.linear(scale),
        disableAnimations: reduce,
      ),
      child: result,
    );
  }
}
