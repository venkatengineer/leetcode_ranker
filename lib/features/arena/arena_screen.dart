import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/animations/motion_utils.dart';
import '../../core/animations/rank_impact_banner.dart';
import '../../core/animations/scan_line_overlay.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/activity_event.dart';
import '../../models/player.dart';
import '../../shared/widgets/backgrounds/diagonal_divider.dart';
import '../../shared/widgets/charts/weekly_progress_chart.dart';
import '../../shared/widgets/common/app_logo_mark.dart';
import '../../shared/widgets/common/clash_button.dart';
import '../../shared/widgets/common/editorial_badge.dart';
import '../../shared/widgets/leaderboard/leaderboard_card.dart';
import '../../shared/widgets/leaderboard/podium_summary_header.dart';
import 'arena_controller.dart';

class ArenaScreen extends StatelessWidget {
  const ArenaScreen({
    super.key,
    required this.controller,
    required this.onOpenPlayer,
    required this.onOpenActivityTab,
    required this.onOpenFriendsTab,
  });

  final ArenaController controller;
  final ValueChanged<Player> onOpenPlayer;
  final VoidCallback onOpenActivityTab;
  final VoidCallback onOpenFriendsTab;

  @override
  Widget build(BuildContext context) {
    final reduce = MotionUtils.reduceMotion(
      context,
      override: controller.reducedMotionOverride,
    );
    final players = controller.players;
    final me = controller.currentUser;
    final recentEvents = controller.activities.take(3).toList();
    final weeklySolves = me?.computeWeeklySolves();

    return RefreshIndicator(
      color: AppColors.championshipGold,
      backgroundColor: AppColors.surfaceCard,
      onRefresh: () async {
        MotionUtils.mediumImpact(enabled: controller.hapticsEnabled);
        await controller.refreshArena();
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _ArenaBrandBar(
                  totalParticipants: controller.totalParticipants,
                  reduceMotion: reduce,
                ),
                const SizedBox(height: 14),
                if (players.isEmpty)
                  _ArenaEmptyState(
                    onAddFriend: onOpenFriendsTab,
                    onRefresh: controller.refreshArena,
                    hapticsEnabled: controller.hapticsEnabled,
                    reduceMotion: reduce,
                  )
                else ...[
                  _maybeStagger(
                    reduce: reduce,
                    delayMs: 40,
                    child: PodiumSummaryHeader(
                      currentUser: me,
                      totalParticipants: controller.totalParticipants,
                      lastSyncAt: controller.lastSyncAt,
                      syncWarning: controller.syncWarning,
                      isScanning: controller.isSyncing,
                      hapticsEnabled: controller.hapticsEnabled,
                      reduceMotion: reduce,
                      onSyncPressed: () {
                        MotionUtils.mediumImpact(
                          enabled: controller.hapticsEnabled,
                        );
                        controller.refreshArena();
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (controller.syncWarning != null &&
                      controller.syncWarning!.isNotEmpty)
                    _StaleDataBanner(
                      message: controller.syncWarning!,
                      isSyncing: controller.isSyncing,
                      onRetry: controller.refreshArena,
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
                  const DiagonalDivider(
                    label: 'RANKING // LEADERBOARD',
                    accentColor: AppColors.championshipGold,
                  ),
                  const SizedBox(height: 10),
                  for (var i = 0; i < players.length; i++) ...[
                    _RankShiftSlideWrapper(
                      player: players[i],
                      reduceMotion: reduce,
                      child: LeaderboardCard(
                        key: ValueKey('lb_${players[i].id}'),
                        player: players[i],
                        index: i,
                        isScanning: controller.isSyncing,
                        hapticsEnabled: controller.hapticsEnabled,
                        reduceMotion: reduce,
                        onTap: () => onOpenPlayer(players[i]),
                      ),
                    ),
                    if (i < players.length - 1) const SizedBox(height: 10),
                  ],
                  if (players.length == 1) ...[
                    const SizedBox(height: 12),
                    _SoloInviteCard(
                      onAddFriends: onOpenFriendsTab,
                      hapticsEnabled: controller.hapticsEnabled,
                      reduceMotion: reduce,
                    ),
                  ],
                  const SizedBox(height: 22),
                  const DiagonalDivider(
                    label: 'WEEKLY SUBMISSIONS // YOU',
                    accentColor: AppColors.accentBlue,
                  ),
                  const SizedBox(height: 10),
                  if (me != null)
                    _maybeStagger(
                      reduce: reduce,
                      delayMs: 120,
                      child: _WeeklyProgressPanel(
                        player: me,
                        weeklySolves: weeklySolves,
                      ),
                    ),
                  const SizedBox(height: 20),
                  const DiagonalDivider(
                    label: 'RECENT ACTIVITY',
                    accentColor: AppColors.vermilionRed,
                  ),
                  const SizedBox(height: 10),
                  _RecentActivityStrip(
                    events: recentEvents,
                    onViewAll: onOpenActivityTab,
                    hapticsEnabled: controller.hapticsEnabled,
                    reduceMotion: reduce,
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _maybeStagger({
    required Widget child,
    required bool reduce,
    required int delayMs,
  }) {
    if (reduce) return child;
    return child
        .animate()
        .fadeIn(duration: 320.ms, delay: delayMs.ms)
        .slideY(begin: 0.04, end: 0, duration: 340.ms, delay: delayMs.ms);
  }
}

class _StaleDataBanner extends StatelessWidget {
  const _StaleDataBanner({
    required this.message,
    required this.isSyncing,
    required this.onRetry,
  });

  final String message;
  final bool isSyncing;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.championshipGold.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.championshipGold, width: 1.2),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_sharp,
            color: AppColors.championshipGold,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodySmall(
                fontSize: 12,
                color: AppColors.offWhite,
              ),
            ),
          ),
          TextButton(
            onPressed: isSyncing ? null : onRetry,
            child: Text(
              'RETRY',
              style: AppTypography.statLabel(
                fontSize: 10.5,
                color: AppColors.championshipGold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SoloInviteCard extends StatelessWidget {
  const _SoloInviteCard({
    required this.onAddFriends,
    required this.hapticsEnabled,
    required this.reduceMotion,
  });

  final VoidCallback onAddFriends;
  final bool hapticsEnabled;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              'Competing solo right now. Add friends to turn this into a live rivalry.',
              style: AppTypography.bodySmall(fontSize: 12.5),
            ),
          ),
          const SizedBox(width: 10),
          ClashButton(
            label: 'ADD RIVALS',
            icon: Icons.person_add_sharp,
            onPressed: onAddFriends,
            hapticsEnabled: hapticsEnabled,
            reduceMotion: reduceMotion,
            compact: true,
          ),
        ],
      ),
    );
  }
}

class _RankShiftSlideWrapper extends StatefulWidget {
  const _RankShiftSlideWrapper({
    required this.player,
    required this.reduceMotion,
    required this.child,
  });

  final Player player;
  final bool reduceMotion;
  final Widget child;

  @override
  State<_RankShiftSlideWrapper> createState() => _RankShiftSlideWrapperState();
}

class _RankShiftSlideWrapperState extends State<_RankShiftSlideWrapper> {
  double _startOffsetY = 0;

  @override
  void didUpdateWidget(covariant _RankShiftSlideWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.player.rank != widget.player.rank) {
      final diff = oldWidget.player.rank - widget.player.rank;
      _startOffsetY = (diff * 0.45).clamp(-1.2, 1.2);
    } else {
      _startOffsetY = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.reduceMotion || _startOffsetY == 0) {
      return widget.child;
    }
    return TweenAnimationBuilder<double>(
      key: ValueKey('shift_${widget.player.id}_${widget.player.rank}'),
      tween: Tween<double>(begin: _startOffsetY, end: 0.0),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, dy, child) {
        return Transform.translate(
          offset: Offset(0, dy * 64),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _ArenaBrandBar extends StatelessWidget {
  const _ArenaBrandBar({
    required this.totalParticipants,
    required this.reduceMotion,
  });

  final int totalParticipants;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const AppLogoMark(
          size: 38,
          borderColor: AppColors.vermilionRed,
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
                      text: 'CLASH',
                      style: AppTypography.displayHero(
                        fontSize: 34,
                        color: AppColors.championshipGold,
                        letterSpacing: 2.4,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'LIVE LEETCODE STANDINGS',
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
          text: '$totalParticipants ACTIVE',
          backgroundColor: AppColors.surfaceCard,
          textColor: AppColors.offWhite,
          borderColor: AppColors.borderStrong,
        ),
      ],
    );

    if (reduceMotion) return row;
    return row.animate().fadeIn(duration: 280.ms).slideX(begin: -0.04, end: 0);
  }
}

class _WeeklyProgressPanel extends StatelessWidget {
  const _WeeklyProgressPanel({
    required this.player,
    required this.weeklySolves,
  });

  final Player player;
  final List<int>? weeklySolves;

  @override
  Widget build(BuildContext context) {
    final weekSum = weeklySolves?.fold<int>(0, (a, b) => a + b);

    return Container(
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '7-DAY SUBMISSION CALENDAR',
                      style: AppTypography.statLabel(
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      weekSum != null
                          ? '$weekSum SUBMISSIONS THIS WEEK'
                          : 'CALENDAR DATA UNAVAILABLE',
                      style: AppTypography.editorialTitle(
                        fontSize: 15.5,
                        color: AppColors.offWhite,
                      ),
                    ),
                  ],
                ),
              ),
              if (player.streakDays != null)
                EditorialBadge(
                  text: '${player.streakDays}D STREAK',
                  backgroundColor: AppColors.accentBlue.withValues(alpha: 0.14),
                  textColor: AppColors.accentBlue,
                  borderColor: AppColors.accentBlue,
                ),
            ],
          ),
          const SizedBox(height: 14),
          WeeklyProgressChart(weeklySolves: weeklySolves),
        ],
      ),
    );
  }
}

class _RecentActivityStrip extends StatelessWidget {
  const _RecentActivityStrip({
    required this.events,
    required this.onViewAll,
    required this.hapticsEnabled,
    required this.reduceMotion,
  });

  final List<ActivityEvent> events;
  final VoidCallback onViewAll;
  final bool hapticsEnabled;
  final bool reduceMotion;

  Color _accentFor(ActivityEvent e) {
    switch (e.type) {
      case ActivityEventType.rankChange:
        return (e.rankDelta ?? 0) >= 0
            ? AppColors.championshipGold
            : AppColors.vermilionRed;
      case ActivityEventType.solvedSubmission:
        return AppColors.accentBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (events.isEmpty)
            Text(
              'No recent accepted submissions or rank changes recorded yet.',
              style: AppTypography.bodySmall(fontSize: 12.5),
            )
          else
            for (var i = 0; i < events.length; i++) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 4,
                    height: 36,
                    color: _accentFor(events[i]),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                events[i].title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.statLabel(
                                  fontSize: 11,
                                  color: AppColors.offWhite,
                                  letterSpacing: 0.9,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              events[i].formatRelativeTime(),
                              style: AppTypography.statLabel(
                                fontSize: 9.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '@${events[i].username} • ${events[i].subtitle}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySmall(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (i < events.length - 1) ...[
                const SizedBox(height: 10),
                Container(height: 1, color: AppColors.borderSubtle),
                const SizedBox(height: 10),
              ],
            ],
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: ClashButton(
              label: 'OPEN TIMELINE',
              icon: Icons.arrow_forward_sharp,
              backgroundColor: AppColors.surfaceCard,
              foregroundColor: AppColors.offWhite,
              borderColor: AppColors.borderStrong,
              onPressed: onViewAll,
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

class _ArenaEmptyState extends StatelessWidget {
  const _ArenaEmptyState({
    required this.onAddFriend,
    required this.onRefresh,
    required this.hapticsEnabled,
    required this.reduceMotion,
  });

  final VoidCallback onAddFriend;
  final VoidCallback onRefresh;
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
            'NO PLAYERS IN ARENA',
            style: AppTypography.displayHero(
              fontSize: 30,
              color: AppColors.championshipGold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your LeetCode handle and friends or refresh to load standings.',
            style: AppTypography.body(fontSize: 13.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              ClashButton(
                label: 'MANAGE FRIENDS',
                icon: Icons.person_add_sharp,
                onPressed: onAddFriend,
                hapticsEnabled: hapticsEnabled,
                reduceMotion: reduceMotion,
                compact: true,
              ),
              const SizedBox(width: 10),
              ClashButton(
                label: 'SYNC NOW',
                backgroundColor: AppColors.surfaceCard,
                borderColor: AppColors.borderStrong,
                onPressed: onRefresh,
                hapticsEnabled: hapticsEnabled,
                reduceMotion: reduceMotion,
                compact: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
