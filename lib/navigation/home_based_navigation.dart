import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';

/// Opens a top-level screen with Home underneath it (Phase 19, BUG-003).
///
/// Screens such as `/guided` and `/guides` sit outside the bottom-navigation
/// shell. `context.go` to them used to leave a one-page stack: the top bar
/// had no back button and the Android back button closed the app. Going
/// Home first and pushing the screen keeps Back working.
extension HomeBasedNavigation on BuildContext {
  void goViaHome(String location) {
    go(AppRoutes.home);
    push(location);
  }
}
