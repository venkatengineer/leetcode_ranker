import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Dramatic anime-sports geometric tournament crest & speed-line illustration.
class OnboardingIllustration extends StatefulWidget {
  const OnboardingIllustration({
    super.key,
    this.reduceMotion = false,
    this.height = 190,
  });

  final bool reduceMotion;
  final double height;

  @override
  State<OnboardingIllustration> createState() =>
      _OnboardingIllustrationState();
}

class _OnboardingIllustrationState extends State<OnboardingIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (!widget.reduceMotion) {
      _controller.forward();
    } else {
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return RepaintBoundary(
            child: CustomPaint(
              painter: _TournamentCrestPainter(
                progress: Curves.easeOutCubic.transform(_controller.value),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TournamentCrestPainter extends CustomPainter {
  const _TournamentCrestPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.52);

    // Outer stadium bracket ring
    final ringPaint = Paint()
      ..color = AppColors.offWhite.withValues(alpha: 0.14 * progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(center, size.height * 0.42 * progress, ringPaint);

    // Inner gold tournament arc
    final goldArc = Paint()
      ..color = AppColors.championshipGold.withValues(alpha: 0.85 * progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    final arcRect = Rect.fromCircle(
      center: center,
      radius: size.height * 0.34,
    );
    canvas.drawArc(
      arcRect,
      -math.pi * 0.78,
      math.pi * 1.15 * progress,
      false,
      goldArc,
    );

    // Diagonal vermilion slash blade
    final redSlash = Paint()
      ..color = AppColors.vermilionRed.withValues(alpha: 0.9 * progress)
      ..style = PaintingStyle.fill;
    final shift = (1 - progress) * 40;
    final slashPath = Path()
      ..moveTo(center.dx - 76 + shift, center.dy + 54)
      ..lineTo(center.dx + 44 + shift, center.dy - 64)
      ..lineTo(center.dx + 74 + shift, center.dy - 64)
      ..lineTo(center.dx - 46 + shift, center.dy + 54)
      ..close();
    canvas.drawPath(slashPath, redSlash);

    // Rival opposing blue blade
    final blueSlash = Paint()
      ..color = AppColors.accentBlue.withValues(alpha: 0.85 * progress)
      ..style = PaintingStyle.fill;
    final bluePath = Path()
      ..moveTo(center.dx - 64 - shift, center.dy - 48)
      ..lineTo(center.dx + 58 - shift, center.dy + 48)
      ..lineTo(center.dx + 34 - shift, center.dy + 48)
      ..lineTo(center.dx - 88 - shift, center.dy - 48)
      ..close();
    canvas.drawPath(bluePath, blueSlash);

    // Central podium monoliths (3 bars: #2, #1 Gold, #3)
    final podiumPaint = Paint()..style = PaintingStyle.fill;
    final barW = 22.0;
    final baseY = center.dy + 46;

    // #2 Left
    podiumPaint.color = AppColors.offWhite.withValues(alpha: 0.88);
    canvas.drawRect(
      Rect.fromLTWH(
        center.dx - barW * 1.85,
        baseY - 46 * progress,
        barW,
        46 * progress,
      ),
      podiumPaint,
    );

    // #1 Center Gold Crown
    podiumPaint.color = AppColors.championshipGold;
    canvas.drawRect(
      Rect.fromLTWH(
        center.dx - barW * 0.5,
        baseY - 72 * progress,
        barW,
        72 * progress,
      ),
      podiumPaint,
    );

    // #3 Right
    podiumPaint.color = AppColors.accentBlue;
    canvas.drawRect(
      Rect.fromLTWH(
        center.dx + barW * 0.85,
        baseY - 32 * progress,
        barW,
        32 * progress,
      ),
      podiumPaint,
    );

    // Crown diamond over #1
    if (progress > 0.3) {
      final diamondY = baseY - 84 * progress;
      final diamond = Path()
        ..moveTo(center.dx, diamondY - 9)
        ..lineTo(center.dx + 8, diamondY)
        ..lineTo(center.dx, diamondY + 9)
        ..lineTo(center.dx - 8, diamondY)
        ..close();
      canvas.drawPath(
        diamond,
        Paint()..color = AppColors.championshipGold,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TournamentCrestPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
