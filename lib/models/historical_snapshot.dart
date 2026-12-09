class HistoricalSnapshotEntry {
  const HistoricalSnapshotEntry({
    required this.platform,
    required this.username,
    required this.snapshotDate,
    required this.primaryScore,
    required this.secondaryCount,
    required this.rankAtSnapshot,
    required this.syncedAt,
    this.metricA,
    this.metricB,
    this.metricC,
    this.streakDays,
  });

  /// 'leetcode' or 'github'
  final String platform;
  final String username;
  /// ISO date 'yyyy-MM-dd'
  final String snapshotDate;
  /// LeetCode points or GitHub total contributions
  final int primaryScore;
  /// LeetCode totalSolved or GitHub publicRepos
  final int secondaryCount;
  /// LeetCode easy or GitHub stars
  final int? metricA;
  /// LeetCode medium or GitHub PRs merged
  final int? metricB;
  /// LeetCode hard or GitHub issues opened
  final int? metricC;
  final int? streakDays;
  final int? rankAtSnapshot;
  final DateTime syncedAt;
}
