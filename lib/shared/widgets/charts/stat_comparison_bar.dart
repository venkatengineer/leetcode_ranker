import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class StatComparisonBar extends StatelessWidget {
  const StatComparisonBar({
    super.key,
    required this.label,
    required this.playerValue,
    required this.userValue,
    required this.playerTag,
    required this.userTag,
    this.suffix = '',
  });

  final String label;
  final num playerValue;
  final num userValue;
  final String playerTag;
  final String userTag;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final maxVal = (playerValue > userValue ? playerValue : userValue)
        .toDouble()
        .clamp(1.0, double.infinity);
    final playerRatio = (playerValue / maxVal).clamp(0.05, 1.0);
    final userRatio = (userValue / maxVal).clamp(0.05, 1.0);
    final playerAhead = playerValue >= userValue;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.statLabel(
                    fontSize: 10.5,
                    color: AppColors.textSecondary,
                    letterSpacing: 1.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$playerTag: $playerValue$suffix',
                style: AppTypography.statLabel(
                  fontSize: 10.5,
                  color: playerAhead
                      ? AppColors.championshipGold
                      : AppColors.offWhite,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$userTag: $userValue$suffix',
                style: AppTypography.statLabel(
                  fontSize: 10.5,
                  color: !playerAhead
                      ? AppColors.vermilionRed
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FractionallySizedBox(
                    widthFactor: playerRatio,
                    child: Container(
                      height: 6,
                      color: playerAhead
                          ? AppColors.championshipGold
                          : AppColors.accentBlue,
                    ),
                  ),
                ),
              ),
              Container(
                width: 2,
                height: 10,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                color: AppColors.offWhite,
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: userRatio,
                    child: Container(
                      height: 6,
                      color: AppColors.vermilionRed,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
