import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

import '../../../shared/widgets/placeholder_screen.dart';

/// S07 placeholder (Phase 02). See docs/SCREEN_FLOW.md.
class HajjTypesScreen extends StatelessWidget {
  const HajjTypesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      screenId: 'S07',
      title: context.l10n.screenHajjTypes,
      links: [
        PlaceholderLink(
          context.l10n.hajjTypeTitle('tamattu'),
          '/guides/hajj/tamattu',
        ),
        PlaceholderLink(
          context.l10n.hajjTypeTitle('qiran'),
          '/guides/hajj/qiran',
        ),
        PlaceholderLink(
          context.l10n.hajjTypeTitle('ifrad'),
          '/guides/hajj/ifrad',
        ),
      ],
    );
  }
}
