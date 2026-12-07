// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ArenaConfigsTable extends ArenaConfigs
    with TableInfo<$ArenaConfigsTable, ArenaConfig> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArenaConfigsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
    'onboarding_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _currentUsernameMeta = const VerificationMeta(
    'currentUsername',
  );
  @override
  late final GeneratedColumn<String> currentUsername = GeneratedColumn<String>(
    'current_username',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncAtMeta = const VerificationMeta(
    'lastSyncAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncAt = GeneratedColumn<DateTime>(
    'last_sync_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncErrorMeta = const VerificationMeta(
    'lastSyncError',
  );
  @override
  late final GeneratedColumn<String> lastSyncError = GeneratedColumn<String>(
    'last_sync_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    onboardingCompleted,
    currentUsername,
    lastSyncAt,
    lastSyncError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'arena_configs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArenaConfig> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
        _onboardingCompletedMeta,
        onboardingCompleted.isAcceptableOrUnknown(
          data['onboarding_completed']!,
          _onboardingCompletedMeta,
        ),
      );
    }
    if (data.containsKey('current_username')) {
      context.handle(
        _currentUsernameMeta,
        currentUsername.isAcceptableOrUnknown(
          data['current_username']!,
          _currentUsernameMeta,
        ),
      );
    }
    if (data.containsKey('last_sync_at')) {
      context.handle(
        _lastSyncAtMeta,
        lastSyncAt.isAcceptableOrUnknown(
          data['last_sync_at']!,
          _lastSyncAtMeta,
        ),
      );
    }
    if (data.containsKey('last_sync_error')) {
      context.handle(
        _lastSyncErrorMeta,
        lastSyncError.isAcceptableOrUnknown(
          data['last_sync_error']!,
          _lastSyncErrorMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ArenaConfig map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArenaConfig(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      onboardingCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_completed'],
      )!,
      currentUsername: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_username'],
      ),
      lastSyncAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_sync_at'],
      ),
      lastSyncError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_sync_error'],
      ),
    );
  }

  @override
  $ArenaConfigsTable createAlias(String alias) {
    return $ArenaConfigsTable(attachedDatabase, alias);
  }
}

class ArenaConfig extends DataClass implements Insertable<ArenaConfig> {
  final int id;
  final bool onboardingCompleted;
  final String? currentUsername;
  final DateTime? lastSyncAt;
  final String? lastSyncError;
  const ArenaConfig({
    required this.id,
    required this.onboardingCompleted,
    this.currentUsername,
    this.lastSyncAt,
    this.lastSyncError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    if (!nullToAbsent || currentUsername != null) {
      map['current_username'] = Variable<String>(currentUsername);
    }
    if (!nullToAbsent || lastSyncAt != null) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt);
    }
    if (!nullToAbsent || lastSyncError != null) {
      map['last_sync_error'] = Variable<String>(lastSyncError);
    }
    return map;
  }

  ArenaConfigsCompanion toCompanion(bool nullToAbsent) {
    return ArenaConfigsCompanion(
      id: Value(id),
      onboardingCompleted: Value(onboardingCompleted),
      currentUsername: currentUsername == null && nullToAbsent
          ? const Value.absent()
          : Value(currentUsername),
      lastSyncAt: lastSyncAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncAt),
      lastSyncError: lastSyncError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncError),
    );
  }

  factory ArenaConfig.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArenaConfig(
      id: serializer.fromJson<int>(json['id']),
      onboardingCompleted: serializer.fromJson<bool>(
        json['onboardingCompleted'],
      ),
      currentUsername: serializer.fromJson<String?>(json['currentUsername']),
      lastSyncAt: serializer.fromJson<DateTime?>(json['lastSyncAt']),
      lastSyncError: serializer.fromJson<String?>(json['lastSyncError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'currentUsername': serializer.toJson<String?>(currentUsername),
      'lastSyncAt': serializer.toJson<DateTime?>(lastSyncAt),
      'lastSyncError': serializer.toJson<String?>(lastSyncError),
    };
  }

  ArenaConfig copyWith({
    int? id,
    bool? onboardingCompleted,
    Value<String?> currentUsername = const Value.absent(),
    Value<DateTime?> lastSyncAt = const Value.absent(),
    Value<String?> lastSyncError = const Value.absent(),
  }) => ArenaConfig(
    id: id ?? this.id,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    currentUsername: currentUsername.present
        ? currentUsername.value
        : this.currentUsername,
    lastSyncAt: lastSyncAt.present ? lastSyncAt.value : this.lastSyncAt,
    lastSyncError: lastSyncError.present
        ? lastSyncError.value
        : this.lastSyncError,
  );
  ArenaConfig copyWithCompanion(ArenaConfigsCompanion data) {
    return ArenaConfig(
      id: data.id.present ? data.id.value : this.id,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      currentUsername: data.currentUsername.present
          ? data.currentUsername.value
          : this.currentUsername,
      lastSyncAt: data.lastSyncAt.present
          ? data.lastSyncAt.value
          : this.lastSyncAt,
      lastSyncError: data.lastSyncError.present
          ? data.lastSyncError.value
          : this.lastSyncError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArenaConfig(')
          ..write('id: $id, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('currentUsername: $currentUsername, ')
          ..write('lastSyncAt: $lastSyncAt, ')
          ..write('lastSyncError: $lastSyncError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    onboardingCompleted,
    currentUsername,
    lastSyncAt,
    lastSyncError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArenaConfig &&
          other.id == this.id &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.currentUsername == this.currentUsername &&
          other.lastSyncAt == this.lastSyncAt &&
          other.lastSyncError == this.lastSyncError);
}

class ArenaConfigsCompanion extends UpdateCompanion<ArenaConfig> {
  final Value<int> id;
  final Value<bool> onboardingCompleted;
  final Value<String?> currentUsername;
  final Value<DateTime?> lastSyncAt;
  final Value<String?> lastSyncError;
  const ArenaConfigsCompanion({
    this.id = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.currentUsername = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
    this.lastSyncError = const Value.absent(),
  });
  ArenaConfigsCompanion.insert({
    this.id = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.currentUsername = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
    this.lastSyncError = const Value.absent(),
  });
  static Insertable<ArenaConfig> custom({
    Expression<int>? id,
    Expression<bool>? onboardingCompleted,
    Expression<String>? currentUsername,
    Expression<DateTime>? lastSyncAt,
    Expression<String>? lastSyncError,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
      if (currentUsername != null) 'current_username': currentUsername,
      if (lastSyncAt != null) 'last_sync_at': lastSyncAt,
      if (lastSyncError != null) 'last_sync_error': lastSyncError,
    });
  }

  ArenaConfigsCompanion copyWith({
    Value<int>? id,
    Value<bool>? onboardingCompleted,
    Value<String?>? currentUsername,
    Value<DateTime?>? lastSyncAt,
    Value<String?>? lastSyncError,
  }) {
    return ArenaConfigsCompanion(
      id: id ?? this.id,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      currentUsername: currentUsername ?? this.currentUsername,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      lastSyncError: lastSyncError ?? this.lastSyncError,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (currentUsername.present) {
      map['current_username'] = Variable<String>(currentUsername.value);
    }
    if (lastSyncAt.present) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt.value);
    }
    if (lastSyncError.present) {
      map['last_sync_error'] = Variable<String>(lastSyncError.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArenaConfigsCompanion(')
          ..write('id: $id, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('currentUsername: $currentUsername, ')
          ..write('lastSyncAt: $lastSyncAt, ')
          ..write('lastSyncError: $lastSyncError')
          ..write(')'))
        .toString();
  }
}

class $TrackedPlayersTable extends TrackedPlayers
    with TableInfo<$TrackedPlayersTable, TrackedPlayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackedPlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCurrentUserMeta = const VerificationMeta(
    'isCurrentUser',
  );
  @override
  late final GeneratedColumn<bool> isCurrentUser = GeneratedColumn<bool>(
    'is_current_user',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_current_user" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarUrlMeta = const VerificationMeta(
    'avatarUrl',
  );
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
    'avatar_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _globalRankingMeta = const VerificationMeta(
    'globalRanking',
  );
  @override
  late final GeneratedColumn<int> globalRanking = GeneratedColumn<int>(
    'global_ranking',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _easySolvedMeta = const VerificationMeta(
    'easySolved',
  );
  @override
  late final GeneratedColumn<int> easySolved = GeneratedColumn<int>(
    'easy_solved',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _mediumSolvedMeta = const VerificationMeta(
    'mediumSolved',
  );
  @override
  late final GeneratedColumn<int> mediumSolved = GeneratedColumn<int>(
    'medium_solved',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hardSolvedMeta = const VerificationMeta(
    'hardSolved',
  );
  @override
  late final GeneratedColumn<int> hardSolved = GeneratedColumn<int>(
    'hard_solved',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalSolvedMeta = const VerificationMeta(
    'totalSolved',
  );
  @override
  late final GeneratedColumn<int> totalSolved = GeneratedColumn<int>(
    'total_solved',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalSubmissionsMeta = const VerificationMeta(
    'totalSubmissions',
  );
  @override
  late final GeneratedColumn<int> totalSubmissions = GeneratedColumn<int>(
    'total_submissions',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _streakDaysMeta = const VerificationMeta(
    'streakDays',
  );
  @override
  late final GeneratedColumn<int> streakDays = GeneratedColumn<int>(
    'streak_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalActiveDaysMeta = const VerificationMeta(
    'totalActiveDays',
  );
  @override
  late final GeneratedColumn<int> totalActiveDays = GeneratedColumn<int>(
    'total_active_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _submissionCalendarJsonMeta =
      const VerificationMeta('submissionCalendarJson');
  @override
  late final GeneratedColumn<String> submissionCalendarJson =
      GeneratedColumn<String>(
        'submission_calendar_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _recentSubmissionsJsonMeta =
      const VerificationMeta('recentSubmissionsJson');
  @override
  late final GeneratedColumn<String> recentSubmissionsJson =
      GeneratedColumn<String>(
        'recent_submissions_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentRankMeta = const VerificationMeta(
    'currentRank',
  );
  @override
  late final GeneratedColumn<int> currentRank = GeneratedColumn<int>(
    'current_rank',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previousRankMeta = const VerificationMeta(
    'previousRank',
  );
  @override
  late final GeneratedColumn<int> previousRank = GeneratedColumn<int>(
    'previous_rank',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isTiedMeta = const VerificationMeta('isTied');
  @override
  late final GeneratedColumn<bool> isTied = GeneratedColumn<bool>(
    'is_tied',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_tied" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    username,
    isCurrentUser,
    displayName,
    avatarUrl,
    globalRanking,
    easySolved,
    mediumSolved,
    hardSolved,
    totalSolved,
    totalSubmissions,
    streakDays,
    totalActiveDays,
    submissionCalendarJson,
    recentSubmissionsJson,
    lastSyncedAt,
    currentRank,
    previousRank,
    isTied,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracked_players';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackedPlayer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('is_current_user')) {
      context.handle(
        _isCurrentUserMeta,
        isCurrentUser.isAcceptableOrUnknown(
          data['is_current_user']!,
          _isCurrentUserMeta,
        ),
      );
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('avatar_url')) {
      context.handle(
        _avatarUrlMeta,
        avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta),
      );
    }
    if (data.containsKey('global_ranking')) {
      context.handle(
        _globalRankingMeta,
        globalRanking.isAcceptableOrUnknown(
          data['global_ranking']!,
          _globalRankingMeta,
        ),
      );
    }
    if (data.containsKey('easy_solved')) {
      context.handle(
        _easySolvedMeta,
        easySolved.isAcceptableOrUnknown(data['easy_solved']!, _easySolvedMeta),
      );
    }
    if (data.containsKey('medium_solved')) {
      context.handle(
        _mediumSolvedMeta,
        mediumSolved.isAcceptableOrUnknown(
          data['medium_solved']!,
          _mediumSolvedMeta,
        ),
      );
    }
    if (data.containsKey('hard_solved')) {
      context.handle(
        _hardSolvedMeta,
        hardSolved.isAcceptableOrUnknown(data['hard_solved']!, _hardSolvedMeta),
      );
    }
    if (data.containsKey('total_solved')) {
      context.handle(
        _totalSolvedMeta,
        totalSolved.isAcceptableOrUnknown(
          data['total_solved']!,
          _totalSolvedMeta,
        ),
      );
    }
    if (data.containsKey('total_submissions')) {
      context.handle(
        _totalSubmissionsMeta,
        totalSubmissions.isAcceptableOrUnknown(
          data['total_submissions']!,
          _totalSubmissionsMeta,
        ),
      );
    }
    if (data.containsKey('streak_days')) {
      context.handle(
        _streakDaysMeta,
        streakDays.isAcceptableOrUnknown(data['streak_days']!, _streakDaysMeta),
      );
    }
    if (data.containsKey('total_active_days')) {
      context.handle(
        _totalActiveDaysMeta,
        totalActiveDays.isAcceptableOrUnknown(
          data['total_active_days']!,
          _totalActiveDaysMeta,
        ),
      );
    }
    if (data.containsKey('submission_calendar_json')) {
      context.handle(
        _submissionCalendarJsonMeta,
        submissionCalendarJson.isAcceptableOrUnknown(
          data['submission_calendar_json']!,
          _submissionCalendarJsonMeta,
        ),
      );
    }
    if (data.containsKey('recent_submissions_json')) {
      context.handle(
        _recentSubmissionsJsonMeta,
        recentSubmissionsJson.isAcceptableOrUnknown(
          data['recent_submissions_json']!,
          _recentSubmissionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    if (data.containsKey('current_rank')) {
      context.handle(
        _currentRankMeta,
        currentRank.isAcceptableOrUnknown(
          data['current_rank']!,
          _currentRankMeta,
        ),
      );
    }
    if (data.containsKey('previous_rank')) {
      context.handle(
        _previousRankMeta,
        previousRank.isAcceptableOrUnknown(
          data['previous_rank']!,
          _previousRankMeta,
        ),
      );
    }
    if (data.containsKey('is_tied')) {
      context.handle(
        _isTiedMeta,
        isTied.isAcceptableOrUnknown(data['is_tied']!, _isTiedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {username};
  @override
  TrackedPlayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackedPlayer(
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      isCurrentUser: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_current_user'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      avatarUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_url'],
      ),
      globalRanking: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}global_ranking'],
      ),
      easySolved: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}easy_solved'],
      )!,
      mediumSolved: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}medium_solved'],
      )!,
      hardSolved: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hard_solved'],
      )!,
      totalSolved: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_solved'],
      )!,
      totalSubmissions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_submissions'],
      ),
      streakDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_days'],
      ),
      totalActiveDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_active_days'],
      ),
      submissionCalendarJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}submission_calendar_json'],
      ),
      recentSubmissionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recent_submissions_json'],
      ),
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      ),
      currentRank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_rank'],
      ),
      previousRank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_rank'],
      ),
      isTied: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_tied'],
      )!,
    );
  }

  @override
  $TrackedPlayersTable createAlias(String alias) {
    return $TrackedPlayersTable(attachedDatabase, alias);
  }
}

class TrackedPlayer extends DataClass implements Insertable<TrackedPlayer> {
  final String username;
  final bool isCurrentUser;
  final String? displayName;
  final String? avatarUrl;
  final int? globalRanking;
  final int easySolved;
  final int mediumSolved;
  final int hardSolved;
  final int totalSolved;
  final int? totalSubmissions;
  final int? streakDays;
  final int? totalActiveDays;
  final String? submissionCalendarJson;
  final String? recentSubmissionsJson;
  final DateTime? lastSyncedAt;
  final int? currentRank;
  final int? previousRank;
  final bool isTied;
  const TrackedPlayer({
    required this.username,
    required this.isCurrentUser,
    this.displayName,
    this.avatarUrl,
    this.globalRanking,
    required this.easySolved,
    required this.mediumSolved,
    required this.hardSolved,
    required this.totalSolved,
    this.totalSubmissions,
    this.streakDays,
    this.totalActiveDays,
    this.submissionCalendarJson,
    this.recentSubmissionsJson,
    this.lastSyncedAt,
    this.currentRank,
    this.previousRank,
    required this.isTied,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['username'] = Variable<String>(username);
    map['is_current_user'] = Variable<bool>(isCurrentUser);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    if (!nullToAbsent || globalRanking != null) {
      map['global_ranking'] = Variable<int>(globalRanking);
    }
    map['easy_solved'] = Variable<int>(easySolved);
    map['medium_solved'] = Variable<int>(mediumSolved);
    map['hard_solved'] = Variable<int>(hardSolved);
    map['total_solved'] = Variable<int>(totalSolved);
    if (!nullToAbsent || totalSubmissions != null) {
      map['total_submissions'] = Variable<int>(totalSubmissions);
    }
    if (!nullToAbsent || streakDays != null) {
      map['streak_days'] = Variable<int>(streakDays);
    }
    if (!nullToAbsent || totalActiveDays != null) {
      map['total_active_days'] = Variable<int>(totalActiveDays);
    }
    if (!nullToAbsent || submissionCalendarJson != null) {
      map['submission_calendar_json'] = Variable<String>(
        submissionCalendarJson,
      );
    }
    if (!nullToAbsent || recentSubmissionsJson != null) {
      map['recent_submissions_json'] = Variable<String>(recentSubmissionsJson);
    }
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    if (!nullToAbsent || currentRank != null) {
      map['current_rank'] = Variable<int>(currentRank);
    }
    if (!nullToAbsent || previousRank != null) {
      map['previous_rank'] = Variable<int>(previousRank);
    }
    map['is_tied'] = Variable<bool>(isTied);
    return map;
  }

  TrackedPlayersCompanion toCompanion(bool nullToAbsent) {
    return TrackedPlayersCompanion(
      username: Value(username),
      isCurrentUser: Value(isCurrentUser),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
      globalRanking: globalRanking == null && nullToAbsent
          ? const Value.absent()
          : Value(globalRanking),
      easySolved: Value(easySolved),
      mediumSolved: Value(mediumSolved),
      hardSolved: Value(hardSolved),
      totalSolved: Value(totalSolved),
      totalSubmissions: totalSubmissions == null && nullToAbsent
          ? const Value.absent()
          : Value(totalSubmissions),
      streakDays: streakDays == null && nullToAbsent
          ? const Value.absent()
          : Value(streakDays),
      totalActiveDays: totalActiveDays == null && nullToAbsent
          ? const Value.absent()
          : Value(totalActiveDays),
      submissionCalendarJson: submissionCalendarJson == null && nullToAbsent
          ? const Value.absent()
          : Value(submissionCalendarJson),
      recentSubmissionsJson: recentSubmissionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(recentSubmissionsJson),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      currentRank: currentRank == null && nullToAbsent
          ? const Value.absent()
          : Value(currentRank),
      previousRank: previousRank == null && nullToAbsent
          ? const Value.absent()
          : Value(previousRank),
      isTied: Value(isTied),
    );
  }

  factory TrackedPlayer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackedPlayer(
      username: serializer.fromJson<String>(json['username']),
      isCurrentUser: serializer.fromJson<bool>(json['isCurrentUser']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      globalRanking: serializer.fromJson<int?>(json['globalRanking']),
      easySolved: serializer.fromJson<int>(json['easySolved']),
      mediumSolved: serializer.fromJson<int>(json['mediumSolved']),
      hardSolved: serializer.fromJson<int>(json['hardSolved']),
      totalSolved: serializer.fromJson<int>(json['totalSolved']),
      totalSubmissions: serializer.fromJson<int?>(json['totalSubmissions']),
      streakDays: serializer.fromJson<int?>(json['streakDays']),
      totalActiveDays: serializer.fromJson<int?>(json['totalActiveDays']),
      submissionCalendarJson: serializer.fromJson<String?>(
        json['submissionCalendarJson'],
      ),
      recentSubmissionsJson: serializer.fromJson<String?>(
        json['recentSubmissionsJson'],
      ),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
      currentRank: serializer.fromJson<int?>(json['currentRank']),
      previousRank: serializer.fromJson<int?>(json['previousRank']),
      isTied: serializer.fromJson<bool>(json['isTied']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'username': serializer.toJson<String>(username),
      'isCurrentUser': serializer.toJson<bool>(isCurrentUser),
      'displayName': serializer.toJson<String?>(displayName),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
      'globalRanking': serializer.toJson<int?>(globalRanking),
      'easySolved': serializer.toJson<int>(easySolved),
      'mediumSolved': serializer.toJson<int>(mediumSolved),
      'hardSolved': serializer.toJson<int>(hardSolved),
      'totalSolved': serializer.toJson<int>(totalSolved),
      'totalSubmissions': serializer.toJson<int?>(totalSubmissions),
      'streakDays': serializer.toJson<int?>(streakDays),
      'totalActiveDays': serializer.toJson<int?>(totalActiveDays),
      'submissionCalendarJson': serializer.toJson<String?>(
        submissionCalendarJson,
      ),
      'recentSubmissionsJson': serializer.toJson<String?>(
        recentSubmissionsJson,
      ),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
      'currentRank': serializer.toJson<int?>(currentRank),
      'previousRank': serializer.toJson<int?>(previousRank),
      'isTied': serializer.toJson<bool>(isTied),
    };
  }

  TrackedPlayer copyWith({
    String? username,
    bool? isCurrentUser,
    Value<String?> displayName = const Value.absent(),
    Value<String?> avatarUrl = const Value.absent(),
    Value<int?> globalRanking = const Value.absent(),
    int? easySolved,
    int? mediumSolved,
    int? hardSolved,
    int? totalSolved,
    Value<int?> totalSubmissions = const Value.absent(),
    Value<int?> streakDays = const Value.absent(),
    Value<int?> totalActiveDays = const Value.absent(),
    Value<String?> submissionCalendarJson = const Value.absent(),
    Value<String?> recentSubmissionsJson = const Value.absent(),
    Value<DateTime?> lastSyncedAt = const Value.absent(),
    Value<int?> currentRank = const Value.absent(),
    Value<int?> previousRank = const Value.absent(),
    bool? isTied,
  }) => TrackedPlayer(
    username: username ?? this.username,
    isCurrentUser: isCurrentUser ?? this.isCurrentUser,
    displayName: displayName.present ? displayName.value : this.displayName,
    avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
    globalRanking: globalRanking.present
        ? globalRanking.value
        : this.globalRanking,
    easySolved: easySolved ?? this.easySolved,
    mediumSolved: mediumSolved ?? this.mediumSolved,
    hardSolved: hardSolved ?? this.hardSolved,
    totalSolved: totalSolved ?? this.totalSolved,
    totalSubmissions: totalSubmissions.present
        ? totalSubmissions.value
        : this.totalSubmissions,
    streakDays: streakDays.present ? streakDays.value : this.streakDays,
    totalActiveDays: totalActiveDays.present
        ? totalActiveDays.value
        : this.totalActiveDays,
    submissionCalendarJson: submissionCalendarJson.present
        ? submissionCalendarJson.value
        : this.submissionCalendarJson,
    recentSubmissionsJson: recentSubmissionsJson.present
        ? recentSubmissionsJson.value
        : this.recentSubmissionsJson,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
    currentRank: currentRank.present ? currentRank.value : this.currentRank,
    previousRank: previousRank.present ? previousRank.value : this.previousRank,
    isTied: isTied ?? this.isTied,
  );
  TrackedPlayer copyWithCompanion(TrackedPlayersCompanion data) {
    return TrackedPlayer(
      username: data.username.present ? data.username.value : this.username,
      isCurrentUser: data.isCurrentUser.present
          ? data.isCurrentUser.value
          : this.isCurrentUser,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      globalRanking: data.globalRanking.present
          ? data.globalRanking.value
          : this.globalRanking,
      easySolved: data.easySolved.present
          ? data.easySolved.value
          : this.easySolved,
      mediumSolved: data.mediumSolved.present
          ? data.mediumSolved.value
          : this.mediumSolved,
      hardSolved: data.hardSolved.present
          ? data.hardSolved.value
          : this.hardSolved,
      totalSolved: data.totalSolved.present
          ? data.totalSolved.value
          : this.totalSolved,
      totalSubmissions: data.totalSubmissions.present
          ? data.totalSubmissions.value
          : this.totalSubmissions,
      streakDays: data.streakDays.present
          ? data.streakDays.value
          : this.streakDays,
      totalActiveDays: data.totalActiveDays.present
          ? data.totalActiveDays.value
          : this.totalActiveDays,
      submissionCalendarJson: data.submissionCalendarJson.present
          ? data.submissionCalendarJson.value
          : this.submissionCalendarJson,
      recentSubmissionsJson: data.recentSubmissionsJson.present
          ? data.recentSubmissionsJson.value
          : this.recentSubmissionsJson,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      currentRank: data.currentRank.present
          ? data.currentRank.value
          : this.currentRank,
      previousRank: data.previousRank.present
          ? data.previousRank.value
          : this.previousRank,
      isTied: data.isTied.present ? data.isTied.value : this.isTied,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackedPlayer(')
          ..write('username: $username, ')
          ..write('isCurrentUser: $isCurrentUser, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('globalRanking: $globalRanking, ')
          ..write('easySolved: $easySolved, ')
          ..write('mediumSolved: $mediumSolved, ')
          ..write('hardSolved: $hardSolved, ')
          ..write('totalSolved: $totalSolved, ')
          ..write('totalSubmissions: $totalSubmissions, ')
          ..write('streakDays: $streakDays, ')
          ..write('totalActiveDays: $totalActiveDays, ')
          ..write('submissionCalendarJson: $submissionCalendarJson, ')
          ..write('recentSubmissionsJson: $recentSubmissionsJson, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('currentRank: $currentRank, ')
          ..write('previousRank: $previousRank, ')
          ..write('isTied: $isTied')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    username,
    isCurrentUser,
    displayName,
    avatarUrl,
    globalRanking,
    easySolved,
    mediumSolved,
    hardSolved,
    totalSolved,
    totalSubmissions,
    streakDays,
    totalActiveDays,
    submissionCalendarJson,
    recentSubmissionsJson,
    lastSyncedAt,
    currentRank,
    previousRank,
    isTied,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackedPlayer &&
          other.username == this.username &&
          other.isCurrentUser == this.isCurrentUser &&
          other.displayName == this.displayName &&
          other.avatarUrl == this.avatarUrl &&
          other.globalRanking == this.globalRanking &&
          other.easySolved == this.easySolved &&
          other.mediumSolved == this.mediumSolved &&
          other.hardSolved == this.hardSolved &&
          other.totalSolved == this.totalSolved &&
          other.totalSubmissions == this.totalSubmissions &&
          other.streakDays == this.streakDays &&
          other.totalActiveDays == this.totalActiveDays &&
          other.submissionCalendarJson == this.submissionCalendarJson &&
          other.recentSubmissionsJson == this.recentSubmissionsJson &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.currentRank == this.currentRank &&
          other.previousRank == this.previousRank &&
          other.isTied == this.isTied);
}

class TrackedPlayersCompanion extends UpdateCompanion<TrackedPlayer> {
  final Value<String> username;
  final Value<bool> isCurrentUser;
  final Value<String?> displayName;
  final Value<String?> avatarUrl;
  final Value<int?> globalRanking;
  final Value<int> easySolved;
  final Value<int> mediumSolved;
  final Value<int> hardSolved;
  final Value<int> totalSolved;
  final Value<int?> totalSubmissions;
  final Value<int?> streakDays;
  final Value<int?> totalActiveDays;
  final Value<String?> submissionCalendarJson;
  final Value<String?> recentSubmissionsJson;
  final Value<DateTime?> lastSyncedAt;
  final Value<int?> currentRank;
  final Value<int?> previousRank;
  final Value<bool> isTied;
  final Value<int> rowid;
  const TrackedPlayersCompanion({
    this.username = const Value.absent(),
    this.isCurrentUser = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.globalRanking = const Value.absent(),
    this.easySolved = const Value.absent(),
    this.mediumSolved = const Value.absent(),
    this.hardSolved = const Value.absent(),
    this.totalSolved = const Value.absent(),
    this.totalSubmissions = const Value.absent(),
    this.streakDays = const Value.absent(),
    this.totalActiveDays = const Value.absent(),
    this.submissionCalendarJson = const Value.absent(),
    this.recentSubmissionsJson = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.currentRank = const Value.absent(),
    this.previousRank = const Value.absent(),
    this.isTied = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackedPlayersCompanion.insert({
    required String username,
    this.isCurrentUser = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.globalRanking = const Value.absent(),
    this.easySolved = const Value.absent(),
    this.mediumSolved = const Value.absent(),
    this.hardSolved = const Value.absent(),
    this.totalSolved = const Value.absent(),
    this.totalSubmissions = const Value.absent(),
    this.streakDays = const Value.absent(),
    this.totalActiveDays = const Value.absent(),
    this.submissionCalendarJson = const Value.absent(),
    this.recentSubmissionsJson = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.currentRank = const Value.absent(),
    this.previousRank = const Value.absent(),
    this.isTied = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : username = Value(username);
  static Insertable<TrackedPlayer> custom({
    Expression<String>? username,
    Expression<bool>? isCurrentUser,
    Expression<String>? displayName,
    Expression<String>? avatarUrl,
    Expression<int>? globalRanking,
    Expression<int>? easySolved,
    Expression<int>? mediumSolved,
    Expression<int>? hardSolved,
    Expression<int>? totalSolved,
    Expression<int>? totalSubmissions,
    Expression<int>? streakDays,
    Expression<int>? totalActiveDays,
    Expression<String>? submissionCalendarJson,
    Expression<String>? recentSubmissionsJson,
    Expression<DateTime>? lastSyncedAt,
    Expression<int>? currentRank,
    Expression<int>? previousRank,
    Expression<bool>? isTied,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (username != null) 'username': username,
      if (isCurrentUser != null) 'is_current_user': isCurrentUser,
      if (displayName != null) 'display_name': displayName,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (globalRanking != null) 'global_ranking': globalRanking,
      if (easySolved != null) 'easy_solved': easySolved,
      if (mediumSolved != null) 'medium_solved': mediumSolved,
      if (hardSolved != null) 'hard_solved': hardSolved,
      if (totalSolved != null) 'total_solved': totalSolved,
      if (totalSubmissions != null) 'total_submissions': totalSubmissions,
      if (streakDays != null) 'streak_days': streakDays,
      if (totalActiveDays != null) 'total_active_days': totalActiveDays,
      if (submissionCalendarJson != null)
        'submission_calendar_json': submissionCalendarJson,
      if (recentSubmissionsJson != null)
        'recent_submissions_json': recentSubmissionsJson,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (currentRank != null) 'current_rank': currentRank,
      if (previousRank != null) 'previous_rank': previousRank,
      if (isTied != null) 'is_tied': isTied,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackedPlayersCompanion copyWith({
    Value<String>? username,
    Value<bool>? isCurrentUser,
    Value<String?>? displayName,
    Value<String?>? avatarUrl,
    Value<int?>? globalRanking,
    Value<int>? easySolved,
    Value<int>? mediumSolved,
    Value<int>? hardSolved,
    Value<int>? totalSolved,
    Value<int?>? totalSubmissions,
    Value<int?>? streakDays,
    Value<int?>? totalActiveDays,
    Value<String?>? submissionCalendarJson,
    Value<String?>? recentSubmissionsJson,
    Value<DateTime?>? lastSyncedAt,
    Value<int?>? currentRank,
    Value<int?>? previousRank,
    Value<bool>? isTied,
    Value<int>? rowid,
  }) {
    return TrackedPlayersCompanion(
      username: username ?? this.username,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      globalRanking: globalRanking ?? this.globalRanking,
      easySolved: easySolved ?? this.easySolved,
      mediumSolved: mediumSolved ?? this.mediumSolved,
      hardSolved: hardSolved ?? this.hardSolved,
      totalSolved: totalSolved ?? this.totalSolved,
      totalSubmissions: totalSubmissions ?? this.totalSubmissions,
      streakDays: streakDays ?? this.streakDays,
      totalActiveDays: totalActiveDays ?? this.totalActiveDays,
      submissionCalendarJson:
          submissionCalendarJson ?? this.submissionCalendarJson,
      recentSubmissionsJson:
          recentSubmissionsJson ?? this.recentSubmissionsJson,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      currentRank: currentRank ?? this.currentRank,
      previousRank: previousRank ?? this.previousRank,
      isTied: isTied ?? this.isTied,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (isCurrentUser.present) {
      map['is_current_user'] = Variable<bool>(isCurrentUser.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (globalRanking.present) {
      map['global_ranking'] = Variable<int>(globalRanking.value);
    }
    if (easySolved.present) {
      map['easy_solved'] = Variable<int>(easySolved.value);
    }
    if (mediumSolved.present) {
      map['medium_solved'] = Variable<int>(mediumSolved.value);
    }
    if (hardSolved.present) {
      map['hard_solved'] = Variable<int>(hardSolved.value);
    }
    if (totalSolved.present) {
      map['total_solved'] = Variable<int>(totalSolved.value);
    }
    if (totalSubmissions.present) {
      map['total_submissions'] = Variable<int>(totalSubmissions.value);
    }
    if (streakDays.present) {
      map['streak_days'] = Variable<int>(streakDays.value);
    }
    if (totalActiveDays.present) {
      map['total_active_days'] = Variable<int>(totalActiveDays.value);
    }
    if (submissionCalendarJson.present) {
      map['submission_calendar_json'] = Variable<String>(
        submissionCalendarJson.value,
      );
    }
    if (recentSubmissionsJson.present) {
      map['recent_submissions_json'] = Variable<String>(
        recentSubmissionsJson.value,
      );
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (currentRank.present) {
      map['current_rank'] = Variable<int>(currentRank.value);
    }
    if (previousRank.present) {
      map['previous_rank'] = Variable<int>(previousRank.value);
    }
    if (isTied.present) {
      map['is_tied'] = Variable<bool>(isTied.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackedPlayersCompanion(')
          ..write('username: $username, ')
          ..write('isCurrentUser: $isCurrentUser, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('globalRanking: $globalRanking, ')
          ..write('easySolved: $easySolved, ')
          ..write('mediumSolved: $mediumSolved, ')
          ..write('hardSolved: $hardSolved, ')
          ..write('totalSolved: $totalSolved, ')
          ..write('totalSubmissions: $totalSubmissions, ')
          ..write('streakDays: $streakDays, ')
          ..write('totalActiveDays: $totalActiveDays, ')
          ..write('submissionCalendarJson: $submissionCalendarJson, ')
          ..write('recentSubmissionsJson: $recentSubmissionsJson, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('currentRank: $currentRank, ')
          ..write('previousRank: $previousRank, ')
          ..write('isTied: $isTied, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ActivityLogsTable extends ActivityLogs
    with TableInfo<$ActivityLogsTable, ActivityLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivityLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtitleMeta = const VerificationMeta(
    'subtitle',
  );
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>(
    'subtitle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accentTagMeta = const VerificationMeta(
    'accentTag',
  );
  @override
  late final GeneratedColumn<String> accentTag = GeneratedColumn<String>(
    'accent_tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rankDeltaMeta = const VerificationMeta(
    'rankDelta',
  );
  @override
  late final GeneratedColumn<int> rankDelta = GeneratedColumn<int>(
    'rank_delta',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventType,
    username,
    title,
    subtitle,
    accentTag,
    timestamp,
    rankDelta,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activity_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('subtitle')) {
      context.handle(
        _subtitleMeta,
        subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta),
      );
    } else if (isInserting) {
      context.missing(_subtitleMeta);
    }
    if (data.containsKey('accent_tag')) {
      context.handle(
        _accentTagMeta,
        accentTag.isAcceptableOrUnknown(data['accent_tag']!, _accentTagMeta),
      );
    } else if (isInserting) {
      context.missing(_accentTagMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('rank_delta')) {
      context.handle(
        _rankDeltaMeta,
        rankDelta.isAcceptableOrUnknown(data['rank_delta']!, _rankDeltaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      subtitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtitle'],
      )!,
      accentTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accent_tag'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      rankDelta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank_delta'],
      ),
    );
  }

  @override
  $ActivityLogsTable createAlias(String alias) {
    return $ActivityLogsTable(attachedDatabase, alias);
  }
}

class ActivityLog extends DataClass implements Insertable<ActivityLog> {
  final int id;
  final String eventType;
  final String username;
  final String title;
  final String subtitle;
  final String accentTag;
  final DateTime timestamp;
  final int? rankDelta;
  const ActivityLog({
    required this.id,
    required this.eventType,
    required this.username,
    required this.title,
    required this.subtitle,
    required this.accentTag,
    required this.timestamp,
    this.rankDelta,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['event_type'] = Variable<String>(eventType);
    map['username'] = Variable<String>(username);
    map['title'] = Variable<String>(title);
    map['subtitle'] = Variable<String>(subtitle);
    map['accent_tag'] = Variable<String>(accentTag);
    map['timestamp'] = Variable<DateTime>(timestamp);
    if (!nullToAbsent || rankDelta != null) {
      map['rank_delta'] = Variable<int>(rankDelta);
    }
    return map;
  }

  ActivityLogsCompanion toCompanion(bool nullToAbsent) {
    return ActivityLogsCompanion(
      id: Value(id),
      eventType: Value(eventType),
      username: Value(username),
      title: Value(title),
      subtitle: Value(subtitle),
      accentTag: Value(accentTag),
      timestamp: Value(timestamp),
      rankDelta: rankDelta == null && nullToAbsent
          ? const Value.absent()
          : Value(rankDelta),
    );
  }

  factory ActivityLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityLog(
      id: serializer.fromJson<int>(json['id']),
      eventType: serializer.fromJson<String>(json['eventType']),
      username: serializer.fromJson<String>(json['username']),
      title: serializer.fromJson<String>(json['title']),
      subtitle: serializer.fromJson<String>(json['subtitle']),
      accentTag: serializer.fromJson<String>(json['accentTag']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      rankDelta: serializer.fromJson<int?>(json['rankDelta']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'eventType': serializer.toJson<String>(eventType),
      'username': serializer.toJson<String>(username),
      'title': serializer.toJson<String>(title),
      'subtitle': serializer.toJson<String>(subtitle),
      'accentTag': serializer.toJson<String>(accentTag),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'rankDelta': serializer.toJson<int?>(rankDelta),
    };
  }

  ActivityLog copyWith({
    int? id,
    String? eventType,
    String? username,
    String? title,
    String? subtitle,
    String? accentTag,
    DateTime? timestamp,
    Value<int?> rankDelta = const Value.absent(),
  }) => ActivityLog(
    id: id ?? this.id,
    eventType: eventType ?? this.eventType,
    username: username ?? this.username,
    title: title ?? this.title,
    subtitle: subtitle ?? this.subtitle,
    accentTag: accentTag ?? this.accentTag,
    timestamp: timestamp ?? this.timestamp,
    rankDelta: rankDelta.present ? rankDelta.value : this.rankDelta,
  );
  ActivityLog copyWithCompanion(ActivityLogsCompanion data) {
    return ActivityLog(
      id: data.id.present ? data.id.value : this.id,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      username: data.username.present ? data.username.value : this.username,
      title: data.title.present ? data.title.value : this.title,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
      accentTag: data.accentTag.present ? data.accentTag.value : this.accentTag,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      rankDelta: data.rankDelta.present ? data.rankDelta.value : this.rankDelta,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityLog(')
          ..write('id: $id, ')
          ..write('eventType: $eventType, ')
          ..write('username: $username, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('accentTag: $accentTag, ')
          ..write('timestamp: $timestamp, ')
          ..write('rankDelta: $rankDelta')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    eventType,
    username,
    title,
    subtitle,
    accentTag,
    timestamp,
    rankDelta,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityLog &&
          other.id == this.id &&
          other.eventType == this.eventType &&
          other.username == this.username &&
          other.title == this.title &&
          other.subtitle == this.subtitle &&
          other.accentTag == this.accentTag &&
          other.timestamp == this.timestamp &&
          other.rankDelta == this.rankDelta);
}

class ActivityLogsCompanion extends UpdateCompanion<ActivityLog> {
  final Value<int> id;
  final Value<String> eventType;
  final Value<String> username;
  final Value<String> title;
  final Value<String> subtitle;
  final Value<String> accentTag;
  final Value<DateTime> timestamp;
  final Value<int?> rankDelta;
  const ActivityLogsCompanion({
    this.id = const Value.absent(),
    this.eventType = const Value.absent(),
    this.username = const Value.absent(),
    this.title = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.accentTag = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.rankDelta = const Value.absent(),
  });
  ActivityLogsCompanion.insert({
    this.id = const Value.absent(),
    required String eventType,
    required String username,
    required String title,
    required String subtitle,
    required String accentTag,
    required DateTime timestamp,
    this.rankDelta = const Value.absent(),
  }) : eventType = Value(eventType),
       username = Value(username),
       title = Value(title),
       subtitle = Value(subtitle),
       accentTag = Value(accentTag),
       timestamp = Value(timestamp);
  static Insertable<ActivityLog> custom({
    Expression<int>? id,
    Expression<String>? eventType,
    Expression<String>? username,
    Expression<String>? title,
    Expression<String>? subtitle,
    Expression<String>? accentTag,
    Expression<DateTime>? timestamp,
    Expression<int>? rankDelta,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventType != null) 'event_type': eventType,
      if (username != null) 'username': username,
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (accentTag != null) 'accent_tag': accentTag,
      if (timestamp != null) 'timestamp': timestamp,
      if (rankDelta != null) 'rank_delta': rankDelta,
    });
  }

  ActivityLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? eventType,
    Value<String>? username,
    Value<String>? title,
    Value<String>? subtitle,
    Value<String>? accentTag,
    Value<DateTime>? timestamp,
    Value<int?>? rankDelta,
  }) {
    return ActivityLogsCompanion(
      id: id ?? this.id,
      eventType: eventType ?? this.eventType,
      username: username ?? this.username,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      accentTag: accentTag ?? this.accentTag,
      timestamp: timestamp ?? this.timestamp,
      rankDelta: rankDelta ?? this.rankDelta,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (accentTag.present) {
      map['accent_tag'] = Variable<String>(accentTag.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (rankDelta.present) {
      map['rank_delta'] = Variable<int>(rankDelta.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivityLogsCompanion(')
          ..write('id: $id, ')
          ..write('eventType: $eventType, ')
          ..write('username: $username, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('accentTag: $accentTag, ')
          ..write('timestamp: $timestamp, ')
          ..write('rankDelta: $rankDelta')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ArenaConfigsTable arenaConfigs = $ArenaConfigsTable(this);
  late final $TrackedPlayersTable trackedPlayers = $TrackedPlayersTable(this);
  late final $ActivityLogsTable activityLogs = $ActivityLogsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    arenaConfigs,
    trackedPlayers,
    activityLogs,
  ];
}

typedef $$ArenaConfigsTableCreateCompanionBuilder =
    ArenaConfigsCompanion Function({
      Value<int> id,
      Value<bool> onboardingCompleted,
      Value<String?> currentUsername,
      Value<DateTime?> lastSyncAt,
      Value<String?> lastSyncError,
    });
typedef $$ArenaConfigsTableUpdateCompanionBuilder =
    ArenaConfigsCompanion Function({
      Value<int> id,
      Value<bool> onboardingCompleted,
      Value<String?> currentUsername,
      Value<DateTime?> lastSyncAt,
      Value<String?> lastSyncError,
    });

class $$ArenaConfigsTableFilterComposer
    extends Composer<_$AppDatabase, $ArenaConfigsTable> {
  $$ArenaConfigsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentUsername => $composableBuilder(
    column: $table.currentUsername,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastSyncError => $composableBuilder(
    column: $table.lastSyncError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ArenaConfigsTableOrderingComposer
    extends Composer<_$AppDatabase, $ArenaConfigsTable> {
  $$ArenaConfigsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentUsername => $composableBuilder(
    column: $table.currentUsername,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSyncError => $composableBuilder(
    column: $table.lastSyncError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ArenaConfigsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArenaConfigsTable> {
  $$ArenaConfigsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currentUsername => $composableBuilder(
    column: $table.currentUsername,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastSyncError => $composableBuilder(
    column: $table.lastSyncError,
    builder: (column) => column,
  );
}

class $$ArenaConfigsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArenaConfigsTable,
          ArenaConfig,
          $$ArenaConfigsTableFilterComposer,
          $$ArenaConfigsTableOrderingComposer,
          $$ArenaConfigsTableAnnotationComposer,
          $$ArenaConfigsTableCreateCompanionBuilder,
          $$ArenaConfigsTableUpdateCompanionBuilder,
          (
            ArenaConfig,
            BaseReferences<_$AppDatabase, $ArenaConfigsTable, ArenaConfig>,
          ),
          ArenaConfig,
          PrefetchHooks Function()
        > {
  $$ArenaConfigsTableTableManager(_$AppDatabase db, $ArenaConfigsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArenaConfigsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArenaConfigsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArenaConfigsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<String?> currentUsername = const Value.absent(),
                Value<DateTime?> lastSyncAt = const Value.absent(),
                Value<String?> lastSyncError = const Value.absent(),
              }) => ArenaConfigsCompanion(
                id: id,
                onboardingCompleted: onboardingCompleted,
                currentUsername: currentUsername,
                lastSyncAt: lastSyncAt,
                lastSyncError: lastSyncError,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<String?> currentUsername = const Value.absent(),
                Value<DateTime?> lastSyncAt = const Value.absent(),
                Value<String?> lastSyncError = const Value.absent(),
              }) => ArenaConfigsCompanion.insert(
                id: id,
                onboardingCompleted: onboardingCompleted,
                currentUsername: currentUsername,
                lastSyncAt: lastSyncAt,
                lastSyncError: lastSyncError,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArenaConfigsTable, ArenaConfig>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ArenaConfigsTable,
                    ArenaConfig
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ArenaConfigsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArenaConfigsTable,
      ArenaConfig,
      $$ArenaConfigsTableFilterComposer,
      $$ArenaConfigsTableOrderingComposer,
      $$ArenaConfigsTableAnnotationComposer,
      $$ArenaConfigsTableCreateCompanionBuilder,
      $$ArenaConfigsTableUpdateCompanionBuilder,
      (
        ArenaConfig,
        BaseReferences<_$AppDatabase, $ArenaConfigsTable, ArenaConfig>,
      ),
      ArenaConfig,
      PrefetchHooks Function()
    >;
typedef $$TrackedPlayersTableCreateCompanionBuilder =
    TrackedPlayersCompanion Function({
      required String username,
      Value<bool> isCurrentUser,
      Value<String?> displayName,
      Value<String?> avatarUrl,
      Value<int?> globalRanking,
      Value<int> easySolved,
      Value<int> mediumSolved,
      Value<int> hardSolved,
      Value<int> totalSolved,
      Value<int?> totalSubmissions,
      Value<int?> streakDays,
      Value<int?> totalActiveDays,
      Value<String?> submissionCalendarJson,
      Value<String?> recentSubmissionsJson,
      Value<DateTime?> lastSyncedAt,
      Value<int?> currentRank,
      Value<int?> previousRank,
      Value<bool> isTied,
      Value<int> rowid,
    });
typedef $$TrackedPlayersTableUpdateCompanionBuilder =
    TrackedPlayersCompanion Function({
      Value<String> username,
      Value<bool> isCurrentUser,
      Value<String?> displayName,
      Value<String?> avatarUrl,
      Value<int?> globalRanking,
      Value<int> easySolved,
      Value<int> mediumSolved,
      Value<int> hardSolved,
      Value<int> totalSolved,
      Value<int?> totalSubmissions,
      Value<int?> streakDays,
      Value<int?> totalActiveDays,
      Value<String?> submissionCalendarJson,
      Value<String?> recentSubmissionsJson,
      Value<DateTime?> lastSyncedAt,
      Value<int?> currentRank,
      Value<int?> previousRank,
      Value<bool> isTied,
      Value<int> rowid,
    });

class $$TrackedPlayersTableFilterComposer
    extends Composer<_$AppDatabase, $TrackedPlayersTable> {
  $$TrackedPlayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCurrentUser => $composableBuilder(
    column: $table.isCurrentUser,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get globalRanking => $composableBuilder(
    column: $table.globalRanking,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get easySolved => $composableBuilder(
    column: $table.easySolved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mediumSolved => $composableBuilder(
    column: $table.mediumSolved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hardSolved => $composableBuilder(
    column: $table.hardSolved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSolved => $composableBuilder(
    column: $table.totalSolved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSubmissions => $composableBuilder(
    column: $table.totalSubmissions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalActiveDays => $composableBuilder(
    column: $table.totalActiveDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get submissionCalendarJson => $composableBuilder(
    column: $table.submissionCalendarJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recentSubmissionsJson => $composableBuilder(
    column: $table.recentSubmissionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentRank => $composableBuilder(
    column: $table.currentRank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousRank => $composableBuilder(
    column: $table.previousRank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTied => $composableBuilder(
    column: $table.isTied,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrackedPlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $TrackedPlayersTable> {
  $$TrackedPlayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCurrentUser => $composableBuilder(
    column: $table.isCurrentUser,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get globalRanking => $composableBuilder(
    column: $table.globalRanking,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get easySolved => $composableBuilder(
    column: $table.easySolved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mediumSolved => $composableBuilder(
    column: $table.mediumSolved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hardSolved => $composableBuilder(
    column: $table.hardSolved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSolved => $composableBuilder(
    column: $table.totalSolved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSubmissions => $composableBuilder(
    column: $table.totalSubmissions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalActiveDays => $composableBuilder(
    column: $table.totalActiveDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get submissionCalendarJson => $composableBuilder(
    column: $table.submissionCalendarJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recentSubmissionsJson => $composableBuilder(
    column: $table.recentSubmissionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentRank => $composableBuilder(
    column: $table.currentRank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousRank => $composableBuilder(
    column: $table.previousRank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTied => $composableBuilder(
    column: $table.isTied,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrackedPlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrackedPlayersTable> {
  $$TrackedPlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<bool> get isCurrentUser => $composableBuilder(
    column: $table.isCurrentUser,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<int> get globalRanking => $composableBuilder(
    column: $table.globalRanking,
    builder: (column) => column,
  );

  GeneratedColumn<int> get easySolved => $composableBuilder(
    column: $table.easySolved,
    builder: (column) => column,
  );

  GeneratedColumn<int> get mediumSolved => $composableBuilder(
    column: $table.mediumSolved,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hardSolved => $composableBuilder(
    column: $table.hardSolved,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalSolved => $composableBuilder(
    column: $table.totalSolved,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalSubmissions => $composableBuilder(
    column: $table.totalSubmissions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalActiveDays => $composableBuilder(
    column: $table.totalActiveDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get submissionCalendarJson => $composableBuilder(
    column: $table.submissionCalendarJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recentSubmissionsJson => $composableBuilder(
    column: $table.recentSubmissionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentRank => $composableBuilder(
    column: $table.currentRank,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousRank => $composableBuilder(
    column: $table.previousRank,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isTied =>
      $composableBuilder(column: $table.isTied, builder: (column) => column);
}

class $$TrackedPlayersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrackedPlayersTable,
          TrackedPlayer,
          $$TrackedPlayersTableFilterComposer,
          $$TrackedPlayersTableOrderingComposer,
          $$TrackedPlayersTableAnnotationComposer,
          $$TrackedPlayersTableCreateCompanionBuilder,
          $$TrackedPlayersTableUpdateCompanionBuilder,
          (
            TrackedPlayer,
            BaseReferences<_$AppDatabase, $TrackedPlayersTable, TrackedPlayer>,
          ),
          TrackedPlayer,
          PrefetchHooks Function()
        > {
  $$TrackedPlayersTableTableManager(
    _$AppDatabase db,
    $TrackedPlayersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackedPlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackedPlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackedPlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> username = const Value.absent(),
                Value<bool> isCurrentUser = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<int?> globalRanking = const Value.absent(),
                Value<int> easySolved = const Value.absent(),
                Value<int> mediumSolved = const Value.absent(),
                Value<int> hardSolved = const Value.absent(),
                Value<int> totalSolved = const Value.absent(),
                Value<int?> totalSubmissions = const Value.absent(),
                Value<int?> streakDays = const Value.absent(),
                Value<int?> totalActiveDays = const Value.absent(),
                Value<String?> submissionCalendarJson = const Value.absent(),
                Value<String?> recentSubmissionsJson = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<int?> currentRank = const Value.absent(),
                Value<int?> previousRank = const Value.absent(),
                Value<bool> isTied = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackedPlayersCompanion(
                username: username,
                isCurrentUser: isCurrentUser,
                displayName: displayName,
                avatarUrl: avatarUrl,
                globalRanking: globalRanking,
                easySolved: easySolved,
                mediumSolved: mediumSolved,
                hardSolved: hardSolved,
                totalSolved: totalSolved,
                totalSubmissions: totalSubmissions,
                streakDays: streakDays,
                totalActiveDays: totalActiveDays,
                submissionCalendarJson: submissionCalendarJson,
                recentSubmissionsJson: recentSubmissionsJson,
                lastSyncedAt: lastSyncedAt,
                currentRank: currentRank,
                previousRank: previousRank,
                isTied: isTied,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String username,
                Value<bool> isCurrentUser = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<int?> globalRanking = const Value.absent(),
                Value<int> easySolved = const Value.absent(),
                Value<int> mediumSolved = const Value.absent(),
                Value<int> hardSolved = const Value.absent(),
                Value<int> totalSolved = const Value.absent(),
                Value<int?> totalSubmissions = const Value.absent(),
                Value<int?> streakDays = const Value.absent(),
                Value<int?> totalActiveDays = const Value.absent(),
                Value<String?> submissionCalendarJson = const Value.absent(),
                Value<String?> recentSubmissionsJson = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<int?> currentRank = const Value.absent(),
                Value<int?> previousRank = const Value.absent(),
                Value<bool> isTied = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackedPlayersCompanion.insert(
                username: username,
                isCurrentUser: isCurrentUser,
                displayName: displayName,
                avatarUrl: avatarUrl,
                globalRanking: globalRanking,
                easySolved: easySolved,
                mediumSolved: mediumSolved,
                hardSolved: hardSolved,
                totalSolved: totalSolved,
                totalSubmissions: totalSubmissions,
                streakDays: streakDays,
                totalActiveDays: totalActiveDays,
                submissionCalendarJson: submissionCalendarJson,
                recentSubmissionsJson: recentSubmissionsJson,
                lastSyncedAt: lastSyncedAt,
                currentRank: currentRank,
                previousRank: previousRank,
                isTied: isTied,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrackedPlayersTable, TrackedPlayer>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TrackedPlayersTable,
                    TrackedPlayer
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrackedPlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrackedPlayersTable,
      TrackedPlayer,
      $$TrackedPlayersTableFilterComposer,
      $$TrackedPlayersTableOrderingComposer,
      $$TrackedPlayersTableAnnotationComposer,
      $$TrackedPlayersTableCreateCompanionBuilder,
      $$TrackedPlayersTableUpdateCompanionBuilder,
      (
        TrackedPlayer,
        BaseReferences<_$AppDatabase, $TrackedPlayersTable, TrackedPlayer>,
      ),
      TrackedPlayer,
      PrefetchHooks Function()
    >;
typedef $$ActivityLogsTableCreateCompanionBuilder =
    ActivityLogsCompanion Function({
      Value<int> id,
      required String eventType,
      required String username,
      required String title,
      required String subtitle,
      required String accentTag,
      required DateTime timestamp,
      Value<int?> rankDelta,
    });
typedef $$ActivityLogsTableUpdateCompanionBuilder =
    ActivityLogsCompanion Function({
      Value<int> id,
      Value<String> eventType,
      Value<String> username,
      Value<String> title,
      Value<String> subtitle,
      Value<String> accentTag,
      Value<DateTime> timestamp,
      Value<int?> rankDelta,
    });

class $$ActivityLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ActivityLogsTable> {
  $$ActivityLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accentTag => $composableBuilder(
    column: $table.accentTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rankDelta => $composableBuilder(
    column: $table.rankDelta,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActivityLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivityLogsTable> {
  $$ActivityLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accentTag => $composableBuilder(
    column: $table.accentTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rankDelta => $composableBuilder(
    column: $table.rankDelta,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActivityLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivityLogsTable> {
  $$ActivityLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subtitle =>
      $composableBuilder(column: $table.subtitle, builder: (column) => column);

  GeneratedColumn<String> get accentTag =>
      $composableBuilder(column: $table.accentTag, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<int> get rankDelta =>
      $composableBuilder(column: $table.rankDelta, builder: (column) => column);
}

class $$ActivityLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivityLogsTable,
          ActivityLog,
          $$ActivityLogsTableFilterComposer,
          $$ActivityLogsTableOrderingComposer,
          $$ActivityLogsTableAnnotationComposer,
          $$ActivityLogsTableCreateCompanionBuilder,
          $$ActivityLogsTableUpdateCompanionBuilder,
          (
            ActivityLog,
            BaseReferences<_$AppDatabase, $ActivityLogsTable, ActivityLog>,
          ),
          ActivityLog,
          PrefetchHooks Function()
        > {
  $$ActivityLogsTableTableManager(_$AppDatabase db, $ActivityLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivityLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivityLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivityLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> subtitle = const Value.absent(),
                Value<String> accentTag = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<int?> rankDelta = const Value.absent(),
              }) => ActivityLogsCompanion(
                id: id,
                eventType: eventType,
                username: username,
                title: title,
                subtitle: subtitle,
                accentTag: accentTag,
                timestamp: timestamp,
                rankDelta: rankDelta,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String eventType,
                required String username,
                required String title,
                required String subtitle,
                required String accentTag,
                required DateTime timestamp,
                Value<int?> rankDelta = const Value.absent(),
              }) => ActivityLogsCompanion.insert(
                id: id,
                eventType: eventType,
                username: username,
                title: title,
                subtitle: subtitle,
                accentTag: accentTag,
                timestamp: timestamp,
                rankDelta: rankDelta,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivityLogsTable, ActivityLog>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ActivityLogsTable,
                    ActivityLog
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActivityLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivityLogsTable,
      ActivityLog,
      $$ActivityLogsTableFilterComposer,
      $$ActivityLogsTableOrderingComposer,
      $$ActivityLogsTableAnnotationComposer,
      $$ActivityLogsTableCreateCompanionBuilder,
      $$ActivityLogsTableUpdateCompanionBuilder,
      (
        ActivityLog,
        BaseReferences<_$AppDatabase, $ActivityLogsTable, ActivityLog>,
      ),
      ActivityLog,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ArenaConfigsTableTableManager get arenaConfigs =>
      $$ArenaConfigsTableTableManager(_db, _db.arenaConfigs);
  $$TrackedPlayersTableTableManager get trackedPlayers =>
      $$TrackedPlayersTableTableManager(_db, _db.trackedPlayers);
  $$ActivityLogsTableTableManager get activityLogs =>
      $$ActivityLogsTableTableManager(_db, _db.activityLogs);
}
