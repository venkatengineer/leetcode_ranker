import 'package:flutter/material.dart';
import '../../core/animations/motion_utils.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/github_profile.dart';
import '../../models/player.dart';
import '../../shared/widgets/backgrounds/diagonal_divider.dart';
import '../../shared/widgets/common/clash_button.dart';
import '../../shared/widgets/common/difficulty_bar.dart';
import '../../shared/widgets/common/editorial_badge.dart';
import '../../shared/widgets/common/player_avatar.dart';
import '../arena/arena_controller.dart';
import '../github_arena/github_controller.dart';

enum FriendsPlatformTab { leetcode, github }

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({
    super.key,
    required this.controller,
    required this.gitHubController,
    required this.onOpenLeetCodePlayer,
    required this.onOpenGitHubPlayer,
    this.initialTab = FriendsPlatformTab.leetcode,
  });

  final ArenaController controller;
  final GitHubController gitHubController;
  final ValueChanged<Player> onOpenLeetCodePlayer;
  final ValueChanged<GitHubPlayer> onOpenGitHubPlayer;
  final FriendsPlatformTab initialTab;

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  late FriendsPlatformTab _tab;
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _myGhController = TextEditingController();

  bool _isValidatingFriend = false;
  bool _isValidatingMyGh = false;
  bool _editingMyGh = false;
  String? _errorText;
  String? _addedBanner;
  String? _myGhError;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  void didUpdateWidget(covariant FriendsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTab != oldWidget.initialTab) {
      _tab = widget.initialTab;
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _myGhController.dispose();
    super.dispose();
  }

  Future<void> _handleAddFriend() async {
    if (_isValidatingFriend) return;
    final raw = _usernameController.text.trim();
    setState(() {
      _isValidatingFriend = true;
      _errorText = null;
      _addedBanner = null;
    });

    final String? err;
    if (_tab == FriendsPlatformTab.leetcode) {
      err = await widget.controller.addFriendByUsername(raw);
    } else {
      err = await widget.gitHubController.addFriendByUsername(
        raw,
        backendBaseUrl: widget.controller.settings.backendBaseUrl,
      );
    }

    if (!mounted) return;
    if (err != null) {
      MotionUtils.mediumImpact(enabled: widget.controller.hapticsEnabled);
      setState(() {
        _isValidatingFriend = false;
        _errorText = err;
      });
      return;
    }

    MotionUtils.heavyClash(enabled: widget.controller.hapticsEnabled);
    _usernameController.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      _isValidatingFriend = false;
      _errorText = null;
      _addedBanner = _tab == FriendsPlatformTab.leetcode
          ? '@$raw ADDED TO LEETCODE ARENA'
          : '@$raw ADDED TO GITHUB ARENA';
    });
  }

  Future<void> _handleSetMyGitHub() async {
    if (_isValidatingMyGh) return;
    setState(() {
      _isValidatingMyGh = true;
      _myGhError = null;
    });

    final err = await widget.gitHubController.setCurrentGitHubUsername(
      _myGhController.text,
      backendBaseUrl: widget.controller.settings.backendBaseUrl,
    );

    if (!mounted) return;
    if (err != null) {
      MotionUtils.mediumImpact(enabled: widget.controller.hapticsEnabled);
      setState(() {
        _isValidatingMyGh = false;
        _myGhError = err;
      });
      return;
    }

    MotionUtils.heavyClash(enabled: widget.controller.hapticsEnabled);
    _myGhController.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      _isValidatingMyGh = false;
      _editingMyGh = false;
      _myGhError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLc = _tab == FriendsPlatformTab.leetcode;
    final reduce = MotionUtils.reduceMotion(
      context,
      override: widget.controller.reducedMotionOverride,
    );

    final lcPlayers = widget.controller.players;
    final ghPlayers = widget.gitHubController.allPlayers;
    final ghMe = widget.gitHubController.currentUser;
    final activeCount = isLc ? lcPlayers.length : ghPlayers.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Row(
          children: [
            Container(
              width: 6,
              height: 32,
              color: isLc ? AppColors.vermilionRed : AppColors.accentBlue,
            ),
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
                    'MANAGE LEETCODE & GITHUB FRIENDS',
                    style: AppTypography.statLabel(
                      fontSize: 9.5,
                      color: AppColors.textMuted,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            EditorialBadge(
              text: '$activeCount ACTIVE',
              backgroundColor: AppColors.surfaceCard,
              borderColor: isLc ? AppColors.vermilionRed : AppColors.accentBlue,
              textColor: isLc ? AppColors.offWhite : AppColors.accentBlue,
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Platform Toggle (LEETCODE | GITHUB)
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  MotionUtils.lightTap(
                    enabled: widget.controller.hapticsEnabled,
                  );
                  setState(() {
                    _tab = FriendsPlatformTab.leetcode;
                    _errorText = null;
                    _addedBanner = null;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isLc
                        ? AppColors.vermilionRed
                        : AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(
                      color: isLc
                          ? AppColors.vermilionRed
                          : AppColors.borderSubtle,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'LEETCODE (${lcPlayers.length})',
                      style: AppTypography.statLabel(
                        fontSize: 11,
                        color: AppColors.offWhite,
                        letterSpacing: 1.3,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  MotionUtils.lightTap(
                    enabled: widget.controller.hapticsEnabled,
                  );
                  setState(() {
                    _tab = FriendsPlatformTab.github;
                    _errorText = null;
                    _addedBanner = null;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: !isLc
                        ? AppColors.accentBlue
                        : AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(
                      color: !isLc
                          ? AppColors.accentBlue
                          : AppColors.borderSubtle,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'GITHUB (${ghPlayers.length})',
                      style: AppTypography.statLabel(
                        fontSize: 11,
                        color: !isLc
                            ? AppColors.obsidianBlack
                            : AppColors.offWhite,
                        letterSpacing: 1.3,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // On GitHub tab: allow linking/updating user's own GitHub handle
        if (!isLc) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: ghMe == null
                    ? AppColors.accentBlue
                    : AppColors.borderSubtle,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'YOUR GITHUB HANDLE',
                      style: AppTypography.statLabel(
                        fontSize: 10.5,
                        color: AppColors.accentBlue,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const Spacer(),
                    if (ghMe != null)
                      ClashButton(
                        label: _editingMyGh ? 'CANCEL' : 'CHANGE',
                        backgroundColor: AppColors.surfaceCard,
                        borderColor: AppColors.borderStrong,
                        onPressed: () => setState(() {
                          _editingMyGh = !_editingMyGh;
                          _myGhError = null;
                        }),
                        hapticsEnabled: widget.controller.hapticsEnabled,
                        reduceMotion: reduce,
                        compact: true,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (ghMe == null || _editingMyGh) ...[
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _myGhController,
                          enabled: !_isValidatingMyGh,
                          style: AppTypography.body(
                            fontSize: 14,
                            color: AppColors.offWhite,
                          ),
                          onSubmitted: (_) => _handleSetMyGitHub(),
                          decoration: InputDecoration(
                            hintText: 'Your GitHub username',
                            hintStyle: AppTypography.body(
                              fontSize: 13.5,
                              color: AppColors.textMuted,
                            ),
                            prefixText: '@ ',
                            prefixStyle: AppTypography.statLabel(
                              fontSize: 13,
                              color: AppColors.accentBlue,
                            ),
                            filled: true,
                            fillColor: AppColors.obsidianBlack,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 11,
                            ),
                            enabledBorder: const OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: AppColors.borderSubtle),
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: AppColors.accentBlue),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ClashButton(
                        label: _isValidatingMyGh ? 'SAVING' : 'SET MINE',
                        isLoading: _isValidatingMyGh,
                        backgroundColor: AppColors.accentBlue,
                        borderColor: AppColors.accentBlue,
                        onPressed: _handleSetMyGitHub,
                        hapticsEnabled: widget.controller.hapticsEnabled,
                        reduceMotion: reduce,
                        compact: true,
                      ),
                    ],
                  ),
                  if (_myGhError != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _myGhError!,
                      style: AppTypography.bodySmall(
                        fontSize: 12,
                        color: AppColors.vermilionRed,
                      ),
                    ),
                  ],
                ] else
                  Text(
                    '@${ghMe.username} (${ghMe.publicRepos} repos • ${ghMe.totalStars} stars)',
                    style: AppTypography.editorialTitle(
                      fontSize: 15,
                      color: AppColors.offWhite,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Add Friend Input Card (works for whichever platform tab is active!)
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
                isLc
                    ? 'ADD FRIEND BY LEETCODE USERNAME'
                    : 'ADD FRIEND BY GITHUB USERNAME',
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
                      enabled: !_isValidatingFriend,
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
                        hintText: isLc ? 'LeetCode handle' : 'GitHub handle',
                        hintStyle: AppTypography.body(
                          fontSize: 13.5,
                          color: AppColors.textMuted,
                        ),
                        prefixText: '@ ',
                        prefixStyle: AppTypography.statLabel(
                          fontSize: 13,
                          color: isLc
                              ? AppColors.vermilionRed
                              : AppColors.accentBlue,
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
                        focusedBorder: OutlineInputBorder(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(3),
                          ),
                          borderSide: BorderSide(
                            color: isLc
                                ? AppColors.championshipGold
                                : AppColors.accentBlue,
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ClashButton(
                    label: _isValidatingFriend ? 'VERIFYING' : 'ADD FRIEND',
                    icon: Icons.person_add_sharp,
                    isLoading: _isValidatingFriend,
                    backgroundColor:
                        isLc ? AppColors.vermilionRed : AppColors.accentBlue,
                    borderColor:
                        isLc ? AppColors.vermilionRed : AppColors.accentBlue,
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

        DiagonalDivider(
          label: isLc ? 'TRACKED LEETCODE RIVALS' : 'TRACKED GITHUB RIVALS',
          accentColor: isLc ? AppColors.vermilionRed : AppColors.accentBlue,
        ),
        const SizedBox(height: 10),

        if (isLc)
          ..._buildLeetCodeRoster(lcPlayers)
        else
          ..._buildGitHubRoster(ghPlayers),
      ],
    );
  }

  List<Widget> _buildLeetCodeRoster(List<Player> players) {
    if (players.where((p) => !p.isCurrentUser).isEmpty && players.length <= 1) {
      return [
        if (players.isNotEmpty) ...[
          _LeetCodeFriendCard(
            player: players.first,
            onTap: () => widget.onOpenLeetCodePlayer(players.first),
          ),
          const SizedBox(height: 12),
        ],
        _EmptyRosterBox(
          title: 'NO LEETCODE FRIENDS YET',
          body: 'Enter any valid LeetCode username above to verify and add a friend.',
        ),
      ];
    }

    return [
      for (var i = 0; i < players.length; i++) ...[
        _LeetCodeFriendCard(
          player: players[i],
          onTap: () => widget.onOpenLeetCodePlayer(players[i]),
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
    ];
  }

  List<Widget> _buildGitHubRoster(List<GitHubPlayer> players) {
    if (players.isEmpty) {
      return [
        const _EmptyRosterBox(
          title: 'NO GITHUB RIVALS YET',
          body: 'Set your own GitHub handle and add friends above to compete in GitHub Arena.',
        ),
      ];
    }

    return [
      for (var i = 0; i < players.length; i++) ...[
        _GitHubFriendCard(
          player: players[i],
          onTap: () => widget.onOpenGitHubPlayer(players[i]),
          onRemove: players[i].isCurrentUser
              ? null
              : () {
                  MotionUtils.mediumImpact(
                    enabled: widget.controller.hapticsEnabled,
                  );
                  widget.gitHubController.removeFriend(players[i].username);
                },
        ),
        if (i < players.length - 1) const SizedBox(height: 10),
      ],
    ];
  }
}

class _EmptyRosterBox extends StatelessWidget {
  const _EmptyRosterBox({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            title,
            style: AppTypography.displayHero(
              fontSize: 26,
              color: AppColors.championshipGold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: AppTypography.body(
              fontSize: 13.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LeetCodeFriendCard extends StatelessWidget {
  const _LeetCodeFriendCard({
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

class _GitHubFriendCard extends StatelessWidget {
  const _GitHubFriendCard({
    required this.player,
    required this.onTap,
    this.onRemove,
  });

  final GitHubPlayer player;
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
                ? AppColors.accentBlue.withValues(alpha: 0.8)
                : AppColors.borderSubtle,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.obsidianBlack,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: player.rank == 1
                          ? AppColors.championshipGold
                          : AppColors.accentBlue,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      player.avatarCode,
                      style: AppTypography.displayHero(
                        fontSize: 20,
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
                            backgroundColor: AppColors.surfaceCard,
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
                    backgroundColor: Color(0x287188F5),
                    textColor: AppColors.accentBlue,
                    borderColor: AppColors.accentBlue,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _FriendStat(label: 'REPOS', value: '${player.publicRepos}'),
                _FriendStat(label: 'STARS', value: '${player.totalStars}'),
                _FriendStat(
                  label: 'CONTRIBS',
                  value: player.totalContributions != null
                      ? '${player.totalContributions}'
                      : 'N/A',
                ),
                _FriendStat(
                  label: 'STREAK',
                  value: player.currentStreak != null
                      ? '${player.currentStreak}D'
                      : 'N/A',
                ),
              ],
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
