import 'dart:convert';
import 'package:drift/drift.dart';
import '../../models/github_profile.dart';
import '../../models/historical_snapshot.dart';
import '../../services/github/github_exceptions.dart';
import '../../services/github/github_service.dart';
import '../local_database/app_database.dart';

class GitHubSyncResult {
  const GitHubSyncResult({
    required this.players,
    required this.updatedCount,
    required this.failedCount,
    this.errorMessage,
    this.lastSyncAt,
  });

  final List<GitHubPlayer> players;
  final int updatedCount;
  final int failedCount;
  final String? errorMessage;
  final DateTime? lastSyncAt;
}

class GitHubRepository {
  GitHubRepository({
    required AppDatabase database,
    required GitHubService gitHubService,
  })  : _db = database,
        _service = gitHubService;

  final AppDatabase _db;
  final GitHubService _service;

  Future<GitHubPlayer> validateAndFetch(
    String username, {
    String? backendBaseUrl,
  }) {
    return _service.fetchProfile(username.trim(), backendBaseUrl: backendBaseUrl);
  }

  Future<List<GitHubPlayer>> loadPlayers({
    GitHubSortMode sortMode = GitHubSortMode.totalContributions,
  }) async {
    final rows = await _db.getAllGitHubPlayers();
    final players = rows.map(_rowToPlayer).toList();
    return sortAndRank(players, sortMode: sortMode, preservePrev: true);
  }

  Future<List<GitHubPlayer>> setCurrentGitHubUser(
    GitHubPlayer profile, {
    GitHubSortMode sortMode = GitHubSortMode.totalContributions,
  }) async {
    final now = DateTime.now();
    final existing = await _db.getAllGitHubPlayers();
    for (final row in existing) {
      if (row.isCurrentUser) {
        await _db.deleteGitHubPlayerByUsername(row.username);
      }
    }
    await _db.deleteGitHubPlayerByUsername(profile.username);

    final remaining = (await _db.getAllGitHubPlayers()).map(_rowToPlayer).toList();
    final me = profile.copyWith(isCurrentUser: true, lastSyncedAt: now);
    final ranked = sortAndRank(
      [me, ...remaining],
      sortMode: sortMode,
      preservePrev: true,
    );

    final dateKey = _isoDay(now);
    for (final p in ranked) {
      await _db.upsertGitHubPlayer(_playerToCompanion(p));
      await _db.upsertDailySnapshot(_snapshotCompanion(p, dateKey, now));
    }
    return ranked;
  }

  Future<List<GitHubPlayer>> addFriend(
    GitHubPlayer profile, {
    GitHubSortMode sortMode = GitHubSortMode.totalContributions,
  }) async {
    final now = DateTime.now();
    final existing = (await _db.getAllGitHubPlayers()).map(_rowToPlayer).toList();
    final added = profile.copyWith(isCurrentUser: false, lastSyncedAt: now);
    final ranked = sortAndRank(
      [...existing, added],
      sortMode: sortMode,
      preservePrev: false,
    );
    final dateKey = _isoDay(now);
    for (final p in ranked) {
      await _db.upsertGitHubPlayer(_playerToCompanion(p));
      await _db.upsertDailySnapshot(_snapshotCompanion(p, dateKey, now));
    }
    return ranked;
  }

  Future<List<GitHubPlayer>> removeFriend(
    String username, {
    GitHubSortMode sortMode = GitHubSortMode.totalContributions,
  }) async {
    final existing = await _db.getAllGitHubPlayers();
    final target = existing.where(
      (p) => p.username.toLowerCase() == username.toLowerCase(),
    );
    if (target.isNotEmpty && target.first.isCurrentUser) {
      return loadPlayers(sortMode: sortMode);
    }

    await _db.deleteGitHubPlayerByUsername(username);
    final remaining = (await _db.getAllGitHubPlayers()).map(_rowToPlayer).toList();
    final ranked = sortAndRank(
      remaining,
      sortMode: sortMode,
      preservePrev: false,
    );
    for (final p in ranked) {
      await _db.upsertGitHubPlayer(_playerToCompanion(p));
    }
    return ranked;
  }

  Future<GitHubSyncResult> syncAll({
    String? backendBaseUrl,
    GitHubSortMode sortMode = GitHubSortMode.totalContributions,
  }) async {
    final rows = await _db.getAllGitHubPlayers();
    if (rows.isEmpty) {
      return const GitHubSyncResult(
        players: [],
        updatedCount: 0,
        failedCount: 0,
      );
    }

    final existing = rows.map(_rowToPlayer).toList()
      ..sort((a, b) => (b.isCurrentUser ? 1 : 0).compareTo(a.isCurrentUser ? 1 : 0));

    final now = DateTime.now();
    final merged = <GitHubPlayer>[];
    var updatedCount = 0;
    var failedCount = 0;
    String? firstError;

    for (final cached in existing) {
      try {
        final fresh = await _service.fetchProfile(
          cached.username,
          backendBaseUrl: backendBaseUrl,
        );
        updatedCount++;

        // Compute activity growth vs earliest snapshot within 30d if available
        final growth = await _computeActivityGrowth(
          fresh.username,
          fresh.totalContributions ?? fresh.publicRepos,
        );

        merged.add(
          fresh.copyWith(
            isCurrentUser: cached.isCurrentUser,
            previousRank: cached.rank,
            lastSyncedAt: now,
            activityGrowthPercent: growth,
          ),
        );
      } on GitHubException catch (e) {
        failedCount++;
        firstError ??= e.message;
        merged.add(cached.copyWith(previousRank: cached.rank));
      } catch (_) {
        failedCount++;
        firstError ??= 'Unable to reach GitHub. Showing cached data.';
        merged.add(cached.copyWith(previousRank: cached.rank));
      }
    }

    final ranked = sortAndRank(
      merged,
      sortMode: sortMode,
      preservePrev: false,
    );
    final dateKey = _isoDay(now);
    for (final p in ranked) {
      await _db.upsertGitHubPlayer(_playerToCompanion(p));
      if (updatedCount > 0) {
        await _db.upsertDailySnapshot(_snapshotCompanion(p, dateKey, now));
      }
    }

    final err = failedCount > 0
        ? (updatedCount == 0
            ? '${firstError ?? "Sync failed."} Showing cached GitHub snapshot.'
            : '$failedCount GitHub profile(s) failed to refresh. Some data may be outdated.')
        : null;

    return GitHubSyncResult(
      players: ranked,
      updatedCount: updatedCount,
      failedCount: failedCount,
      errorMessage: err,
      lastSyncAt: updatedCount > 0 ? now : null,
    );
  }

  Future<double?> _computeActivityGrowth(
    String username,
    int currentScore,
  ) async {
    final snaps = await _db.getSnapshotsForUser(
      platform: 'github',
      username: username,
    );
    if (snaps.isEmpty) return null;
    final baseline = snaps.first.primaryScore;
    if (baseline <= 0) return null;
    return ((currentScore - baseline) / baseline) * 100.0;
  }

  Future<List<HistoricalSnapshotEntry>> loadGitHubHistory(
    String username,
  ) async {
    final rows = await _db.getSnapshotsForUser(
      platform: 'github',
      username: username,
    );
    return rows
        .map(
          (r) => HistoricalSnapshotEntry(
            platform: r.platform,
            username: r.username,
            snapshotDate: r.snapshotDate,
            primaryScore: r.primaryScore,
            secondaryCount: r.secondaryCount,
            metricA: r.metricA,
            metricB: r.metricB,
            metricC: r.metricC,
            streakDays: r.streakDays,
            rankAtSnapshot: r.rankAtSnapshot,
            syncedAt: r.syncedAt,
          ),
        )
        .toList();
  }

  List<GitHubPlayer> sortAndRank(
    List<GitHubPlayer> input, {
    required GitHubSortMode sortMode,
    required bool preservePrev,
  }) {
    if (input.isEmpty) return const [];

    num metricFor(GitHubPlayer p) {
      switch (sortMode) {
        case GitHubSortMode.totalContributions:
          return p.totalContributions ?? p.publicRepos;
        case GitHubSortMode.weeklyContributions:
          return p.weeklyContributions ?? (p.totalContributions ?? 0);
        case GitHubSortMode.monthlyContributions:
          return p.monthlyContributions ?? (p.totalContributions ?? 0);
        case GitHubSortMode.currentStreak:
          return p.currentStreak ?? 0;
        case GitHubSortMode.longestStreak:
          return p.longestStreak ?? 0;
        case GitHubSortMode.repositoryStars:
          return p.totalStars;
        case GitHubSortMode.mergedPullRequests:
          return p.pullRequestsMerged ?? 0;
        case GitHubSortMode.activityGrowth:
          return p.activityGrowthPercent ?? 0;
      }
    }

    final sorted = List<GitHubPlayer>.from(input)
      ..sort((a, b) {
        final primary = metricFor(b).compareTo(metricFor(a));
        if (primary != 0) return primary;
        final stars = b.totalStars.compareTo(a.totalStars);
        if (stars != 0) return stars;
        return a.username.toLowerCase().compareTo(b.username.toLowerCase());
      });

    final out = <GitHubPlayer>[];
    for (var i = 0; i < sorted.length; i++) {
      final curr = sorted[i];
      int assignedRank;
      var tied = false;
      if (i > 0 && metricFor(sorted[i - 1]) == metricFor(curr)) {
        assignedRank = out[i - 1].rank;
        tied = true;
        out[i - 1] = out[i - 1].copyWith(isTied: true);
      } else {
        assignedRank = i + 1;
      }
      out.add(
        curr.copyWith(
          rank: assignedRank,
          previousRank: preservePrev ? curr.previousRank : curr.rank,
          isTied: tied,
        ),
      );
    }
    return out;
  }

  String _isoDay(DateTime dt) {
    final u = dt.toUtc();
    return '${u.year.toString().padLeft(4, '0')}-${u.month.toString().padLeft(2, '0')}-${u.day.toString().padLeft(2, '0')}';
  }

  HistoricalSnapshotsCompanion _snapshotCompanion(
    GitHubPlayer p,
    String dateKey,
    DateTime now,
  ) {
    return HistoricalSnapshotsCompanion.insert(
      platform: 'github',
      username: p.username,
      snapshotDate: dateKey,
      primaryScore: Value(p.totalContributions ?? p.totalStars),
      secondaryCount: Value(p.publicRepos),
      metricA: Value(p.totalStars),
      metricB: Value(p.pullRequestsMerged),
      metricC: Value(p.issuesOpened),
      streakDays: Value(p.currentStreak),
      rankAtSnapshot: Value(p.rank),
      syncedAt: now,
    );
  }

  TrackedGitHubPlayersCompanion _playerToCompanion(GitHubPlayer p) {
    return TrackedGitHubPlayersCompanion(
      username: Value(p.username),
      isCurrentUser: Value(p.isCurrentUser),
      displayName: Value(p.displayName),
      avatarUrl: Value(p.avatarUrl),
      bio: Value(p.bio),
      publicRepos: Value(p.publicRepos),
      followers: Value(p.followers),
      following: Value(p.following),
      totalStars: Value(p.totalStars),
      totalForks: Value(p.totalForks),
      totalContributions: Value(p.totalContributions),
      weeklyContributions: Value(p.weeklyContributions),
      monthlyContributions: Value(p.monthlyContributions),
      yearlyContributions: Value(p.yearlyContributions),
      currentStreak: Value(p.currentStreak),
      longestStreak: Value(p.longestStreak),
      pullRequestsOpened: Value(p.pullRequestsOpened),
      pullRequestsMerged: Value(p.pullRequestsMerged),
      issuesOpened: Value(p.issuesOpened),
      issuesClosed: Value(p.issuesClosed),
      reviewsSubmitted: Value(p.reviewsSubmitted),
      activityGrowthPercent: Value(p.activityGrowthPercent),
      extraJson: Value(GitHubPlayer.encodeExtra(p)),
      lastSyncedAt: Value(p.lastSyncedAt),
      currentRank: Value(p.rank),
      previousRank: Value(p.previousRank),
      isTied: Value(p.isTied),
    );
  }

  GitHubPlayer _rowToPlayer(TrackedGitHubPlayer r) {
    final extra = GitHubPlayer.decodeExtra(r.extraJson);
    final langs = <String, int>{};
    if (extra['languageDistribution'] is Map) {
      (extra['languageDistribution'] as Map).forEach((k, v) {
        final val = v is int ? v : int.tryParse(v.toString());
        if (val != null) langs[k.toString()] = val;
      });
    }
    final daily = <String, int>{};
    if (extra['dailyContributions'] is Map) {
      (extra['dailyContributions'] as Map).forEach((k, v) {
        final val = v is int ? v : int.tryParse(v.toString());
        if (val != null) daily[k.toString()] = val;
      });
    }
    final repos = extra['topRepositories'] is List
        ? (extra['topRepositories'] as List)
            .whereType<Map<String, dynamic>>()
            .map(GitHubRepoSummary.fromJson)
            .toList()
        : <GitHubRepoSummary>[];
    final events = extra['recentEvents'] is List
        ? (extra['recentEvents'] as List)
            .whereType<Map<String, dynamic>>()
            .map(GitHubRecentEvent.fromJson)
            .toList()
        : <GitHubRecentEvent>[];

    return GitHubPlayer(
      username: r.username,
      displayName: r.displayName,
      avatarUrl: r.avatarUrl,
      bio: r.bio,
      publicRepos: r.publicRepos,
      followers: r.followers,
      following: r.following,
      totalStars: r.totalStars,
      totalForks: r.totalForks,
      totalContributions: r.totalContributions,
      weeklyContributions: r.weeklyContributions,
      monthlyContributions: r.monthlyContributions,
      yearlyContributions: r.yearlyContributions,
      currentStreak: r.currentStreak,
      longestStreak: r.longestStreak,
      mostActiveDay: extra['mostActiveDay']?.toString(),
      avgContributionsPerActiveDay:
          (extra['avgContributionsPerActiveDay'] as num?)?.toDouble(),
      activeDaysLastYear: (extra['activeDaysLastYear'] as num?)?.toInt(),
      pullRequestsOpened: r.pullRequestsOpened,
      pullRequestsMerged: r.pullRequestsMerged,
      issuesOpened: r.issuesOpened,
      issuesClosed: r.issuesClosed,
      reviewsSubmitted: r.reviewsSubmitted,
      languageDistribution: langs,
      dailyContributions: daily,
      topRepositories: repos,
      recentEvents: events,
      rank: r.currentRank ?? 1,
      previousRank: r.previousRank,
      isTied: r.isTied,
      activityGrowthPercent: r.activityGrowthPercent,
      lastSyncedAt: r.lastSyncedAt,
      isCurrentUser: r.isCurrentUser,
      sourceNote: extra['sourceNote']?.toString(),
    );
  }

  static String encodeMap(Map<String, dynamic> m) => jsonEncode(m);
}
