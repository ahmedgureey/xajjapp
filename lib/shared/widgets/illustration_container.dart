import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import 'review_status_label.dart';

/// Frame for educational illustrations (SVG from Phase 12).
///
/// The content is forced left-to-right so diagrams of physical movement
/// (e.g. the direction of Tawaf) are never mirrored in Arabic
/// (REQUIREMENTS T-04, FR-ILL-02). With no [child], a neutral placeholder
/// is shown — never an invented religious drawing.
class IllustrationContainer extends StatelessWidget {
  const IllustrationContainer({
    super.key,
    required this.semanticLabel,
    required this.approved,
    this.child,
    this.caption,
    this.aspectRatio = 4 / 3,
    this.placeholderText,
  });

  final Widget? child;

  /// Alt text read by screen readers (FR-ILL-03).
  final String semanticLabel;
  final bool approved;
  final String? caption;
  final double aspectRatio;
  final String? placeholderText;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          image: true,
          label: semanticLabel,
          child: ClipRRect(
            borderRadius: AppRadius.lgAll,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: p.goldContainer.withValues(alpha: p.isDark ? 0.12 : 0.6),
                border: Border.all(color: p.border),
                borderRadius: AppRadius.lgAll,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Over a drawing the label sits above it, so it never
                  // covers a marker (e.g. the tick of a comparison).
                  if (!approved && child != null)
                    const Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: AppSpacing.xs,
                        top: AppSpacing.xs,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: ReviewStatusLabel(),
                      ),
                    ),
                  AspectRatio(
                    aspectRatio: aspectRatio,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: ExcludeSemantics(
                              child:
                                  child ?? _Placeholder(text: placeholderText),
                            ),
                          ),
                        ),
                        if (!approved && child == null)
                          const PositionedDirectional(
                            top: AppSpacing.xs,
                            start: AppSpacing.xs,
                            child: ReviewStatusLabel(),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (caption != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(caption!, textAlign: TextAlign.center, style: t.bodySmall),
        ],
      ],
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({this.text});

  final String? text;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: FittedBox(
        // Scales down instead of overflowing in short frames or at 200% text.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.illustration, size: 48, color: p.textSecondary),
            if (text != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                text!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
