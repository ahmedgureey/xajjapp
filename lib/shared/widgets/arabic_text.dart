import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import 'app_surface.dart';
import 'review_status_label.dart';

/// Arabic religious text: always right-to-left with the Arabic text font,
/// whatever the UI language (REQUIREMENTS NFR-L10N-04).
/// Display-only spelling fixes so imported text is drawn as in the Madinah
/// mushaf (owner request). The stored text is not changed. Tanzil writes
/// Ibrahim (al-Baqarah) with a low small yeh (U+06E6); the mushaf draws it
/// as a high small yeh after a tatweel (U+0640 U+06E7): same letters,
/// same reading.
String mushafForm(String text) =>
    text.replaceAll('إِبْرَٰهِۦم', 'إِبْرَٰهِـۧم');

class ArabicText extends StatelessWidget {
  const ArabicText(
    this.text, {
    super.key,
    this.size = 28,
    this.textAlign = TextAlign.center,
    this.color,
    this.maxLines,
  });

  final String text;
  final double size;
  final TextAlign textAlign;
  final Color? color;

  /// Limits the height (long hadith collapsed); the end is shown as "…".
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Text(
        mushafForm(text),
        textAlign: textAlign,
        locale: const Locale('ar'),
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
        style: AppTypography.arabic(
          size: size,
          color: color ?? context.palette.textPrimary,
        ),
      ),
    );
  }
}

/// Arabic text with optional transliteration and translation
/// (dua cards).
class ArabicTextCard extends StatelessWidget {
  const ArabicTextCard({
    super.key,
    required this.arabic,
    this.transliteration,
    this.translation,
    this.source,
    required this.approved,
    this.arabicSize = 30,
  });

  final String arabic;
  final String? transliteration;
  final String? translation;
  final String? source;

  /// False shows the draft label. Religious text must be approved before
  /// production (CONTENT_MODEL §8).
  final bool approved;
  final double arabicSize;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!approved)
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: ReviewStatusLabel(),
            ),
          if (!approved) const SizedBox(height: AppSpacing.sm),
          ArabicText(arabic, size: arabicSize),
          if (transliteration != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                transliteration!,
                textAlign: TextAlign.center,
                style: t.bodyLarge!.copyWith(
                  fontStyle: FontStyle.italic,
                  color: p.textSecondary,
                ),
              ),
            ),
          ],
          if (translation != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(translation!, textAlign: TextAlign.center, style: t.bodyLarge),
          ],
          if (source != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(source!, textAlign: TextAlign.center, style: t.bodySmall),
          ],
        ],
      ),
    );
  }
}
