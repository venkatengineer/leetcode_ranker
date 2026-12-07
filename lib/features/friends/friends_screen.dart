import 'package:flutter/material.dart';
import '../../core/animations/motion_utils.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/player.dart';
import '../../shared/widgets/backgrounds/diagonal_divider.dart';
import '../../shared/widgets/common/clash_button.dart';
import '../../shared/widgets/common/difficulty_bar.dart';
import '../../shared/widgets/common/editorial_badge.dart';
import '../../shared/widgets/common/player_avatar.dart';
import '../arena/arena_controller.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({
    super.key,
    required this.controller,
    required this.onOpenPlayer,
  });

  final ArenaController controller;
  final ValueChanged<Player> onOpenPlayer;

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final TextEditingController _usernameController = TextEditingController();
  bool _isValidating = false;
  String? _errorText;
  String? _addedBanner;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _handleAddFriend() async {
    if (_isValidating) return;
    final raw = _usernameController.text.trim();
    setState(() {
      _isValidating = true;
      _errorText = null;
      _addedBanner = null;
    });

    final err = await widget.controller.addFriendByUsername(raw);
    if (!mounted) return;

    if (err != null) {
      MotionUtils.mediumImpact(enabled: widget.controller.hapticsEnabled);
      setState(() {
        _isValidating = false;
        _errorText = err;
      });
      return;
    }

    MotionUtils.heavyClash(enabled: widget.controller.hapticsEnabled);
    _usernameController.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      _isValidating = false;
      _errorText = null;
      _addedBanner = '@$raw VERIFIED & ADDED TO ARENA';
    });
  }

  @override
  Widget build(BuildContext context) {
    final players = widget.controller.players;
    final rivals = players.where((p) => !p.isCurrentUser).toList();
    final reduce = MotionUtils.reduceMotion(
      context,
      override: widget.controller.reducedMotionOverride,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Row(
          children: [
            Container(width: 6, height: 32, color: AppColors.accentBlue),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'RIVALS // ROSTER',
                    style: AppTypography.displayHero(
                      fontSize: 34,
                      color: AppColors.offWhite,
                      letterSpacing: 2.0,
                    ),
                  ),
                  Text(
                    'VALIDATED LEETCODE COMPETITORS',
                    style: AppTypography.statLabel(
                      fontSize: 9.5,
                      color: AppColors.textMuted,
                      letterSpacing: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            EditorialBadge(
              text: '${players.length} ACTIVE',
              backgroundColor: AppColors.surfaceCard,
              borderColor: AppColors.accentBlue,
              textColor: AppColors.accentBlue,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: _errorText != null
                  ? AppColors.vermilionRed
                  : AppColors.borderStrong,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ADD FRIEND BY LEETCODE USERNAME',
                style: AppTypography.statLabel(
                  fontSize: 10.5,
                  color: AppColors.championshipGold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _usernameController,
                      enabled: !_isValidating,
                      style: AppTypography.body(
                        fontSize: 14,
                        color: AppColors.offWhite,
                      ),
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _handleAddFriend(),
                      onChanged: (_) {
                        if (_errorText != null || _addedBanner != null) {
                          setState(() {
                            _errorText = null;
                            _addedBanner = null;
                          });
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'LeetCode handle',
                        hintStyle: AppTypography.body(
                          fontSize: 13.5,
                          color: AppColors.textMuted,
                        ),
                        prefixText: '@ ',
                        prefixStyle: AppTypography.statLabel(
                          fontSize: 13,
                          color: AppColors.vermilionRed,
                        ),
                        filled: true,
                        fillColor: AppColors.obsidianBlack,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        enabledBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(3)),
                          borderSide: BorderSide(color: AppColors.borderSubtle),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(3)),
                          borderSide: BorderSide(
                            color: AppColors.championshipGold,
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ClashButton(
                    label: _isValidating ? 'VERIFYING' : 'ADD FRIEND',
                    icon: Icons.person_add_sharp,
                    isLoading: _isValidating,
                    onPressed: _handleAddFriend,
                    hapticsEnabled: widget.controller.hapticsEnabled,
                    reduceMotion: reduce,
                    compact: true,
                  ),
                ],
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorText!,
                  style: AppTypography.bodySmall(
                    fontSize: 12,
                    color: AppColors.vermilionRed,
                  ),
                ),
              ],
              if (_addedBanner != null) ...[
                const SizedBox(height: 8),
                Text(
                  _addedBanner!,
                  style: AppTypography.statLabel(
                    fontSize: 10.5,
                    color: AppColors.championshipGold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        const DiagonalDivider(
          label: 'TRACKED PLAYERS',
          accentColor: AppColors.vermilionRed,
        ),
        const SizedBox(height: 10),
        if (rivals.isEmpty && players.length <= 1) ...[
          if (players.isNotEmpty) ...[
            _FriendRosterCard(
              player: players.first,
              onTap: () => widget.onOpenPlayer(players.first),
            ),
            const SizedBox(height: 12),
          ],
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NO FRIENDS ADDED YET',
                  style: AppTypography.displayHero(
                    fontSize: 26,
                    color: AppColors.championshipGold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Enter any valid LeetCode username above to verify and add a friend to your leaderboard.',
                  style: AppTypography.body(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ] else
          for (var i = 0; i < players.length; i++) ...[
            _FriendRosterCard(
              player: players[i],
              onTap: () => widget.onOpenPlayer(players[i]),
              onRemove: players[i].isCurrentUser
                  ? null
                  : () {
                      MotionUtils.mediumImpact(
                        enabled: widget.controller.hapticsEnabled,
                      );
                      widget.controller.removeFriend(players[i].username);
                    },
            ),
            if (i < players.length - 1) const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _FriendRosterCard extends StatelessWidget {
  const _FriendRosterCard({
    required this.player,
    required this.onTap,
    this.onRemove,
  });

  final Player player;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: player.isCurrentUser
                ? AppColors.vermilionRed.withValues(alpha: 0.7)
                : AppColors.borderSubtle,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                PlayerAvatar(
                  player: player,
                  size: 44,
                  heroTag: 'friend_avatar_${player.id}',
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '@${player.username}',
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.editorialTitle(
                                fontSize: 16,
                                color: AppColors.offWhite,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          EditorialBadge(
                            text: '#${player.rank.toString().padLeft(2, '0')}',
                            backgroundColor: player.rank == 1
                                ? AppColors.championshipGold
                                    .withValues(alpha: 0.16)
                                : AppColors.surfaceCard,
                            textColor: player.rank == 1
                                ? AppColors.championshipGold
                                : AppColors.textSecondary,
                            borderColor: player.rank == 1
                                ? AppColors.championshipGold
                                : AppColors.borderSubtle,
                          ),
                        ],
                      ),
                      if (player.displayName != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          player.displayName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.statLabel(
                            fontSize: 9.5,
                            color: AppColors.textMuted,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (onRemove != null)
                  IconButton(
                    onPressed: onRemove,
                    tooltip: 'Remove @${player.username}',
                    icon: const Icon(
                      Icons.close_sharp,
                      size: 19,
                      color: AppColors.textSecondary,
                    ),
                  )
                else
                  const EditorialBadge(
                    text: 'YOU',
                    backgroundColor: Color(0x2EE94343),
                    borderColor: AppColors.vermilionRed,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _FriendStat(label: 'POINTS', value: '${player.totalPoints}'),
                _FriendStat(label: 'SOLVED', value: '${player.totalSolved}'),
                _FriendStat(
                  label: 'GLOBAL RANK',
                  value: player.globalRanking != null
                      ? '#${player.globalRanking}'
                      : 'N/A',
                ),
                _FriendStat(
                  label: 'STREAK',
                  value:
                      player.streakDays != null ? '${player.streakDays}D' : 'N/A',
                ),
              ],
            ),
            const SizedBox(height: 10),
            DifficultyBreakdownBar(
              easy: player.easySolved,
              medium: player.mediumSolved,
              hard: player.hardSolved,
            ),
          ],
        ),
      ),
    );
  }
}

class _FriendStat extends StatelessWidget {
  const _FriendStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.statLabel(
            fontSize: 9,
            color: AppColors.textMuted,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTypography.statLarge(
            fontSize: 15,
            color: AppColors.offWhite,
          ),
        ),
      ],
    );
  }
}
