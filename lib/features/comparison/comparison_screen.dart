import 'package:flutter/material.dart';
import '../../core/animations/motion_utils.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/github_profile.dart';
import '../../models/player.dart';
import '../../shared/widgets/backgrounds/arena_background.dart';
import '../../shared/widgets/backgrounds/diagonal_divider.dart';
import '../../shared/widgets/charts/stat_comparison_bar.dart';
import '../../shared/widgets/common/editorial_badge.dart';
import '../arena/arena_controller.dart';
import '../github_arena/github_controller.dart';

enum ComparisonScope { leetcode, github, crossPlatform }

enum HistoricalPeriod { d7, d30, d90, y1 }

class ComparisonScreen extends StatefulWidget {
  const ComparisonScreen({
    super.key,
    required this.arenaController,
    required this.gitHubController,
    this.initialScope = ComparisonScope.crossPlatform,
    this.initialLeftUsername,
    this.initialRightUsername,
  });

  final ArenaController arenaController;
  final GitHubController gitHubController;
  final ComparisonScope initialScope;
  final String? initialLeftUsername;
  final String? initialRightUsername;

  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> {
  late ComparisonScope _scope;
  HistoricalPeriod _period = HistoricalPeriod.d30;
  String? _leftUser;
  String? _rightUser;

  int _lcDeltaA = 0;
  int _lcDeltaB = 0;
  int _ghDeltaA = 0;
  int _ghDeltaB = 0;

  @override
  void initState() {
    super.initState();
    _scope = widget.initialScope;
    _initSelections();
  }

  void _initSelections() {
    final lc = widget.arenaController.players;
    final gh = widget.gitHubController.allPlayers;

    if (widget.initialLeftUsername != null) {
      _leftUser = widget.initialLeftUsername;
    } else if (_scope == ComparisonScope.github && gh.isNotEmpty) {
      _leftUser = gh.first.username;
    } else if (lc.isNotEmpty) {
      _leftUser = lc.first.username;
    }

    if (widget.initialRightUsername != null) {
      _rightUser = widget.initialRightUsername;
    } else if (_scope == ComparisonScope.github && gh.length > 1) {
      _rightUser = gh[1].username;
    } else if (lc.length > 1) {
      _rightUser = lc[1].username;
    }

    _recomputeHistoricalDeltas();
  }

  int get _daysForPeriod {
    switch (_period) {
      case HistoricalPeriod.d7:
        return 7;
      case HistoricalPeriod.d30:
        return 30;
      case HistoricalPeriod.d90:
        return 90;
      case HistoricalPeriod.y1:
        return 365;
    }
  }

  Future<void> _recomputeHistoricalDeltas() async {
    final a = _leftUser;
    final b = _rightUser;
    if (a == null || b == null) return;

    // Derive historical growth from LeetCode calendar or GitHub daily contributions
    final ghA = _findGh(a);
    final ghB = _findGh(b);
    final ghWinA = ghA?.contributionsInWindow(_daysForPeriod) ?? 0;
    final ghWinB = ghB?.contributionsInWindow(_daysForPeriod) ?? 0;

    final lcA = _findLc(a);
    final lcB = _findLc(b);
    final lcWinA = _lcWindowSolves(lcA, _daysForPeriod);
    final lcWinB = _lcWindowSolves(lcB, _daysForPeriod);

    if (mounted) {
      setState(() {
        _lcDeltaA = lcWinA;
        _lcDeltaB = lcWinB;
        _ghDeltaA = ghWinA;
        _ghDeltaB = ghWinB;
      });
    }
  }

  int _lcWindowSolves(Player? p, int days) {
    final cal = p?.submissionCalendar;
    if (cal == null || cal.isEmpty) return 0;
    final cutoff = DateTime.now()
        .toUtc()
        .subtract(Duration(days: days))
        .millisecondsSinceEpoch ~/
        1000;
    var sum = 0;
    cal.forEach((ts, count) {
      if (ts >= cutoff) sum += count;
    });
    return sum;
  }

  Player? _findLc(String? username) {
    if (username == null) return null;
    for (final p in widget.arenaController.players) {
      if (p.username.toLowerCase() == username.toLowerCase()) return p;
    }
    return null;
  }

  GitHubPlayer? _findGh(String? username) {
    if (username == null) return null;
    for (final p in widget.gitHubController.allPlayers) {
      if (p.username.toLowerCase() == username.toLowerCase()) return p;
    }
    return null;
  }

  /// Transparent normalized Developer Score (0..100) using configurable weights.
  /// Never mixes raw problem counts with raw contributions without normalization!
  double _normalizedDeveloperScore({
    required Player? lc,
    required GitHubPlayer? gh,
    required int maxLcPts,
    required int maxGhScore,
    required int lcWeight,
    required int ghWeight,
  }) {
    final totalW = (lcWeight + ghWeight).clamp(1, 200);
    final lcNorm = lc != null && maxLcPts > 0
        ? (lc.totalPoints / maxLcPts).clamp(0.0, 1.0)
        : 0.0;
    final ghRaw = gh != null ? (gh.totalContributions ?? gh.totalStars) : 0;
    final ghNorm =
        gh != null && maxGhScore > 0 ? (ghRaw / maxGhScore).clamp(0.0, 1.0) : 0.0;

    return ((lcNorm * lcWeight) + (ghNorm * ghWeight)) / totalW * 100.0;
  }

  @override
  Widget build(BuildContext context) {
    final allNames = <String>{
      ...widget.arenaController.players.map((p) => p.username),
      ...widget.gitHubController.allPlayers.map((p) => p.username),
    }.toList();

    final lcA = _findLc(_leftUser);
    final lcB = _findLc(_rightUser);
    final ghA = _findGh(_leftUser);
    final ghB = _findGh(_rightUser);

    final lcWeight = widget.arenaController.settings.leetCodeWeightPercent;
    final ghWeight = widget.arenaController.settings.gitHubWeightPercent;

    final maxLcPts = widget.arenaController.players.fold<int>(
      1,
      (m, p) => p.totalPoints > m ? p.totalPoints : m,
    );
    final maxGhScore = widget.gitHubController.allPlayers.fold<int>(
      1,
      (m, p) {
        final v = p.totalContributions ?? p.totalStars;
        return v > m ? v : m;
      },
    );

    final devScoreA = _normalizedDeveloperScore(
      lc: lcA,
      gh: ghA,
      maxLcPts: maxLcPts,
      maxGhScore: maxGhScore,
      lcWeight: lcWeight,
      ghWeight: ghWeight,
    );
    final devScoreB = _normalizedDeveloperScore(
      lc: lcB,
      gh: ghB,
      maxLcPts: maxLcPts,
      maxGhScore: maxGhScore,
      lcWeight: lcWeight,
      ghWeight: ghWeight,
    );

    return Scaffold(
      backgroundColor: AppColors.obsidianBlack,
      body: ArenaBackground(
        accentColor: AppColors.championshipGold,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      MotionUtils.lightTap(
                        enabled: widget.arenaController.hapticsEnabled,
                      );
                      Navigator.of(context).pop();
                    },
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
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  const EditorialBadge(
                    text: 'HEAD-TO-HEAD DUEL',
                    borderColor: AppColors.championshipGold,
                    textColor: AppColors.championshipGold,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'RIVAL COMPARISON',
                style: AppTypography.displayHero(
                  fontSize: 38,
                  color: AppColors.offWhite,
                  letterSpacing: 2.0,
                ),
              ),
              const SizedBox(height: 12),

              // Player A & B Selectors
              if (allNames.length < 2)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: Text(
                    'Track at least 2 players in LeetCode or GitHub Arena to run a head-to-head comparison.',
                    style: AppTypography.bodySmall(fontSize: 13),
                  ),
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: _PlayerDropdown(
                        label: 'PLAYER A',
                        value: allNames.contains(_leftUser)
                            ? _leftUser
                            : allNames.first,
                        options: allNames,
                        accent: AppColors.championshipGold,
                        onChanged: (v) {
                          setState(() => _leftUser = v);
                          _recomputeHistoricalDeltas();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _PlayerDropdown(
                        label: 'PLAYER B',
                        value: allNames.contains(_rightUser)
                            ? _rightUser
                            : allNames[1],
                        options: allNames,
                        accent: AppColors.vermilionRed,
                        onChanged: (v) {
                          setState(() => _rightUser = v);
                          _recomputeHistoricalDeltas();
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Scope Switcher
                Row(
                  children: ComparisonScope.values.map((s) {
                    final selected = _scope == s;
                    final label = switch (s) {
                      ComparisonScope.leetcode => 'LEETCODE',
                      ComparisonScope.github => 'GITHUB',
                      ComparisonScope.crossPlatform => 'CROSS-PLATFORM',
                    };
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _scope = s),
                        child: Container(
                          margin: EdgeInsets.only(
                            right: s != ComparisonScope.crossPlatform ? 6 : 0,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.vermilionRed
                                : AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(
                              color: selected
                                  ? AppColors.vermilionRed
                                  : AppColors.borderSubtle,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              label,
                              style: AppTypography.statLabel(
                                fontSize: 10,
                                color: AppColors.offWhite,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Historical Window Selector
                Row(
                  children: HistoricalPeriod.values.map((p) {
                    final selected = _period == p;
                    final label = switch (p) {
                      HistoricalPeriod.d7 => '7D',
                      HistoricalPeriod.d30 => '30D',
                      HistoricalPeriod.d90 => '90D',
                      HistoricalPeriod.y1 => '1Y',
                    };
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _period = p);
                          _recomputeHistoricalDeltas();
                        },
                        child: Container(
                          margin: EdgeInsets.only(
                            right: p != HistoricalPeriod.y1 ? 6 : 0,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.accentBlue
                                : AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Center(
                            child: Text(
                              label,
                              style: AppTypography.statLabel(
                                fontSize: 10,
                                color: selected
                                    ? AppColors.obsidianBlack
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                if (_scope == ComparisonScope.crossPlatform) ...[
                  const DiagonalDivider(
                    label: 'NORMALIZED DEVELOPER SCORE',
                    accentColor: AppColors.championshipGold,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.championshipGold),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FORMULA: $lcWeight% NORMALIZED LEETCODE + $ghWeight% NORMALIZED GITHUB (ADJUSTABLE IN SETTINGS)',
                          style: AppTypography.statLabel(
                            fontSize: 9.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 10),
                        StatComparisonBar(
                          label: 'DEVELOPER SCORE (0-100)',
                          playerValue: devScoreA.round(),
                          userValue: devScoreB.round(),
                          playerTag: _leftUser ?? 'A',
                          userTag: _rightUser ?? 'B',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                if (_scope == ComparisonScope.leetcode ||
                    _scope == ComparisonScope.crossPlatform) ...[
                  const DiagonalDivider(
                    label: 'LEETCODE COMPARISON',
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
                    child: (lcA == null || lcB == null)
                        ? Text(
                            'Both selected players must be tracked in LeetCode Arena to compare LeetCode stats.',
                            style: AppTypography.bodySmall(),
                          )
                        : Column(
                            children: [
                              StatComparisonBar(
                                label: 'LEETCODE POINTS',
                                playerValue: lcA.totalPoints,
                                userValue: lcB.totalPoints,
                                playerTag: lcA.avatarCode,
                                userTag: lcB.avatarCode,
                              ),
                              StatComparisonBar(
                                label: 'TOTAL SOLVED',
                                playerValue: lcA.totalSolved,
                                userValue: lcB.totalSolved,
                                playerTag: lcA.avatarCode,
                                userTag: lcB.avatarCode,
                              ),
                              StatComparisonBar(
                                label: 'EASY / MED / HARD',
                                playerValue: lcA.hardSolved,
                                userValue: lcB.hardSolved,
                                playerTag: '${lcA.easySolved}/${lcA.mediumSolved}/${lcA.hardSolved}',
                                userTag: '${lcB.easySolved}/${lcB.mediumSolved}/${lcB.hardSolved}',
                              ),
                              StatComparisonBar(
                                label: '${_daysForPeriod}D SUBMISSIONS',
                                playerValue: _lcDeltaA,
                                userValue: _lcDeltaB,
                                playerTag: lcA.avatarCode,
                                userTag: lcB.avatarCode,
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 16),
                ],

                if (_scope == ComparisonScope.github ||
                    _scope == ComparisonScope.crossPlatform) ...[
                  const DiagonalDivider(
                    label: 'GITHUB COMPARISON',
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
                    child: (ghA == null || ghB == null)
                        ? Text(
                            'Both selected players must be tracked in GitHub Arena to compare GitHub stats.',
                            style: AppTypography.bodySmall(),
                          )
                        : Column(
                            children: [
                              StatComparisonBar(
                                label: 'TOTAL CONTRIBUTIONS',
                                playerValue: ghA.totalContributions ?? 0,
                                userValue: ghB.totalContributions ?? 0,
                                playerTag: ghA.totalContributions?.toString() ?? 'N/A',
                                userTag: ghB.totalContributions?.toString() ?? 'N/A',
                              ),
                              StatComparisonBar(
                                label: '${_daysForPeriod}D CONTRIBUTIONS',
                                playerValue: _ghDeltaA,
                                userValue: _ghDeltaB,
                                playerTag: ghA.avatarCode,
                                userTag: ghB.avatarCode,
                              ),
                              StatComparisonBar(
                                label: 'PUBLIC REPOSITORIES',
                                playerValue: ghA.publicRepos,
                                userValue: ghB.publicRepos,
                                playerTag: ghA.avatarCode,
                                userTag: ghB.avatarCode,
                              ),
                              StatComparisonBar(
                                label: 'REPOSITORY STARS',
                                playerValue: ghA.totalStars,
                                userValue: ghB.totalStars,
                                playerTag: ghA.avatarCode,
                                userTag: ghB.avatarCode,
                              ),
                              StatComparisonBar(
                                label: 'CURRENT STREAK (DAYS)',
                                playerValue: ghA.currentStreak ?? 0,
                                userValue: ghB.currentStreak ?? 0,
                                playerTag: ghA.currentStreak != null
                                    ? '${ghA.currentStreak}D'
                                    : 'N/A',
                                userTag: ghB.currentStreak != null
                                    ? '${ghB.currentStreak}D'
                                    : 'N/A',
                              ),
                              StatComparisonBar(
                                label: 'MERGED PULL REQUESTS',
                                playerValue: ghA.pullRequestsMerged ?? 0,
                                userValue: ghB.pullRequestsMerged ?? 0,
                                playerTag: ghA.pullRequestsMerged?.toString() ?? 'N/A',
                                userTag: ghB.pullRequestsMerged?.toString() ?? 'N/A',
                              ),
                            ],
                          ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerDropdown extends StatelessWidget {
  const _PlayerDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.accent,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final List<String> options;
  final Color accent;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: accent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.statLabel(fontSize: 9, color: accent),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: value,
              dropdownColor: AppColors.surfaceCard,
              style: AppTypography.editorialTitle(
                fontSize: 13.5,
                color: AppColors.offWhite,
              ),
              items: options
                  .map(
                    (o) => DropdownMenuItem<String>(
                      value: o,
                      child: Text('@$o', overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
