import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../core/animations/motion_utils.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/github_profile.dart';
import '../../models/historical_snapshot.dart';
import '../../shared/widgets/backgrounds/arena_background.dart';
import '../../shared/widgets/backgrounds/diagonal_divider.dart';
import '../../shared/widgets/charts/activity_heatmap.dart';
import '../../shared/widgets/charts/weekly_progress_chart.dart';
import '../../shared/widgets/common/editorial_badge.dart';
import 'github_controller.dart';

enum GitHubTimeFilter { d7, d30, d90, y1 }

class GitHubPlayerProfileScreen extends StatefulWidget {
  const GitHubPlayerProfileScreen({
    super.key,
    required this.player,
    required this.controller,
    required this.onComparePressed,
    this.hapticsEnabled = true,
    this.reduceMotion = false,
  });

  final GitHubPlayer player;
  final GitHubController controller;
  final VoidCallback onComparePressed;
  final bool hapticsEnabled;
  final bool reduceMotion;

  @override
  State<GitHubPlayerProfileScreen> createState() =>
      _GitHubPlayerProfileScreenState();
}

class _GitHubPlayerProfileScreenState extends State<GitHubPlayerProfileScreen> {
  GitHubTimeFilter _filter = GitHubTimeFilter.d30;
  List<HistoricalSnapshotEntry> _history = const [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final hist = await widget.controller.loadHistoryFor(widget.player.username);
    if (mounted) setState(() => _history = hist);
  }

  int get _windowDays {
    switch (_filter) {
      case GitHubTimeFilter.d7:
        return 7;
      case GitHubTimeFilter.d30:
        return 30;
      case GitHubTimeFilter.d90:
        return 90;
      case GitHubTimeFilter.y1:
        return 365;
    }
  }

  String get _windowLabel {
    switch (_filter) {
      case GitHubTimeFilter.d7:
        return '7 DAYS';
      case GitHubTimeFilter.d30:
        return '30 DAYS';
      case GitHubTimeFilter.d90:
        return '90 DAYS';
      case GitHubTimeFilter.y1:
        return '1 YEAR';
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.player;
    final isFirst = p.rank == 1;
    final heatmap = p.computeHeatmapLevels();
    final weeklyBars = p.computeWeeklyBars();
    final periodContribs = p.contributionsInWindow(_windowDays);
    final periodActiveDays = p.activeDaysInWindow(_windowDays);

    return Scaffold(
      backgroundColor: AppColors.obsidianBlack,
      body: ArenaBackground(
        accentColor: isFirst ? AppColors.championshipGold : AppColors.accentBlue,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      MotionUtils.lightTap(enabled: widget.hapticsEnabled);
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
                  InkWell(
                    onTap: widget.onComparePressed,
                    child: const EditorialBadge(
                      text: 'COMPARE PLAYER',
                      backgroundColor: Color(0x28F5C84C),
                      textColor: AppColors.championshipGold,
                      borderColor: AppColors.championshipGold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Profile Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: isFirst
                        ? AppColors.championshipGold
                        : AppColors.borderStrong,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: AppColors.obsidianBlack,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: isFirst
                                  ? AppColors.championshipGold
                                  : AppColors.accentBlue,
                              width: 1.6,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              p.avatarCode,
                              style: AppTypography.displayHero(
                                fontSize: 28,
                                color: AppColors.offWhite,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '@${p.username}',
                                style: AppTypography.editorialTitle(
                                  fontSize: 20,
                                  color: AppColors.offWhite,
                                ),
                              ),
                              if (p.displayName != null)
                                Text(
                                  p.displayName!,
                                  style: AppTypography.statLabel(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              const SizedBox(height: 6),
                              Text(
                                '${p.followers} FOLLOWERS  //  ${p.following} FOLLOWING',
                                style: AppTypography.statLabel(
                                  fontSize: 9.5,
                                  color: AppColors.accentBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '#${p.rank.toString().padLeft(2, '0')}',
                          style: AppTypography.displayHero(
                            fontSize: 44,
                            color: isFirst
                                ? AppColors.championshipGold
                                : AppColors.vermilionRed,
                          ),
                        ),
                      ],
                    ),
                    if (p.bio != null) ...[
                      const SizedBox(height: 10),
                      Text(p.bio!, style: AppTypography.bodySmall(fontSize: 12.5)),
                    ],
                    if (p.sourceNote != null) ...[
                      const SizedBox(height: 10),
                      EditorialBadge(
                        text: p.sourceNote!,
                        backgroundColor: AppColors.surfaceCard,
                        textColor: AppColors.textSecondary,
                        borderColor: AppColors.borderSubtle,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Time Period Filter (7D / 30D / 90D / 1Y)
              Row(
                children: GitHubTimeFilter.values.map((f) {
                  final selected = _filter == f;
                  final label = switch (f) {
                    GitHubTimeFilter.d7 => '7D',
                    GitHubTimeFilter.d30 => '30D',
                    GitHubTimeFilter.d90 => '90D',
                    GitHubTimeFilter.y1 => '1Y',
                  };
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        MotionUtils.lightTap(enabled: widget.hapticsEnabled);
                        setState(() => _filter = f);
                      },
                      child: Container(
                        margin: EdgeInsets.only(
                          right: f != GitHubTimeFilter.y1 ? 8 : 0,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 8),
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
                        child: Center(
                          child: Text(
                            label,
                            style: AppTypography.statLabel(
                              fontSize: 11,
                              color: selected
                                  ? AppColors.obsidianBlack
                                  : AppColors.offWhite,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Contribution & Streak Grid
              const DiagonalDivider(
                label: 'CONTRIBUTIONS & STREAKS',
                accentColor: AppColors.championshipGold,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetricCard(
                    label: '$_windowLabel CONTRIBS',
                    value: periodContribs != null ? '$periodContribs' : 'N/A',
                    accent: AppColors.championshipGold,
                  ),
                  _MetricCard(
                    label: 'TOTAL CONTRIBS',
                    value: p.totalContributions != null
                        ? '${p.totalContributions}'
                        : 'N/A',
                    accent: AppColors.offWhite,
                  ),
                  _MetricCard(
                    label: 'CURRENT STREAK',
                    value: p.currentStreak != null ? '${p.currentStreak}D' : 'N/A',
                    accent: AppColors.vermilionRed,
                  ),
                  _MetricCard(
                    label: 'LONGEST STREAK',
                    value: p.longestStreak != null ? '${p.longestStreak}D' : 'N/A',
                    accent: AppColors.accentBlue,
                  ),
                  _MetricCard(
                    label: 'ACTIVE DAYS ($_windowLabel)',
                    value: periodActiveDays != null ? '$periodActiveDays' : 'N/A',
                    accent: AppColors.offWhite,
                  ),
                  _MetricCard(
                    label: 'AVG / ACTIVE DAY',
                    value: p.avgContributionsPerActiveDay != null
                        ? p.avgContributionsPerActiveDay!.toStringAsFixed(1)
                        : 'N/A',
                    accent: AppColors.championshipGold,
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Contribution Heatmap
              const DiagonalDivider(
                label: 'CONTRIBUTION HEATMAP // 12 WEEKS',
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
                child: ActivityHeatmap(values: heatmap),
              ),
              const SizedBox(height: 18),

              // Weekly Trend
              const DiagonalDivider(
                label: 'WEEKLY CONTRIBUTION TREND',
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
                child: WeeklyProgressChart(
                  weeklySolves: weeklyBars,
                  highlightColor: AppColors.accentBlue,
                ),
              ),
              const SizedBox(height: 18),

              // Repository & Collaboration Analytics
              const DiagonalDivider(
                label: 'REPOSITORIES & COLLABORATION',
                accentColor: AppColors.championshipGold,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetricCard(
                    label: 'PUBLIC REPOS',
                    value: '${p.publicRepos}',
                    accent: AppColors.offWhite,
                  ),
                  _MetricCard(
                    label: 'TOTAL STARS',
                    value: '${p.totalStars}',
                    accent: AppColors.championshipGold,
                  ),
                  _MetricCard(
                    label: 'TOTAL FORKS',
                    value: '${p.totalForks}',
                    accent: AppColors.accentBlue,
                  ),
                  _MetricCard(
                    label: 'PRS OPENED',
                    value: p.pullRequestsOpened != null
                        ? '${p.pullRequestsOpened}'
                        : 'N/A',
                    accent: AppColors.offWhite,
                  ),
                  _MetricCard(
                    label: 'PRS MERGED',
                    value: p.pullRequestsMerged != null
                        ? '${p.pullRequestsMerged}'
                        : 'N/A',
                    accent: AppColors.championshipGold,
                  ),
                  _MetricCard(
                    label: 'ISSUES OPENED',
                    value: p.issuesOpened != null ? '${p.issuesOpened}' : 'N/A',
                    accent: AppColors.vermilionRed,
                  ),
                  _MetricCard(
                    label: 'ISSUES CLOSED',
                    value: p.issuesClosed != null ? '${p.issuesClosed}' : 'N/A',
                    accent: AppColors.accentBlue,
                  ),
                  _MetricCard(
                    label: 'CODE REVIEWS',
                    value: p.reviewsSubmitted != null
                        ? '${p.reviewsSubmitted}'
                        : 'N/A',
                    accent: AppColors.offWhite,
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Language Distribution
              const DiagonalDivider(
                label: 'LANGUAGE DISTRIBUTION',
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
                child: p.languageDistribution.isEmpty
                    ? Text(
                        'No public repository language breakdown available.',
                        style: AppTypography.bodySmall(),
                      )
                    : _LanguageBreakdown(langs: p.languageDistribution),
              ),
              const SizedBox(height: 18),

              // Historical Snapshot Progress Chart
              const DiagonalDivider(
                label: 'HISTORICAL SNAPSHOTS',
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
                child: _history.length < 2
                    ? Text(
                        '${_history.length} daily snapshot(s) stored locally. Sync on future days to plot historical growth.',
                        style: AppTypography.bodySmall(fontSize: 12.5),
                      )
                    : SizedBox(
                        height: 150,
                        child: LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: false),
                            borderData: FlBorderData(show: false),
                            titlesData: const FlTitlesData(
                              topTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: List<FlSpot>.generate(
                                  _history.length,
                                  (i) => FlSpot(
                                    i.toDouble(),
                                    _history[i].primaryScore.toDouble(),
                                  ),
                                ),
                                isCurved: true,
                                color: AppColors.championshipGold,
                                barWidth: 2.5,
                                dotData: const FlDotData(show: true),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 18),

              // Recent GitHub Events
              const DiagonalDivider(
                label: 'RECENT PUBLIC ACTIVITY',
                accentColor: AppColors.vermilionRed,
              ),
              const SizedBox(height: 10),
              if (p.recentEvents.isEmpty)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: Text(
                    'No recent public GitHub events found.',
                    style: AppTypography.bodySmall(),
                  ),
                )
              else
                for (final ev in p.recentEvents.take(6))
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 4,
                          height: 30,
                          color: AppColors.accentBlue,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ev.summary,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.editorialTitle(
                                  fontSize: 13.5,
                                  color: AppColors.offWhite,
                                ),
                              ),
                              Text(
                                ev.type,
                                style: AppTypography.statLabel(
                                  fontSize: 9.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 152,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(4),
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
                fontSize: 9.5,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: AppTypography.statLarge(fontSize: 22, color: accent),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageBreakdown extends StatelessWidget {
  const _LanguageBreakdown({required this.langs});

  final Map<String, int> langs;

  @override
  Widget build(BuildContext context) {
    final entries = langs.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<int>(0, (s, e) => s + e.value).clamp(1, 999999);
    final colors = [
      AppColors.championshipGold,
      AppColors.accentBlue,
      AppColors.vermilionRed,
      AppColors.offWhite,
    ];

    return Column(
      children: List<Widget>.generate(entries.take(6).length, (i) {
        final e = entries[i];
        final pct = (e.value / total) * 100;
        final c = colors[i % colors.length];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    e.key.toUpperCase(),
                    style: AppTypography.statLabel(
                      fontSize: 10.5,
                      color: AppColors.offWhite,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${e.value} REPOS (${pct.toStringAsFixed(0)}%)',
                    style: AppTypography.statLabel(fontSize: 10, color: c),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              LinearProgressIndicator(
                value: (e.value / total).clamp(0.02, 1.0),
                backgroundColor: AppColors.surfaceHighlight,
                color: c,
                minHeight: 5,
              ),
            ],
          ),
        );
      }),
    );
  }
}
