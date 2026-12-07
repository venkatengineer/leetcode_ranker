import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class RankDeltaIndicator extends StatelessWidget {
  const RankDeltaIndicator({
    super.key,
    required this.delta,
    this.compact = false,
  });

  final int delta;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (delta == 0) {
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 5 : 7,
          vertical: compact ? 2 : 3,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceHighlight,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Text(
          '— 0',
          style: AppTypography.statLabel(
            fontSize: compact ? 9 : 10,
            color: AppColors.textMuted,
            letterSpacing: 0.8,
          ),
        ),
      );
    }

    final isUp = delta > 0;
    final color = isUp ? AppColors.championshipGold : AppColors.vermilionRed;
    final icon = isUp ? Icons.arrow_drop_up_sharp : Icons.arrow_drop_down_sharp;
    final label = isUp ? '+$delta' : '$delta';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 5 : 7,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 14 : 16, color: color),
          Text(
            label,
            style: AppTypography.statLabel(
              fontSize: compact ? 9.5 : 10.5,
              color: color,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
