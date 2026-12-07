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

@DriftDatabase(tables: [ArenaConfigs, TrackedPlayers, ActivityLogs])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  factory AppDatabase.inMemory() => AppDatabase.forTesting(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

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
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'code_clash.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
