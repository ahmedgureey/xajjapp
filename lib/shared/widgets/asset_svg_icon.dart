import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/data/asset_paths.dart';
import '../../core/theme/design_tokens.dart';

/// Bundled line icon from `assets/icons/home` (original artwork, offline).
/// Strokes use `currentColor`, so the icon follows [color] or the palette's
/// feature-icon colour in light and dark mode. Decorative: the label next
/// to it carries the meaning.
class AssetSvgIcon extends StatelessWidget {
  const AssetSvgIcon(
    this.name, {
    super.key,
    this.size = AppSizes.iconLg,
    this.color,
  });

  /// File name without extension, e.g. `duas`.
  final String name;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SvgPicture.asset(
        AssetPaths.homeIcon(name),
        width: size,
        height: size,
        theme: SvgTheme(currentColor: color ?? context.palette.featureIcon),
      ),
    );
  }
}

/// [AssetSvgIcon] in a round tinted badge, for list cards.
class SvgIconBadge extends StatelessWidget {
  const SvgIconBadge(this.name, {super.key, this.size = 44});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.palette.primaryContainer,
      ),
      child: AssetSvgIcon(name, size: size * 0.62),
    );
  }
}
