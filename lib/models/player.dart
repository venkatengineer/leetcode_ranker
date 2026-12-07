import 'leetcode_profile.dart';

class Player {
  const Player({
    required this.username,
    required this.rank,
    required this.easySolved,
    required this.mediumSolved,
    required this.hardSolved,
    required this.totalSolved,
    this.displayName,
    this.avatarUrl,
    this.globalRanking,
    this.previousRank,
    this.isTied = false,
    this.totalSubmissions,
    this.streakDays,
    this.totalActiveDays,
    this.submissionCalendar,
    this.recentSubmissions = const [],
    this.lastSyncedAt,
    this.isCurrentUser = false,
  });

  final String username;
  final String? displayName;
  final String? avatarUrl;
  final int? globalRanking;
  final int rank;
  final int? previousRank;
  final bool isTied;
  final int easySolved;
  final int mediumSolved;
  final int hardSolved;
  final int totalSolved;
  final int? totalSubmissions;
  final int? streakDays;
  final int? totalActiveDays;
  final Map<int, int>? submissionCalendar;
  final List<LeetCodeSubmission> recentSubmissions;
  final DateTime? lastSyncedAt;
  final bool isCurrentUser;

  /// Initial scoring rule: Easy = 1, Medium = 3, Hard = 5.
  int get totalPoints => easySolved * 1 + mediumSolved * 3 + hardSolved * 5;

  String get id => username.toLowerCase();

  String get avatarCode {
    final cleaned = username.trim().toUpperCase();
    if (cleaned.length >= 2) return cleaned.substring(0, 2);
    if (cleaned.length == 1) return '${cleaned}_';
    return 'CC';
  }

  int get avatarStyleIndex =>
      username.codeUnits.fold<int>(0, (acc, c) => acc + c) % 4;

  /// Positive = moved up (e.g., previousRank 3 -> rank 1 => +2).
  int get rankDelta {
    if (previousRank == null) return 0;
    return previousRank! - rank;
  }

  /// Derives real 7-day solves (Mon..Sun of current week) from submissionCalendar.
  /// Returns null when submissionCalendar is unavailable.
  List<int>? computeWeeklySolves({DateTime? referenceNow}) {
    final cal = submissionCalendar;
    if (cal == null) return null;

    final now = (referenceNow ?? DateTime.now()).toUtc();
    final todayUtc = DateTime.utc(now.year, now.month, now.day);
    final mondayOffset = todayUtc.weekday - DateTime.monday;
    final mondayUtc = todayUtc.subtract(Duration(days: mondayOffset));

    final dayCounts = _bucketByUtcDay(cal);
    return List<int>.generate(7, (i) {
      final day = mondayUtc.add(Duration(days: i));
      return dayCounts[_dayKey(day)] ?? 0;
    });
  }

  /// Derives 84 days (12 weeks x 7 days) intensity levels 0..4 from real calendar.
  /// Returns null when submissionCalendar is unavailable.
  List<int>? computeHeatmapLevels({DateTime? referenceNow}) {
    final cal = submissionCalendar;
    if (cal == null) return null;

    final now = (referenceNow ?? DateTime.now()).toUtc();
    final todayUtc = DateTime.utc(now.year, now.month, now.day);
    final startUtc = todayUtc.subtract(const Duration(days: 83));
    final dayCounts = _bucketByUtcDay(cal);

    return List<int>.generate(84, (i) {
      final day = startUtc.add(Duration(days: i));
      final count = dayCounts[_dayKey(day)] ?? 0;
      if (count <= 0) return 0;
      if (count == 1) return 1;
      if (count <= 3) return 2;
      if (count <= 6) return 3;
      return 4;
    });
  }

  static Map<int, int> _bucketByUtcDay(Map<int, int> cal) {
    final map = <int, int>{};
    cal.forEach((epochSeconds, count) {
      final dt = DateTime.fromMillisecondsSinceEpoch(
        epochSeconds * 1000,
        isUtc: true,
      );
      final key = _dayKey(dt);
      map[key] = (map[key] ?? 0) + count;
    });
    return map;
  }

  static int _dayKey(DateTime utcDate) =>
      utcDate.year * 10000 + utcDate.month * 100 + utcDate.day;

  Player copyWith({
    String? username,
    String? displayName,
    String? avatarUrl,
    int? globalRanking,
    int? rank,
    int? previousRank,
    bool? isTied,
    int? easySolved,
    int? mediumSolved,
    int? hardSolved,
    int? totalSolved,
    int? totalSubmissions,
    int? streakDays,
    int? totalActiveDays,
    Map<int, int>? submissionCalendar,
    List<LeetCodeSubmission>? recentSubmissions,
    DateTime? lastSyncedAt,
    bool? isCurrentUser,
  }) {
    return Player(
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      globalRanking: globalRanking ?? this.globalRanking,
      rank: rank ?? this.rank,
      previousRank: previousRank ?? this.previousRank,
      isTied: isTied ?? this.isTied,
      easySolved: easySolved ?? this.easySolved,
      mediumSolved: mediumSolved ?? this.mediumSolved,
      hardSolved: hardSolved ?? this.hardSolved,
      totalSolved: totalSolved ?? this.totalSolved,
      totalSubmissions: totalSubmissions ?? this.totalSubmissions,
      streakDays: streakDays ?? this.streakDays,
      totalActiveDays: totalActiveDays ?? this.totalActiveDays,
      submissionCalendar: submissionCalendar ?? this.submissionCalendar,
      recentSubmissions: recentSubmissions ?? this.recentSubmissions,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
    );
  }
}
