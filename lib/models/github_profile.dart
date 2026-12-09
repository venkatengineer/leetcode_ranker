import 'dart:convert';

class GitHubRepoSummary {
  const GitHubRepoSummary({
    required this.name,
    required this.stars,
    required this.forks,
    required this.openIssues,
    required this.pushedAt,
    this.language,
    this.description,
  });

  final String name;
  final int stars;
  final int forks;
  final int openIssues;
  final DateTime? pushedAt;
  final String? language;
  final String? description;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'stars': stars,
        'forks': forks,
        'openIssues': openIssues,
        'pushedAt': pushedAt?.toIso8601String(),
        'language': language,
        'description': description,
      };

  factory GitHubRepoSummary.fromJson(Map<String, dynamic> json) {
    return GitHubRepoSummary(
      name: json['name']?.toString() ?? '',
      stars: (json['stars'] as num?)?.toInt() ?? 0,
      forks: (json['forks'] as num?)?.toInt() ?? 0,
      openIssues: (json['openIssues'] as num?)?.toInt() ?? 0,
      pushedAt: json['pushedAt'] != null
          ? DateTime.tryParse(json['pushedAt'].toString())
          : null,
      language: json['language']?.toString(),
      description: json['description']?.toString(),
    );
  }
}

class GitHubRecentEvent {
  const GitHubRecentEvent({
    required this.id,
    required this.type,
    required this.repoName,
    required this.summary,
    required this.createdAt,
  });

  final String id;
  final String type;
  final String repoName;
  final String summary;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'type': type,
        'repoName': repoName,
        'summary': summary,
        'createdAt': createdAt.toIso8601String(),
      };

  factory GitHubRecentEvent.fromJson(Map<String, dynamic> json) {
    return GitHubRecentEvent(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'Event',
      repoName: json['repoName']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

/// Real GitHub profile & analytics model.
/// Any metric unavailable from the source API (e.g., private contributions,
/// code reviews without OAuth/backend GraphQL) remains null rather than fabricated.
class GitHubPlayer {
  const GitHubPlayer({
    required this.username,
    required this.publicRepos,
    required this.followers,
    required this.following,
    required this.totalStars,
    required this.totalForks,
    this.displayName,
    this.avatarUrl,
    this.bio,
    this.totalContributions,
    this.weeklyContributions,
    this.monthlyContributions,
    this.yearlyContributions,
    this.currentStreak,
    this.longestStreak,
    this.mostActiveDay,
    this.avgContributionsPerActiveDay,
    this.activeDaysLastYear,
    this.pullRequestsOpened,
    this.pullRequestsMerged,
    this.issuesOpened,
    this.issuesClosed,
    this.reviewsSubmitted,
    this.languageDistribution = const {},
    this.dailyContributions = const {},
    this.topRepositories = const [],
    this.recentEvents = const [],
    this.rank = 1,
    this.previousRank,
    this.isTied = false,
    this.activityGrowthPercent,
    this.lastSyncedAt,
    this.isCurrentUser = false,
    this.sourceNote,
  });

  final String username;
  final String? displayName;
  final String? avatarUrl;
  final String? bio;
  final int publicRepos;
  final int followers;
  final int following;
  final int totalStars;
  final int totalForks;

  // Contribution metrics (nullable when full GraphQL calendar is unavailable)
  final int? totalContributions;
  final int? weeklyContributions;
  final int? monthlyContributions;
  final int? yearlyContributions;

  // Streak metrics
  final int? currentStreak;
  final int? longestStreak;
  final String? mostActiveDay;
  final double? avgContributionsPerActiveDay;
  final int? activeDaysLastYear;

  // Collaboration metrics
  final int? pullRequestsOpened;
  final int? pullRequestsMerged;
  final int? issuesOpened;
  final int? issuesClosed;
  final int? reviewsSubmitted;

  // Distributions & lists
  final Map<String, int> languageDistribution;
  /// ISO date (`yyyy-MM-dd`) -> count
  final Map<String, int> dailyContributions;
  final List<GitHubRepoSummary> topRepositories;
  final List<GitHubRecentEvent> recentEvents;

  // Ranking metadata
  final int rank;
  final int? previousRank;
  final bool isTied;
  final double? activityGrowthPercent;
  final DateTime? lastSyncedAt;
  final bool isCurrentUser;
  final String? sourceNote;

  String get id => username.toLowerCase();

  String get avatarCode {
    final cleaned = username.trim().toUpperCase();
    if (cleaned.length >= 2) return cleaned.substring(0, 2);
    if (cleaned.length == 1) return '${cleaned}_';
    return 'GH';
  }

  int get rankDelta {
    if (previousRank == null) return 0;
    return previousRank! - rank;
  }

  /// Derives 84-day heatmap levels (0..4) from [dailyContributions] when non-empty.
  List<int>? computeHeatmapLevels({DateTime? referenceNow}) {
    if (dailyContributions.isEmpty) return null;
    final now = (referenceNow ?? DateTime.now()).toUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    final start = today.subtract(const Duration(days: 83));

    return List<int>.generate(84, (i) {
      final d = start.add(Duration(days: i));
      final key =
          '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final count = dailyContributions[key] ?? 0;
      if (count <= 0) return 0;
      if (count <= 2) return 1;
      if (count <= 5) return 2;
      if (count <= 9) return 3;
      return 4;
    });
  }

  /// Derives 7-day bar counts (Mon..Sun of current week) when calendar is available.
  List<int>? computeWeeklyBars({DateTime? referenceNow}) {
    if (dailyContributions.isEmpty) return null;
    final now = (referenceNow ?? DateTime.now()).toUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - DateTime.monday));
    return List<int>.generate(7, (i) {
      final d = monday.add(Duration(days: i));
      final key =
          '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      return dailyContributions[key] ?? 0;
    });
  }

  /// Computes sum of contributions within the last [days] days from [dailyContributions].
  int? contributionsInWindow(int days, {DateTime? referenceNow}) {
    if (dailyContributions.isEmpty) return null;
    final now = (referenceNow ?? DateTime.now()).toUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    final cutoff = today.subtract(Duration(days: days - 1));
    var sum = 0;
    dailyContributions.forEach((dateStr, count) {
      final dt = DateTime.tryParse(dateStr);
      if (dt != null) {
        final utc = DateTime.utc(dt.year, dt.month, dt.day);
        if (!utc.isBefore(cutoff) && !utc.isAfter(today)) {
          sum += count;
        }
      }
    });
    return sum;
  }

  int? activeDaysInWindow(int days, {DateTime? referenceNow}) {
    if (dailyContributions.isEmpty) return null;
    final now = (referenceNow ?? DateTime.now()).toUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    final cutoff = today.subtract(Duration(days: days - 1));
    var active = 0;
    dailyContributions.forEach((dateStr, count) {
      if (count <= 0) return;
      final dt = DateTime.tryParse(dateStr);
      if (dt != null) {
        final utc = DateTime.utc(dt.year, dt.month, dt.day);
        if (!utc.isBefore(cutoff) && !utc.isAfter(today)) {
          active++;
        }
      }
    });
    return active;
  }

  GitHubPlayer copyWith({
    String? username,
    String? displayName,
    String? avatarUrl,
    String? bio,
    int? publicRepos,
    int? followers,
    int? following,
    int? totalStars,
    int? totalForks,
    int? totalContributions,
    int? weeklyContributions,
    int? monthlyContributions,
    int? yearlyContributions,
    int? currentStreak,
    int? longestStreak,
    String? mostActiveDay,
    double? avgContributionsPerActiveDay,
    int? activeDaysLastYear,
    int? pullRequestsOpened,
    int? pullRequestsMerged,
    int? issuesOpened,
    int? issuesClosed,
    int? reviewsSubmitted,
    Map<String, int>? languageDistribution,
    Map<String, int>? dailyContributions,
    List<GitHubRepoSummary>? topRepositories,
    List<GitHubRecentEvent>? recentEvents,
    int? rank,
    int? previousRank,
    bool? isTied,
    double? activityGrowthPercent,
    DateTime? lastSyncedAt,
    bool? isCurrentUser,
    String? sourceNote,
  }) {
    return GitHubPlayer(
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      publicRepos: publicRepos ?? this.publicRepos,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      totalStars: totalStars ?? this.totalStars,
      totalForks: totalForks ?? this.totalForks,
      totalContributions: totalContributions ?? this.totalContributions,
      weeklyContributions: weeklyContributions ?? this.weeklyContributions,
      monthlyContributions: monthlyContributions ?? this.monthlyContributions,
      yearlyContributions: yearlyContributions ?? this.yearlyContributions,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      mostActiveDay: mostActiveDay ?? this.mostActiveDay,
      avgContributionsPerActiveDay:
          avgContributionsPerActiveDay ?? this.avgContributionsPerActiveDay,
      activeDaysLastYear: activeDaysLastYear ?? this.activeDaysLastYear,
      pullRequestsOpened: pullRequestsOpened ?? this.pullRequestsOpened,
      pullRequestsMerged: pullRequestsMerged ?? this.pullRequestsMerged,
      issuesOpened: issuesOpened ?? this.issuesOpened,
      issuesClosed: issuesClosed ?? this.issuesClosed,
      reviewsSubmitted: reviewsSubmitted ?? this.reviewsSubmitted,
      languageDistribution: languageDistribution ?? this.languageDistribution,
      dailyContributions: dailyContributions ?? this.dailyContributions,
      topRepositories: topRepositories ?? this.topRepositories,
      recentEvents: recentEvents ?? this.recentEvents,
      rank: rank ?? this.rank,
      previousRank: previousRank ?? this.previousRank,
      isTied: isTied ?? this.isTied,
      activityGrowthPercent:
          activityGrowthPercent ?? this.activityGrowthPercent,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
      sourceNote: sourceNote ?? this.sourceNote,
    );
  }

  Map<String, dynamic> toExtraJson() => <String, dynamic>{
        'languageDistribution': languageDistribution,
        'dailyContributions': dailyContributions,
        'topRepositories': topRepositories.map((r) => r.toJson()).toList(),
        'recentEvents': recentEvents.map((e) => e.toJson()).toList(),
        'mostActiveDay': mostActiveDay,
        'avgContributionsPerActiveDay': avgContributionsPerActiveDay,
        'activeDaysLastYear': activeDaysLastYear,
        'sourceNote': sourceNote,
      };

  static String encodeExtra(GitHubPlayer p) => jsonEncode(p.toExtraJson());

  static Map<String, dynamic> decodeExtra(String? raw) {
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : const {};
    } catch (_) {
      return const {};
    }
  }
}

enum GitHubSortMode {
  totalContributions,
  weeklyContributions,
  monthlyContributions,
  currentStreak,
  longestStreak,
  repositoryStars,
  mergedPullRequests,
  activityGrowth,
}
