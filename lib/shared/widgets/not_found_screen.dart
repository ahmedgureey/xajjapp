import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import 'app_top_bar.dart';
import 'state_views.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: ''),
      body: EmptyState(title: context.l10n.pageNotFound),
    );
  }
}
