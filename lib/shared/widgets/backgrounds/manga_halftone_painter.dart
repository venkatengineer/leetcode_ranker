import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Selective manga halftone dot matrix painter.
class MangaHalftonePainter extends CustomPainter {
  const MangaHalftonePainter({
    this.dotColor = AppColors.offWhite,
    this.maxOpacity = 0.08,
    this.spacing = 12,
    this.fadeFromTopRight = true,
  });

  final Color dotColor;
  final double maxOpacity;
  final double spacing;
  final bool fadeFromTopRight;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final cols = (size.width / spacing).ceil() + 2;
    final rows = (size.height / spacing).ceil() + 2;

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final x = c * spacing + (r.isOdd ? spacing * 0.5 : 0);
        final y = r * spacing;

        final nx = (x / math.max(1, size.width)).clamp(0.0, 1.0);
        final ny = (y / math.max(1, size.height)).clamp(0.0, 1.0);

        final falloff = fadeFromTopRight
            ? ((nx * 0.65) + ((1.0 - ny) * 0.55)).clamp(0.0, 1.0)
            : ((1.0 - nx) * 0.5 + (1.0 - ny) * 0.5).clamp(0.0, 1.0);

        if (falloff <= 0.08) continue;

        final radius = 0.7 + falloff * 1.9;
        paint.color = dotColor.withValues(alpha: maxOpacity * falloff);
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant MangaHalftonePainter oldDelegate) {
    return oldDelegate.dotColor != dotColor ||
        oldDelegate.maxOpacity != maxOpacity ||
        oldDelegate.spacing != spacing ||
        oldDelegate.fadeFromTopRight != fadeFromTopRight;
  }
}
