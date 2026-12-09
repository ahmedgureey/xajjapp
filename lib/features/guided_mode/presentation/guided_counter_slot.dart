import 'package:flutter/material.dart';

import '../../../core/content/content_models.dart';
import '../../../navigation/app_routes.dart';

/// Integration point for the Tawaf and Sa'i counters in Guided Mode
/// (Phase 12, completed in Phase 13).
///
/// A step marked with the `tawaf_counter` or `sai_counter` icon is where a
/// counter belongs. Until Phase 13 delivers working counters,
/// [countersAvailable] is false and this widget shows nothing, so no
/// unusable button or counter value appears in the guide.
class GuidedCounterSlot extends StatelessWidget {
  const GuidedCounterSlot({
    super.key,
    required this.ritual,
    required this.step,
  });

  final String ritual;
  final GuideStep step;

  /// Set to true in Phase 13, together with the counter screens.
  static const bool countersAvailable = false;

  /// The counter route that belongs to [step], if any.
  static String? routeFor(GuideStep step) => switch (step.icon) {
    'tawaf_counter' => AppRoutes.tawafCounter,
    'sai_counter' => AppRoutes.saiCounter,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    if (!countersAvailable || routeFor(step) == null) {
      return const SizedBox.shrink();
    }
    // Phase 13: link to the counter for this step.
    return const SizedBox.shrink();
  }
}
