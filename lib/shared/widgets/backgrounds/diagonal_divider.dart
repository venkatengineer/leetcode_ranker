import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Sharp diagonal graphic divider inspired by Japanese sports tournament broadcasts.
class DiagonalDivider extends StatelessWidget {
  const DiagonalDivider({
    super.key,
    this.accentColor = AppColors.vermilionRed,
    this.label,
    this.height = 18,
  });

  final Color accentColor;
  final String? label;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        children: [
          CustomPaint(
            size: const Size(26, 10),
            painter: _DiagonalSlashesPainter(color: accentColor),
          ),
          if (label != null) ...[
            const SizedBox(width: 8),
            Flexible(
              flex: 0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 230),
                child: Text(
                  label!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.8,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
          ] else
            const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 1,
              color: AppColors.borderSubtle,
            ),
          ),
        ],
      ),
    );
  }
}

class _DiagonalSlashesPainter extends CustomPainter {
  const _DiagonalSlashesPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (var i = 0; i < 3; i++) {
      final dx = i * 8.0;
      final path = Path()
        ..moveTo(dx + 3, 0)
        ..lineTo(dx + 7, 0)
        ..lineTo(dx + 4, size.height)
        ..lineTo(dx, size.height)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DiagonalSlashesPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
