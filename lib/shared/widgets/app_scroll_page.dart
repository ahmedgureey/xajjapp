import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import 'app_top_bar.dart';

/// Standard full-screen page: top bar and a scrolling column of content,
/// centred and width-capped on tablets.
///
/// The scaffold key is `screen-<screenId>` (docs/SCREEN_FLOW.md IDs), so
/// tests and reports can find a screen without reading its text.
class AppScrollPage extends StatelessWidget {
  const AppScrollPage({
    super.key,
    required this.screenId,
    required this.title,
    required this.children,
    this.overline,
    this.actions,
    this.bottomBar,
  });

  final String screenId;
  final String title;
  final String? overline;
  final List<Widget>? actions;
  final List<Widget> children;

  /// Fixed bar under the content (Guided Mode's step buttons).
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: ValueKey('screen-$screenId'),
      appBar: AppTopBar(title: title, overline: overline, actions: actions),
      bottomNavigationBar: bottomBar,
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.screen,
                AppSpacing.xs,
                AppSpacing.screen,
                AppSpacing.xl,
              ),
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// Vertical gap between cards in a list.
class ListGap extends StatelessWidget {
  const ListGap({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(height: AppSpacing.sm);
}
