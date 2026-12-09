import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/animations/motion_utils.dart';
import '../../core/animations/rank_impact_banner.dart';
import '../../core/animations/scan_line_overlay.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/github_profile.dart';
import '../../shared/widgets/backgrounds/diagonal_divider.dart';
import '../../shared/widgets/common/animated_counter.dart';
import '../../shared/widgets/common/clash_button.dart';
import '../../shared/widgets/common/editorial_badge.dart';
import '../../shared/widgets/common/rank_badge.dart';
import 'github_controller.dart';

class GitHubArenaScreen extends StatefulWidget {
  const GitHubArenaScreen({
    super.key,
    required this.controller,
    required this.backendBaseUrl,
    required this.hapticsEnabled,
    required this.reduceMotion,
    required this.onOpenProfile,
    required this.onOpenComparison,
  });

  final GitHubController controller;
  final String backendBaseUrl;
  final bool hapticsEnabled;
  final bool reduceMotion;
  final ValueChanged<GitHubPlayer> onOpenProfile;
  final VoidCallback onOpenComparison;

  @override
  State<GitHubArenaScreen> createState() => _GitHubArenaScreenState();
}

class _GitHubArenaScreenState extends State<GitHubArenaScreen> {
  final TextEditingController _myHandleController = TextEditingController();
  final TextEditingController _friendHandleController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  bool _isValidatingMe = false;
  bool _isValidatingFriend = false;
  bool _editingMyHandle = false;
  String? _myHandleError;
  String? _friendError;
  String? _friendAddedMsg;

  @override
  void dispose() {
    _myHandleController.dispose();
    _friendHandleController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _submitMyHandle() async {
    if (_isValidatingMe) return;
    setState(() {
      _isValidatingMe = true;
      _myHandleError = null;
    });
    final err = await widget.controller.setCurrentGitHubUsername(
      _myHandleController.text,
      backendBaseUrl: widget.backendBaseUrl,
    );
    if (!mounted) return;
    if (err != null) {
      MotionUtils.mediumImpact(enabled: widget.hapticsEnabled);
      setState(() {
        _isValidatingMe = false;
        _myHandleError = err;
      });
      return;
    }
    MotionUtils.heavyClash(enabled: widget.hapticsEnabled);
    _myHandleController.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      _isValidatingMe = false;
      _editingMyHandle = false;
      _myHandleError = null;
    });
  }

  Future<void> _submitFriendHandle() async {
    if (_isValidatingFriend) return;
    final raw = _friendHandleController.text.trim();
    setState(() {
      _isValidatingFriend = true;
      _friendError = null;
      _friendAddedMsg = null;
    });
    final err = await widget.controller.addFriendByUsername(
      raw,
      backendBaseUrl: widget.backendBaseUrl,
    );
    if (!mounted) return;
    if (err != null) {
      MotionUtils.mediumImpact(enabled: widget.hapticsEnabled);
      setState(() {
        _isValidatingFriend = false;
        _friendError = err;
      });
      return;
    }
    MotionUtils.heavyClash(enabled: widget.hapticsEnabled);
    _friendHandleController.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      _isValidatingFriend = false;
      _friendError = null;
      _friendAddedMsg = '@$raw ADDED TO GITHUB ARENA';
    });
  }

  String _sortLabel(GitHubSortMode m) {
    switch (m) {
      case GitHubSortMode.totalContributions:
        return 'TOTAL CONTRIBS';
      case GitHubSortMode.weeklyContributions:
        return 'WEEKLY';
      case GitHubSortMode.monthlyContributions:
        return 'MONTHLY';
      case GitHubSortMode.currentStreak:
        return 'CUR STREAK';
      case GitHubSortMode.longestStreak:
        return 'MAX STREAK';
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
    final me = widget.controller.currentUser;
    final players = widget.controller.filteredPlayers;
    final totalPlayers = widget.controller.allPlayers.length;
    final reduce = MotionUtils.reduceMotion(
      context,
      override: widget.reduceMotion,
    );

    return RefreshIndicator(
      color: AppColors.championshipGold,
      backgroundColor: AppColors.surfaceCard,
      onRefresh: () async {
        MotionUtils.mediumImpact(enabled: widget.hapticsEnabled);
        await widget.controller.refreshAll(
          backendBaseUrl: widget.backendBaseUrl,
        );
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Brand Header
                Row(
                  children: [
                    Container(width: 6, height: 34, color: AppColors.accentBlue),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'GITHUB ',
                                  style: AppTypography.displayHero(
                                    fontSize: 34,
                                    color: AppColors.offWhite,
                                    letterSpacing: 2.2,
                                  ),
                                ),
                                TextSpan(
                                  text: 'ARENA',
                                  style: AppTypography.displayHero(
                                    fontSize: 34,
                                    color: AppColors.accentBlue,
                                    letterSpacing: 2.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'CONTRIBUTIONS, STREAKS & REPO RIVALRY',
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
                      text: '$totalPlayers RIVALS',
                      borderColor: AppColors.accentBlue,
                      textColor: AppColors.accentBlue,
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Your GitHub Handle Registration / Summary Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: me == null
                          ? AppColors.accentBlue
                          : AppColors.borderStrong,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: EditorialBadge(
                              text: _formatSyncLabel(
                                widget.controller.lastSyncAt,
                              ),
                              leadingDotColor: widget.controller.syncWarning != null
                                  ? AppColors.championshipGold
                                  : AppColors.accentBlue,
                            ),
                          ),
                          const Spacer(),
                          if (me != null)
                            ClashButton(
                              label: _editingMyHandle ? 'CANCEL' : 'CHANGE',
                              backgroundColor: AppColors.surfaceCard,
                              borderColor: AppColors.borderStrong,
                              onPressed: () => setState(() {
                                _editingMyHandle = !_editingMyHandle;
                                _myHandleError = null;
                              }),
                              hapticsEnabled: widget.hapticsEnabled,
                              reduceMotion: reduce,
                              compact: true,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (me == null || _editingMyHandle) ...[
                        Text(
                          me == null
                              ? 'ENTER YOUR GITHUB USERNAME'
                              : 'UPDATE YOUR GITHUB USERNAME',
                          style: AppTypography.statLabel(
                            fontSize: 10.5,
                            color: AppColors.championshipGold,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Independent of your LeetCode handle. No GitHub password or token required.',
                          style: AppTypography.bodySmall(fontSize: 12),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _myHandleController,
                                enabled: !_isValidatingMe,
                                style: AppTypography.body(
                                  fontSize: 14,
                                  color: AppColors.offWhite,
                                ),
                                onSubmitted: (_) => _submitMyHandle(),
                                decoration: InputDecoration(
                                  hintText: 'GitHub handle',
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
                                    borderSide: BorderSide(
                                      color: AppColors.accentBlue,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ClashButton(
                              label: _isValidatingMe ? 'CHECKING' : 'SET HANDLE',
                              isLoading: _isValidatingMe,
                              backgroundColor: AppColors.accentBlue,
                              borderColor: AppColors.accentBlue,
                              onPressed: _submitMyHandle,
                              hapticsEnabled: widget.hapticsEnabled,
                              reduceMotion: reduce,
                              compact: true,
                            ),
                          ],
                        ),
                        if (_myHandleError != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            _myHandleError!,
                            style: AppTypography.bodySmall(
                              fontSize: 12,
                              color: AppColors.vermilionRed,
                            ),
                          ),
                        ],
                      ] else ...[
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'YOUR GITHUB STANDING',
                                    style: AppTypography.statLabel(
                                      fontSize: 9.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '#${me.rank.toString().padLeft(2, '0')}  @${me.username}',
                                    style: AppTypography.displayHero(
                                      fontSize: 34,
                                      color: me.rank == 1
                                          ? AppColors.championshipGold
                                          : AppColors.offWhite,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'STARS: ${me.totalStars}',
                                  style: AppTypography.statLabel(
                                    fontSize: 10.5,
                                    color: AppColors.championshipGold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'REPOS: ${me.publicRepos}',
                                  style: AppTypography.statLabel(
                                    fontSize: 10.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ClashButton(
                              label: widget.controller.isSyncing
                                  ? 'SYNCING...'
                                  : 'REFRESH GITHUB',
                              icon: Icons.sync_sharp,
                              isLoading: widget.controller.isSyncing,
                              onPressed: totalPlayers == 0 ||
                                      widget.controller.isSyncing
                                  ? null
                                  : () => widget.controller.refreshAll(
                                        backendBaseUrl: widget.backendBaseUrl,
                                      ),
                              hapticsEnabled: widget.hapticsEnabled,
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
                              onPressed: widget.onOpenComparison,
                              hapticsEnabled: widget.hapticsEnabled,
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

                // Add Friend on GitHub Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: _friendError != null
                          ? AppColors.vermilionRed
                          : AppColors.borderSubtle,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ADD GITHUB RIVAL',
                        style: AppTypography.statLabel(
                          fontSize: 10.5,
                          color: AppColors.accentBlue,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _friendHandleController,
                              enabled: !_isValidatingFriend,
                              style: AppTypography.body(
                                fontSize: 14,
                                color: AppColors.offWhite,
                              ),
                              onSubmitted: (_) => _submitFriendHandle(),
                              onChanged: (_) {
                                if (_friendError != null ||
                                    _friendAddedMsg != null) {
                                  setState(() {
                                    _friendError = null;
                                    _friendAddedMsg = null;
                                  });
                                }
                              },
                              decoration: InputDecoration(
                                hintText: 'Friend GitHub username',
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
                            label: _isValidatingFriend ? 'ADDING' : 'ADD',
                            icon: Icons.person_add_sharp,
                            isLoading: _isValidatingFriend,
                            backgroundColor: AppColors.accentBlue,
                            borderColor: AppColors.accentBlue,
                            onPressed: _submitFriendHandle,
                            hapticsEnabled: widget.hapticsEnabled,
                            reduceMotion: reduce,
                            compact: true,
                          ),
                        ],
                      ),
                      if (_friendError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _friendError!,
                          style: AppTypography.bodySmall(
                            fontSize: 12,
                            color: AppColors.vermilionRed,
                          ),
                        ),
                      ],
                      if (_friendAddedMsg != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _friendAddedMsg!,
                          style: AppTypography.statLabel(
                            fontSize: 10.5,
                            color: AppColors.championshipGold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                if (widget.controller.syncWarning != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.championshipGold.withValues(alpha: 0.12),
                      border: Border.all(color: AppColors.championshipGold),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      widget.controller.syncWarning!,
                      style: AppTypography.bodySmall(color: AppColors.offWhite),
                    ),
                  ),

                ScanLineOverlay(
                  isScanning: widget.controller.isSyncing,
                  refreshCompleted: widget.controller.syncCompletedBanner,
                  reduceMotion: reduce,
                ),

                if (widget.controller.activeRankNotice != null)
                  RankImpactBanner(
                    notice: widget.controller.activeRankNotice!,
                    onDismiss: widget.controller.dismissRankNotice,
                    reduceMotion: reduce,
                  ),

                // Search + Sort Bar
                if (totalPlayers > 0) ...[
                  TextField(
                    controller: _searchController,
                    onChanged: widget.controller.setSearchQuery,
                    style: AppTypography.body(
                      fontSize: 13.5,
                      color: AppColors.offWhite,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search tracked GitHub rivals...',
                      hintStyle: AppTypography.bodySmall(
                        color: AppColors.textMuted,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_sharp,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceElevated,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      enabledBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.borderSubtle),
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.accentBlue),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: GitHubSortMode.values.map((m) {
                        final selected = widget.controller.sortMode == m;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () {
                              MotionUtils.lightTap(
                                enabled: widget.hapticsEnabled,
                              );
                              widget.controller.setSortMode(m);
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
                ],

                const DiagonalDivider(
                  label: 'GITHUB LEADERBOARD',
                  accentColor: AppColors.accentBlue,
                ),
                const SizedBox(height: 10),

                if (players.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Text(
                      totalPlayers == 0
                          ? 'No GitHub players tracked yet. Set your GitHub handle or add friends above to begin.'
                          : 'No tracked rivals match "${widget.controller.searchQuery}".',
                      style: AppTypography.bodySmall(fontSize: 13),
                    ),
                  )
                else
                  for (var i = 0; i < players.length; i++) ...[
                    _GitHubLeaderboardCard(
                      player: players[i],
                      index: i,
                      metricHeadline: _metricHeadlineFor(
                        players[i],
                        widget.controller.sortMode,
                      ),
                      metricUnit: _metricUnitFor(
                        players[i],
                        widget.controller.sortMode,
                      ),
                      reduceMotion: reduce,
                      onTap: () => widget.onOpenProfile(players[i]),
                      onRemove: players[i].isCurrentUser
                          ? null
                          : () {
                              MotionUtils.mediumImpact(
                                enabled: widget.hapticsEnabled,
                              );
                              widget.controller.removeFriend(
                                players[i].username,
                              );
                            },
                    ),
                    if (i < players.length - 1) const SizedBox(height: 10),
                  ],
              ]),
            ),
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
    this.onRemove,
  });

  final GitHubPlayer player;
  final int index;
  final String metricHeadline;
  final String metricUnit;
  final bool reduceMotion;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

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
        ),
        child: Row(
          children: [
            if (isFirst || isMe)
              Container(
                width: 4,
                height: 98,
                color: isFirst
                    ? AppColors.championshipGold
                    : AppColors.vermilionRed,
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 36,
                          child: Text(
                            player.rank.toString().padLeft(2, '0'),
                            style: AppTypography.rankNumber(
                              fontSize: isFirst ? 34 : 30,
                              color: isFirst
                                  ? AppColors.championshipGold
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.obsidianBlack,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: isFirst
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
                        const SizedBox(width: 10),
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
                                      fontSize: 15.5,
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
                                  fontSize: 9.5,
                                  color: AppColors.textSecondary,
                                  letterSpacing: 0.9,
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
                                  fontSize: 28,
                                  color: isFirst
                                      ? AppColors.championshipGold
                                      : AppColors.offWhite,
                                ),
                              )
                            else
                              Text(
                                metricHeadline,
                                style: AppTypography.displayHero(
                                  fontSize: 24,
                                  color: isFirst
                                      ? AppColors.championshipGold
                                      : AppColors.offWhite,
                                ),
                              ),
                            Text(
                              metricUnit,
                              style: AppTypography.statLabel(
                                fontSize: 9,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        RankDeltaIndicator(delta: player.rankDelta, compact: true),
                        const SizedBox(width: 8),
                        if (player.pullRequestsMerged != null)
                          Text(
                            'PRS MERGED: ${player.pullRequestsMerged}',
                            style: AppTypography.statLabel(
                              fontSize: 9.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        const Spacer(),
                        if (onRemove != null)
                          InkWell(
                            onTap: onRemove,
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(
                                Icons.close_sharp,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (reduceMotion) return card;
    return card
        .animate()
        .fadeIn(duration: 280.ms, delay: (index * 45).clamp(0, 260).ms)
        .slideX(begin: 0.04, end: 0);
  }
}
