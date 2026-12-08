import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';
import 'app_list_card.dart';
import 'app_top_bar.dart';

/// A link shown on a placeholder screen. Always pushes, so Back works.
class PlaceholderLink {
  const PlaceholderLink(this.label, this.location);

  final String label;
  final String location;
}

/// Temporary screen used to test navigation (Phase 02). Uses the design
/// system components; replaced feature by feature from Phase 08 onward.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.screenId,
    required this.title,
    this.links = const [],
    this.children = const [],
  });

  final String screenId;
  final String title;
  final List<PlaceholderLink> links;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(title: title),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.screen,
            AppSpacing.xs,
            AppSpacing.screen,
            AppSpacing.xl,
          ),
          children: [
            Text(
              context.l10n.placeholderNotice(screenId),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            ...children,
            for (final PlaceholderLink link in links)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppListCard(
                  title: link.label,
                  onTap: () => context.push(link.location),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
