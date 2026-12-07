import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/animations/motion_utils.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../models/player.dart';
import '../common/animated_counter.dart';
import '../common/difficulty_bar.dart';
import '../common/editorial_badge.dart';
import '../common/player_avatar.dart';
import '../common/rank_badge.dart';

class LeaderboardCard extends StatefulWidget {
  const LeaderboardCard({
    super.key,
    required this.player,
    required this.index,
    required this.onTap,
    this.isScanning = false,
    this.hapticsEnabled = true,
    this.reduceMotion = false,
  });

  final Player player;
  final int index;
  final VoidCallback onTap;
  final bool isScanning;
  final bool hapticsEnabled;
  final bool reduceMotion;

  @override
  State<LeaderboardCard> createState() => _LeaderboardCardState();
}

class _LeaderboardCardState extends State<LeaderboardCard> {
  bool _pressed = false;

  String _subtitleFor(Player p) {
    final parts = <String>['${p.totalSolved} SOLVED'];
    if (p.streakDays != null) {
      parts.add('${p.streakDays}D STREAK');
    } else if (p.globalRanking != null) {
      parts.add('GLOBAL #${p.globalRanking}');
    }
    return parts.join('  //  ');
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.player;
    final isFirst = p.rank == 1;
    final isMe = p.isCurrentUser;
    final reduce = MotionUtils.reduceMotion(context, override: widget.reduceMotion);

    final borderColor = isFirst
        ? AppColors.championshipGold
        : (isMe ? AppColors.vermilionRed : AppColors.borderSubtle);

    final cardColor = isFirst ? AppColors.surfaceCard : AppColors.surfaceElevated;
    final rankFormatted = p.rank.toString().padLeft(2, '0');

    final card = GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
        MotionUtils.lightTap(enabled: widget.hapticsEnabled);
      },
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: (_pressed && !reduce) ? 0.98 : 1.0,
        duration: reduce ? Duration.zero : const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: reduce ? Duration.zero : const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: widget.isScanning
                  ? AppColors.accentBlue.withValues(alpha: 0.75)
                  : borderColor,
              width: isFirst || isMe ? 1.6 : 1.0,
            ),
            boxShadow: isFirst
                ? [
                    BoxShadow(
                      color: AppColors.championshipGold.withValues(alpha: 0.14),
                      blurRadius: 18,
                      spreadRadius: 0,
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
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 42,
                            child: AnimatedSwitcher(
                              duration: reduce
                                  ? Duration.zero
                                  : const Duration(milliseconds: 300),
                              transitionBuilder: (child, anim) {
                                return SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 0.35),
                                    end: Offset.zero,
                                  ).animate(anim),
                                  child: FadeTransition(opacity: anim, child: child),
                                );
                              },
                              child: Text(
                                rankFormatted,
                                key: ValueKey<int>(p.rank),
                                style: AppTypography.rankNumber(
                                  fontSize: isFirst ? 38 : 32,
                                  color: isFirst
                                      ? AppColors.championshipGold
                                      : (isMe
                                          ? AppColors.offWhite
                                          : AppColors.textSecondary),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          PlayerAvatar(
                            player: p,
                            size: isFirst ? 48 : 44,
                            heroTag: 'player_avatar_${p.id}',
                            highlightGold: isFirst,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      '@${p.username}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.editorialTitle(
                                        fontSize: 16,
                                        color: AppColors.offWhite,
                                      ),
                                    ),
                                    if (isFirst)
                                      EditorialBadge(
                                        text: p.isTied ? 'TIED #1' : '1ST SEED',
                                        backgroundColor: const Color(0x28F5C84C),
                                        textColor: AppColors.championshipGold,
                                        borderColor: AppColors.championshipGold,
                                      )
                                    else if (p.isTied)
                                      const EditorialBadge(
                                        text: 'TIE',
                                        backgroundColor: Color(0x227188F5),
                                        textColor: AppColors.accentBlue,
                                        borderColor: AppColors.accentBlue,
                                      ),
                                    if (isMe)
                                      const EditorialBadge(
                                        text: 'YOU',
                                        backgroundColor: Color(0x2EE94343),
                                        textColor: AppColors.offWhite,
                                        borderColor: AppColors.vermilionRed,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  _subtitleFor(p),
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
                              AnimatedCounter(
                                value: p.totalPoints,
                                reduceMotion: reduce,
                                style: AppTypography.displayHero(
                                  fontSize: isFirst ? 30 : 26,
                                  color: isFirst
                                      ? AppColors.championshipGold
                                      : AppColors.offWhite,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              Text(
                                'PTS',
                                style: AppTypography.statLabel(
                                  fontSize: 9.5,
                                  color: AppColors.textMuted,
                                  letterSpacing: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 11),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: DifficultyBreakdownBar(
                              easy: p.easySolved,
                              medium: p.mediumSolved,
                              hard: p.hardSolved,
                              barHeight: 4,
                            ),
                          ),
                          const SizedBox(width: 12),
                          RankDeltaIndicator(delta: p.rankDelta),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (reduce) return card;

    return card
        .animate(key: ValueKey('entry_${p.id}'))
        .fadeIn(
          duration: 320.ms,
          delay: (widget.index * 55).clamp(0, 320).ms,
          curve: Curves.easeOut,
        )
        .slideX(
          begin: 0.06,
          end: 0,
          duration: 340.ms,
          delay: (widget.index * 55).clamp(0, 320).ms,
          curve: Curves.easeOutCubic,
        );
  }
}
