import 'package:flutter/material.dart';

import '../../../core/state/counter_controller.dart';
import 'counter_screen.dart';

/// S20 Sa'i counter (Phase 13). See [CounterScreen].
class SaiCounterScreen extends StatelessWidget {
  const SaiCounterScreen({
    super.key,
    this.stepId,
    this.ritual,
    this.practice = false,
    this.choose = false,
  });

  final String? stepId;
  final String? ritual;
  final bool practice;
  final bool choose;

  @override
  Widget build(BuildContext context) => CounterScreen(
    type: CounterType.sai,
    stepId: stepId,
    ritual: ritual,
    practice: practice,
    choose: choose,
  );
}
