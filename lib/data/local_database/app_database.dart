import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class ArenaConfigs extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();
  TextColumn get currentUsername => text().nullable()();
  DateTimeColumn get lastSyncAt => dateTime().nullable()();
  TextColumn get lastSyncError => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class TrackedPlayers extends Table {
  TextColumn get username => text()();
  BoolColumn get isCurrentUser =>
      boolean().withDefault(const Constant(false))();
  TextColumn get displayName => text().nullable()();
  TextColumn get avatarUrl => text().nullable()();
  IntColumn get globalRanking => integer().nullable()();
  IntColumn get easySolved => integer().withDefault(const Constant(0))();
  IntColumn get mediumSolved => integer().withDefault(const Constant(0))();
  IntColumn get hardSolved => integer().withDefault(const Constant(0))();
  IntColumn get totalSolved => integer().withDefault(const Constant(0))();
  IntColumn get totalSubmissions => integer().nullable()();
  IntColumn get streakDays => integer().nullable()();
  IntColumn get totalActiveDays => integer().nullable()();
  TextColumn get submissionCalendarJson => text().nullable()();
  TextColumn get recentSubmissionsJson => text().nullable()();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  IntColumn get currentRank => integer().nullable()();
  IntColumn get previousRank => integer().nullable()();
  BoolColumn get isTied => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {username};
}

class ActivityLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get eventType => text()();
  TextColumn get username => text()();
  TextColumn get title => text()();
  TextColumn get subtitle => text()();
  TextColumn get accentTag => text()();
  DateTimeColumn get timestamp => dateTime()();
  IntColumn get rankDelta => integer().nullable()();
}

class TrackedGitHubPlayers extends Table {
  TextColumn get username => text()();
  BoolColumn get isCurrentUser =>
      boolean().withDefault(const Constant(false))();
  TextColumn get displayName => text().nullable()();
  TextColumn get avatarUrl => text().nullable()();
  TextColumn get bio => text().nullable()();
  IntColumn get publicRepos => integer().withDefault(const Constant(0))();
  IntColumn get followers => integer().withDefault(const Constant(0))();
  IntColumn get following => integer().withDefault(const Constant(0))();
  IntColumn get totalStars => integer().withDefault(const Constant(0))();
  IntColumn get totalForks => integer().withDefault(const Constant(0))();
  IntColumn get totalContributions => integer().nullable()();
  IntColumn get weeklyContributions => integer().nullable()();
  IntColumn get monthlyContributions => integer().nullable()();
  IntColumn get yearlyContributions => integer().nullable()();
  IntColumn get currentStreak => integer().nullable()();
  IntColumn get longestStreak => integer().nullable()();
  IntColumn get pullRequestsOpened => integer().nullable()();
  IntColumn get pullRequestsMerged => integer().nullable()();
  IntColumn get issuesOpened => integer().nullable()();
  IntColumn get issuesClosed => integer().nullable()();
  IntColumn get reviewsSubmitted => integer().nullable()();
  RealColumn get activityGrowthPercent => real().nullable()();
  TextColumn get extraJson => text().nullable()();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  IntColumn get currentRank => integer().nullable()();
  IntColumn get previousRank => integer().nullable()();
  BoolColumn get isTied => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {username};
}

class HistoricalSnapshots extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get platform => text()(); // 'leetcode' | 'github'
  TextColumn get username => text()();
  TextColumn get snapshotDate => text()(); // 'yyyy-MM-dd'
  IntColumn get primaryScore => integer().withDefault(const Constant(0))();
  IntColumn get secondaryCount => integer().withDefault(const Constant(0))();
  IntColumn get metricA => integer().nullable()();
  IntColumn get metricB => integer().nullable()();
  IntColumn get metricC => integer().nullable()();
  IntColumn get streakDays => integer().nullable()();
  IntColumn get rankAtSnapshot => integer().nullable()();
  DateTimeColumn get syncedAt => dateTime()();
}

class CachedAnnouncements extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get summary => text()();
  TextColumn get body => text()();
  TextColumn get category => text()();
  TextColumn get priority => text()();
  DateTimeColumn get publishedAt => dateTime()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get externalUrl => text().nullable()();
  TextColumn get internalRoute => text().nullable()();
  TextColumn get versionTag => text().nullable()();
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class InstallationInfos extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get installationId => text()();
  BoolColumn get registeredWithBackend =>
      boolean().withDefault(const Constant(false))();
  TextColumn get fcmToken => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get lastHeartbeatAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  ArenaConfigs,
  TrackedPlayers,
  ActivityLogs,
  TrackedGitHubPlayers,
  HistoricalSnapshots,
  CachedAnnouncements,
  InstallationInfos,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  factory AppDatabase.inMemory() =>
      AppDatabase.forTesting(NativeDatabase.memory());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(trackedGitHubPlayers);
            await m.createTable(historicalSnapshots);
            await m.createTable(cachedAnnouncements);
            await m.createTable(installationInfos);
          }
        },
      );

  Future<ArenaConfig?> getConfig() {
    return (select(arenaConfigs)..where((t) => t.id.equals(1)))
        .getSingleOrNull();
  }

  Future<void> upsertConfig({
    required bool onboardingCompleted,
    required String? currentUsername,
    DateTime? lastSyncAt,
    String? lastSyncError,
    bool updateSyncError = false,
  }) async {
    final existing = await getConfig();
    await into(arenaConfigs).insertOnConflictUpdate(
      ArenaConfigsCompanion(
        id: const Value(1),
        onboardingCompleted: Value(onboardingCompleted),
        currentUsername: Value(currentUsername),
        lastSyncAt: Value(lastSyncAt ?? existing?.lastSyncAt),
        lastSyncError: updateSyncError
            ? Value(lastSyncError)
            : Value(existing?.lastSyncError),
      ),
    );
  }

  Future<List<TrackedPlayer>> getAllPlayers() {
    return select(trackedPlayers).get();
  }

  Future<void> upsertPlayer(TrackedPlayersCompanion player) {
    return into(trackedPlayers).insertOnConflictUpdate(player);
  }

  Future<void> deletePlayerByUsername(String username) {
    return (delete(trackedPlayers)
          ..where((t) => t.username.lower().equals(username.toLowerCase())))
        .go();
  }

  Future<void> clearAllPlayersAndLogs() async {
    await transaction(() async {
      await delete(trackedPlayers).go();
      await delete(activityLogs).go();
    });
  }

  Future<List<ActivityLog>> getRecentLogs({int limit = 50}) {
    return (select(activityLogs)
          ..orderBy([(t) => OrderingTerm.desc(t.timestamp)])
          ..limit(limit))
        .get();
  }

  Future<void> insertLog(ActivityLogsCompanion entry) {
    return into(activityLogs).insert(entry);
  }

  // --- GitHub Players ---
  Future<List<TrackedGitHubPlayer>> getAllGitHubPlayers() {
    return select(trackedGitHubPlayers).get();
  }

  Future<void> upsertGitHubPlayer(TrackedGitHubPlayersCompanion player) {
    return into(trackedGitHubPlayers).insertOnConflictUpdate(player);
  }

  Future<void> deleteGitHubPlayerByUsername(String username) {
    return (delete(trackedGitHubPlayers)
          ..where((t) => t.username.lower().equals(username.toLowerCase())))
        .go();
  }

  // --- Historical Snapshots ---
  Future<void> upsertDailySnapshot(HistoricalSnapshotsCompanion snap) async {
    final existing = await (select(historicalSnapshots)
          ..where((t) =>
              t.platform.equals(snap.platform.value) &
              t.username.lower().equals(snap.username.value.toLowerCase()) &
              t.snapshotDate.equals(snap.snapshotDate.value)))
        .getSingleOrNull();
    if (existing != null) {
      await (update(historicalSnapshots)
            ..where((t) => t.id.equals(existing.id)))
          .write(snap);
    } else {
      await into(historicalSnapshots).insert(snap);
    }
  }

  Future<List<HistoricalSnapshot>> getSnapshotsForUser({
    required String platform,
    required String username,
    int limit = 365,
  }) {
    return (select(historicalSnapshots)
          ..where((t) =>
              t.platform.equals(platform) &
              t.username.lower().equals(username.toLowerCase()))
          ..orderBy([(t) => OrderingTerm.asc(t.snapshotDate)])
          ..limit(limit))
        .get();
  }

  Future<List<HistoricalSnapshot>> getSnapshotsForPlatform({
    required String platform,
  }) {
    return (select(historicalSnapshots)
          ..where((t) => t.platform.equals(platform))
          ..orderBy([(t) => OrderingTerm.asc(t.snapshotDate)]))
        .get();
  }

  // --- Announcements Cache ---
  Future<List<CachedAnnouncement>> getCachedAnnouncements() {
    return (select(cachedAnnouncements)
          ..orderBy([(t) => OrderingTerm.desc(t.publishedAt)]))
        .get();
  }

  Future<void> upsertAnnouncement(CachedAnnouncementsCompanion item) {
    return into(cachedAnnouncements).insertOnConflictUpdate(item);
  }

  Future<void> replaceAnnouncements(
    List<CachedAnnouncementsCompanion> items,
  ) async {
    await transaction(() async {
      await delete(cachedAnnouncements).go();
      for (final item in items) {
        await into(cachedAnnouncements).insert(item);
      }
    });
  }

  Future<void> markAnnouncementRead(String id) {
    return (update(cachedAnnouncements)..where((t) => t.id.equals(id)))
        .write(const CachedAnnouncementsCompanion(isRead: Value(true)));
  }

  // --- Installation Info ---
  Future<InstallationInfo?> getInstallationInfo() {
    return (select(installationInfos)..where((t) => t.id.equals(1)))
        .getSingleOrNull();
  }

  Future<void> upsertInstallationInfo(InstallationInfosCompanion info) {
    return into(installationInfos).insertOnConflictUpdate(info);
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'code_clash.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
