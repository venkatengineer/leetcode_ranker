import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../models/player.dart';
import '../common/animated_counter.dart';
import '../common/clash_button.dart';
import '../common/editorial_badge.dart';

class PodiumSummaryHeader extends StatelessWidget {
  const PodiumSummaryHeader({
    super.key,
    required this.currentUser,
    required this.totalParticipants,
    required this.lastSyncAt,
    required this.isScanning,
    required this.onSyncPressed,
    this.syncWarning,
    this.hapticsEnabled = true,
    this.reduceMotion = false,
  });

  final Player? currentUser;
  final int totalParticipants;
  final DateTime? lastSyncAt;
  final bool isScanning;
  final VoidCallback onSyncPressed;
  final String? syncWarning;
  final bool hapticsEnabled;
  final bool reduceMotion;

  String _formatSyncLabel(DateTime? dt) {
    if (dt == null) return 'NOT SYNCED YET';
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'SYNCED JUST NOW';
    if (diff.inMinutes < 60) return 'SYNCED ${diff.inMinutes}M AGO';
    if (diff.inHours < 24) return 'SYNCED ${diff.inHours}H AGO';
    return 'SYNCED ${diff.inDays}D AGO';
  }

  @override
  Widget build(BuildContext context) {
    final rankStr = currentUser != null
        ? '#${currentUser!.rank.toString().padLeft(2, '0')}'
        : '--';
    final totalStr = totalParticipants.toString().padLeft(2, '0');
    final totalPoints = currentUser?.totalPoints ?? 0;
    final totalSolved = currentUser?.totalSolved ?? 0;
    final hasWarning = syncWarning != null && syncWarning!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: hasWarning
              ? AppColors.championshipGold.withValues(alpha: 0.7)
              : AppColors.borderSubtle,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: EditorialBadge(
                  text: _formatSyncLabel(lastSyncAt),
                  leadingDotColor: hasWarning
                      ? AppColors.championshipGold
                      : AppColors.accentBlue,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'SQUAD $totalStr',
                style: AppTypography.statLabel(
                  fontSize: 11,
                  color: AppColors.championshipGold,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final standingWidget = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'YOUR STANDING',
                    style: AppTypography.statLabel(
                      fontSize: 10,
                      color: AppColors.textMuted,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          rankStr,
                          style: AppTypography.displayHero(
                            fontSize: 52,
                            color: (currentUser?.rank ?? 99) == 1
                                ? AppColors.championshipGold
                                : AppColors.vermilionRed,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '/ $totalStr',
                          style: AppTypography.statLarge(
                            fontSize: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );

              final statsRow = Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: _MiniStatBox(
                      label: 'SOLVED',
                      value: totalSolved,
                      accent: AppColors.offWhite,
                      reduceMotion: reduceMotion,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: _MiniStatBox(
                      label: 'POINTS',
                      value: totalPoints,
                      accent: AppColors.championshipGold,
                      reduceMotion: reduceMotion,
                    ),
                  ),
                ],
              );

              if (constraints.maxWidth < 290) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    standingWidget,
                    const SizedBox(height: 10),
                    statsRow,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(flex: 3, child: standingWidget),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 4,
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: statsRow,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Text(
            'SCORING: EASY 1 PT  //  MED 3 PTS  //  HARD 5 PTS',
            style: AppTypography.statLabel(
              fontSize: 9.5,
              color: AppColors.textMuted,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ClashButton(
              label: isScanning ? 'SYNCING PROFILES...' : 'REFRESH LEADERBOARD',
              icon: Icons.radar_sharp,
              isLoading: isScanning,
              onPressed: isScanning ? null : onSyncPressed,
              hapticsEnabled: hapticsEnabled,
              reduceMotion: reduceMotion,
              compact: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStatBox extends StatelessWidget {
  const _MiniStatBox({
    required this.label,
    required this.value,
    required this.accent,
    this.reduceMotion = false,
  });

  final String label;
  final int value;
  final Color accent;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            label,
            style: AppTypography.statLabel(
              fontSize: 9.5,
              color: AppColors.textMuted,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 3),
          AnimatedCounter(
            value: value,
            reduceMotion: reduceMotion,
            style: AppTypography.statLarge(
              fontSize: 20,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}
