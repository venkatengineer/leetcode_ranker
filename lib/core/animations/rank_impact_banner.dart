import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'motion_utils.dart';

class RankImpactNotice {
  const RankImpactNotice({
    required this.username,
    required this.newRank,
    required this.oldRank,
    required this.isRankUp,
  });

  final String username;
  final int newRank;
  final int oldRank;
  final bool isRankUp;
}

/// Temporary dramatic RANK UP / RANK DOWN impact banner with brief geometric burst.
class RankImpactBanner extends StatefulWidget {
  const RankImpactBanner({
    super.key,
    required this.notice,
    required this.onDismiss,
    this.reduceMotion = false,
  });

  final RankImpactNotice notice;
  final VoidCallback onDismiss;
  final bool reduceMotion;

  @override
  State<RankImpactBanner> createState() => _RankImpactBannerState();
}

class _RankImpactBannerState extends State<RankImpactBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burstController;

  @override
  void initState() {
    super.initState();
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    if (!widget.reduceMotion) {
      _burstController.forward();
    }
  }

  @override
  void didUpdateWidget(covariant RankImpactBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.notice.username != widget.notice.username ||
        oldWidget.notice.newRank != widget.notice.newRank) {
      if (!MotionUtils.reduceMotion(context, override: widget.reduceMotion)) {
        _burstController.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _burstController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUp = widget.notice.isRankUp;
    final accent = isUp ? AppColors.championshipGold : AppColors.vermilionRed;
    final label = isUp ? 'RANK UP' : 'RANK DOWN';
    final reduce = MotionUtils.reduceMotion(context, override: widget.reduceMotion);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            border: Border.all(color: accent, width: 1.6),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                color: accent,
                child: Text(
                  label,
                  style: AppTypography.displayHero(
                    fontSize: 20,
                    color: AppColors.obsidianBlack,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '@${widget.notice.username.toUpperCase()}',
                      style: AppTypography.editorialTitle(
                        fontSize: 14,
                        color: AppColors.offWhite,
                      ),
                    ),
                    Text(
                      'POSITION SHIFT: #${widget.notice.oldRank} → #${widget.notice.newRank}',
                      style: AppTypography.statLabel(
                        fontSize: 10.5,
                        color: accent,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: widget.onDismiss,
                icon: const Icon(Icons.close, size: 18, color: AppColors.textSecondary),
                visualDensity: VisualDensity.compact,
                tooltip: 'Dismiss',
              ),
            ],
          ),
        ),
        if (!reduce)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _burstController,
                builder: (context, _) {
                  if (_burstController.value >= 1.0) return const SizedBox.shrink();
                  return CustomPaint(
                    painter: _ImpactBurstPainter(
                      progress: _burstController.value,
                      color: accent,
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _ImpactBurstPainter extends CustomPainter {
  const _ImpactBurstPainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final opacity = (1.0 - progress).clamp(0.0, 1.0);
    final paint = Paint()
      ..color = color.withValues(alpha: opacity * 0.85)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.fill;

    final center = Offset(44, size.height * 0.45);
    const count = 10;
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * math.pi * 2;
      final dist = 14 + progress * 44;
      final p = center + Offset(math.cos(angle) * dist, math.sin(angle) * dist);
      final r = (1 - progress) * 3.4;
      canvas.drawRect(Rect.fromCenter(center: p, width: r * 2, height: r * 2), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ImpactBurstPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
