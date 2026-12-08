import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';

/// Gold-tinted hint box with an info icon ("Toddoba wareeg ayaa la sameeyaa.").
class InfoNote extends StatelessWidget {
  const InfoNote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: p.evidenceBackground,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: p.evidenceBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(AppIcons.info, color: p.goldText, size: AppSizes.iconMd),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: p.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
