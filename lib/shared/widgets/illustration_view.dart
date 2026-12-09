import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/content/content_models.dart';
import '../../core/content/content_repository.dart';
import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';
import 'illustration_container.dart';

/// An educational illustration from `illustrations.json` (Phase 09):
/// the drawing in its frame, then its legend. Tapping the frame opens it
/// full screen, where it can be zoomed.
///
/// The drawing is never mirrored (the frame forces left-to-right), its
/// alt text is the record's description in the current language, and
/// the draft label shows until the record is approved.
class IllustrationView extends StatelessWidget {
  const IllustrationView({
    super.key,
    required this.illustration,
    required this.content,
    required this.title,
  });

  final Illustration illustration;
  final ContentSnapshot content;

  /// Shown at the top of the full-screen viewer.
  final String title;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    final String description =
        illustration.description.pick(locale) ?? illustration.id;
    final bool approved = !content.needsLabel(illustration.review);
    return Column(
      key: ValueKey('illustration-${illustration.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          hint: l10n.illustrationEnlarge,
          child: GestureDetector(
            key: ValueKey('illustration-open-${illustration.id}'),
            onTap: () => _open(context, approved),
            child: IllustrationContainer(
              semanticLabel: description,
              approved: approved,
              aspectRatio: 16 / 9,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: IllustrationImage(asset: illustration.asset),
                  ),
                  PositionedDirectional(
                    end: AppSpacing.xs,
                    bottom: AppSpacing.xs,
                    child: _ZoomHint(),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (illustration.legend.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          IllustrationLegendList(illustration: illustration),
        ],
      ],
    );
  }

  void _open(BuildContext context, bool approved) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => IllustrationViewer(
          illustration: illustration,
          title: title,
          approved: approved,
        ),
      ),
    );
  }
}

class _ZoomHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface.withValues(alpha: 0.9),
        shape: BoxShape.circle,
        border: Border.all(color: p.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxs),
        child: Icon(Icons.zoom_in_rounded, size: 20, color: p.goldText),
      ),
    );
  }
}

/// The SVG itself, with its themed colours swapped in dark mode.
class IllustrationImage extends StatelessWidget {
  const IllustrationImage({super.key, required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    final bool dark = context.palette.isDark;
    return SvgPicture.asset(
      asset,
      fit: BoxFit.contain,
      colorMapper: dark ? const DarkIllustrationColors() : null,
      excludeFromSemantics: true,
      placeholderBuilder: (_) => const SizedBox.expand(),
    );
  }
}

/// Dark-mode colours for the illustration palette
/// (tool/generate_illustrations.dart). Kaaba black, white ihram cloth,
/// gold and garment tones are kept.
class DarkIllustrationColors extends ColorMapper {
  const DarkIllustrationColors();

  static const Map<int, Color> swaps = {
    0xFF202B27: Color(0xFFE6E1D6), // ink
    0xFF24634F: Color(0xFF8CCFA6), // green
    0xFFE6EFEA: Color(0xFF1C3325), // green fill
    0xFF8A6420: Color(0xFFE7CB95), // gold text
    0xFFEFEADF: Color(0xFF30413A), // sand
    0xFFE5DDCC: Color(0xFF465A51), // stone
    0xFFF7F5EF: Color(0xFF17221D), // paper
    0xFFB0302B: Color(0xFFF0928A), // red
    0xFFFBECEA: Color(0xFF3A1F1C), // red fill
  };

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) => swaps[color.toARGB32()] ?? color;
}

/// Legend rows: numbered markers, or the correct / incorrect panels.
/// Correct and incorrect use an icon and a word as well as colour.
class IllustrationLegendList extends StatelessWidget {
  const IllustrationLegendList({super.key, required this.illustration});

  final Illustration illustration;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    return Column(
      key: ValueKey('illustration-legend-${illustration.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final IllustrationLegend l in illustration.legend)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Marker(legend: l),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        if (l.kind != null)
                          TextSpan(
                            text:
                                '${l.kind == IllustrationLegend.correct ? l10n.illustrationCorrect : l10n.illustrationIncorrect}: ',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: l.kind == IllustrationLegend.correct
                                  ? p.success
                                  : p.error,
                            ),
                          ),
                        TextSpan(text: l.text.pick(locale) ?? ''),
                      ],
                    ),
                    style: t.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Marker extends StatelessWidget {
  const _Marker({required this.legend});

  final IllustrationLegend legend;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final String? kind = legend.kind;
    if (kind != null) {
      final bool ok = kind == IllustrationLegend.correct;
      return ExcludeSemantics(
        child: CircleAvatar(
          radius: 11,
          backgroundColor: ok ? p.success : p.error,
          child: Icon(
            ok ? AppIcons.correct : AppIcons.wrong,
            size: 16,
            color: ok ? p.onSuccess : p.onError,
          ),
        ),
      );
    }
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: p.surface,
        border: Border.all(color: p.goldText, width: 1.4),
      ),
      child: Text(
        legend.marker ?? '',
        style: Theme.of(context).textTheme.labelSmall!.copyWith(
          fontWeight: FontWeight.w700,
          color: p.goldText,
          height: 1,
        ),
      ),
    );
  }
}

/// Full-screen viewer: pinch or double-tap to zoom, legend below.
class IllustrationViewer extends StatelessWidget {
  const IllustrationViewer({
    super.key,
    required this.illustration,
    required this.title,
    required this.approved,
  });

  final Illustration illustration;
  final String title;
  final bool approved;

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).languageCode;
    final TextTheme t = Theme.of(context).textTheme;
    return Scaffold(
      key: const ValueKey('illustration-viewer'),
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          key: const ValueKey('illustration-viewer-close'),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(AppIcons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Semantics(
                image: true,
                label: illustration.description.pick(locale),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: InteractiveViewer(
                    key: const ValueKey('illustration-zoom'),
                    maxScale: 5,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: IllustrationImage(asset: illustration.asset),
                    ),
                  ),
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!approved) ...[
                      Text(
                        context.l10n.illustrationDraftNote,
                        style: t.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                    IllustrationLegendList(illustration: illustration),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A step's other illustrations as captioned thumbnails, two or three per
/// row. Tapping one opens it full screen with its legend.
class IllustrationGrid extends StatelessWidget {
  const IllustrationGrid({
    super.key,
    required this.illustrations,
    required this.content,
  });

  final List<Illustration> illustrations;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final int columns = constraints.maxWidth >= 560 ? 3 : 2;
        final List<Widget> rows = [];
        for (int i = 0; i < illustrations.length; i += columns) {
          rows.add(
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int j = i; j < i + columns; j++) ...[
                    if (j > i) const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: j < illustrations.length
                          ? IllustrationTile(
                              illustration: illustrations[j],
                              content: content,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
        }
        return Column(
          key: const ValueKey('illustration-grid'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

/// Thumbnail with its caption; opens the full-screen viewer.
class IllustrationTile extends StatelessWidget {
  const IllustrationTile({
    super.key,
    required this.illustration,
    required this.content,
  });

  final Illustration illustration;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).languageCode;
    final String title = illustration.title.pick(locale) ?? illustration.id;
    final bool approved = !content.needsLabel(illustration.review);
    return Semantics(
      button: true,
      hint: context.l10n.illustrationEnlarge,
      child: InkWell(
        key: ValueKey('illustration-tile-${illustration.id}'),
        borderRadius: AppRadius.lgAll,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (_) => IllustrationViewer(
              illustration: illustration,
              title: title,
              approved: approved,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IllustrationContainer(
              semanticLabel: illustration.description.pick(locale) ?? title,
              approved: approved,
              aspectRatio: 16 / 9,
              child: IllustrationImage(asset: illustration.asset),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
