import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S07 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class HajjTypesScreen extends StatelessWidget {
  const HajjTypesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      screenId: 'S07',
      title: 'Hajj types',
      links: [
        PlaceholderLink("Tamattu'", '/guides/hajj/tamattu'),
        PlaceholderLink('Qiraan', '/guides/hajj/qiran'),
        PlaceholderLink('Ifraad', '/guides/hajj/ifrad'),
      ],
    );
  }
}
