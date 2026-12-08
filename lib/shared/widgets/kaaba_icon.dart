import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';

/// Simple geometric Ka'bah icon used on the Xaj / Cumro tiles and cards.
///
/// PLACEHOLDER artwork drawn in code (no image asset). The reference uses
/// illustrated icons; final icons come from the illustrator (see
/// docs/DESIGN_SYSTEM.md §9). Decorative: excluded from semantics.
class KaabaIcon extends StatelessWidget {
  const KaabaIcon({
    super.key,
    this.size = AppSizes.iconXl,
    this.bodyColor,
    this.bandColor,
  });

  final double size;
  final Color? bodyColor;
  final Color? bandColor;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _KaabaPainter(
          body: bodyColor ?? const Color(0xFF1A1A1A),
          band: bandColor ?? p.gold,
        ),
      ),
    );
  }
}

class _KaabaPainter extends CustomPainter {
  _KaabaPainter({required this.body, required this.band});

  final Color body;
  final Color band;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint bodyPaint = Paint()..color = body;
    final Paint topPaint = Paint()
      ..color = Color.lerp(body, Colors.white, 0.18)!;
    final Paint bandPaint = Paint()..color = band;

    // Top face, left face, right face of a cube seen slightly from above.
    final Path top = Path()
      ..moveTo(w * 0.5, h * 0.08)
      ..lineTo(w * 0.92, h * 0.24)
      ..lineTo(w * 0.5, h * 0.40)
      ..lineTo(w * 0.08, h * 0.24)
      ..close();
    final Path left = Path()
      ..moveTo(w * 0.08, h * 0.24)
      ..lineTo(w * 0.5, h * 0.40)
      ..lineTo(w * 0.5, h * 0.94)
      ..lineTo(w * 0.08, h * 0.78)
      ..close();
    final Path right = Path()
      ..moveTo(w * 0.5, h * 0.40)
      ..lineTo(w * 0.92, h * 0.24)
      ..lineTo(w * 0.92, h * 0.78)
      ..lineTo(w * 0.5, h * 0.94)
      ..close();
    canvas
      ..drawPath(top, topPaint)
      ..drawPath(left, bodyPaint)
      ..drawPath(right, Paint()..color = Color.lerp(body, Colors.black, 0.15)!);

    // Gold band across both faces.
    final Path bandPath = Path()
      ..moveTo(w * 0.08, h * 0.34)
      ..lineTo(w * 0.5, h * 0.50)
      ..lineTo(w * 0.92, h * 0.34)
      ..lineTo(w * 0.92, h * 0.41)
      ..lineTo(w * 0.5, h * 0.57)
      ..lineTo(w * 0.08, h * 0.41)
      ..close();
    canvas.drawPath(bandPath, bandPaint);
  }

  @override
  bool shouldRepaint(_KaabaPainter old) => old.body != body || old.band != band;
}
