import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../../shared/widgets/backgrounds/manga_halftone_painter.dart';
import '../../shared/widgets/common/app_logo_mark.dart';
import 'motion_utils.dart';

/// Dramatic anime-tournament opening reveal with diagonal slash wipe and
/// subtle halftone drift. Dismisses cleanly and skips immediately under
/// reduced motion.
class ClashOpeningOverlay extends StatefulWidget {
  const ClashOpeningOverlay({
    super.key,
    required this.onFinished,
    this.reduceMotion = false,
  });

  final VoidCallback onFinished;
  final bool reduceMotion;

  @override
  State<ClashOpeningOverlay> createState() => _ClashOpeningOverlayState();
}

class _ClashOpeningOverlayState extends State<ClashOpeningOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MotionUtils.reduceMotion(context, override: widget.reduceMotion)) {
        widget.onFinished();
        return;
      }
      _controller.forward().whenComplete(() {
        if (mounted) widget.onFinished();
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onFinished,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final wipeOut = ((t - 0.72) / 0.28).clamp(0.0, 1.0);
          final logoOpacity = (t / 0.28).clamp(0.0, 1.0) * (1.0 - wipeOut);
          final slashSlide =
              Curves.easeOutExpo.transform((t / 0.5).clamp(0.0, 1.0));
          final bgDrift = t * 28.0;

          return IgnorePointer(
            ignoring: wipeOut > 0.85,
            child: Opacity(
              opacity: (1.0 - wipeOut).clamp(0.0, 1.0),
              child: ColoredBox(
                color: AppColors.obsidianBlack,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Transform.translate(
                      offset: Offset(-bgDrift, bgDrift * 0.4),
                      child: CustomPaint(
                        painter: const MangaHalftonePainter(
                          dotColor: AppColors.offWhite,
                          maxOpacity: 0.1,
                          spacing: 13,
                        ),
                      ),
                    ),
                    CustomPaint(
                      painter: _OpeningSlashPainter(
                        progress: slashSlide,
                        exitProgress: wipeOut,
                      ),
                    ),
                    Center(
                      child: Opacity(
                        opacity: logoOpacity,
                        child: Transform.translate(
                          offset: Offset(0, (1.0 - slashSlide) * 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const AppLogoMark(
                                size: 84,
                                borderColor: AppColors.vermilionRed,
                                borderRadius: 14,
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                color: AppColors.vermilionRed,
                                child: Text(
                                  'TOURNAMENT BRACKET // CODE CLASH',
                                  style: AppTypography.statLabel(
                                    fontSize: 10.5,
                                    color: AppColors.offWhite,
                                    letterSpacing: 2.2,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'CODE ',
                                      style: AppTypography.displayHero(
                                        fontSize: 64,
                                        color: AppColors.offWhite,
                                        letterSpacing: 4.0,
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'CLASH',
                                      style: AppTypography.displayHero(
                                        fontSize: 64,
                                        color: AppColors.championshipGold,
                                        letterSpacing: 4.0,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'OUTCODE YOUR RIVALS',
                                style: AppTypography.statLabel(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                  letterSpacing: 3.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OpeningSlashPainter extends CustomPainter {
  const _OpeningSlashPainter({
    required this.progress,
    required this.exitProgress,
  });

  final double progress;
  final double exitProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final redPaint = Paint()
      ..color = AppColors.vermilionRed.withValues(alpha: 0.22 * (1 - exitProgress))
      ..style = PaintingStyle.fill;

    final goldLine = Paint()
      ..color = AppColors.championshipGold.withValues(alpha: 0.7 * (1 - exitProgress))
      ..strokeWidth = 2.0;

    final offsetX =
        (1 - progress) * -size.width * 0.45 + exitProgress * size.width * 0.5;

    final band = Path()
      ..moveTo(size.width * 0.15 + offsetX, 0)
      ..lineTo(size.width * 0.48 + offsetX, 0)
      ..lineTo(size.width * 0.22 + offsetX, size.height)
      ..lineTo(-size.width * 0.1 + offsetX, size.height)
      ..close();

    canvas.drawPath(band, redPaint);
    canvas.drawLine(
      Offset(size.width * 0.48 + offsetX, 0),
      Offset(size.width * 0.22 + offsetX, size.height),
      goldLine,
    );
  }

  @override
  bool shouldRepaint(covariant _OpeningSlashPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.exitProgress != exitProgress;
  }
}
