import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/animations/motion_utils.dart';
import '../../core/animations/rank_impact_banner.dart';
import '../../core/animations/scan_line_overlay.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/github_profile.dart';
import '../../shared/widgets/backgrounds/diagonal_divider.dart';
import '../../shared/widgets/charts/weekly_progress_chart.dart';
import '../../shared/widgets/common/animated_counter.dart';
import '../../shared/widgets/common/app_logo_mark.dart';
import '../../shared/widgets/common/clash_button.dart';
import '../../shared/widgets/common/editorial_badge.dart';
import '../../shared/widgets/common/rank_badge.dart';
import 'github_controller.dart';

class GitHubArenaScreen extends StatelessWidget {
  const GitHubArenaScreen({
    super.key,
    required this.controller,
    required this.backendBaseUrl,
    required this.hapticsEnabled,
    required this.reduceMotion,
    required this.onOpenProfile,
    required this.onOpenComparison,
    required this.onManageGitHubFriends,
  });

  final GitHubController controller;
  final String backendBaseUrl;
  final bool hapticsEnabled;
  final bool reduceMotion;
  final ValueChanged<GitHubPlayer> onOpenProfile;
  final VoidCallback onOpenComparison;
  final VoidCallback onManageGitHubFriends;

  String _sortLabel(GitHubSortMode m) {
    switch (m) {
      case GitHubSortMode.totalContributions:
        return 'CONTRIBS';
      case GitHubSortMode.weeklyContributions:
        return 'WEEKLY';
      case GitHubSortMode.monthlyContributions:
        return 'MONTHLY';
      case GitHubSortMode.currentStreak:
        return 'STREAK';
      case GitHubSortMode.longestStreak:
        return 'BEST STREAK';
      case GitHubSortMode.repositoryStars:
        return 'STARS';
      case GitHubSortMode.mergedPullRequests:
        return 'MERGED PRS';
      case GitHubSortMode.activityGrowth:
        return 'GROWTH %';
    }
  }

  String _metricHeadlineFor(GitHubPlayer p, GitHubSortMode mode) {
    switch (mode) {
      case GitHubSortMode.totalContributions:
        return p.totalContributions != null
            ? '${p.totalContributions}'
            : '${p.publicRepos}';
      case GitHubSortMode.weeklyContributions:
        return p.weeklyContributions != null
            ? '${p.weeklyContributions}'
            : 'N/A';
      case GitHubSortMode.monthlyContributions:
        return p.monthlyContributions != null
            ? '${p.monthlyContributions}'
            : 'N/A';
      case GitHubSortMode.currentStreak:
        return p.currentStreak != null ? '${p.currentStreak}D' : 'N/A';
      case GitHubSortMode.longestStreak:
        return p.longestStreak != null ? '${p.longestStreak}D' : 'N/A';
      case GitHubSortMode.repositoryStars:
        return '${p.totalStars}';
      case GitHubSortMode.mergedPullRequests:
        return p.pullRequestsMerged != null ? '${p.pullRequestsMerged}' : 'N/A';
      case GitHubSortMode.activityGrowth:
        return p.activityGrowthPercent != null
            ? '${p.activityGrowthPercent!.toStringAsFixed(1)}%'
            : '0.0%';
    }
  }

  String _metricUnitFor(GitHubPlayer p, GitHubSortMode mode) {
    switch (mode) {
      case GitHubSortMode.totalContributions:
        return p.totalContributions != null ? 'CONTRIBS' : 'REPOS';
      case GitHubSortMode.weeklyContributions:
        return 'WK CONTRIBS';
      case GitHubSortMode.monthlyContributions:
        return 'MO CONTRIBS';
      case GitHubSortMode.currentStreak:
        return 'CUR STREAK';
      case GitHubSortMode.longestStreak:
        return 'BEST STREAK';
      case GitHubSortMode.repositoryStars:
        return 'STARS';
      case GitHubSortMode.mergedPullRequests:
        return 'MERGED PRS';
      case GitHubSortMode.activityGrowth:
        return 'GROWTH';
    }
  }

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
    final reduce = MotionUtils.reduceMotion(context, override: reduceMotion);
    final players = controller.allPlayers;
    final me = controller.currentUser;
    final totalStr = players.length.toString().padLeft(2, '0');
    final weeklyBars = me?.computeWeeklyBars();

    return RefreshIndicator(
      color: AppColors.championshipGold,
      backgroundColor: AppColors.surfaceCard,
      onRefresh: () async {
        MotionUtils.mediumImpact(enabled: hapticsEnabled);
        await controller.refreshAll(backendBaseUrl: backendBaseUrl);
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Brand Bar matching LeetCode page
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const AppLogoMark(
                      size: 38,
                      borderColor: AppColors.accentBlue,
                      borderRadius: 6,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'CODE ',
                                  style: AppTypography.displayHero(
                                    fontSize: 34,
                                    color: AppColors.offWhite,
                                    letterSpacing: 2.4,
                                  ),
                                ),
                                TextSpan(
                                  text: 'GITHUB',
                                  style: AppTypography.displayHero(
                                    fontSize: 34,
                                    color: AppColors.accentBlue,
                                    letterSpacing: 2.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'LIVE GITHUB STANDINGS',
                            style: AppTypography.statLabel(
                              fontSize: 9.5,
                              color: AppColors.textMuted,
                              letterSpacing: 1.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    EditorialBadge(
                      text: '${players.length} ACTIVE',
                      backgroundColor: AppColors.surfaceCard,
                      textColor: AppColors.offWhite,
                      borderColor: AppColors.borderStrong,
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                if (players.isEmpty)
                  _GitHubEmptyState(
                    onAddHandles: onManageGitHubFriends,
                    hapticsEnabled: hapticsEnabled,
                    reduceMotion: reduce,
                  )
                else ...[
                  // Standing Summary Card mirroring PodiumSummaryHeader
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: controller.syncWarning != null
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
                                text: _formatSyncLabel(controller.lastSyncAt),
                                leadingDotColor: controller.syncWarning != null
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
                        if (me == null)
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Link your own GitHub handle in Friends to track your rank.',
                                  style: AppTypography.bodySmall(fontSize: 12.5),
                                ),
                              ),
                              const SizedBox(width: 10),
                              ClashButton(
                                label: 'LINK HANDLE',
                                icon: Icons.person_add_sharp,
                                backgroundColor: AppColors.accentBlue,
                                borderColor: AppColors.accentBlue,
                                onPressed: onManageGitHubFriends,
                                hapticsEnabled: hapticsEnabled,
                                reduceMotion: reduce,
                                compact: true,
                              ),
                            ],
                          )
                        else
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final standing = Column(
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Text(
                                          '#${me.rank.toString().padLeft(2, '0')}',
                                          style: AppTypography.displayHero(
                                            fontSize: 52,
                                            color: me.rank == 1
                                                ? AppColors.championshipGold
                                                : AppColors.accentBlue,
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

                              final stats = Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _MiniBox(
                                    label: 'REPOS',
                                    value: me.publicRepos,
                                    accent: AppColors.offWhite,
                                    reduceMotion: reduce,
                                  ),
                                  const SizedBox(width: 8),
                                  _MiniBox(
                                    label: me.totalContributions != null
                                        ? 'CONTRIBS'
                                        : 'STARS',
                                    value: me.totalContributions ?? me.totalStars,
                                    accent: AppColors.championshipGold,
                                    reduceMotion: reduce,
                                  ),
                                ],
                              );

                              if (constraints.maxWidth < 290) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    standing,
                                    const SizedBox(height: 10),
                                    stats,
                                  ],
                                );
                              }
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(flex: 3, child: standing),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 4,
                                    child: Align(
                                      alignment: Alignment.bottomRight,
                                      child: stats,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ClashButton(
                                label: controller.isSyncing
                                    ? 'SYNCING...'
                                    : 'REFRESH GITHUB',
                                icon: Icons.radar_sharp,
                                isLoading: controller.isSyncing,
                                onPressed: controller.isSyncing
                                    ? null
                                    : () => controller.refreshAll(
                                          backendBaseUrl: backendBaseUrl,
                                        ),
                                hapticsEnabled: hapticsEnabled,
                                reduceMotion: reduce,
                                compact: true,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ClashButton(
                                label: 'HEAD-TO-HEAD',
                                icon: Icons.compare_arrows_sharp,
                                backgroundColor: AppColors.surfaceCard,
                                foregroundColor: AppColors.championshipGold,
                                borderColor: AppColors.championshipGold,
                                onPressed: onOpenComparison,
                                hapticsEnabled: hapticsEnabled,
                                reduceMotion: reduce,
                                compact: true,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  if (controller.syncWarning != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.championshipGold.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.championshipGold),
                      ),
                      child: Text(
                        controller.syncWarning!,
                        style: AppTypography.bodySmall(color: AppColors.offWhite),
                      ),
                    ),

                  ScanLineOverlay(
                    isScanning: controller.isSyncing,
                    refreshCompleted: controller.syncCompletedBanner,
                    reduceMotion: reduce,
                  ),

                  if (controller.activeRankNotice != null)
                    RankImpactBanner(
                      notice: controller.activeRankNotice!,
                      onDismiss: controller.dismissRankNotice,
                      reduceMotion: reduce,
                    ),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: GitHubSortMode.values.map((m) {
                        final selected = controller.sortMode == m;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () {
                              MotionUtils.lightTap(enabled: hapticsEnabled);
                              controller.setSortMode(m);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.accentBlue
                                    : AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(3),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.accentBlue
                                      : AppColors.borderSubtle,
                                ),
                              ),
                              child: Text(
                                _sortLabel(m),
                                style: AppTypography.statLabel(
                                  fontSize: 10,
                                  color: selected
                                      ? AppColors.obsidianBlack
                                      : AppColors.textSecondary,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),

                  const DiagonalDivider(
                    label: 'RANKING // LEADERBOARD',
                    accentColor: AppColors.championshipGold,
                  ),
                  const SizedBox(height: 10),

                  for (var i = 0; i < players.length; i++) ...[
                    _GitHubLeaderboardCard(
                      player: players[i],
                      index: i,
                      metricHeadline: _metricHeadlineFor(
                        players[i],
                        controller.sortMode,
                      ),
                      metricUnit: _metricUnitFor(
                        players[i],
                        controller.sortMode,
                      ),
                      reduceMotion: reduce,
                      onTap: () => onOpenProfile(players[i]),
                    ),
                    if (i < players.length - 1) const SizedBox(height: 10),
                  ],

                  if (players.length == 1) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Add GitHub friends in the Friends tab to turn this into a live rivalry.',
                              style: AppTypography.bodySmall(fontSize: 12.5),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ClashButton(
                            label: 'ADD RIVALS',
                            icon: Icons.person_add_sharp,
                            onPressed: onManageGitHubFriends,
                            hapticsEnabled: hapticsEnabled,
                            reduceMotion: reduce,
                            compact: true,
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 22),
                  const DiagonalDivider(
                    label: 'WEEKLY CONTRIBUTIONS // YOU',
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
                    child: WeeklyProgressChart(
                      weeklySolves: weeklyBars,
                      highlightColor: AppColors.accentBlue,
                    ),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBox extends StatelessWidget {
  const _MiniBox({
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
            style: AppTypography.statLarge(fontSize: 20, color: accent),
          ),
        ],
      ),
    );
  }
}

class _GitHubEmptyState extends StatelessWidget {
  const _GitHubEmptyState({
    required this.onAddHandles,
    required this.hapticsEnabled,
    required this.reduceMotion,
  });

  final VoidCallback onAddHandles;
  final bool hapticsEnabled;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'GITHUB ARENA READY',
            style: AppTypography.displayHero(
              fontSize: 30,
              color: AppColors.accentBlue,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your GitHub username and your friends\' GitHub handles in the Friends tab to start competing.',
            style: AppTypography.body(
              fontSize: 13.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          ClashButton(
            label: 'OPEN FRIENDS // GITHUB',
            icon: Icons.person_add_sharp,
            backgroundColor: AppColors.accentBlue,
            borderColor: AppColors.accentBlue,
            onPressed: onAddHandles,
            hapticsEnabled: hapticsEnabled,
            reduceMotion: reduceMotion,
          ),
        ],
      ),
    );
  }
}

class _GitHubLeaderboardCard extends StatelessWidget {
  const _GitHubLeaderboardCard({
    required this.player,
    required this.index,
    required this.metricHeadline,
    required this.metricUnit,
    required this.reduceMotion,
    required this.onTap,
  });

  final GitHubPlayer player;
  final int index;
  final String metricHeadline;
  final String metricUnit;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isFirst = player.rank == 1;
    final isMe = player.isCurrentUser;
    final borderColor = isFirst
        ? AppColors.championshipGold
        : (isMe ? AppColors.vermilionRed : AppColors.borderSubtle);

    final card = GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isFirst ? AppColors.surfaceCard : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: borderColor,
            width: isFirst || isMe ? 1.6 : 1.0,
          ),
          boxShadow: isFirst
              ? [
                  BoxShadow(
                    color: AppColors.championshipGold.withValues(alpha: 0.14),
                    blurRadius: 18,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: Stack(
            children: [
              if (isFirst || isMe)
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: 0,
                  width: 4,
                  child: Container(
                    color: isFirst
                        ? AppColors.championshipGold
                        : AppColors.vermilionRed,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 42,
                          child: Text(
                            player.rank.toString().padLeft(2, '0'),
                            style: AppTypography.rankNumber(
                              fontSize: isFirst ? 38 : 32,
                              color: isFirst
                                  ? AppColors.championshipGold
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: isFirst ? 48 : 44,
                          height: isFirst ? 48 : 44,
                          decoration: BoxDecoration(
                            color: AppColors.obsidianBlack,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: isFirst
                                  ? AppColors.championshipGold
                                  : AppColors.accentBlue,
                              width: isFirst || isMe ? 1.8 : 1.2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              player.avatarCode,
                              style: AppTypography.displayHero(
                                fontSize: 21,
                                color: AppColors.offWhite,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  Text(
                                    '@${player.username}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.editorialTitle(
                                      fontSize: 16,
                                      color: AppColors.offWhite,
                                    ),
                                  ),
                                  if (isFirst)
                                    EditorialBadge(
                                      text: player.isTied ? 'TIED #1' : '1ST SEED',
                                      backgroundColor: const Color(0x28F5C84C),
                                      textColor: AppColors.championshipGold,
                                      borderColor: AppColors.championshipGold,
                                    ),
                                  if (isMe)
                                    const EditorialBadge(
                                      text: 'YOU',
                                      backgroundColor: Color(0x2EE94343),
                                      borderColor: AppColors.vermilionRed,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${player.publicRepos} REPOS  //  ${player.totalStars} STARS  //  STREAK: ${player.currentStreak != null ? "${player.currentStreak}D" : "N/A"}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.statLabel(
                                  fontSize: 10,
                                  color: AppColors.textSecondary,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (int.tryParse(metricHeadline) != null)
                              AnimatedCounter(
                                value: int.parse(metricHeadline),
                                reduceMotion: reduceMotion,
                                style: AppTypography.displayHero(
                                  fontSize: isFirst ? 30 : 26,
                                  color: isFirst
                                      ? AppColors.championshipGold
                                      : AppColors.offWhite,
                                ),
                              )
                            else
                              Text(
                                metricHeadline,
                                style: AppTypography.displayHero(
                                  fontSize: isFirst ? 26 : 23,
                                  color: isFirst
                                      ? AppColors.championshipGold
                                      : AppColors.offWhite,
                                ),
                              ),
                            Text(
                              metricUnit,
                              style: AppTypography.statLabel(
                                fontSize: 9.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 11),
                    Row(
                      children: [
                        Text(
                          'PRS MERGED: ${player.pullRequestsMerged ?? "N/A"}  //  FOLLOWERS: ${player.followers}',
                          style: AppTypography.statLabel(
                            fontSize: 9.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const Spacer(),
                        RankDeltaIndicator(delta: player.rankDelta),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (reduceMotion) return card;
    return card
        .animate()
        .fadeIn(duration: 300.ms, delay: (index * 50).clamp(0, 280).ms)
        .slideX(begin: 0.05, end: 0);
  }
}
