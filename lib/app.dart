import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_locales.dart';
import 'core/state/app_scope.dart';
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
        builder: (context, _) => MaterialApp.router(
          onGenerateTitle: (context) => context.l10n.appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: widget.services.settings.themeMode,
          locale: widget.services.settings.locale,
          supportedLocales: AppLocales.all,
          localizationsDelegates: appLocalizationsDelegates,
          routerConfig: _router,
          // Respect system font scaling, capped so layouts stay usable (NFR-A11Y-06).
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            maxScaleFactor: AppSizes.maxTextScale,
            child: child!,
          ),
        ),
      ),
    );
  }
}
