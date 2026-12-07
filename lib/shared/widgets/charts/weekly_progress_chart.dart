import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class WeeklyProgressChart extends StatelessWidget {
  const WeeklyProgressChart({
    super.key,
    required this.weeklySolves,
    this.highlightColor = AppColors.vermilionRed,
    this.height = 148,
  });

  final List<int>? weeklySolves;
  final Color highlightColor;
  final double height;

  static const _days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final data = weeklySolves;
    if (data == null || data.length != 7) {
      return SizedBox(
        height: 74,
        child: Center(
          child: Text(
            'Weekly calendar telemetry unavailable for this profile.',
            style: AppTypography.bodySmall(fontSize: 12),
          ),
        ),
      );
    }

    final maxVal = data.fold<int>(4, (m, v) => v > m ? v : m).toDouble();

    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxVal + 2,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 2,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.borderSubtle,
              strokeWidth: 0.8,
              dashArray: [3, 4],
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: 2,
                getTitlesWidget: (val, _) => Text(
                  val.toInt().toString(),
                  style: AppTypography.statLabel(
                    fontSize: 9.5,
                    color: AppColors.textMuted,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (val, _) {
                  final idx = val.toInt();
                  if (idx < 0 || idx >= _days.length) {
                    return const SizedBox.shrink();
                  }
                  final isToday = idx == DateTime.now().weekday - 1;
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _days[idx],
                      style: AppTypography.statLabel(
                        fontSize: 10,
                        color: isToday
                            ? AppColors.championshipGold
                            : AppColors.textSecondary,
                        letterSpacing: 0.8,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => AppColors.obsidianBlack,
              tooltipBorder: const BorderSide(color: AppColors.borderStrong),
              getTooltipItem: (group, _, rod, _) {
                return BarTooltipItem(
                  '${rod.toY.toInt()} SUBMISSIONS',
                  AppTypography.statLabel(
                    fontSize: 10,
                    color: AppColors.offWhite,
                    letterSpacing: 1.0,
                  ),
                );
              },
            ),
          ),
          barGroups: List<BarChartGroupData>.generate(7, (i) {
            final val = data[i].toDouble();
            final isPeak = val > 0 && data[i] >= maxVal.toInt();
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: val,
                  width: 16,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                  color: isPeak ? AppColors.championshipGold : highlightColor,
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: maxVal + 2,
                    color: AppColors.surfaceHighlight.withValues(alpha: 0.45),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
