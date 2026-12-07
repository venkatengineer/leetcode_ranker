import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'manga_halftone_painter.dart';

class ArenaBackground extends StatelessWidget {
  const ArenaBackground({
    super.key,
    required this.child,
    this.accentColor = AppColors.vermilionRed,
  });

  final Widget child;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.obsidianBlack,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _EditorialGeometryPainter(accentColor: accentColor),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            width: 220,
            height: 220,
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: const MangaHalftonePainter(
                    dotColor: AppColors.offWhite,
                    maxOpacity: 0.065,
                    spacing: 11,
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _EditorialGeometryPainter extends CustomPainter {
  const _EditorialGeometryPainter({required this.accentColor});

  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final hairline = Paint()
      ..color = AppColors.offWhite.withValues(alpha: 0.04)
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(size.width * 0.14, 0),
      Offset(size.width * 0.14, size.height),
      hairline,
    );
    canvas.drawLine(
      Offset(size.width * 0.86, 0),
      Offset(size.width * 0.86, size.height),
      hairline,
    );

    final diagonalPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.055)
      ..style = PaintingStyle.fill;

    final slashPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.42, 0)
      ..lineTo(size.width * 0.18, 175)
      ..lineTo(0, 175)
      ..close();
    canvas.drawPath(slashPath, diagonalPaint);

    final cornerPaint = Paint()
      ..color = AppColors.offWhite.withValues(alpha: 0.03)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(0, size.height * 0.34),
      Offset(size.width, size.height * 0.27),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _EditorialGeometryPainter oldDelegate) {
    return oldDelegate.accentColor != accentColor;
  }
}
