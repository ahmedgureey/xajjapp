import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/design_tokens.dart';
import '../l10n/l10n.dart';
import '../shared/widgets/app_bottom_nav.dart';

/// Scaffold with the reference's 4-item bottom bar:
/// Hoyga · Raadi · Kaydi · Dejin. Each tab keeps its own state
/// (indexed stack), so switching tabs never loses a search or scroll.
///
/// Back (Android button or predictive gesture): on Search, Bookmarks or
/// Settings it returns to Home; only on Home does it leave the app.
/// Full-screen pages sit above the shell and pop normally (iOS swipe-back
/// included).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final bool onHome = navigationShell.currentIndex == 0;
    return PopScope(
      canPop: onHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigationShell.goBranch(0);
      },
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: AppBottomNav(
          selectedIndex: navigationShell.currentIndex,
          // Tapping the active tab returns to its root.
          onSelected: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          items: [
            AppNavItem(
              icon: AppIcons.home,
              selectedIcon: AppIcons.homeSelected,
              label: l10n.navHome,
            ),
            AppNavItem(
              icon: AppIcons.search,
              selectedIcon: AppIcons.search,
              label: l10n.navSearch,
            ),
            AppNavItem(
              icon: AppIcons.bookmark,
              selectedIcon: AppIcons.bookmarkSelected,
              label: l10n.navBookmarks,
            ),
            AppNavItem(
              icon: AppIcons.settings,
              selectedIcon: AppIcons.settingsSelected,
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
