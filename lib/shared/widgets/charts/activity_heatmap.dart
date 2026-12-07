import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class ActivityHeatmap extends StatelessWidget {
  const ActivityHeatmap({
    super.key,
    required this.values,
  });

  final List<int>? values;

  Color _colorForLevel(int level) {
    switch (level) {
      case 0:
        return AppColors.surfaceHighlight;
      case 1:
        return AppColors.accentBlue.withValues(alpha: 0.42);
      case 2:
        return AppColors.accentBlue;
      case 3:
        return AppColors.championshipGold;
      default:
        return AppColors.vermilionRed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = values;
    if (data == null || data.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'Submission calendar is unavailable for this LeetCode profile.',
          style: AppTypography.bodySmall(fontSize: 12),
        ),
      );
    }

    const cols = 12;
    const rows = 7;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 4.0;
            final cellSize = ((constraints.maxWidth - (cols - 1) * gap) / cols)
                .clamp(10.0, 24.0);

            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List<Widget>.generate(cols, (c) {
                return Column(
                  children: List<Widget>.generate(rows, (r) {
                    final idx = c * rows + r;
                    final level = idx < data.length ? data[idx].clamp(0, 4) : 0;
                    return Container(
                      width: cellSize,
                      height: cellSize,
                      margin: EdgeInsets.only(bottom: r < rows - 1 ? gap : 0),
                      decoration: BoxDecoration(
                        color: _colorForLevel(level),
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(
                          color: level == 0
                              ? AppColors.borderSubtle
                              : Colors.transparent,
                          width: 0.5,
                        ),
                      ),
                    );
                  }),
                );
              }),
            );
          },
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'LESS',
              style: AppTypography.statLabel(
                fontSize: 9,
                color: AppColors.textMuted,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(width: 6),
            for (var lvl = 0; lvl <= 4; lvl++)
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  color: _colorForLevel(lvl),
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
            const SizedBox(width: 2),
            Text(
              'MAX CLASH',
              style: AppTypography.statLabel(
                fontSize: 9,
                color: AppColors.textMuted,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
