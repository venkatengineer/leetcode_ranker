import 'package:drift/drift.dart';
import '../../models/activity_event.dart';
import '../../models/historical_snapshot.dart';
import '../../models/leetcode_profile.dart';
import '../../models/player.dart';
import '../../services/leetcode/leetcode_exceptions.dart';
import '../../services/leetcode/leetcode_service.dart';
import '../local_database/app_database.dart';

class ArenaSnapshot {
  const ArenaSnapshot({
    required this.onboardingCompleted,
    required this.currentUsername,
    required this.players,
    required this.activities,
    this.lastSyncAt,
    this.lastSyncError,
  });

  final bool onboardingCompleted;
  final String? currentUsername;
  final List<Player> players;
  final List<ActivityEvent> activities;
  final DateTime? lastSyncAt;
  final String? lastSyncError;

  bool get isStale => lastSyncError != null && lastSyncError!.isNotEmpty;
}

class SyncResult {
  const SyncResult({
    required this.snapshot,
    required this.updatedCount,
    required this.failedCount,
    this.errorMessage,
  });

  final ArenaSnapshot snapshot;
  final int updatedCount;
  final int failedCount;
  final String? errorMessage;

  bool get hasFailures => failedCount > 0;
  bool get allFailed => updatedCount == 0 && failedCount > 0;
}

class ArenaRepository {
  ArenaRepository({
    required AppDatabase database,
    required LeetCodeService leetCodeService,
  })  : _db = database,
        _leetCode = leetCodeService;

  final AppDatabase _db;
  final LeetCodeService _leetCode;

  Future<LeetCodeProfile> validateUsername(String username) {
    return _leetCode.fetchProfile(username.trim());
  }

  Future<ArenaSnapshot> loadSnapshot() async {
    final config = await _db.getConfig();
    final rows = await _db.getAllPlayers();
    final logs = await _db.getRecentLogs(limit: 60);

    final players = _rankPlayers(rows.map(_rowToPlayer).toList(), preservePrev: true);
    final activities = _buildActivities(logs, players);

    return ArenaSnapshot(
      onboardingCompleted: config?.onboardingCompleted ?? false,
      currentUsername: config?.currentUsername,
      players: players,
      activities: activities,
      lastSyncAt: config?.lastSyncAt,
      lastSyncError: config?.lastSyncError,
    );
  }

  Future<ArenaSnapshot> completeOnboarding({
    required LeetCodeProfile currentUserProfile,
    required List<LeetCodeProfile> friendProfiles,
  }) async {
    final now = DateTime.now();
    await _db.clearAllPlayersAndLogs();

    final seen = <String>{currentUserProfile.username.toLowerCase()};
    final dedupedFriends = <LeetCodeProfile>[];
    for (final f in friendProfiles) {
      final key = f.username.toLowerCase();
      if (seen.add(key)) {
        dedupedFriends.add(f);
      }
    }

    final rawPlayers = <Player>[
      _profileToPlayer(currentUserProfile, isCurrentUser: true, syncedAt: now),
      for (final f in dedupedFriends)
        _profileToPlayer(f, isCurrentUser: false, syncedAt: now),
    ];

    final ranked = _rankPlayers(rawPlayers, preservePrev: true);
    final dateKey = _isoDay(now);
    for (final p in ranked) {
      await _db.upsertPlayer(_playerToCompanion(p));
      await _db.upsertDailySnapshot(
        _leetcodeSnapshotCompanion(p, dateKey, now),
      );
      for (final sub in p.recentSubmissions.take(3)) {
        await _db.insertLog(
          ActivityLogsCompanion.insert(
            eventType: 'solved',
            username: p.username,
            title: 'SOLVED ${sub.title.toUpperCase()}',
            subtitle: 'Accepted (${sub.language}) via LeetCode sync.',
            accentTag: sub.language.toUpperCase(),
            timestamp: sub.timestampSeconds > 0 ? sub.timestamp : now,
          ),
        );
      }
    }

    await _db.upsertConfig(
      onboardingCompleted: true,
      currentUsername: currentUserProfile.username,
      lastSyncAt: now,
      lastSyncError: null,
      updateSyncError: true,
    );

    return loadSnapshot();
  }

  /// Syncs all tracked profiles from LeetCode.
  /// On partial or total failure, retains all previously cached snapshots
  /// and surfaces a clear error message indicating data may be outdated.
  Future<SyncResult> syncAll() async {
    final existingRows = await _db.getAllPlayers();
    final config = await _db.getConfig();
    if (existingRows.isEmpty) {
      final snap = await loadSnapshot();
      return SyncResult(snapshot: snap, updatedCount: 0, failedCount: 0);
    }

    final existingMap = <String, Player>{
      for (final r in existingRows) r.username.toLowerCase(): _rowToPlayer(r),
    };

    // Order: current user first, then friends
    final orderedExisting = existingMap.values.toList()
      ..sort((a, b) => (b.isCurrentUser ? 1 : 0).compareTo(a.isCurrentUser ? 1 : 0));

    final now = DateTime.now();
    final mergedPlayers = <Player>[];
    var updatedCount = 0;
    var failedCount = 0;
    String? firstError;

    for (final cached in orderedExisting) {
      try {
        final fresh = await _leetCode.fetchProfile(cached.username);
        updatedCount++;

        final updated = _profileToPlayer(
          fresh,
          isCurrentUser: cached.isCurrentUser,
          syncedAt: now,
          rank: cached.rank,
          previousRank: cached.rank,
        );
        mergedPlayers.add(updated);

        // Log newly observed accepted submissions not in previous snapshot
        final prevSubIds = cached.recentSubmissions.map((s) => s.id).toSet();
        for (final sub in fresh.recentSubmissions.take(3)) {
          if (sub.id.isNotEmpty && !prevSubIds.contains(sub.id)) {
            await _db.insertLog(
              ActivityLogsCompanion.insert(
                eventType: 'solved',
                username: updated.username,
                title: 'SOLVED ${sub.title.toUpperCase()}',
                subtitle: 'Accepted (${sub.language}) detected during sync.',
                accentTag: sub.language.toUpperCase(),
                timestamp: sub.timestampSeconds > 0 ? sub.timestamp : now,
              ),
            );
          }
        }
      } on LeetCodeException catch (e) {
        failedCount++;
        firstError ??= e.message;
        // Retain cached snapshot intact on failure
        mergedPlayers.add(cached.copyWith(previousRank: cached.rank));
      } catch (_) {
        failedCount++;
        firstError ??= 'Unable to reach LeetCode. Showing cached data.';
        mergedPlayers.add(cached.copyWith(previousRank: cached.rank));
      }
    }

    final reRanked = _rankPlayers(mergedPlayers, preservePrev: false);
    final dateKey = _isoDay(now);
    for (final p in reRanked) {
      await _db.upsertPlayer(_playerToCompanion(p));
      await _db.upsertDailySnapshot(
        _leetcodeSnapshotCompanion(p, dateKey, now),
      );
      if (p.previousRank != null && p.rankDelta != 0) {
        final isUp = p.rankDelta > 0;
        await _db.insertLog(
          ActivityLogsCompanion.insert(
            eventType: 'rank_change',
            username: p.username,
            title: isUp
                ? '${p.username.toUpperCase()} CLIMBED TO #${p.rank}'
                : '${p.username.toUpperCase()} MOVED TO #${p.rank}',
            subtitle:
                'Ranking updated from #${p.previousRank} to #${p.rank} (${p.totalPoints} PTS).',
            accentTag: 'RANK #${p.previousRank} → #${p.rank}',
            timestamp: now,
            rankDelta: Value(p.rankDelta),
          ),
        );
      }
    }

    final syncError = failedCount > 0
        ? (updatedCount == 0
            ? '${firstError ?? "Sync failed."} Showing cached snapshot.'
            : '$failedCount profile(s) failed to refresh. Some data may be outdated.')
        : null;

    await _db.upsertConfig(
      onboardingCompleted: config?.onboardingCompleted ?? true,
      currentUsername: config?.currentUsername,
      lastSyncAt: updatedCount > 0 ? now : config?.lastSyncAt,
      lastSyncError: syncError,
      updateSyncError: true,
    );

    final snapshot = await loadSnapshot();
    return SyncResult(
      snapshot: snapshot,
      updatedCount: updatedCount,
      failedCount: failedCount,
      errorMessage: syncError,
    );
  }

  Future<ArenaSnapshot> addFriend(LeetCodeProfile profile) async {
    final now = DateTime.now();
    final existing = await _db.getAllPlayers();
    final duplicate = existing.any(
      (p) => p.username.toLowerCase() == profile.username.toLowerCase(),
    );
    if (duplicate) {
      throw const LeetCodeInvalidResponseException(
        'That LeetCode username is already in your leaderboard.',
      );
    }

    final currentPlayers = existing.map(_rowToPlayer).toList();
    final added = _profileToPlayer(
      profile,
      isCurrentUser: false,
      syncedAt: now,
    );
    final reRanked = _rankPlayers([...currentPlayers, added], preservePrev: false);
    for (final p in reRanked) {
      await _db.upsertPlayer(_playerToCompanion(p));
    }

    for (final sub in profile.recentSubmissions.take(2)) {
      await _db.insertLog(
        ActivityLogsCompanion.insert(
          eventType: 'solved',
          username: profile.username,
          title: 'SOLVED ${sub.title.toUpperCase()}',
          subtitle: 'Accepted (${sub.language}) loaded on friend add.',
          accentTag: sub.language.toUpperCase(),
          timestamp: sub.timestampSeconds > 0 ? sub.timestamp : now,
        ),
      );
    }

    return loadSnapshot();
  }

  Future<ArenaSnapshot> removeFriend(String username) async {
    final existing = await _db.getAllPlayers();
    final target = existing.where(
      (p) => p.username.toLowerCase() == username.toLowerCase(),
    );
    if (target.isNotEmpty && target.first.isCurrentUser) {
      return loadSnapshot();
    }

    await _db.deletePlayerByUsername(username);
    final remaining = (await _db.getAllPlayers()).map(_rowToPlayer).toList();
    final reRanked = _rankPlayers(remaining, preservePrev: false);
    for (final p in reRanked) {
      await _db.upsertPlayer(_playerToCompanion(p));
    }

    return loadSnapshot();
  }

  Future<ArenaSnapshot> replaceCurrentUser(LeetCodeProfile newProfile) async {
    final now = DateTime.now();
    final existing = await _db.getAllPlayers();
    for (final row in existing) {
      if (row.isCurrentUser) {
        await _db.deletePlayerByUsername(row.username);
      }
    }
    // Also remove if the newly selected username was previously added as a friend
    await _db.deletePlayerByUsername(newProfile.username);

    final remaining = (await _db.getAllPlayers()).map(_rowToPlayer).toList();
    final me = _profileToPlayer(
      newProfile,
      isCurrentUser: true,
      syncedAt: now,
    );
    final reRanked = _rankPlayers([me, ...remaining], preservePrev: false);
    for (final p in reRanked) {
      await _db.upsertPlayer(_playerToCompanion(p));
    }

    final config = await _db.getConfig();
    await _db.upsertConfig(
      onboardingCompleted: true,
      currentUsername: newProfile.username,
      lastSyncAt: now,
      lastSyncError: config?.lastSyncError,
      updateSyncError: false,
    );

    return loadSnapshot();
  }

  Future<void> resetOnboarding() async {
    await _db.clearAllPlayersAndLogs();
    await _db.upsertConfig(
      onboardingCompleted: false,
      currentUsername: null,
      lastSyncAt: null,
      lastSyncError: null,
      updateSyncError: true,
    );
  }

  Future<List<HistoricalSnapshotEntry>> loadLeetCodeHistory(
    String username,
  ) async {
    final rows = await _db.getSnapshotsForUser(
      platform: 'leetcode',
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

  String _isoDay(DateTime dt) {
    final u = dt.toUtc();
    return '${u.year.toString().padLeft(4, '0')}-${u.month.toString().padLeft(2, '0')}-${u.day.toString().padLeft(2, '0')}';
  }

  HistoricalSnapshotsCompanion _leetcodeSnapshotCompanion(
    Player p,
    String dateKey,
    DateTime now,
  ) {
    return HistoricalSnapshotsCompanion.insert(
      platform: 'leetcode',
      username: p.username,
      snapshotDate: dateKey,
      primaryScore: Value(p.totalPoints),
      secondaryCount: Value(p.totalSolved),
      metricA: Value(p.easySolved),
      metricB: Value(p.mediumSolved),
      metricC: Value(p.hardSolved),
      streakDays: Value(p.streakDays),
      rankAtSnapshot: Value(p.rank),
      syncedAt: now,
    );
  }

  /// Consistent scoring & tie handling:
  /// Easy=1, Medium=3, Hard=5.
  /// Sort order: points desc -> totalSolved desc -> hardSolved desc -> username asc.
  /// Standard competition ranking on exact points ties (e.g., 1, 1, 3).
  List<Player> _rankPlayers(
    List<Player> players, {
    required bool preservePrev,
  }) {
    if (players.isEmpty) return const [];

    final sorted = List<Player>.from(players)
      ..sort((a, b) {
        final pts = b.totalPoints.compareTo(a.totalPoints);
        if (pts != 0) return pts;
        final solved = b.totalSolved.compareTo(a.totalSolved);
        if (solved != 0) return solved;
        final hard = b.hardSolved.compareTo(a.hardSolved);
        if (hard != 0) return hard;
        return a.username.toLowerCase().compareTo(b.username.toLowerCase());
      });

    final result = <Player>[];
    for (var i = 0; i < sorted.length; i++) {
      final current = sorted[i];
      int assignedRank;
      bool isTied = false;
      if (i > 0 && sorted[i - 1].totalPoints == current.totalPoints) {
        assignedRank = result[i - 1].rank;
        isTied = true;
        result[i - 1] = result[i - 1].copyWith(isTied: true);
      } else {
        assignedRank = i + 1;
      }

      result.add(
        current.copyWith(
          rank: assignedRank,
          previousRank: preservePrev ? current.previousRank : current.rank,
          isTied: isTied,
        ),
      );
    }
    return result;
  }

  Player _profileToPlayer(
    LeetCodeProfile profile, {
    required bool isCurrentUser,
    required DateTime syncedAt,
    int rank = 1,
    int? previousRank,
  }) {
    return Player(
      username: profile.username,
      displayName: profile.realName,
      avatarUrl: profile.avatarUrl,
      globalRanking: profile.globalRanking,
      rank: rank,
      previousRank: previousRank,
      easySolved: profile.easySolved,
      mediumSolved: profile.mediumSolved,
      hardSolved: profile.hardSolved,
      totalSolved: profile.totalSolved,
      totalSubmissions: profile.totalSubmissions,
      streakDays: profile.streakDays,
      totalActiveDays: profile.totalActiveDays,
      submissionCalendar: profile.submissionCalendar,
      recentSubmissions: profile.recentSubmissions,
      lastSyncedAt: syncedAt,
      isCurrentUser: isCurrentUser,
    );
  }

  Player _rowToPlayer(TrackedPlayer row) {
    return Player(
      username: row.username,
      displayName: row.displayName,
      avatarUrl: row.avatarUrl,
      globalRanking: row.globalRanking,
      rank: row.currentRank ?? 1,
      previousRank: row.previousRank,
      isTied: row.isTied,
      easySolved: row.easySolved,
      mediumSolved: row.mediumSolved,
      hardSolved: row.hardSolved,
      totalSolved: row.totalSolved,
      totalSubmissions: row.totalSubmissions,
      streakDays: row.streakDays,
      totalActiveDays: row.totalActiveDays,
      submissionCalendar:
          LeetCodeProfile.parseCalendarJson(row.submissionCalendarJson),
      recentSubmissions:
          LeetCodeSubmission.decodeList(row.recentSubmissionsJson),
      lastSyncedAt: row.lastSyncedAt,
      isCurrentUser: row.isCurrentUser,
    );
  }

  TrackedPlayersCompanion _playerToCompanion(Player p) {
    return TrackedPlayersCompanion(
      username: Value(p.username),
      isCurrentUser: Value(p.isCurrentUser),
      displayName: Value(p.displayName),
      avatarUrl: Value(p.avatarUrl),
      globalRanking: Value(p.globalRanking),
      easySolved: Value(p.easySolved),
      mediumSolved: Value(p.mediumSolved),
      hardSolved: Value(p.hardSolved),
      totalSolved: Value(p.totalSolved),
      totalSubmissions: Value(p.totalSubmissions),
      streakDays: Value(p.streakDays),
      totalActiveDays: Value(p.totalActiveDays),
      submissionCalendarJson:
          Value(LeetCodeProfile.encodeCalendarMap(p.submissionCalendar)),
      recentSubmissionsJson:
          Value(LeetCodeSubmission.encodeList(p.recentSubmissions)),
      lastSyncedAt: Value(p.lastSyncedAt),
      currentRank: Value(p.rank),
      previousRank: Value(p.previousRank),
      isTied: Value(p.isTied),
    );
  }

  List<ActivityEvent> _buildActivities(
    List<ActivityLog> logs,
    List<Player> players,
  ) {
    if (logs.isNotEmpty) {
      return logs
          .map(
            (l) => ActivityEvent(
              id: 'log_${l.id}',
              type: l.eventType == 'rank_change'
                  ? ActivityEventType.rankChange
                  : ActivityEventType.solvedSubmission,
              username: l.username,
              title: l.title,
              subtitle: l.subtitle,
              timestamp: l.timestamp,
              accentTag: l.accentTag,
              rankDelta: l.rankDelta,
            ),
          )
          .toList();
    }

    // Fallback: derive strictly from real persisted recentSubmissions if no logs exist
    final derived = <ActivityEvent>[];
    for (final p in players) {
      for (final sub in p.recentSubmissions) {
        derived.add(
          ActivityEvent(
            id: 'sub_${p.username}_${sub.id}',
            type: ActivityEventType.solvedSubmission,
            username: p.username,
            title: 'SOLVED ${sub.title.toUpperCase()}',
            subtitle: 'Accepted (${sub.language}) on LeetCode.',
            timestamp: sub.timestampSeconds > 0
                ? sub.timestamp
                : (p.lastSyncedAt ?? DateTime.now()),
            accentTag: sub.language.toUpperCase(),
          ),
        );
      }
    }
    derived.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return derived;
  }
}
