import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/animations/motion_utils.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/leetcode_profile.dart';
import '../../models/player.dart';
import '../../shared/widgets/backgrounds/arena_background.dart';
import '../../shared/widgets/backgrounds/diagonal_divider.dart';
import '../../shared/widgets/charts/activity_heatmap.dart';
import '../../shared/widgets/charts/stat_comparison_bar.dart';
import '../../shared/widgets/charts/weekly_progress_chart.dart';
import '../../shared/widgets/common/animated_counter.dart';
import '../../shared/widgets/common/difficulty_bar.dart';
import '../../shared/widgets/common/editorial_badge.dart';
import '../../shared/widgets/common/player_avatar.dart';
import '../../shared/widgets/common/rank_badge.dart';

class PlayerDetailsScreen extends StatelessWidget {
  const PlayerDetailsScreen({
    super.key,
    required this.player,
    required this.currentUser,
    this.heroTag,
    this.hapticsEnabled = true,
    this.reduceMotion = false,
    this.onComparePressed,
  });

  final Player player;
  final Player? currentUser;
  final String? heroTag;
  final bool hapticsEnabled;
  final bool reduceMotion;
  final VoidCallback? onComparePressed;

  String _formatRelativeTimestamp(int epochSeconds) {
    if (epochSeconds <= 0) return 'RECENT';
    final dt = DateTime.fromMillisecondsSinceEpoch(epochSeconds * 1000);
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes.clamp(1, 59)}M AGO';
    if (diff.inHours < 24) return '${diff.inHours}H AGO';
    return '${diff.inDays}D AGO';
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MotionUtils.reduceMotion(context, override: reduceMotion);
    final isFirst = player.rank == 1;
    final rankText = '#${player.rank.toString().padLeft(2, '0')}';
    final heatmapLevels = player.computeHeatmapLevels();
    final weeklySolves = player.computeWeeklySolves();

    return Scaffold(
      backgroundColor: AppColors.obsidianBlack,
      body: ArenaBackground(
        accentColor: isFirst ? AppColors.championshipGold : AppColors.vermilionRed,
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Row(
                      children: [
                        InkWell(
                          onTap: () {
                            MotionUtils.lightTap(enabled: hapticsEnabled);
                            Navigator.of(context).pop();
                          },
                          borderRadius: BorderRadius.circular(3),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(3),
                              border: Border.all(color: AppColors.borderStrong),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.arrow_back_sharp,
                                  size: 16,
                                  color: AppColors.offWhite,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'BACK',
                                  style: AppTypography.statLabel(
                                    fontSize: 10.5,
                                    color: AppColors.offWhite,
                                    letterSpacing: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (onComparePressed != null) ...[
                          InkWell(
                            onTap: onComparePressed,
                            child: const EditorialBadge(
                              text: 'COMPARE',
                              backgroundColor: Color(0x28F5C84C),
                              textColor: AppColors.championshipGold,
                              borderColor: AppColors.championshipGold,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        if (player.globalRanking != null)
                          EditorialBadge(
                            text: 'GLOBAL #${player.globalRanking}',
                            backgroundColor: AppColors.surfaceCard,
                            borderColor: AppColors.borderStrong,
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: isFirst
                              ? AppColors.championshipGold
                              : AppColors.borderStrong,
                          width: isFirst ? 1.6 : 1.1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              PlayerAvatar(
                                player: player,
                                size: 64,
                                heroTag: heroTag ?? 'player_avatar_${player.id}',
                                highlightGold: isFirst,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '@${player.username}',
                                      style: AppTypography.editorialTitle(
                                        fontSize: 20,
                                        color: AppColors.offWhite,
                                      ),
                                    ),
                                    if (player.displayName != null) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        player.displayName!,
                                        style: AppTypography.statLabel(
                                          fontSize: 11,
                                          color: AppColors.textSecondary,
                                          letterSpacing: 1.4,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        RankDeltaIndicator(delta: player.rankDelta),
                                        if (player.isCurrentUser)
                                          const EditorialBadge(
                                            text: 'CURRENT USER',
                                            backgroundColor: Color(0x2EE94343),
                                            borderColor: AppColors.vermilionRed,
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    player.isTied ? 'TIED RANK' : 'RANK',
                                    style: AppTypography.statLabel(
                                      fontSize: 9.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  Text(
                                    rankText,
                                    style: AppTypography.displayHero(
                                      fontSize: 48,
                                      color: isFirst
                                          ? AppColors.championshipGold
                                          : AppColors.vermilionRed,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _BigMetricTile(
                                  label: 'POINTS',
                                  value: player.totalPoints,
                                  accent: AppColors.championshipGold,
                                  reduceMotion: reduce,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _BigMetricTile(
                                  label: 'SOLVED',
                                  value: player.totalSolved,
                                  accent: AppColors.offWhite,
                                  reduceMotion: reduce,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _StaticMetricTile(
                                  label: 'ACTIVE DAYS',
                                  value: player.totalActiveDays != null
                                      ? '${player.totalActiveDays}'
                                      : 'N/A',
                                  accent: AppColors.accentBlue,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          DifficultyBreakdownBar(
                            easy: player.easySolved,
                            medium: player.mediumSolved,
                            hard: player.hardSolved,
                            barHeight: 7,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const DiagonalDivider(
                      label: 'ACTIVITY HEATMAP // 12 WEEKS',
                      accentColor: AppColors.championshipGold,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: ActivityHeatmap(values: heatmapLevels),
                    ),
                    const SizedBox(height: 20),
                    const DiagonalDivider(
                      label: 'WEEKLY SUBMISSION CADENCE',
                      accentColor: AppColors.accentBlue,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'AC SUBMISSIONS: ${player.totalSubmissions ?? "N/A"}',
                                style: AppTypography.statLabel(
                                  fontSize: 10.5,
                                  color: AppColors.offWhite,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                'STREAK: ${player.streakDays != null ? "${player.streakDays} DAYS" : "N/A"}',
                                style: AppTypography.statLabel(
                                  fontSize: 10.5,
                                  color: AppColors.championshipGold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          WeeklyProgressChart(
                            weeklySolves: weeklySolves,
                            highlightColor: isFirst
                                ? AppColors.championshipGold
                                : AppColors.accentBlue,
                            height: 136,
                          ),
                        ],
                      ),
                    ),
                    if (currentUser != null && !player.isCurrentUser) ...[
                      const SizedBox(height: 20),
                      const DiagonalDivider(
                        label: 'HEAD-TO-HEAD VS YOU',
                        accentColor: AppColors.vermilionRed,
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Column(
                          children: [
                            StatComparisonBar(
                              label: 'POINTS',
                              playerValue: player.totalPoints,
                              userValue: currentUser!.totalPoints,
                              playerTag: player.avatarCode,
                              userTag: 'YOU',
                            ),
                            StatComparisonBar(
                              label: 'TOTAL SOLVED',
                              playerValue: player.totalSolved,
                              userValue: currentUser!.totalSolved,
                              playerTag: player.avatarCode,
                              userTag: 'YOU',
                            ),
                            StatComparisonBar(
                              label: 'HARD PROBLEMS',
                              playerValue: player.hardSolved,
                              userValue: currentUser!.hardSolved,
                              playerTag: player.avatarCode,
                              userTag: 'YOU',
                            ),
                            StatComparisonBar(
                              label: 'MEDIUM PROBLEMS',
                              playerValue: player.mediumSolved,
                              userValue: currentUser!.mediumSolved,
                              playerTag: player.avatarCode,
                              userTag: 'YOU',
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    const DiagonalDivider(
                      label: 'RECENT ACCEPTED SUBMISSIONS',
                      accentColor: AppColors.offWhite,
                    ),
                    const SizedBox(height: 10),
                    if (player.recentSubmissions.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Text(
                          'No recent accepted submissions available from LeetCode for this profile.',
                          style: AppTypography.body(color: AppColors.textSecondary),
                        ),
                      )
                    else
                      for (var i = 0; i < player.recentSubmissions.length; i++) ...[
                        _SubmissionTile(
                          submission: player.recentSubmissions[i],
                          relativeTime: _formatRelativeTimestamp(
                            player.recentSubmissions[i].timestampSeconds,
                          ),
                          reduceMotion: reduce,
                          index: i,
                        ),
                        if (i < player.recentSubmissions.length - 1)
                          const SizedBox(height: 8),
                      ],
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BigMetricTile extends StatelessWidget {
  const _BigMetricTile({
    required this.label,
    required this.value,
    required this.accent,
    required this.reduceMotion,
  });

  final String label;
  final int value;
  final Color accent;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.statLabel(
              fontSize: 9,
              color: AppColors.textMuted,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedCounter(
            value: value,
            reduceMotion: reduceMotion,
            style: AppTypography.statLarge(
              fontSize: 22,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _StaticMetricTile extends StatelessWidget {
  const _StaticMetricTile({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.statLabel(
              fontSize: 9,
              color: AppColors.textMuted,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.statLarge(
              fontSize: 22,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubmissionTile extends StatelessWidget {
  const _SubmissionTile({
    required this.submission,
    required this.relativeTime,
    required this.reduceMotion,
    required this.index,
  });

  final LeetCodeSubmission submission;
  final String relativeTime;
  final bool reduceMotion;
  final int index;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          Container(width: 4, height: 36, color: AppColors.accentBlue),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  submission.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.editorialTitle(
                    fontSize: 14,
                    color: AppColors.offWhite,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'ACCEPTED  //  ${submission.language.toUpperCase()}',
                  style: AppTypography.statLabel(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            relativeTime,
            style: AppTypography.statLabel(
              fontSize: 10,
              color: AppColors.championshipGold,
            ),
          ),
        ],
      ),
    );

    if (reduceMotion) return tile;
    return tile
        .animate()
        .fadeIn(duration: 260.ms, delay: (index * 55).ms)
        .slideX(begin: 0.04, end: 0, duration: 260.ms, delay: (index * 55).ms);
  }
}
