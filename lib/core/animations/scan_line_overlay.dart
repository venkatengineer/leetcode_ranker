import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'motion_utils.dart';

/// Animated scanning laser bar overlaid during live LeetCode refresh,
/// followed by a crisp completion state banner.
class ScanLineOverlay extends StatefulWidget {
  const ScanLineOverlay({
    super.key,
    required this.isScanning,
    required this.refreshCompleted,
    this.reduceMotion = false,
  });

  final bool isScanning;
  final bool refreshCompleted;
  final bool reduceMotion;

  @override
  State<ScanLineOverlay> createState() => _ScanLineOverlayState();
}

class _ScanLineOverlayState extends State<ScanLineOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    if (widget.isScanning && !widget.reduceMotion) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant ScanLineOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    final reduce = MotionUtils.reduceMotion(context, override: widget.reduceMotion);
    if (widget.isScanning && !reduce) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MotionUtils.reduceMotion(context, override: widget.reduceMotion);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.isScanning)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              border: Border.all(color: AppColors.accentBlue, width: 1.2),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(width: 8, height: 8, color: AppColors.accentBlue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'SYNCING LEETCODE PROFILES...',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.statLabel(
                          fontSize: 11,
                          color: AppColors.offWhite,
                          letterSpacing: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!reduce) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 3,
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        return LayoutBuilder(
                          builder: (context, constraints) {
                            final travel =
                                (constraints.maxWidth - 72).clamp(0.0, double.infinity);
                            final left = travel * _controller.value;
                            return Stack(
                              children: [
                                Container(
                                  width: constraints.maxWidth,
                                  height: 3,
                                  color: AppColors.surfaceHighlight,
                                ),
                                Positioned(
                                  left: left,
                                  child: Container(
                                    width: 72,
                                    height: 3,
                                    color: AppColors.accentBlue,
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        if (!widget.isScanning && widget.refreshCompleted)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.championshipGold.withValues(alpha: 0.12),
              border: Border.all(color: AppColors.championshipGold, width: 1.2),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_sharp,
                  size: 16,
                  color: AppColors.championshipGold,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'ARENA SYNC COMPLETE // STANDINGS UPDATED',
                    style: AppTypography.statLabel(
                      fontSize: 11,
                      color: AppColors.championshipGold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
