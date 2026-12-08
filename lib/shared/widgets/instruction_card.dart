import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';

/// "Sida loo sameeyo" — a short checklist of how to perform a step.
class InstructionCard extends StatelessWidget {
  const InstructionCard({super.key, required this.items, this.title});

  final List<String> items;

  /// Defaults to "Sida loo sameeyo" / "How to do it".
  final String? title;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title ?? context.l10n.howToDoIt, style: t.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        for (final String item in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 2),
                  child: Icon(
                    AppIcons.check,
                    color: p.success,
                    size: AppSizes.iconMd,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: Text(item, style: t.bodyLarge)),
              ],
            ),
          ),
      ],
    );
  }
}
