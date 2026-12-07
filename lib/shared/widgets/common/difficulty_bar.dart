import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class DifficultyBreakdownBar extends StatelessWidget {
  const DifficultyBreakdownBar({
    super.key,
    required this.easy,
    required this.medium,
    required this.hard,
    this.showLabels = true,
    this.barHeight = 5,
  });

  final int easy;
  final int medium;
  final int hard;
  final bool showLabels;
  final double barHeight;

  @override
  Widget build(BuildContext context) {
    final total = (easy + medium + hard).clamp(1, 999999);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(1),
          child: SizedBox(
            height: barHeight,
            child: Row(
              children: [
                if (easy > 0)
                  Expanded(
                    flex: easy,
                    child: Container(color: AppColors.difficultyEasy),
                  ),
                if (medium > 0) ...[
                  if (easy > 0) const SizedBox(width: 2),
                  Expanded(
                    flex: medium,
                    child: Container(color: AppColors.difficultyMedium),
                  ),
                ],
                if (hard > 0) ...[
                  if (easy > 0 || medium > 0) const SizedBox(width: 2),
                  Expanded(
                    flex: hard,
                    child: Container(color: AppColors.difficultyHard),
                  ),
                ],
                if (easy + medium + hard == 0)
                  Expanded(
                    flex: total,
                    child: Container(color: AppColors.surfaceHighlight),
                  ),
              ],
            ),
          ),
        ),
        if (showLabels) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              _DiffPill(label: 'E', count: easy, color: AppColors.difficultyEasy),
              _DiffPill(label: 'M', count: medium, color: AppColors.difficultyMedium),
              _DiffPill(label: 'H', count: hard, color: AppColors.difficultyHard),
            ],
          ),
        ],
      ],
    );
  }
}

class _DiffPill extends StatelessWidget {
  const _DiffPill({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 6, height: 6, color: color),
        const SizedBox(width: 4),
        Text(
          '$label $count',
          style: AppTypography.statLabel(
            fontSize: 10,
            color: AppColors.textSecondary,
            letterSpacing: 0.7,
          ),
        ),
      ],
    );
  }
}
