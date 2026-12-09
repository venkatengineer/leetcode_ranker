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

class $TrackedGitHubPlayersTable extends TrackedGitHubPlayers
    with TableInfo<$TrackedGitHubPlayersTable, TrackedGitHubPlayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackedGitHubPlayersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bioMeta = const VerificationMeta('bio');
  @override
  late final GeneratedColumn<String> bio = GeneratedColumn<String>(
    'bio',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _publicReposMeta = const VerificationMeta(
    'publicRepos',
  );
  @override
  late final GeneratedColumn<int> publicRepos = GeneratedColumn<int>(
    'public_repos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _followersMeta = const VerificationMeta(
    'followers',
  );
  @override
  late final GeneratedColumn<int> followers = GeneratedColumn<int>(
    'followers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _followingMeta = const VerificationMeta(
    'following',
  );
  @override
  late final GeneratedColumn<int> following = GeneratedColumn<int>(
    'following',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalStarsMeta = const VerificationMeta(
    'totalStars',
  );
  @override
  late final GeneratedColumn<int> totalStars = GeneratedColumn<int>(
    'total_stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalForksMeta = const VerificationMeta(
    'totalForks',
  );
  @override
  late final GeneratedColumn<int> totalForks = GeneratedColumn<int>(
    'total_forks',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalContributionsMeta =
      const VerificationMeta('totalContributions');
  @override
  late final GeneratedColumn<int> totalContributions = GeneratedColumn<int>(
    'total_contributions',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weeklyContributionsMeta =
      const VerificationMeta('weeklyContributions');
  @override
  late final GeneratedColumn<int> weeklyContributions = GeneratedColumn<int>(
    'weekly_contributions',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _monthlyContributionsMeta =
      const VerificationMeta('monthlyContributions');
  @override
  late final GeneratedColumn<int> monthlyContributions = GeneratedColumn<int>(
    'monthly_contributions',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yearlyContributionsMeta =
      const VerificationMeta('yearlyContributions');
  @override
  late final GeneratedColumn<int> yearlyContributions = GeneratedColumn<int>(
    'yearly_contributions',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentStreakMeta = const VerificationMeta(
    'currentStreak',
  );
  @override
  late final GeneratedColumn<int> currentStreak = GeneratedColumn<int>(
    'current_streak',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longestStreakMeta = const VerificationMeta(
    'longestStreak',
  );
  @override
  late final GeneratedColumn<int> longestStreak = GeneratedColumn<int>(
    'longest_streak',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pullRequestsOpenedMeta =
      const VerificationMeta('pullRequestsOpened');
  @override
  late final GeneratedColumn<int> pullRequestsOpened = GeneratedColumn<int>(
    'pull_requests_opened',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pullRequestsMergedMeta =
      const VerificationMeta('pullRequestsMerged');
  @override
  late final GeneratedColumn<int> pullRequestsMerged = GeneratedColumn<int>(
    'pull_requests_merged',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _issuesOpenedMeta = const VerificationMeta(
    'issuesOpened',
  );
  @override
  late final GeneratedColumn<int> issuesOpened = GeneratedColumn<int>(
    'issues_opened',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _issuesClosedMeta = const VerificationMeta(
    'issuesClosed',
  );
  @override
  late final GeneratedColumn<int> issuesClosed = GeneratedColumn<int>(
    'issues_closed',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewsSubmittedMeta = const VerificationMeta(
    'reviewsSubmitted',
  );
  @override
  late final GeneratedColumn<int> reviewsSubmitted = GeneratedColumn<int>(
    'reviews_submitted',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activityGrowthPercentMeta =
      const VerificationMeta('activityGrowthPercent');
  @override
  late final GeneratedColumn<double> activityGrowthPercent =
      GeneratedColumn<double>(
        'activity_growth_percent',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _extraJsonMeta = const VerificationMeta(
    'extraJson',
  );
  @override
  late final GeneratedColumn<String> extraJson = GeneratedColumn<String>(
    'extra_json',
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
    bio,
    publicRepos,
    followers,
    following,
    totalStars,
    totalForks,
    totalContributions,
    weeklyContributions,
    monthlyContributions,
    yearlyContributions,
    currentStreak,
    longestStreak,
    pullRequestsOpened,
    pullRequestsMerged,
    issuesOpened,
    issuesClosed,
    reviewsSubmitted,
    activityGrowthPercent,
    extraJson,
    lastSyncedAt,
    currentRank,
    previousRank,
    isTied,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracked_git_hub_players';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackedGitHubPlayer> instance, {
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
    if (data.containsKey('bio')) {
      context.handle(
        _bioMeta,
        bio.isAcceptableOrUnknown(data['bio']!, _bioMeta),
      );
    }
    if (data.containsKey('public_repos')) {
      context.handle(
        _publicReposMeta,
        publicRepos.isAcceptableOrUnknown(
          data['public_repos']!,
          _publicReposMeta,
        ),
      );
    }
    if (data.containsKey('followers')) {
      context.handle(
        _followersMeta,
        followers.isAcceptableOrUnknown(data['followers']!, _followersMeta),
      );
    }
    if (data.containsKey('following')) {
      context.handle(
        _followingMeta,
        following.isAcceptableOrUnknown(data['following']!, _followingMeta),
      );
    }
    if (data.containsKey('total_stars')) {
      context.handle(
        _totalStarsMeta,
        totalStars.isAcceptableOrUnknown(data['total_stars']!, _totalStarsMeta),
      );
    }
    if (data.containsKey('total_forks')) {
      context.handle(
        _totalForksMeta,
        totalForks.isAcceptableOrUnknown(data['total_forks']!, _totalForksMeta),
      );
    }
    if (data.containsKey('total_contributions')) {
      context.handle(
        _totalContributionsMeta,
        totalContributions.isAcceptableOrUnknown(
          data['total_contributions']!,
          _totalContributionsMeta,
        ),
      );
    }
    if (data.containsKey('weekly_contributions')) {
      context.handle(
        _weeklyContributionsMeta,
        weeklyContributions.isAcceptableOrUnknown(
          data['weekly_contributions']!,
          _weeklyContributionsMeta,
        ),
      );
    }
    if (data.containsKey('monthly_contributions')) {
      context.handle(
        _monthlyContributionsMeta,
        monthlyContributions.isAcceptableOrUnknown(
          data['monthly_contributions']!,
          _monthlyContributionsMeta,
        ),
      );
    }
    if (data.containsKey('yearly_contributions')) {
      context.handle(
        _yearlyContributionsMeta,
        yearlyContributions.isAcceptableOrUnknown(
          data['yearly_contributions']!,
          _yearlyContributionsMeta,
        ),
      );
    }
    if (data.containsKey('current_streak')) {
      context.handle(
        _currentStreakMeta,
        currentStreak.isAcceptableOrUnknown(
          data['current_streak']!,
          _currentStreakMeta,
        ),
      );
    }
    if (data.containsKey('longest_streak')) {
      context.handle(
        _longestStreakMeta,
        longestStreak.isAcceptableOrUnknown(
          data['longest_streak']!,
          _longestStreakMeta,
        ),
      );
    }
    if (data.containsKey('pull_requests_opened')) {
      context.handle(
        _pullRequestsOpenedMeta,
        pullRequestsOpened.isAcceptableOrUnknown(
          data['pull_requests_opened']!,
          _pullRequestsOpenedMeta,
        ),
      );
    }
    if (data.containsKey('pull_requests_merged')) {
      context.handle(
        _pullRequestsMergedMeta,
        pullRequestsMerged.isAcceptableOrUnknown(
          data['pull_requests_merged']!,
          _pullRequestsMergedMeta,
        ),
      );
    }
    if (data.containsKey('issues_opened')) {
      context.handle(
        _issuesOpenedMeta,
        issuesOpened.isAcceptableOrUnknown(
          data['issues_opened']!,
          _issuesOpenedMeta,
        ),
      );
    }
    if (data.containsKey('issues_closed')) {
      context.handle(
        _issuesClosedMeta,
        issuesClosed.isAcceptableOrUnknown(
          data['issues_closed']!,
          _issuesClosedMeta,
        ),
      );
    }
    if (data.containsKey('reviews_submitted')) {
      context.handle(
        _reviewsSubmittedMeta,
        reviewsSubmitted.isAcceptableOrUnknown(
          data['reviews_submitted']!,
          _reviewsSubmittedMeta,
        ),
      );
    }
    if (data.containsKey('activity_growth_percent')) {
      context.handle(
        _activityGrowthPercentMeta,
        activityGrowthPercent.isAcceptableOrUnknown(
          data['activity_growth_percent']!,
          _activityGrowthPercentMeta,
        ),
      );
    }
    if (data.containsKey('extra_json')) {
      context.handle(
        _extraJsonMeta,
        extraJson.isAcceptableOrUnknown(data['extra_json']!, _extraJsonMeta),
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
  TrackedGitHubPlayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackedGitHubPlayer(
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
      bio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bio'],
      ),
      publicRepos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}public_repos'],
      )!,
      followers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}followers'],
      )!,
      following: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}following'],
      )!,
      totalStars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_stars'],
      )!,
      totalForks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_forks'],
      )!,
      totalContributions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_contributions'],
      ),
      weeklyContributions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_contributions'],
      ),
      monthlyContributions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_contributions'],
      ),
      yearlyContributions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}yearly_contributions'],
      ),
      currentStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_streak'],
      ),
      longestStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}longest_streak'],
      ),
      pullRequestsOpened: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pull_requests_opened'],
      ),
      pullRequestsMerged: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pull_requests_merged'],
      ),
      issuesOpened: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}issues_opened'],
      ),
      issuesClosed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}issues_closed'],
      ),
      reviewsSubmitted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reviews_submitted'],
      ),
      activityGrowthPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}activity_growth_percent'],
      ),
      extraJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extra_json'],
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
  $TrackedGitHubPlayersTable createAlias(String alias) {
    return $TrackedGitHubPlayersTable(attachedDatabase, alias);
  }
}

class TrackedGitHubPlayer extends DataClass
    implements Insertable<TrackedGitHubPlayer> {
  final String username;
  final bool isCurrentUser;
  final String? displayName;
  final String? avatarUrl;
  final String? bio;
  final int publicRepos;
  final int followers;
  final int following;
  final int totalStars;
  final int totalForks;
  final int? totalContributions;
  final int? weeklyContributions;
  final int? monthlyContributions;
  final int? yearlyContributions;
  final int? currentStreak;
  final int? longestStreak;
  final int? pullRequestsOpened;
  final int? pullRequestsMerged;
  final int? issuesOpened;
  final int? issuesClosed;
  final int? reviewsSubmitted;
  final double? activityGrowthPercent;
  final String? extraJson;
  final DateTime? lastSyncedAt;
  final int? currentRank;
  final int? previousRank;
  final bool isTied;
  const TrackedGitHubPlayer({
    required this.username,
    required this.isCurrentUser,
    this.displayName,
    this.avatarUrl,
    this.bio,
    required this.publicRepos,
    required this.followers,
    required this.following,
    required this.totalStars,
    required this.totalForks,
    this.totalContributions,
    this.weeklyContributions,
    this.monthlyContributions,
    this.yearlyContributions,
    this.currentStreak,
    this.longestStreak,
    this.pullRequestsOpened,
    this.pullRequestsMerged,
    this.issuesOpened,
    this.issuesClosed,
    this.reviewsSubmitted,
    this.activityGrowthPercent,
    this.extraJson,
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
    if (!nullToAbsent || bio != null) {
      map['bio'] = Variable<String>(bio);
    }
    map['public_repos'] = Variable<int>(publicRepos);
    map['followers'] = Variable<int>(followers);
    map['following'] = Variable<int>(following);
    map['total_stars'] = Variable<int>(totalStars);
    map['total_forks'] = Variable<int>(totalForks);
    if (!nullToAbsent || totalContributions != null) {
      map['total_contributions'] = Variable<int>(totalContributions);
    }
    if (!nullToAbsent || weeklyContributions != null) {
      map['weekly_contributions'] = Variable<int>(weeklyContributions);
    }
    if (!nullToAbsent || monthlyContributions != null) {
      map['monthly_contributions'] = Variable<int>(monthlyContributions);
    }
    if (!nullToAbsent || yearlyContributions != null) {
      map['yearly_contributions'] = Variable<int>(yearlyContributions);
    }
    if (!nullToAbsent || currentStreak != null) {
      map['current_streak'] = Variable<int>(currentStreak);
    }
    if (!nullToAbsent || longestStreak != null) {
      map['longest_streak'] = Variable<int>(longestStreak);
    }
    if (!nullToAbsent || pullRequestsOpened != null) {
      map['pull_requests_opened'] = Variable<int>(pullRequestsOpened);
    }
    if (!nullToAbsent || pullRequestsMerged != null) {
      map['pull_requests_merged'] = Variable<int>(pullRequestsMerged);
    }
    if (!nullToAbsent || issuesOpened != null) {
      map['issues_opened'] = Variable<int>(issuesOpened);
    }
    if (!nullToAbsent || issuesClosed != null) {
      map['issues_closed'] = Variable<int>(issuesClosed);
    }
    if (!nullToAbsent || reviewsSubmitted != null) {
      map['reviews_submitted'] = Variable<int>(reviewsSubmitted);
    }
    if (!nullToAbsent || activityGrowthPercent != null) {
      map['activity_growth_percent'] = Variable<double>(activityGrowthPercent);
    }
    if (!nullToAbsent || extraJson != null) {
      map['extra_json'] = Variable<String>(extraJson);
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

  TrackedGitHubPlayersCompanion toCompanion(bool nullToAbsent) {
    return TrackedGitHubPlayersCompanion(
      username: Value(username),
      isCurrentUser: Value(isCurrentUser),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
      bio: bio == null && nullToAbsent ? const Value.absent() : Value(bio),
      publicRepos: Value(publicRepos),
      followers: Value(followers),
      following: Value(following),
      totalStars: Value(totalStars),
      totalForks: Value(totalForks),
      totalContributions: totalContributions == null && nullToAbsent
          ? const Value.absent()
          : Value(totalContributions),
      weeklyContributions: weeklyContributions == null && nullToAbsent
          ? const Value.absent()
          : Value(weeklyContributions),
      monthlyContributions: monthlyContributions == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyContributions),
      yearlyContributions: yearlyContributions == null && nullToAbsent
          ? const Value.absent()
          : Value(yearlyContributions),
      currentStreak: currentStreak == null && nullToAbsent
          ? const Value.absent()
          : Value(currentStreak),
      longestStreak: longestStreak == null && nullToAbsent
          ? const Value.absent()
          : Value(longestStreak),
      pullRequestsOpened: pullRequestsOpened == null && nullToAbsent
          ? const Value.absent()
          : Value(pullRequestsOpened),
      pullRequestsMerged: pullRequestsMerged == null && nullToAbsent
          ? const Value.absent()
          : Value(pullRequestsMerged),
      issuesOpened: issuesOpened == null && nullToAbsent
          ? const Value.absent()
          : Value(issuesOpened),
      issuesClosed: issuesClosed == null && nullToAbsent
          ? const Value.absent()
          : Value(issuesClosed),
      reviewsSubmitted: reviewsSubmitted == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewsSubmitted),
      activityGrowthPercent: activityGrowthPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(activityGrowthPercent),
      extraJson: extraJson == null && nullToAbsent
          ? const Value.absent()
          : Value(extraJson),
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

  factory TrackedGitHubPlayer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackedGitHubPlayer(
      username: serializer.fromJson<String>(json['username']),
      isCurrentUser: serializer.fromJson<bool>(json['isCurrentUser']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      bio: serializer.fromJson<String?>(json['bio']),
      publicRepos: serializer.fromJson<int>(json['publicRepos']),
      followers: serializer.fromJson<int>(json['followers']),
      following: serializer.fromJson<int>(json['following']),
      totalStars: serializer.fromJson<int>(json['totalStars']),
      totalForks: serializer.fromJson<int>(json['totalForks']),
      totalContributions: serializer.fromJson<int?>(json['totalContributions']),
      weeklyContributions: serializer.fromJson<int?>(
        json['weeklyContributions'],
      ),
      monthlyContributions: serializer.fromJson<int?>(
        json['monthlyContributions'],
      ),
      yearlyContributions: serializer.fromJson<int?>(
        json['yearlyContributions'],
      ),
      currentStreak: serializer.fromJson<int?>(json['currentStreak']),
      longestStreak: serializer.fromJson<int?>(json['longestStreak']),
      pullRequestsOpened: serializer.fromJson<int?>(json['pullRequestsOpened']),
      pullRequestsMerged: serializer.fromJson<int?>(json['pullRequestsMerged']),
      issuesOpened: serializer.fromJson<int?>(json['issuesOpened']),
      issuesClosed: serializer.fromJson<int?>(json['issuesClosed']),
      reviewsSubmitted: serializer.fromJson<int?>(json['reviewsSubmitted']),
      activityGrowthPercent: serializer.fromJson<double?>(
        json['activityGrowthPercent'],
      ),
      extraJson: serializer.fromJson<String?>(json['extraJson']),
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
      'bio': serializer.toJson<String?>(bio),
      'publicRepos': serializer.toJson<int>(publicRepos),
      'followers': serializer.toJson<int>(followers),
      'following': serializer.toJson<int>(following),
      'totalStars': serializer.toJson<int>(totalStars),
      'totalForks': serializer.toJson<int>(totalForks),
      'totalContributions': serializer.toJson<int?>(totalContributions),
      'weeklyContributions': serializer.toJson<int?>(weeklyContributions),
      'monthlyContributions': serializer.toJson<int?>(monthlyContributions),
      'yearlyContributions': serializer.toJson<int?>(yearlyContributions),
      'currentStreak': serializer.toJson<int?>(currentStreak),
      'longestStreak': serializer.toJson<int?>(longestStreak),
      'pullRequestsOpened': serializer.toJson<int?>(pullRequestsOpened),
      'pullRequestsMerged': serializer.toJson<int?>(pullRequestsMerged),
      'issuesOpened': serializer.toJson<int?>(issuesOpened),
      'issuesClosed': serializer.toJson<int?>(issuesClosed),
      'reviewsSubmitted': serializer.toJson<int?>(reviewsSubmitted),
      'activityGrowthPercent': serializer.toJson<double?>(
        activityGrowthPercent,
      ),
      'extraJson': serializer.toJson<String?>(extraJson),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
      'currentRank': serializer.toJson<int?>(currentRank),
      'previousRank': serializer.toJson<int?>(previousRank),
      'isTied': serializer.toJson<bool>(isTied),
    };
  }

  TrackedGitHubPlayer copyWith({
    String? username,
    bool? isCurrentUser,
    Value<String?> displayName = const Value.absent(),
    Value<String?> avatarUrl = const Value.absent(),
    Value<String?> bio = const Value.absent(),
    int? publicRepos,
    int? followers,
    int? following,
    int? totalStars,
    int? totalForks,
    Value<int?> totalContributions = const Value.absent(),
    Value<int?> weeklyContributions = const Value.absent(),
    Value<int?> monthlyContributions = const Value.absent(),
    Value<int?> yearlyContributions = const Value.absent(),
    Value<int?> currentStreak = const Value.absent(),
    Value<int?> longestStreak = const Value.absent(),
    Value<int?> pullRequestsOpened = const Value.absent(),
    Value<int?> pullRequestsMerged = const Value.absent(),
    Value<int?> issuesOpened = const Value.absent(),
    Value<int?> issuesClosed = const Value.absent(),
    Value<int?> reviewsSubmitted = const Value.absent(),
    Value<double?> activityGrowthPercent = const Value.absent(),
    Value<String?> extraJson = const Value.absent(),
    Value<DateTime?> lastSyncedAt = const Value.absent(),
    Value<int?> currentRank = const Value.absent(),
    Value<int?> previousRank = const Value.absent(),
    bool? isTied,
  }) => TrackedGitHubPlayer(
    username: username ?? this.username,
    isCurrentUser: isCurrentUser ?? this.isCurrentUser,
    displayName: displayName.present ? displayName.value : this.displayName,
    avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
    bio: bio.present ? bio.value : this.bio,
    publicRepos: publicRepos ?? this.publicRepos,
    followers: followers ?? this.followers,
    following: following ?? this.following,
    totalStars: totalStars ?? this.totalStars,
    totalForks: totalForks ?? this.totalForks,
    totalContributions: totalContributions.present
        ? totalContributions.value
        : this.totalContributions,
    weeklyContributions: weeklyContributions.present
        ? weeklyContributions.value
        : this.weeklyContributions,
    monthlyContributions: monthlyContributions.present
        ? monthlyContributions.value
        : this.monthlyContributions,
    yearlyContributions: yearlyContributions.present
        ? yearlyContributions.value
        : this.yearlyContributions,
    currentStreak: currentStreak.present
        ? currentStreak.value
        : this.currentStreak,
    longestStreak: longestStreak.present
        ? longestStreak.value
        : this.longestStreak,
    pullRequestsOpened: pullRequestsOpened.present
        ? pullRequestsOpened.value
        : this.pullRequestsOpened,
    pullRequestsMerged: pullRequestsMerged.present
        ? pullRequestsMerged.value
        : this.pullRequestsMerged,
    issuesOpened: issuesOpened.present ? issuesOpened.value : this.issuesOpened,
    issuesClosed: issuesClosed.present ? issuesClosed.value : this.issuesClosed,
    reviewsSubmitted: reviewsSubmitted.present
        ? reviewsSubmitted.value
        : this.reviewsSubmitted,
    activityGrowthPercent: activityGrowthPercent.present
        ? activityGrowthPercent.value
        : this.activityGrowthPercent,
    extraJson: extraJson.present ? extraJson.value : this.extraJson,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
    currentRank: currentRank.present ? currentRank.value : this.currentRank,
    previousRank: previousRank.present ? previousRank.value : this.previousRank,
    isTied: isTied ?? this.isTied,
  );
  TrackedGitHubPlayer copyWithCompanion(TrackedGitHubPlayersCompanion data) {
    return TrackedGitHubPlayer(
      username: data.username.present ? data.username.value : this.username,
      isCurrentUser: data.isCurrentUser.present
          ? data.isCurrentUser.value
          : this.isCurrentUser,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      bio: data.bio.present ? data.bio.value : this.bio,
      publicRepos: data.publicRepos.present
          ? data.publicRepos.value
          : this.publicRepos,
      followers: data.followers.present ? data.followers.value : this.followers,
      following: data.following.present ? data.following.value : this.following,
      totalStars: data.totalStars.present
          ? data.totalStars.value
          : this.totalStars,
      totalForks: data.totalForks.present
          ? data.totalForks.value
          : this.totalForks,
      totalContributions: data.totalContributions.present
          ? data.totalContributions.value
          : this.totalContributions,
      weeklyContributions: data.weeklyContributions.present
          ? data.weeklyContributions.value
          : this.weeklyContributions,
      monthlyContributions: data.monthlyContributions.present
          ? data.monthlyContributions.value
          : this.monthlyContributions,
      yearlyContributions: data.yearlyContributions.present
          ? data.yearlyContributions.value
          : this.yearlyContributions,
      currentStreak: data.currentStreak.present
          ? data.currentStreak.value
          : this.currentStreak,
      longestStreak: data.longestStreak.present
          ? data.longestStreak.value
          : this.longestStreak,
      pullRequestsOpened: data.pullRequestsOpened.present
          ? data.pullRequestsOpened.value
          : this.pullRequestsOpened,
      pullRequestsMerged: data.pullRequestsMerged.present
          ? data.pullRequestsMerged.value
          : this.pullRequestsMerged,
      issuesOpened: data.issuesOpened.present
          ? data.issuesOpened.value
          : this.issuesOpened,
      issuesClosed: data.issuesClosed.present
          ? data.issuesClosed.value
          : this.issuesClosed,
      reviewsSubmitted: data.reviewsSubmitted.present
          ? data.reviewsSubmitted.value
          : this.reviewsSubmitted,
      activityGrowthPercent: data.activityGrowthPercent.present
          ? data.activityGrowthPercent.value
          : this.activityGrowthPercent,
      extraJson: data.extraJson.present ? data.extraJson.value : this.extraJson,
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
    return (StringBuffer('TrackedGitHubPlayer(')
          ..write('username: $username, ')
          ..write('isCurrentUser: $isCurrentUser, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('bio: $bio, ')
          ..write('publicRepos: $publicRepos, ')
          ..write('followers: $followers, ')
          ..write('following: $following, ')
          ..write('totalStars: $totalStars, ')
          ..write('totalForks: $totalForks, ')
          ..write('totalContributions: $totalContributions, ')
          ..write('weeklyContributions: $weeklyContributions, ')
          ..write('monthlyContributions: $monthlyContributions, ')
          ..write('yearlyContributions: $yearlyContributions, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('longestStreak: $longestStreak, ')
          ..write('pullRequestsOpened: $pullRequestsOpened, ')
          ..write('pullRequestsMerged: $pullRequestsMerged, ')
          ..write('issuesOpened: $issuesOpened, ')
          ..write('issuesClosed: $issuesClosed, ')
          ..write('reviewsSubmitted: $reviewsSubmitted, ')
          ..write('activityGrowthPercent: $activityGrowthPercent, ')
          ..write('extraJson: $extraJson, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('currentRank: $currentRank, ')
          ..write('previousRank: $previousRank, ')
          ..write('isTied: $isTied')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    username,
    isCurrentUser,
    displayName,
    avatarUrl,
    bio,
    publicRepos,
    followers,
    following,
    totalStars,
    totalForks,
    totalContributions,
    weeklyContributions,
    monthlyContributions,
    yearlyContributions,
    currentStreak,
    longestStreak,
    pullRequestsOpened,
    pullRequestsMerged,
    issuesOpened,
    issuesClosed,
    reviewsSubmitted,
    activityGrowthPercent,
    extraJson,
    lastSyncedAt,
    currentRank,
    previousRank,
    isTied,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackedGitHubPlayer &&
          other.username == this.username &&
          other.isCurrentUser == this.isCurrentUser &&
          other.displayName == this.displayName &&
          other.avatarUrl == this.avatarUrl &&
          other.bio == this.bio &&
          other.publicRepos == this.publicRepos &&
          other.followers == this.followers &&
          other.following == this.following &&
          other.totalStars == this.totalStars &&
          other.totalForks == this.totalForks &&
          other.totalContributions == this.totalContributions &&
          other.weeklyContributions == this.weeklyContributions &&
          other.monthlyContributions == this.monthlyContributions &&
          other.yearlyContributions == this.yearlyContributions &&
          other.currentStreak == this.currentStreak &&
          other.longestStreak == this.longestStreak &&
          other.pullRequestsOpened == this.pullRequestsOpened &&
          other.pullRequestsMerged == this.pullRequestsMerged &&
          other.issuesOpened == this.issuesOpened &&
          other.issuesClosed == this.issuesClosed &&
          other.reviewsSubmitted == this.reviewsSubmitted &&
          other.activityGrowthPercent == this.activityGrowthPercent &&
          other.extraJson == this.extraJson &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.currentRank == this.currentRank &&
          other.previousRank == this.previousRank &&
          other.isTied == this.isTied);
}

class TrackedGitHubPlayersCompanion
    extends UpdateCompanion<TrackedGitHubPlayer> {
  final Value<String> username;
  final Value<bool> isCurrentUser;
  final Value<String?> displayName;
  final Value<String?> avatarUrl;
  final Value<String?> bio;
  final Value<int> publicRepos;
  final Value<int> followers;
  final Value<int> following;
  final Value<int> totalStars;
  final Value<int> totalForks;
  final Value<int?> totalContributions;
  final Value<int?> weeklyContributions;
  final Value<int?> monthlyContributions;
  final Value<int?> yearlyContributions;
  final Value<int?> currentStreak;
  final Value<int?> longestStreak;
  final Value<int?> pullRequestsOpened;
  final Value<int?> pullRequestsMerged;
  final Value<int?> issuesOpened;
  final Value<int?> issuesClosed;
  final Value<int?> reviewsSubmitted;
  final Value<double?> activityGrowthPercent;
  final Value<String?> extraJson;
  final Value<DateTime?> lastSyncedAt;
  final Value<int?> currentRank;
  final Value<int?> previousRank;
  final Value<bool> isTied;
  final Value<int> rowid;
  const TrackedGitHubPlayersCompanion({
    this.username = const Value.absent(),
    this.isCurrentUser = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.bio = const Value.absent(),
    this.publicRepos = const Value.absent(),
    this.followers = const Value.absent(),
    this.following = const Value.absent(),
    this.totalStars = const Value.absent(),
    this.totalForks = const Value.absent(),
    this.totalContributions = const Value.absent(),
    this.weeklyContributions = const Value.absent(),
    this.monthlyContributions = const Value.absent(),
    this.yearlyContributions = const Value.absent(),
    this.currentStreak = const Value.absent(),
    this.longestStreak = const Value.absent(),
    this.pullRequestsOpened = const Value.absent(),
    this.pullRequestsMerged = const Value.absent(),
    this.issuesOpened = const Value.absent(),
    this.issuesClosed = const Value.absent(),
    this.reviewsSubmitted = const Value.absent(),
    this.activityGrowthPercent = const Value.absent(),
    this.extraJson = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.currentRank = const Value.absent(),
    this.previousRank = const Value.absent(),
    this.isTied = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackedGitHubPlayersCompanion.insert({
    required String username,
    this.isCurrentUser = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.bio = const Value.absent(),
    this.publicRepos = const Value.absent(),
    this.followers = const Value.absent(),
    this.following = const Value.absent(),
    this.totalStars = const Value.absent(),
    this.totalForks = const Value.absent(),
    this.totalContributions = const Value.absent(),
    this.weeklyContributions = const Value.absent(),
    this.monthlyContributions = const Value.absent(),
    this.yearlyContributions = const Value.absent(),
    this.currentStreak = const Value.absent(),
    this.longestStreak = const Value.absent(),
    this.pullRequestsOpened = const Value.absent(),
    this.pullRequestsMerged = const Value.absent(),
    this.issuesOpened = const Value.absent(),
    this.issuesClosed = const Value.absent(),
    this.reviewsSubmitted = const Value.absent(),
    this.activityGrowthPercent = const Value.absent(),
    this.extraJson = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.currentRank = const Value.absent(),
    this.previousRank = const Value.absent(),
    this.isTied = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : username = Value(username);
  static Insertable<TrackedGitHubPlayer> custom({
    Expression<String>? username,
    Expression<bool>? isCurrentUser,
    Expression<String>? displayName,
    Expression<String>? avatarUrl,
    Expression<String>? bio,
    Expression<int>? publicRepos,
    Expression<int>? followers,
    Expression<int>? following,
    Expression<int>? totalStars,
    Expression<int>? totalForks,
    Expression<int>? totalContributions,
    Expression<int>? weeklyContributions,
    Expression<int>? monthlyContributions,
    Expression<int>? yearlyContributions,
    Expression<int>? currentStreak,
    Expression<int>? longestStreak,
    Expression<int>? pullRequestsOpened,
    Expression<int>? pullRequestsMerged,
    Expression<int>? issuesOpened,
    Expression<int>? issuesClosed,
    Expression<int>? reviewsSubmitted,
    Expression<double>? activityGrowthPercent,
    Expression<String>? extraJson,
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
      if (bio != null) 'bio': bio,
      if (publicRepos != null) 'public_repos': publicRepos,
      if (followers != null) 'followers': followers,
      if (following != null) 'following': following,
      if (totalStars != null) 'total_stars': totalStars,
      if (totalForks != null) 'total_forks': totalForks,
      if (totalContributions != null) 'total_contributions': totalContributions,
      if (weeklyContributions != null)
        'weekly_contributions': weeklyContributions,
      if (monthlyContributions != null)
        'monthly_contributions': monthlyContributions,
      if (yearlyContributions != null)
        'yearly_contributions': yearlyContributions,
      if (currentStreak != null) 'current_streak': currentStreak,
      if (longestStreak != null) 'longest_streak': longestStreak,
      if (pullRequestsOpened != null)
        'pull_requests_opened': pullRequestsOpened,
      if (pullRequestsMerged != null)
        'pull_requests_merged': pullRequestsMerged,
      if (issuesOpened != null) 'issues_opened': issuesOpened,
      if (issuesClosed != null) 'issues_closed': issuesClosed,
      if (reviewsSubmitted != null) 'reviews_submitted': reviewsSubmitted,
      if (activityGrowthPercent != null)
        'activity_growth_percent': activityGrowthPercent,
      if (extraJson != null) 'extra_json': extraJson,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (currentRank != null) 'current_rank': currentRank,
      if (previousRank != null) 'previous_rank': previousRank,
      if (isTied != null) 'is_tied': isTied,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackedGitHubPlayersCompanion copyWith({
    Value<String>? username,
    Value<bool>? isCurrentUser,
    Value<String?>? displayName,
    Value<String?>? avatarUrl,
    Value<String?>? bio,
    Value<int>? publicRepos,
    Value<int>? followers,
    Value<int>? following,
    Value<int>? totalStars,
    Value<int>? totalForks,
    Value<int?>? totalContributions,
    Value<int?>? weeklyContributions,
    Value<int?>? monthlyContributions,
    Value<int?>? yearlyContributions,
    Value<int?>? currentStreak,
    Value<int?>? longestStreak,
    Value<int?>? pullRequestsOpened,
    Value<int?>? pullRequestsMerged,
    Value<int?>? issuesOpened,
    Value<int?>? issuesClosed,
    Value<int?>? reviewsSubmitted,
    Value<double?>? activityGrowthPercent,
    Value<String?>? extraJson,
    Value<DateTime?>? lastSyncedAt,
    Value<int?>? currentRank,
    Value<int?>? previousRank,
    Value<bool>? isTied,
    Value<int>? rowid,
  }) {
    return TrackedGitHubPlayersCompanion(
      username: username ?? this.username,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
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
      pullRequestsOpened: pullRequestsOpened ?? this.pullRequestsOpened,
      pullRequestsMerged: pullRequestsMerged ?? this.pullRequestsMerged,
      issuesOpened: issuesOpened ?? this.issuesOpened,
      issuesClosed: issuesClosed ?? this.issuesClosed,
      reviewsSubmitted: reviewsSubmitted ?? this.reviewsSubmitted,
      activityGrowthPercent:
          activityGrowthPercent ?? this.activityGrowthPercent,
      extraJson: extraJson ?? this.extraJson,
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
    if (bio.present) {
      map['bio'] = Variable<String>(bio.value);
    }
    if (publicRepos.present) {
      map['public_repos'] = Variable<int>(publicRepos.value);
    }
    if (followers.present) {
      map['followers'] = Variable<int>(followers.value);
    }
    if (following.present) {
      map['following'] = Variable<int>(following.value);
    }
    if (totalStars.present) {
      map['total_stars'] = Variable<int>(totalStars.value);
    }
    if (totalForks.present) {
      map['total_forks'] = Variable<int>(totalForks.value);
    }
    if (totalContributions.present) {
      map['total_contributions'] = Variable<int>(totalContributions.value);
    }
    if (weeklyContributions.present) {
      map['weekly_contributions'] = Variable<int>(weeklyContributions.value);
    }
    if (monthlyContributions.present) {
      map['monthly_contributions'] = Variable<int>(monthlyContributions.value);
    }
    if (yearlyContributions.present) {
      map['yearly_contributions'] = Variable<int>(yearlyContributions.value);
    }
    if (currentStreak.present) {
      map['current_streak'] = Variable<int>(currentStreak.value);
    }
    if (longestStreak.present) {
      map['longest_streak'] = Variable<int>(longestStreak.value);
    }
    if (pullRequestsOpened.present) {
      map['pull_requests_opened'] = Variable<int>(pullRequestsOpened.value);
    }
    if (pullRequestsMerged.present) {
      map['pull_requests_merged'] = Variable<int>(pullRequestsMerged.value);
    }
    if (issuesOpened.present) {
      map['issues_opened'] = Variable<int>(issuesOpened.value);
    }
    if (issuesClosed.present) {
      map['issues_closed'] = Variable<int>(issuesClosed.value);
    }
    if (reviewsSubmitted.present) {
      map['reviews_submitted'] = Variable<int>(reviewsSubmitted.value);
    }
    if (activityGrowthPercent.present) {
      map['activity_growth_percent'] = Variable<double>(
        activityGrowthPercent.value,
      );
    }
    if (extraJson.present) {
      map['extra_json'] = Variable<String>(extraJson.value);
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
    return (StringBuffer('TrackedGitHubPlayersCompanion(')
          ..write('username: $username, ')
          ..write('isCurrentUser: $isCurrentUser, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('bio: $bio, ')
          ..write('publicRepos: $publicRepos, ')
          ..write('followers: $followers, ')
          ..write('following: $following, ')
          ..write('totalStars: $totalStars, ')
          ..write('totalForks: $totalForks, ')
          ..write('totalContributions: $totalContributions, ')
          ..write('weeklyContributions: $weeklyContributions, ')
          ..write('monthlyContributions: $monthlyContributions, ')
          ..write('yearlyContributions: $yearlyContributions, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('longestStreak: $longestStreak, ')
          ..write('pullRequestsOpened: $pullRequestsOpened, ')
          ..write('pullRequestsMerged: $pullRequestsMerged, ')
          ..write('issuesOpened: $issuesOpened, ')
          ..write('issuesClosed: $issuesClosed, ')
          ..write('reviewsSubmitted: $reviewsSubmitted, ')
          ..write('activityGrowthPercent: $activityGrowthPercent, ')
          ..write('extraJson: $extraJson, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('currentRank: $currentRank, ')
          ..write('previousRank: $previousRank, ')
          ..write('isTied: $isTied, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HistoricalSnapshotsTable extends HistoricalSnapshots
    with TableInfo<$HistoricalSnapshotsTable, HistoricalSnapshot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoricalSnapshotsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _platformMeta = const VerificationMeta(
    'platform',
  );
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
    'platform',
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
  static const VerificationMeta _snapshotDateMeta = const VerificationMeta(
    'snapshotDate',
  );
  @override
  late final GeneratedColumn<String> snapshotDate = GeneratedColumn<String>(
    'snapshot_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _primaryScoreMeta = const VerificationMeta(
    'primaryScore',
  );
  @override
  late final GeneratedColumn<int> primaryScore = GeneratedColumn<int>(
    'primary_score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _secondaryCountMeta = const VerificationMeta(
    'secondaryCount',
  );
  @override
  late final GeneratedColumn<int> secondaryCount = GeneratedColumn<int>(
    'secondary_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _metricAMeta = const VerificationMeta(
    'metricA',
  );
  @override
  late final GeneratedColumn<int> metricA = GeneratedColumn<int>(
    'metric_a',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metricBMeta = const VerificationMeta(
    'metricB',
  );
  @override
  late final GeneratedColumn<int> metricB = GeneratedColumn<int>(
    'metric_b',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metricCMeta = const VerificationMeta(
    'metricC',
  );
  @override
  late final GeneratedColumn<int> metricC = GeneratedColumn<int>(
    'metric_c',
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
  static const VerificationMeta _rankAtSnapshotMeta = const VerificationMeta(
    'rankAtSnapshot',
  );
  @override
  late final GeneratedColumn<int> rankAtSnapshot = GeneratedColumn<int>(
    'rank_at_snapshot',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    platform,
    username,
    snapshotDate,
    primaryScore,
    secondaryCount,
    metricA,
    metricB,
    metricC,
    streakDays,
    rankAtSnapshot,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'historical_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<HistoricalSnapshot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('platform')) {
      context.handle(
        _platformMeta,
        platform.isAcceptableOrUnknown(data['platform']!, _platformMeta),
      );
    } else if (isInserting) {
      context.missing(_platformMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('snapshot_date')) {
      context.handle(
        _snapshotDateMeta,
        snapshotDate.isAcceptableOrUnknown(
          data['snapshot_date']!,
          _snapshotDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_snapshotDateMeta);
    }
    if (data.containsKey('primary_score')) {
      context.handle(
        _primaryScoreMeta,
        primaryScore.isAcceptableOrUnknown(
          data['primary_score']!,
          _primaryScoreMeta,
        ),
      );
    }
    if (data.containsKey('secondary_count')) {
      context.handle(
        _secondaryCountMeta,
        secondaryCount.isAcceptableOrUnknown(
          data['secondary_count']!,
          _secondaryCountMeta,
        ),
      );
    }
    if (data.containsKey('metric_a')) {
      context.handle(
        _metricAMeta,
        metricA.isAcceptableOrUnknown(data['metric_a']!, _metricAMeta),
      );
    }
    if (data.containsKey('metric_b')) {
      context.handle(
        _metricBMeta,
        metricB.isAcceptableOrUnknown(data['metric_b']!, _metricBMeta),
      );
    }
    if (data.containsKey('metric_c')) {
      context.handle(
        _metricCMeta,
        metricC.isAcceptableOrUnknown(data['metric_c']!, _metricCMeta),
      );
    }
    if (data.containsKey('streak_days')) {
      context.handle(
        _streakDaysMeta,
        streakDays.isAcceptableOrUnknown(data['streak_days']!, _streakDaysMeta),
      );
    }
    if (data.containsKey('rank_at_snapshot')) {
      context.handle(
        _rankAtSnapshotMeta,
        rankAtSnapshot.isAcceptableOrUnknown(
          data['rank_at_snapshot']!,
          _rankAtSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_syncedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HistoricalSnapshot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoricalSnapshot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      platform: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      snapshotDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot_date'],
      )!,
      primaryScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}primary_score'],
      )!,
      secondaryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}secondary_count'],
      )!,
      metricA: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}metric_a'],
      ),
      metricB: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}metric_b'],
      ),
      metricC: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}metric_c'],
      ),
      streakDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_days'],
      ),
      rankAtSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank_at_snapshot'],
      ),
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      )!,
    );
  }

  @override
  $HistoricalSnapshotsTable createAlias(String alias) {
    return $HistoricalSnapshotsTable(attachedDatabase, alias);
  }
}

class HistoricalSnapshot extends DataClass
    implements Insertable<HistoricalSnapshot> {
  final int id;
  final String platform;
  final String username;
  final String snapshotDate;
  final int primaryScore;
  final int secondaryCount;
  final int? metricA;
  final int? metricB;
  final int? metricC;
  final int? streakDays;
  final int? rankAtSnapshot;
  final DateTime syncedAt;
  const HistoricalSnapshot({
    required this.id,
    required this.platform,
    required this.username,
    required this.snapshotDate,
    required this.primaryScore,
    required this.secondaryCount,
    this.metricA,
    this.metricB,
    this.metricC,
    this.streakDays,
    this.rankAtSnapshot,
    required this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['platform'] = Variable<String>(platform);
    map['username'] = Variable<String>(username);
    map['snapshot_date'] = Variable<String>(snapshotDate);
    map['primary_score'] = Variable<int>(primaryScore);
    map['secondary_count'] = Variable<int>(secondaryCount);
    if (!nullToAbsent || metricA != null) {
      map['metric_a'] = Variable<int>(metricA);
    }
    if (!nullToAbsent || metricB != null) {
      map['metric_b'] = Variable<int>(metricB);
    }
    if (!nullToAbsent || metricC != null) {
      map['metric_c'] = Variable<int>(metricC);
    }
    if (!nullToAbsent || streakDays != null) {
      map['streak_days'] = Variable<int>(streakDays);
    }
    if (!nullToAbsent || rankAtSnapshot != null) {
      map['rank_at_snapshot'] = Variable<int>(rankAtSnapshot);
    }
    map['synced_at'] = Variable<DateTime>(syncedAt);
    return map;
  }

  HistoricalSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return HistoricalSnapshotsCompanion(
      id: Value(id),
      platform: Value(platform),
      username: Value(username),
      snapshotDate: Value(snapshotDate),
      primaryScore: Value(primaryScore),
      secondaryCount: Value(secondaryCount),
      metricA: metricA == null && nullToAbsent
          ? const Value.absent()
          : Value(metricA),
      metricB: metricB == null && nullToAbsent
          ? const Value.absent()
          : Value(metricB),
      metricC: metricC == null && nullToAbsent
          ? const Value.absent()
          : Value(metricC),
      streakDays: streakDays == null && nullToAbsent
          ? const Value.absent()
          : Value(streakDays),
      rankAtSnapshot: rankAtSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(rankAtSnapshot),
      syncedAt: Value(syncedAt),
    );
  }

  factory HistoricalSnapshot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoricalSnapshot(
      id: serializer.fromJson<int>(json['id']),
      platform: serializer.fromJson<String>(json['platform']),
      username: serializer.fromJson<String>(json['username']),
      snapshotDate: serializer.fromJson<String>(json['snapshotDate']),
      primaryScore: serializer.fromJson<int>(json['primaryScore']),
      secondaryCount: serializer.fromJson<int>(json['secondaryCount']),
      metricA: serializer.fromJson<int?>(json['metricA']),
      metricB: serializer.fromJson<int?>(json['metricB']),
      metricC: serializer.fromJson<int?>(json['metricC']),
      streakDays: serializer.fromJson<int?>(json['streakDays']),
      rankAtSnapshot: serializer.fromJson<int?>(json['rankAtSnapshot']),
      syncedAt: serializer.fromJson<DateTime>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'platform': serializer.toJson<String>(platform),
      'username': serializer.toJson<String>(username),
      'snapshotDate': serializer.toJson<String>(snapshotDate),
      'primaryScore': serializer.toJson<int>(primaryScore),
      'secondaryCount': serializer.toJson<int>(secondaryCount),
      'metricA': serializer.toJson<int?>(metricA),
      'metricB': serializer.toJson<int?>(metricB),
      'metricC': serializer.toJson<int?>(metricC),
      'streakDays': serializer.toJson<int?>(streakDays),
      'rankAtSnapshot': serializer.toJson<int?>(rankAtSnapshot),
      'syncedAt': serializer.toJson<DateTime>(syncedAt),
    };
  }

  HistoricalSnapshot copyWith({
    int? id,
    String? platform,
    String? username,
    String? snapshotDate,
    int? primaryScore,
    int? secondaryCount,
    Value<int?> metricA = const Value.absent(),
    Value<int?> metricB = const Value.absent(),
    Value<int?> metricC = const Value.absent(),
    Value<int?> streakDays = const Value.absent(),
    Value<int?> rankAtSnapshot = const Value.absent(),
    DateTime? syncedAt,
  }) => HistoricalSnapshot(
    id: id ?? this.id,
    platform: platform ?? this.platform,
    username: username ?? this.username,
    snapshotDate: snapshotDate ?? this.snapshotDate,
    primaryScore: primaryScore ?? this.primaryScore,
    secondaryCount: secondaryCount ?? this.secondaryCount,
    metricA: metricA.present ? metricA.value : this.metricA,
    metricB: metricB.present ? metricB.value : this.metricB,
    metricC: metricC.present ? metricC.value : this.metricC,
    streakDays: streakDays.present ? streakDays.value : this.streakDays,
    rankAtSnapshot: rankAtSnapshot.present
        ? rankAtSnapshot.value
        : this.rankAtSnapshot,
    syncedAt: syncedAt ?? this.syncedAt,
  );
  HistoricalSnapshot copyWithCompanion(HistoricalSnapshotsCompanion data) {
    return HistoricalSnapshot(
      id: data.id.present ? data.id.value : this.id,
      platform: data.platform.present ? data.platform.value : this.platform,
      username: data.username.present ? data.username.value : this.username,
      snapshotDate: data.snapshotDate.present
          ? data.snapshotDate.value
          : this.snapshotDate,
      primaryScore: data.primaryScore.present
          ? data.primaryScore.value
          : this.primaryScore,
      secondaryCount: data.secondaryCount.present
          ? data.secondaryCount.value
          : this.secondaryCount,
      metricA: data.metricA.present ? data.metricA.value : this.metricA,
      metricB: data.metricB.present ? data.metricB.value : this.metricB,
      metricC: data.metricC.present ? data.metricC.value : this.metricC,
      streakDays: data.streakDays.present
          ? data.streakDays.value
          : this.streakDays,
      rankAtSnapshot: data.rankAtSnapshot.present
          ? data.rankAtSnapshot.value
          : this.rankAtSnapshot,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoricalSnapshot(')
          ..write('id: $id, ')
          ..write('platform: $platform, ')
          ..write('username: $username, ')
          ..write('snapshotDate: $snapshotDate, ')
          ..write('primaryScore: $primaryScore, ')
          ..write('secondaryCount: $secondaryCount, ')
          ..write('metricA: $metricA, ')
          ..write('metricB: $metricB, ')
          ..write('metricC: $metricC, ')
          ..write('streakDays: $streakDays, ')
          ..write('rankAtSnapshot: $rankAtSnapshot, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    platform,
    username,
    snapshotDate,
    primaryScore,
    secondaryCount,
    metricA,
    metricB,
    metricC,
    streakDays,
    rankAtSnapshot,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoricalSnapshot &&
          other.id == this.id &&
          other.platform == this.platform &&
          other.username == this.username &&
          other.snapshotDate == this.snapshotDate &&
          other.primaryScore == this.primaryScore &&
          other.secondaryCount == this.secondaryCount &&
          other.metricA == this.metricA &&
          other.metricB == this.metricB &&
          other.metricC == this.metricC &&
          other.streakDays == this.streakDays &&
          other.rankAtSnapshot == this.rankAtSnapshot &&
          other.syncedAt == this.syncedAt);
}

class HistoricalSnapshotsCompanion extends UpdateCompanion<HistoricalSnapshot> {
  final Value<int> id;
  final Value<String> platform;
  final Value<String> username;
  final Value<String> snapshotDate;
  final Value<int> primaryScore;
  final Value<int> secondaryCount;
  final Value<int?> metricA;
  final Value<int?> metricB;
  final Value<int?> metricC;
  final Value<int?> streakDays;
  final Value<int?> rankAtSnapshot;
  final Value<DateTime> syncedAt;
  const HistoricalSnapshotsCompanion({
    this.id = const Value.absent(),
    this.platform = const Value.absent(),
    this.username = const Value.absent(),
    this.snapshotDate = const Value.absent(),
    this.primaryScore = const Value.absent(),
    this.secondaryCount = const Value.absent(),
    this.metricA = const Value.absent(),
    this.metricB = const Value.absent(),
    this.metricC = const Value.absent(),
    this.streakDays = const Value.absent(),
    this.rankAtSnapshot = const Value.absent(),
    this.syncedAt = const Value.absent(),
  });
  HistoricalSnapshotsCompanion.insert({
    this.id = const Value.absent(),
    required String platform,
    required String username,
    required String snapshotDate,
    this.primaryScore = const Value.absent(),
    this.secondaryCount = const Value.absent(),
    this.metricA = const Value.absent(),
    this.metricB = const Value.absent(),
    this.metricC = const Value.absent(),
    this.streakDays = const Value.absent(),
    this.rankAtSnapshot = const Value.absent(),
    required DateTime syncedAt,
  }) : platform = Value(platform),
       username = Value(username),
       snapshotDate = Value(snapshotDate),
       syncedAt = Value(syncedAt);
  static Insertable<HistoricalSnapshot> custom({
    Expression<int>? id,
    Expression<String>? platform,
    Expression<String>? username,
    Expression<String>? snapshotDate,
    Expression<int>? primaryScore,
    Expression<int>? secondaryCount,
    Expression<int>? metricA,
    Expression<int>? metricB,
    Expression<int>? metricC,
    Expression<int>? streakDays,
    Expression<int>? rankAtSnapshot,
    Expression<DateTime>? syncedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (platform != null) 'platform': platform,
      if (username != null) 'username': username,
      if (snapshotDate != null) 'snapshot_date': snapshotDate,
      if (primaryScore != null) 'primary_score': primaryScore,
      if (secondaryCount != null) 'secondary_count': secondaryCount,
      if (metricA != null) 'metric_a': metricA,
      if (metricB != null) 'metric_b': metricB,
      if (metricC != null) 'metric_c': metricC,
      if (streakDays != null) 'streak_days': streakDays,
      if (rankAtSnapshot != null) 'rank_at_snapshot': rankAtSnapshot,
      if (syncedAt != null) 'synced_at': syncedAt,
    });
  }

  HistoricalSnapshotsCompanion copyWith({
    Value<int>? id,
    Value<String>? platform,
    Value<String>? username,
    Value<String>? snapshotDate,
    Value<int>? primaryScore,
    Value<int>? secondaryCount,
    Value<int?>? metricA,
    Value<int?>? metricB,
    Value<int?>? metricC,
    Value<int?>? streakDays,
    Value<int?>? rankAtSnapshot,
    Value<DateTime>? syncedAt,
  }) {
    return HistoricalSnapshotsCompanion(
      id: id ?? this.id,
      platform: platform ?? this.platform,
      username: username ?? this.username,
      snapshotDate: snapshotDate ?? this.snapshotDate,
      primaryScore: primaryScore ?? this.primaryScore,
      secondaryCount: secondaryCount ?? this.secondaryCount,
      metricA: metricA ?? this.metricA,
      metricB: metricB ?? this.metricB,
      metricC: metricC ?? this.metricC,
      streakDays: streakDays ?? this.streakDays,
      rankAtSnapshot: rankAtSnapshot ?? this.rankAtSnapshot,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (snapshotDate.present) {
      map['snapshot_date'] = Variable<String>(snapshotDate.value);
    }
    if (primaryScore.present) {
      map['primary_score'] = Variable<int>(primaryScore.value);
    }
    if (secondaryCount.present) {
      map['secondary_count'] = Variable<int>(secondaryCount.value);
    }
    if (metricA.present) {
      map['metric_a'] = Variable<int>(metricA.value);
    }
    if (metricB.present) {
      map['metric_b'] = Variable<int>(metricB.value);
    }
    if (metricC.present) {
      map['metric_c'] = Variable<int>(metricC.value);
    }
    if (streakDays.present) {
      map['streak_days'] = Variable<int>(streakDays.value);
    }
    if (rankAtSnapshot.present) {
      map['rank_at_snapshot'] = Variable<int>(rankAtSnapshot.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoricalSnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('platform: $platform, ')
          ..write('username: $username, ')
          ..write('snapshotDate: $snapshotDate, ')
          ..write('primaryScore: $primaryScore, ')
          ..write('secondaryCount: $secondaryCount, ')
          ..write('metricA: $metricA, ')
          ..write('metricB: $metricB, ')
          ..write('metricC: $metricC, ')
          ..write('streakDays: $streakDays, ')
          ..write('rankAtSnapshot: $rankAtSnapshot, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }
}

class $CachedAnnouncementsTable extends CachedAnnouncements
    with TableInfo<$CachedAnnouncementsTable, CachedAnnouncement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedAnnouncementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> publishedAt = GeneratedColumn<DateTime>(
    'published_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _externalUrlMeta = const VerificationMeta(
    'externalUrl',
  );
  @override
  late final GeneratedColumn<String> externalUrl = GeneratedColumn<String>(
    'external_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _internalRouteMeta = const VerificationMeta(
    'internalRoute',
  );
  @override
  late final GeneratedColumn<String> internalRoute = GeneratedColumn<String>(
    'internal_route',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionTagMeta = const VerificationMeta(
    'versionTag',
  );
  @override
  late final GeneratedColumn<String> versionTag = GeneratedColumn<String>(
    'version_tag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  @override
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
    'is_read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    summary,
    body,
    category,
    priority,
    publishedAt,
    imageUrl,
    externalUrl,
    internalRoute,
    versionTag,
    isRead,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_announcements';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedAnnouncement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('published_at')) {
      context.handle(
        _publishedAtMeta,
        publishedAt.isAcceptableOrUnknown(
          data['published_at']!,
          _publishedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publishedAtMeta);
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('external_url')) {
      context.handle(
        _externalUrlMeta,
        externalUrl.isAcceptableOrUnknown(
          data['external_url']!,
          _externalUrlMeta,
        ),
      );
    }
    if (data.containsKey('internal_route')) {
      context.handle(
        _internalRouteMeta,
        internalRoute.isAcceptableOrUnknown(
          data['internal_route']!,
          _internalRouteMeta,
        ),
      );
    }
    if (data.containsKey('version_tag')) {
      context.handle(
        _versionTagMeta,
        versionTag.isAcceptableOrUnknown(data['version_tag']!, _versionTagMeta),
      );
    }
    if (data.containsKey('is_read')) {
      context.handle(
        _isReadMeta,
        isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedAnnouncement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedAnnouncement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}published_at'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      externalUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_url'],
      ),
      internalRoute: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}internal_route'],
      ),
      versionTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version_tag'],
      ),
      isRead: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_read'],
      )!,
    );
  }

  @override
  $CachedAnnouncementsTable createAlias(String alias) {
    return $CachedAnnouncementsTable(attachedDatabase, alias);
  }
}

class CachedAnnouncement extends DataClass
    implements Insertable<CachedAnnouncement> {
  final String id;
  final String title;
  final String summary;
  final String body;
  final String category;
  final String priority;
  final DateTime publishedAt;
  final String? imageUrl;
  final String? externalUrl;
  final String? internalRoute;
  final String? versionTag;
  final bool isRead;
  const CachedAnnouncement({
    required this.id,
    required this.title,
    required this.summary,
    required this.body,
    required this.category,
    required this.priority,
    required this.publishedAt,
    this.imageUrl,
    this.externalUrl,
    this.internalRoute,
    this.versionTag,
    required this.isRead,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['summary'] = Variable<String>(summary);
    map['body'] = Variable<String>(body);
    map['category'] = Variable<String>(category);
    map['priority'] = Variable<String>(priority);
    map['published_at'] = Variable<DateTime>(publishedAt);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    if (!nullToAbsent || externalUrl != null) {
      map['external_url'] = Variable<String>(externalUrl);
    }
    if (!nullToAbsent || internalRoute != null) {
      map['internal_route'] = Variable<String>(internalRoute);
    }
    if (!nullToAbsent || versionTag != null) {
      map['version_tag'] = Variable<String>(versionTag);
    }
    map['is_read'] = Variable<bool>(isRead);
    return map;
  }

  CachedAnnouncementsCompanion toCompanion(bool nullToAbsent) {
    return CachedAnnouncementsCompanion(
      id: Value(id),
      title: Value(title),
      summary: Value(summary),
      body: Value(body),
      category: Value(category),
      priority: Value(priority),
      publishedAt: Value(publishedAt),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      externalUrl: externalUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(externalUrl),
      internalRoute: internalRoute == null && nullToAbsent
          ? const Value.absent()
          : Value(internalRoute),
      versionTag: versionTag == null && nullToAbsent
          ? const Value.absent()
          : Value(versionTag),
      isRead: Value(isRead),
    );
  }

  factory CachedAnnouncement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedAnnouncement(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      summary: serializer.fromJson<String>(json['summary']),
      body: serializer.fromJson<String>(json['body']),
      category: serializer.fromJson<String>(json['category']),
      priority: serializer.fromJson<String>(json['priority']),
      publishedAt: serializer.fromJson<DateTime>(json['publishedAt']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      externalUrl: serializer.fromJson<String?>(json['externalUrl']),
      internalRoute: serializer.fromJson<String?>(json['internalRoute']),
      versionTag: serializer.fromJson<String?>(json['versionTag']),
      isRead: serializer.fromJson<bool>(json['isRead']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'summary': serializer.toJson<String>(summary),
      'body': serializer.toJson<String>(body),
      'category': serializer.toJson<String>(category),
      'priority': serializer.toJson<String>(priority),
      'publishedAt': serializer.toJson<DateTime>(publishedAt),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'externalUrl': serializer.toJson<String?>(externalUrl),
      'internalRoute': serializer.toJson<String?>(internalRoute),
      'versionTag': serializer.toJson<String?>(versionTag),
      'isRead': serializer.toJson<bool>(isRead),
    };
  }

  CachedAnnouncement copyWith({
    String? id,
    String? title,
    String? summary,
    String? body,
    String? category,
    String? priority,
    DateTime? publishedAt,
    Value<String?> imageUrl = const Value.absent(),
    Value<String?> externalUrl = const Value.absent(),
    Value<String?> internalRoute = const Value.absent(),
    Value<String?> versionTag = const Value.absent(),
    bool? isRead,
  }) => CachedAnnouncement(
    id: id ?? this.id,
    title: title ?? this.title,
    summary: summary ?? this.summary,
    body: body ?? this.body,
    category: category ?? this.category,
    priority: priority ?? this.priority,
    publishedAt: publishedAt ?? this.publishedAt,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    externalUrl: externalUrl.present ? externalUrl.value : this.externalUrl,
    internalRoute: internalRoute.present
        ? internalRoute.value
        : this.internalRoute,
    versionTag: versionTag.present ? versionTag.value : this.versionTag,
    isRead: isRead ?? this.isRead,
  );
  CachedAnnouncement copyWithCompanion(CachedAnnouncementsCompanion data) {
    return CachedAnnouncement(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      summary: data.summary.present ? data.summary.value : this.summary,
      body: data.body.present ? data.body.value : this.body,
      category: data.category.present ? data.category.value : this.category,
      priority: data.priority.present ? data.priority.value : this.priority,
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      externalUrl: data.externalUrl.present
          ? data.externalUrl.value
          : this.externalUrl,
      internalRoute: data.internalRoute.present
          ? data.internalRoute.value
          : this.internalRoute,
      versionTag: data.versionTag.present
          ? data.versionTag.value
          : this.versionTag,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedAnnouncement(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('body: $body, ')
          ..write('category: $category, ')
          ..write('priority: $priority, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('externalUrl: $externalUrl, ')
          ..write('internalRoute: $internalRoute, ')
          ..write('versionTag: $versionTag, ')
          ..write('isRead: $isRead')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    summary,
    body,
    category,
    priority,
    publishedAt,
    imageUrl,
    externalUrl,
    internalRoute,
    versionTag,
    isRead,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedAnnouncement &&
          other.id == this.id &&
          other.title == this.title &&
          other.summary == this.summary &&
          other.body == this.body &&
          other.category == this.category &&
          other.priority == this.priority &&
          other.publishedAt == this.publishedAt &&
          other.imageUrl == this.imageUrl &&
          other.externalUrl == this.externalUrl &&
          other.internalRoute == this.internalRoute &&
          other.versionTag == this.versionTag &&
          other.isRead == this.isRead);
}

class CachedAnnouncementsCompanion extends UpdateCompanion<CachedAnnouncement> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> summary;
  final Value<String> body;
  final Value<String> category;
  final Value<String> priority;
  final Value<DateTime> publishedAt;
  final Value<String?> imageUrl;
  final Value<String?> externalUrl;
  final Value<String?> internalRoute;
  final Value<String?> versionTag;
  final Value<bool> isRead;
  final Value<int> rowid;
  const CachedAnnouncementsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.body = const Value.absent(),
    this.category = const Value.absent(),
    this.priority = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.externalUrl = const Value.absent(),
    this.internalRoute = const Value.absent(),
    this.versionTag = const Value.absent(),
    this.isRead = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedAnnouncementsCompanion.insert({
    required String id,
    required String title,
    required String summary,
    required String body,
    required String category,
    required String priority,
    required DateTime publishedAt,
    this.imageUrl = const Value.absent(),
    this.externalUrl = const Value.absent(),
    this.internalRoute = const Value.absent(),
    this.versionTag = const Value.absent(),
    this.isRead = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       summary = Value(summary),
       body = Value(body),
       category = Value(category),
       priority = Value(priority),
       publishedAt = Value(publishedAt);
  static Insertable<CachedAnnouncement> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? summary,
    Expression<String>? body,
    Expression<String>? category,
    Expression<String>? priority,
    Expression<DateTime>? publishedAt,
    Expression<String>? imageUrl,
    Expression<String>? externalUrl,
    Expression<String>? internalRoute,
    Expression<String>? versionTag,
    Expression<bool>? isRead,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (body != null) 'body': body,
      if (category != null) 'category': category,
      if (priority != null) 'priority': priority,
      if (publishedAt != null) 'published_at': publishedAt,
      if (imageUrl != null) 'image_url': imageUrl,
      if (externalUrl != null) 'external_url': externalUrl,
      if (internalRoute != null) 'internal_route': internalRoute,
      if (versionTag != null) 'version_tag': versionTag,
      if (isRead != null) 'is_read': isRead,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedAnnouncementsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? summary,
    Value<String>? body,
    Value<String>? category,
    Value<String>? priority,
    Value<DateTime>? publishedAt,
    Value<String?>? imageUrl,
    Value<String?>? externalUrl,
    Value<String?>? internalRoute,
    Value<String?>? versionTag,
    Value<bool>? isRead,
    Value<int>? rowid,
  }) {
    return CachedAnnouncementsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      body: body ?? this.body,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      publishedAt: publishedAt ?? this.publishedAt,
      imageUrl: imageUrl ?? this.imageUrl,
      externalUrl: externalUrl ?? this.externalUrl,
      internalRoute: internalRoute ?? this.internalRoute,
      versionTag: versionTag ?? this.versionTag,
      isRead: isRead ?? this.isRead,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<DateTime>(publishedAt.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (externalUrl.present) {
      map['external_url'] = Variable<String>(externalUrl.value);
    }
    if (internalRoute.present) {
      map['internal_route'] = Variable<String>(internalRoute.value);
    }
    if (versionTag.present) {
      map['version_tag'] = Variable<String>(versionTag.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedAnnouncementsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('body: $body, ')
          ..write('category: $category, ')
          ..write('priority: $priority, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('externalUrl: $externalUrl, ')
          ..write('internalRoute: $internalRoute, ')
          ..write('versionTag: $versionTag, ')
          ..write('isRead: $isRead, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InstallationInfosTable extends InstallationInfos
    with TableInfo<$InstallationInfosTable, InstallationInfo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstallationInfosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _installationIdMeta = const VerificationMeta(
    'installationId',
  );
  @override
  late final GeneratedColumn<String> installationId = GeneratedColumn<String>(
    'installation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _registeredWithBackendMeta =
      const VerificationMeta('registeredWithBackend');
  @override
  late final GeneratedColumn<bool> registeredWithBackend =
      GeneratedColumn<bool>(
        'registered_with_backend',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("registered_with_backend" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _fcmTokenMeta = const VerificationMeta(
    'fcmToken',
  );
  @override
  late final GeneratedColumn<String> fcmToken = GeneratedColumn<String>(
    'fcm_token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastHeartbeatAtMeta = const VerificationMeta(
    'lastHeartbeatAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastHeartbeatAt =
      GeneratedColumn<DateTime>(
        'last_heartbeat_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    installationId,
    registeredWithBackend,
    fcmToken,
    createdAt,
    lastHeartbeatAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'installation_infos';
  @override
  VerificationContext validateIntegrity(
    Insertable<InstallationInfo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('installation_id')) {
      context.handle(
        _installationIdMeta,
        installationId.isAcceptableOrUnknown(
          data['installation_id']!,
          _installationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_installationIdMeta);
    }
    if (data.containsKey('registered_with_backend')) {
      context.handle(
        _registeredWithBackendMeta,
        registeredWithBackend.isAcceptableOrUnknown(
          data['registered_with_backend']!,
          _registeredWithBackendMeta,
        ),
      );
    }
    if (data.containsKey('fcm_token')) {
      context.handle(
        _fcmTokenMeta,
        fcmToken.isAcceptableOrUnknown(data['fcm_token']!, _fcmTokenMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_heartbeat_at')) {
      context.handle(
        _lastHeartbeatAtMeta,
        lastHeartbeatAt.isAcceptableOrUnknown(
          data['last_heartbeat_at']!,
          _lastHeartbeatAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InstallationInfo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InstallationInfo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      installationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}installation_id'],
      )!,
      registeredWithBackend: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}registered_with_backend'],
      )!,
      fcmToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fcm_token'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      lastHeartbeatAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_heartbeat_at'],
      ),
    );
  }

  @override
  $InstallationInfosTable createAlias(String alias) {
    return $InstallationInfosTable(attachedDatabase, alias);
  }
}

class InstallationInfo extends DataClass
    implements Insertable<InstallationInfo> {
  final int id;
  final String installationId;
  final bool registeredWithBackend;
  final String? fcmToken;
  final DateTime createdAt;
  final DateTime? lastHeartbeatAt;
  const InstallationInfo({
    required this.id,
    required this.installationId,
    required this.registeredWithBackend,
    this.fcmToken,
    required this.createdAt,
    this.lastHeartbeatAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['installation_id'] = Variable<String>(installationId);
    map['registered_with_backend'] = Variable<bool>(registeredWithBackend);
    if (!nullToAbsent || fcmToken != null) {
      map['fcm_token'] = Variable<String>(fcmToken);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || lastHeartbeatAt != null) {
      map['last_heartbeat_at'] = Variable<DateTime>(lastHeartbeatAt);
    }
    return map;
  }

  InstallationInfosCompanion toCompanion(bool nullToAbsent) {
    return InstallationInfosCompanion(
      id: Value(id),
      installationId: Value(installationId),
      registeredWithBackend: Value(registeredWithBackend),
      fcmToken: fcmToken == null && nullToAbsent
          ? const Value.absent()
          : Value(fcmToken),
      createdAt: Value(createdAt),
      lastHeartbeatAt: lastHeartbeatAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastHeartbeatAt),
    );
  }

  factory InstallationInfo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InstallationInfo(
      id: serializer.fromJson<int>(json['id']),
      installationId: serializer.fromJson<String>(json['installationId']),
      registeredWithBackend: serializer.fromJson<bool>(
        json['registeredWithBackend'],
      ),
      fcmToken: serializer.fromJson<String?>(json['fcmToken']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      lastHeartbeatAt: serializer.fromJson<DateTime?>(json['lastHeartbeatAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'installationId': serializer.toJson<String>(installationId),
      'registeredWithBackend': serializer.toJson<bool>(registeredWithBackend),
      'fcmToken': serializer.toJson<String?>(fcmToken),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'lastHeartbeatAt': serializer.toJson<DateTime?>(lastHeartbeatAt),
    };
  }

  InstallationInfo copyWith({
    int? id,
    String? installationId,
    bool? registeredWithBackend,
    Value<String?> fcmToken = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> lastHeartbeatAt = const Value.absent(),
  }) => InstallationInfo(
    id: id ?? this.id,
    installationId: installationId ?? this.installationId,
    registeredWithBackend: registeredWithBackend ?? this.registeredWithBackend,
    fcmToken: fcmToken.present ? fcmToken.value : this.fcmToken,
    createdAt: createdAt ?? this.createdAt,
    lastHeartbeatAt: lastHeartbeatAt.present
        ? lastHeartbeatAt.value
        : this.lastHeartbeatAt,
  );
  InstallationInfo copyWithCompanion(InstallationInfosCompanion data) {
    return InstallationInfo(
      id: data.id.present ? data.id.value : this.id,
      installationId: data.installationId.present
          ? data.installationId.value
          : this.installationId,
      registeredWithBackend: data.registeredWithBackend.present
          ? data.registeredWithBackend.value
          : this.registeredWithBackend,
      fcmToken: data.fcmToken.present ? data.fcmToken.value : this.fcmToken,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastHeartbeatAt: data.lastHeartbeatAt.present
          ? data.lastHeartbeatAt.value
          : this.lastHeartbeatAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InstallationInfo(')
          ..write('id: $id, ')
          ..write('installationId: $installationId, ')
          ..write('registeredWithBackend: $registeredWithBackend, ')
          ..write('fcmToken: $fcmToken, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastHeartbeatAt: $lastHeartbeatAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    installationId,
    registeredWithBackend,
    fcmToken,
    createdAt,
    lastHeartbeatAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InstallationInfo &&
          other.id == this.id &&
          other.installationId == this.installationId &&
          other.registeredWithBackend == this.registeredWithBackend &&
          other.fcmToken == this.fcmToken &&
          other.createdAt == this.createdAt &&
          other.lastHeartbeatAt == this.lastHeartbeatAt);
}

class InstallationInfosCompanion extends UpdateCompanion<InstallationInfo> {
  final Value<int> id;
  final Value<String> installationId;
  final Value<bool> registeredWithBackend;
  final Value<String?> fcmToken;
  final Value<DateTime> createdAt;
  final Value<DateTime?> lastHeartbeatAt;
  const InstallationInfosCompanion({
    this.id = const Value.absent(),
    this.installationId = const Value.absent(),
    this.registeredWithBackend = const Value.absent(),
    this.fcmToken = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastHeartbeatAt = const Value.absent(),
  });
  InstallationInfosCompanion.insert({
    this.id = const Value.absent(),
    required String installationId,
    this.registeredWithBackend = const Value.absent(),
    this.fcmToken = const Value.absent(),
    required DateTime createdAt,
    this.lastHeartbeatAt = const Value.absent(),
  }) : installationId = Value(installationId),
       createdAt = Value(createdAt);
  static Insertable<InstallationInfo> custom({
    Expression<int>? id,
    Expression<String>? installationId,
    Expression<bool>? registeredWithBackend,
    Expression<String>? fcmToken,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? lastHeartbeatAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (installationId != null) 'installation_id': installationId,
      if (registeredWithBackend != null)
        'registered_with_backend': registeredWithBackend,
      if (fcmToken != null) 'fcm_token': fcmToken,
      if (createdAt != null) 'created_at': createdAt,
      if (lastHeartbeatAt != null) 'last_heartbeat_at': lastHeartbeatAt,
    });
  }

  InstallationInfosCompanion copyWith({
    Value<int>? id,
    Value<String>? installationId,
    Value<bool>? registeredWithBackend,
    Value<String?>? fcmToken,
    Value<DateTime>? createdAt,
    Value<DateTime?>? lastHeartbeatAt,
  }) {
    return InstallationInfosCompanion(
      id: id ?? this.id,
      installationId: installationId ?? this.installationId,
      registeredWithBackend:
          registeredWithBackend ?? this.registeredWithBackend,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt ?? this.createdAt,
      lastHeartbeatAt: lastHeartbeatAt ?? this.lastHeartbeatAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (installationId.present) {
      map['installation_id'] = Variable<String>(installationId.value);
    }
    if (registeredWithBackend.present) {
      map['registered_with_backend'] = Variable<bool>(
        registeredWithBackend.value,
      );
    }
    if (fcmToken.present) {
      map['fcm_token'] = Variable<String>(fcmToken.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (lastHeartbeatAt.present) {
      map['last_heartbeat_at'] = Variable<DateTime>(lastHeartbeatAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InstallationInfosCompanion(')
          ..write('id: $id, ')
          ..write('installationId: $installationId, ')
          ..write('registeredWithBackend: $registeredWithBackend, ')
          ..write('fcmToken: $fcmToken, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastHeartbeatAt: $lastHeartbeatAt')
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
  late final $TrackedGitHubPlayersTable trackedGitHubPlayers =
      $TrackedGitHubPlayersTable(this);
  late final $HistoricalSnapshotsTable historicalSnapshots =
      $HistoricalSnapshotsTable(this);
  late final $CachedAnnouncementsTable cachedAnnouncements =
      $CachedAnnouncementsTable(this);
  late final $InstallationInfosTable installationInfos =
      $InstallationInfosTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    arenaConfigs,
    trackedPlayers,
    activityLogs,
    trackedGitHubPlayers,
    historicalSnapshots,
    cachedAnnouncements,
    installationInfos,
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
typedef $$TrackedGitHubPlayersTableCreateCompanionBuilder =
    TrackedGitHubPlayersCompanion Function({
      required String username,
      Value<bool> isCurrentUser,
      Value<String?> displayName,
      Value<String?> avatarUrl,
      Value<String?> bio,
      Value<int> publicRepos,
      Value<int> followers,
      Value<int> following,
      Value<int> totalStars,
      Value<int> totalForks,
      Value<int?> totalContributions,
      Value<int?> weeklyContributions,
      Value<int?> monthlyContributions,
      Value<int?> yearlyContributions,
      Value<int?> currentStreak,
      Value<int?> longestStreak,
      Value<int?> pullRequestsOpened,
      Value<int?> pullRequestsMerged,
      Value<int?> issuesOpened,
      Value<int?> issuesClosed,
      Value<int?> reviewsSubmitted,
      Value<double?> activityGrowthPercent,
      Value<String?> extraJson,
      Value<DateTime?> lastSyncedAt,
      Value<int?> currentRank,
      Value<int?> previousRank,
      Value<bool> isTied,
      Value<int> rowid,
    });
typedef $$TrackedGitHubPlayersTableUpdateCompanionBuilder =
    TrackedGitHubPlayersCompanion Function({
      Value<String> username,
      Value<bool> isCurrentUser,
      Value<String?> displayName,
      Value<String?> avatarUrl,
      Value<String?> bio,
      Value<int> publicRepos,
      Value<int> followers,
      Value<int> following,
      Value<int> totalStars,
      Value<int> totalForks,
      Value<int?> totalContributions,
      Value<int?> weeklyContributions,
      Value<int?> monthlyContributions,
      Value<int?> yearlyContributions,
      Value<int?> currentStreak,
      Value<int?> longestStreak,
      Value<int?> pullRequestsOpened,
      Value<int?> pullRequestsMerged,
      Value<int?> issuesOpened,
      Value<int?> issuesClosed,
      Value<int?> reviewsSubmitted,
      Value<double?> activityGrowthPercent,
      Value<String?> extraJson,
      Value<DateTime?> lastSyncedAt,
      Value<int?> currentRank,
      Value<int?> previousRank,
      Value<bool> isTied,
      Value<int> rowid,
    });

class $$TrackedGitHubPlayersTableFilterComposer
    extends Composer<_$AppDatabase, $TrackedGitHubPlayersTable> {
  $$TrackedGitHubPlayersTableFilterComposer({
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

  ColumnFilters<String> get bio => $composableBuilder(
    column: $table.bio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get publicRepos => $composableBuilder(
    column: $table.publicRepos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get followers => $composableBuilder(
    column: $table.followers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get following => $composableBuilder(
    column: $table.following,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalStars => $composableBuilder(
    column: $table.totalStars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalForks => $composableBuilder(
    column: $table.totalForks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalContributions => $composableBuilder(
    column: $table.totalContributions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeklyContributions => $composableBuilder(
    column: $table.weeklyContributions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlyContributions => $composableBuilder(
    column: $table.monthlyContributions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get yearlyContributions => $composableBuilder(
    column: $table.yearlyContributions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pullRequestsOpened => $composableBuilder(
    column: $table.pullRequestsOpened,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pullRequestsMerged => $composableBuilder(
    column: $table.pullRequestsMerged,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get issuesOpened => $composableBuilder(
    column: $table.issuesOpened,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get issuesClosed => $composableBuilder(
    column: $table.issuesClosed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewsSubmitted => $composableBuilder(
    column: $table.reviewsSubmitted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get activityGrowthPercent => $composableBuilder(
    column: $table.activityGrowthPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extraJson => $composableBuilder(
    column: $table.extraJson,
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

class $$TrackedGitHubPlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $TrackedGitHubPlayersTable> {
  $$TrackedGitHubPlayersTableOrderingComposer({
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

  ColumnOrderings<String> get bio => $composableBuilder(
    column: $table.bio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get publicRepos => $composableBuilder(
    column: $table.publicRepos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get followers => $composableBuilder(
    column: $table.followers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get following => $composableBuilder(
    column: $table.following,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalStars => $composableBuilder(
    column: $table.totalStars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalForks => $composableBuilder(
    column: $table.totalForks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalContributions => $composableBuilder(
    column: $table.totalContributions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeklyContributions => $composableBuilder(
    column: $table.weeklyContributions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyContributions => $composableBuilder(
    column: $table.monthlyContributions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get yearlyContributions => $composableBuilder(
    column: $table.yearlyContributions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pullRequestsOpened => $composableBuilder(
    column: $table.pullRequestsOpened,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pullRequestsMerged => $composableBuilder(
    column: $table.pullRequestsMerged,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get issuesOpened => $composableBuilder(
    column: $table.issuesOpened,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get issuesClosed => $composableBuilder(
    column: $table.issuesClosed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewsSubmitted => $composableBuilder(
    column: $table.reviewsSubmitted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get activityGrowthPercent => $composableBuilder(
    column: $table.activityGrowthPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extraJson => $composableBuilder(
    column: $table.extraJson,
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

class $$TrackedGitHubPlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrackedGitHubPlayersTable> {
  $$TrackedGitHubPlayersTableAnnotationComposer({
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

  GeneratedColumn<String> get bio =>
      $composableBuilder(column: $table.bio, builder: (column) => column);

  GeneratedColumn<int> get publicRepos => $composableBuilder(
    column: $table.publicRepos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get followers =>
      $composableBuilder(column: $table.followers, builder: (column) => column);

  GeneratedColumn<int> get following =>
      $composableBuilder(column: $table.following, builder: (column) => column);

  GeneratedColumn<int> get totalStars => $composableBuilder(
    column: $table.totalStars,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalForks => $composableBuilder(
    column: $table.totalForks,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalContributions => $composableBuilder(
    column: $table.totalContributions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weeklyContributions => $composableBuilder(
    column: $table.weeklyContributions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthlyContributions => $composableBuilder(
    column: $table.monthlyContributions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get yearlyContributions => $composableBuilder(
    column: $table.yearlyContributions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentStreak => $composableBuilder(
    column: $table.currentStreak,
    builder: (column) => column,
  );

  GeneratedColumn<int> get longestStreak => $composableBuilder(
    column: $table.longestStreak,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pullRequestsOpened => $composableBuilder(
    column: $table.pullRequestsOpened,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pullRequestsMerged => $composableBuilder(
    column: $table.pullRequestsMerged,
    builder: (column) => column,
  );

  GeneratedColumn<int> get issuesOpened => $composableBuilder(
    column: $table.issuesOpened,
    builder: (column) => column,
  );

  GeneratedColumn<int> get issuesClosed => $composableBuilder(
    column: $table.issuesClosed,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reviewsSubmitted => $composableBuilder(
    column: $table.reviewsSubmitted,
    builder: (column) => column,
  );

  GeneratedColumn<double> get activityGrowthPercent => $composableBuilder(
    column: $table.activityGrowthPercent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extraJson =>
      $composableBuilder(column: $table.extraJson, builder: (column) => column);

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

class $$TrackedGitHubPlayersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrackedGitHubPlayersTable,
          TrackedGitHubPlayer,
          $$TrackedGitHubPlayersTableFilterComposer,
          $$TrackedGitHubPlayersTableOrderingComposer,
          $$TrackedGitHubPlayersTableAnnotationComposer,
          $$TrackedGitHubPlayersTableCreateCompanionBuilder,
          $$TrackedGitHubPlayersTableUpdateCompanionBuilder,
          (
            TrackedGitHubPlayer,
            BaseReferences<
              _$AppDatabase,
              $TrackedGitHubPlayersTable,
              TrackedGitHubPlayer
            >,
          ),
          TrackedGitHubPlayer,
          PrefetchHooks Function()
        > {
  $$TrackedGitHubPlayersTableTableManager(
    _$AppDatabase db,
    $TrackedGitHubPlayersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackedGitHubPlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackedGitHubPlayersTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$TrackedGitHubPlayersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> username = const Value.absent(),
                Value<bool> isCurrentUser = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<String?> bio = const Value.absent(),
                Value<int> publicRepos = const Value.absent(),
                Value<int> followers = const Value.absent(),
                Value<int> following = const Value.absent(),
                Value<int> totalStars = const Value.absent(),
                Value<int> totalForks = const Value.absent(),
                Value<int?> totalContributions = const Value.absent(),
                Value<int?> weeklyContributions = const Value.absent(),
                Value<int?> monthlyContributions = const Value.absent(),
                Value<int?> yearlyContributions = const Value.absent(),
                Value<int?> currentStreak = const Value.absent(),
                Value<int?> longestStreak = const Value.absent(),
                Value<int?> pullRequestsOpened = const Value.absent(),
                Value<int?> pullRequestsMerged = const Value.absent(),
                Value<int?> issuesOpened = const Value.absent(),
                Value<int?> issuesClosed = const Value.absent(),
                Value<int?> reviewsSubmitted = const Value.absent(),
                Value<double?> activityGrowthPercent = const Value.absent(),
                Value<String?> extraJson = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<int?> currentRank = const Value.absent(),
                Value<int?> previousRank = const Value.absent(),
                Value<bool> isTied = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackedGitHubPlayersCompanion(
                username: username,
                isCurrentUser: isCurrentUser,
                displayName: displayName,
                avatarUrl: avatarUrl,
                bio: bio,
                publicRepos: publicRepos,
                followers: followers,
                following: following,
                totalStars: totalStars,
                totalForks: totalForks,
                totalContributions: totalContributions,
                weeklyContributions: weeklyContributions,
                monthlyContributions: monthlyContributions,
                yearlyContributions: yearlyContributions,
                currentStreak: currentStreak,
                longestStreak: longestStreak,
                pullRequestsOpened: pullRequestsOpened,
                pullRequestsMerged: pullRequestsMerged,
                issuesOpened: issuesOpened,
                issuesClosed: issuesClosed,
                reviewsSubmitted: reviewsSubmitted,
                activityGrowthPercent: activityGrowthPercent,
                extraJson: extraJson,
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
                Value<String?> bio = const Value.absent(),
                Value<int> publicRepos = const Value.absent(),
                Value<int> followers = const Value.absent(),
                Value<int> following = const Value.absent(),
                Value<int> totalStars = const Value.absent(),
                Value<int> totalForks = const Value.absent(),
                Value<int?> totalContributions = const Value.absent(),
                Value<int?> weeklyContributions = const Value.absent(),
                Value<int?> monthlyContributions = const Value.absent(),
                Value<int?> yearlyContributions = const Value.absent(),
                Value<int?> currentStreak = const Value.absent(),
                Value<int?> longestStreak = const Value.absent(),
                Value<int?> pullRequestsOpened = const Value.absent(),
                Value<int?> pullRequestsMerged = const Value.absent(),
                Value<int?> issuesOpened = const Value.absent(),
                Value<int?> issuesClosed = const Value.absent(),
                Value<int?> reviewsSubmitted = const Value.absent(),
                Value<double?> activityGrowthPercent = const Value.absent(),
                Value<String?> extraJson = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<int?> currentRank = const Value.absent(),
                Value<int?> previousRank = const Value.absent(),
                Value<bool> isTied = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackedGitHubPlayersCompanion.insert(
                username: username,
                isCurrentUser: isCurrentUser,
                displayName: displayName,
                avatarUrl: avatarUrl,
                bio: bio,
                publicRepos: publicRepos,
                followers: followers,
                following: following,
                totalStars: totalStars,
                totalForks: totalForks,
                totalContributions: totalContributions,
                weeklyContributions: weeklyContributions,
                monthlyContributions: monthlyContributions,
                yearlyContributions: yearlyContributions,
                currentStreak: currentStreak,
                longestStreak: longestStreak,
                pullRequestsOpened: pullRequestsOpened,
                pullRequestsMerged: pullRequestsMerged,
                issuesOpened: issuesOpened,
                issuesClosed: issuesClosed,
                reviewsSubmitted: reviewsSubmitted,
                activityGrowthPercent: activityGrowthPercent,
                extraJson: extraJson,
                lastSyncedAt: lastSyncedAt,
                currentRank: currentRank,
                previousRank: previousRank,
                isTied: isTied,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrackedGitHubPlayersTable, TrackedGitHubPlayer>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $TrackedGitHubPlayersTable,
                    TrackedGitHubPlayer
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrackedGitHubPlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrackedGitHubPlayersTable,
      TrackedGitHubPlayer,
      $$TrackedGitHubPlayersTableFilterComposer,
      $$TrackedGitHubPlayersTableOrderingComposer,
      $$TrackedGitHubPlayersTableAnnotationComposer,
      $$TrackedGitHubPlayersTableCreateCompanionBuilder,
      $$TrackedGitHubPlayersTableUpdateCompanionBuilder,
      (
        TrackedGitHubPlayer,
        BaseReferences<
          _$AppDatabase,
          $TrackedGitHubPlayersTable,
          TrackedGitHubPlayer
        >,
      ),
      TrackedGitHubPlayer,
      PrefetchHooks Function()
    >;
typedef $$HistoricalSnapshotsTableCreateCompanionBuilder =
    HistoricalSnapshotsCompanion Function({
      Value<int> id,
      required String platform,
      required String username,
      required String snapshotDate,
      Value<int> primaryScore,
      Value<int> secondaryCount,
      Value<int?> metricA,
      Value<int?> metricB,
      Value<int?> metricC,
      Value<int?> streakDays,
      Value<int?> rankAtSnapshot,
      required DateTime syncedAt,
    });
typedef $$HistoricalSnapshotsTableUpdateCompanionBuilder =
    HistoricalSnapshotsCompanion Function({
      Value<int> id,
      Value<String> platform,
      Value<String> username,
      Value<String> snapshotDate,
      Value<int> primaryScore,
      Value<int> secondaryCount,
      Value<int?> metricA,
      Value<int?> metricB,
      Value<int?> metricC,
      Value<int?> streakDays,
      Value<int?> rankAtSnapshot,
      Value<DateTime> syncedAt,
    });

class $$HistoricalSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $HistoricalSnapshotsTable> {
  $$HistoricalSnapshotsTableFilterComposer({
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

  ColumnFilters<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshotDate => $composableBuilder(
    column: $table.snapshotDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get primaryScore => $composableBuilder(
    column: $table.primaryScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get secondaryCount => $composableBuilder(
    column: $table.secondaryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get metricA => $composableBuilder(
    column: $table.metricA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get metricB => $composableBuilder(
    column: $table.metricB,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get metricC => $composableBuilder(
    column: $table.metricC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rankAtSnapshot => $composableBuilder(
    column: $table.rankAtSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HistoricalSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $HistoricalSnapshotsTable> {
  $$HistoricalSnapshotsTableOrderingComposer({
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

  ColumnOrderings<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshotDate => $composableBuilder(
    column: $table.snapshotDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get primaryScore => $composableBuilder(
    column: $table.primaryScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get secondaryCount => $composableBuilder(
    column: $table.secondaryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get metricA => $composableBuilder(
    column: $table.metricA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get metricB => $composableBuilder(
    column: $table.metricB,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get metricC => $composableBuilder(
    column: $table.metricC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rankAtSnapshot => $composableBuilder(
    column: $table.rankAtSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HistoricalSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HistoricalSnapshotsTable> {
  $$HistoricalSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get snapshotDate => $composableBuilder(
    column: $table.snapshotDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get primaryScore => $composableBuilder(
    column: $table.primaryScore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get secondaryCount => $composableBuilder(
    column: $table.secondaryCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get metricA =>
      $composableBuilder(column: $table.metricA, builder: (column) => column);

  GeneratedColumn<int> get metricB =>
      $composableBuilder(column: $table.metricB, builder: (column) => column);

  GeneratedColumn<int> get metricC =>
      $composableBuilder(column: $table.metricC, builder: (column) => column);

  GeneratedColumn<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rankAtSnapshot => $composableBuilder(
    column: $table.rankAtSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$HistoricalSnapshotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HistoricalSnapshotsTable,
          HistoricalSnapshot,
          $$HistoricalSnapshotsTableFilterComposer,
          $$HistoricalSnapshotsTableOrderingComposer,
          $$HistoricalSnapshotsTableAnnotationComposer,
          $$HistoricalSnapshotsTableCreateCompanionBuilder,
          $$HistoricalSnapshotsTableUpdateCompanionBuilder,
          (
            HistoricalSnapshot,
            BaseReferences<
              _$AppDatabase,
              $HistoricalSnapshotsTable,
              HistoricalSnapshot
            >,
          ),
          HistoricalSnapshot,
          PrefetchHooks Function()
        > {
  $$HistoricalSnapshotsTableTableManager(
    _$AppDatabase db,
    $HistoricalSnapshotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistoricalSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HistoricalSnapshotsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$HistoricalSnapshotsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> platform = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> snapshotDate = const Value.absent(),
                Value<int> primaryScore = const Value.absent(),
                Value<int> secondaryCount = const Value.absent(),
                Value<int?> metricA = const Value.absent(),
                Value<int?> metricB = const Value.absent(),
                Value<int?> metricC = const Value.absent(),
                Value<int?> streakDays = const Value.absent(),
                Value<int?> rankAtSnapshot = const Value.absent(),
                Value<DateTime> syncedAt = const Value.absent(),
              }) => HistoricalSnapshotsCompanion(
                id: id,
                platform: platform,
                username: username,
                snapshotDate: snapshotDate,
                primaryScore: primaryScore,
                secondaryCount: secondaryCount,
                metricA: metricA,
                metricB: metricB,
                metricC: metricC,
                streakDays: streakDays,
                rankAtSnapshot: rankAtSnapshot,
                syncedAt: syncedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String platform,
                required String username,
                required String snapshotDate,
                Value<int> primaryScore = const Value.absent(),
                Value<int> secondaryCount = const Value.absent(),
                Value<int?> metricA = const Value.absent(),
                Value<int?> metricB = const Value.absent(),
                Value<int?> metricC = const Value.absent(),
                Value<int?> streakDays = const Value.absent(),
                Value<int?> rankAtSnapshot = const Value.absent(),
                required DateTime syncedAt,
              }) => HistoricalSnapshotsCompanion.insert(
                id: id,
                platform: platform,
                username: username,
                snapshotDate: snapshotDate,
                primaryScore: primaryScore,
                secondaryCount: secondaryCount,
                metricA: metricA,
                metricB: metricB,
                metricC: metricC,
                streakDays: streakDays,
                rankAtSnapshot: rankAtSnapshot,
                syncedAt: syncedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HistoricalSnapshotsTable, HistoricalSnapshot>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $HistoricalSnapshotsTable,
                    HistoricalSnapshot
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HistoricalSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HistoricalSnapshotsTable,
      HistoricalSnapshot,
      $$HistoricalSnapshotsTableFilterComposer,
      $$HistoricalSnapshotsTableOrderingComposer,
      $$HistoricalSnapshotsTableAnnotationComposer,
      $$HistoricalSnapshotsTableCreateCompanionBuilder,
      $$HistoricalSnapshotsTableUpdateCompanionBuilder,
      (
        HistoricalSnapshot,
        BaseReferences<
          _$AppDatabase,
          $HistoricalSnapshotsTable,
          HistoricalSnapshot
        >,
      ),
      HistoricalSnapshot,
      PrefetchHooks Function()
    >;
typedef $$CachedAnnouncementsTableCreateCompanionBuilder =
    CachedAnnouncementsCompanion Function({
      required String id,
      required String title,
      required String summary,
      required String body,
      required String category,
      required String priority,
      required DateTime publishedAt,
      Value<String?> imageUrl,
      Value<String?> externalUrl,
      Value<String?> internalRoute,
      Value<String?> versionTag,
      Value<bool> isRead,
      Value<int> rowid,
    });
typedef $$CachedAnnouncementsTableUpdateCompanionBuilder =
    CachedAnnouncementsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> summary,
      Value<String> body,
      Value<String> category,
      Value<String> priority,
      Value<DateTime> publishedAt,
      Value<String?> imageUrl,
      Value<String?> externalUrl,
      Value<String?> internalRoute,
      Value<String?> versionTag,
      Value<bool> isRead,
      Value<int> rowid,
    });

class $$CachedAnnouncementsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedAnnouncementsTable> {
  $$CachedAnnouncementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalUrl => $composableBuilder(
    column: $table.externalUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get internalRoute => $composableBuilder(
    column: $table.internalRoute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versionTag => $composableBuilder(
    column: $table.versionTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedAnnouncementsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedAnnouncementsTable> {
  $$CachedAnnouncementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalUrl => $composableBuilder(
    column: $table.externalUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get internalRoute => $composableBuilder(
    column: $table.internalRoute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versionTag => $composableBuilder(
    column: $table.versionTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedAnnouncementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedAnnouncementsTable> {
  $$CachedAnnouncementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get externalUrl => $composableBuilder(
    column: $table.externalUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get internalRoute => $composableBuilder(
    column: $table.internalRoute,
    builder: (column) => column,
  );

  GeneratedColumn<String> get versionTag => $composableBuilder(
    column: $table.versionTag,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isRead =>
      $composableBuilder(column: $table.isRead, builder: (column) => column);
}

class $$CachedAnnouncementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedAnnouncementsTable,
          CachedAnnouncement,
          $$CachedAnnouncementsTableFilterComposer,
          $$CachedAnnouncementsTableOrderingComposer,
          $$CachedAnnouncementsTableAnnotationComposer,
          $$CachedAnnouncementsTableCreateCompanionBuilder,
          $$CachedAnnouncementsTableUpdateCompanionBuilder,
          (
            CachedAnnouncement,
            BaseReferences<
              _$AppDatabase,
              $CachedAnnouncementsTable,
              CachedAnnouncement
            >,
          ),
          CachedAnnouncement,
          PrefetchHooks Function()
        > {
  $$CachedAnnouncementsTableTableManager(
    _$AppDatabase db,
    $CachedAnnouncementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedAnnouncementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedAnnouncementsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedAnnouncementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<DateTime> publishedAt = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> externalUrl = const Value.absent(),
                Value<String?> internalRoute = const Value.absent(),
                Value<String?> versionTag = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedAnnouncementsCompanion(
                id: id,
                title: title,
                summary: summary,
                body: body,
                category: category,
                priority: priority,
                publishedAt: publishedAt,
                imageUrl: imageUrl,
                externalUrl: externalUrl,
                internalRoute: internalRoute,
                versionTag: versionTag,
                isRead: isRead,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String summary,
                required String body,
                required String category,
                required String priority,
                required DateTime publishedAt,
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> externalUrl = const Value.absent(),
                Value<String?> internalRoute = const Value.absent(),
                Value<String?> versionTag = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedAnnouncementsCompanion.insert(
                id: id,
                title: title,
                summary: summary,
                body: body,
                category: category,
                priority: priority,
                publishedAt: publishedAt,
                imageUrl: imageUrl,
                externalUrl: externalUrl,
                internalRoute: internalRoute,
                versionTag: versionTag,
                isRead: isRead,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedAnnouncementsTable, CachedAnnouncement>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedAnnouncementsTable,
                    CachedAnnouncement
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedAnnouncementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedAnnouncementsTable,
      CachedAnnouncement,
      $$CachedAnnouncementsTableFilterComposer,
      $$CachedAnnouncementsTableOrderingComposer,
      $$CachedAnnouncementsTableAnnotationComposer,
      $$CachedAnnouncementsTableCreateCompanionBuilder,
      $$CachedAnnouncementsTableUpdateCompanionBuilder,
      (
        CachedAnnouncement,
        BaseReferences<
          _$AppDatabase,
          $CachedAnnouncementsTable,
          CachedAnnouncement
        >,
      ),
      CachedAnnouncement,
      PrefetchHooks Function()
    >;
typedef $$InstallationInfosTableCreateCompanionBuilder =
    InstallationInfosCompanion Function({
      Value<int> id,
      required String installationId,
      Value<bool> registeredWithBackend,
      Value<String?> fcmToken,
      required DateTime createdAt,
      Value<DateTime?> lastHeartbeatAt,
    });
typedef $$InstallationInfosTableUpdateCompanionBuilder =
    InstallationInfosCompanion Function({
      Value<int> id,
      Value<String> installationId,
      Value<bool> registeredWithBackend,
      Value<String?> fcmToken,
      Value<DateTime> createdAt,
      Value<DateTime?> lastHeartbeatAt,
    });

class $$InstallationInfosTableFilterComposer
    extends Composer<_$AppDatabase, $InstallationInfosTable> {
  $$InstallationInfosTableFilterComposer({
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

  ColumnFilters<String> get installationId => $composableBuilder(
    column: $table.installationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get registeredWithBackend => $composableBuilder(
    column: $table.registeredWithBackend,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fcmToken => $composableBuilder(
    column: $table.fcmToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastHeartbeatAt => $composableBuilder(
    column: $table.lastHeartbeatAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InstallationInfosTableOrderingComposer
    extends Composer<_$AppDatabase, $InstallationInfosTable> {
  $$InstallationInfosTableOrderingComposer({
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

  ColumnOrderings<String> get installationId => $composableBuilder(
    column: $table.installationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get registeredWithBackend => $composableBuilder(
    column: $table.registeredWithBackend,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fcmToken => $composableBuilder(
    column: $table.fcmToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastHeartbeatAt => $composableBuilder(
    column: $table.lastHeartbeatAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InstallationInfosTableAnnotationComposer
    extends Composer<_$AppDatabase, $InstallationInfosTable> {
  $$InstallationInfosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get installationId => $composableBuilder(
    column: $table.installationId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get registeredWithBackend => $composableBuilder(
    column: $table.registeredWithBackend,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fcmToken =>
      $composableBuilder(column: $table.fcmToken, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastHeartbeatAt => $composableBuilder(
    column: $table.lastHeartbeatAt,
    builder: (column) => column,
  );
}

class $$InstallationInfosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InstallationInfosTable,
          InstallationInfo,
          $$InstallationInfosTableFilterComposer,
          $$InstallationInfosTableOrderingComposer,
          $$InstallationInfosTableAnnotationComposer,
          $$InstallationInfosTableCreateCompanionBuilder,
          $$InstallationInfosTableUpdateCompanionBuilder,
          (
            InstallationInfo,
            BaseReferences<
              _$AppDatabase,
              $InstallationInfosTable,
              InstallationInfo
            >,
          ),
          InstallationInfo,
          PrefetchHooks Function()
        > {
  $$InstallationInfosTableTableManager(
    _$AppDatabase db,
    $InstallationInfosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InstallationInfosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InstallationInfosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InstallationInfosTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> installationId = const Value.absent(),
                Value<bool> registeredWithBackend = const Value.absent(),
                Value<String?> fcmToken = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> lastHeartbeatAt = const Value.absent(),
              }) => InstallationInfosCompanion(
                id: id,
                installationId: installationId,
                registeredWithBackend: registeredWithBackend,
                fcmToken: fcmToken,
                createdAt: createdAt,
                lastHeartbeatAt: lastHeartbeatAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String installationId,
                Value<bool> registeredWithBackend = const Value.absent(),
                Value<String?> fcmToken = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> lastHeartbeatAt = const Value.absent(),
              }) => InstallationInfosCompanion.insert(
                id: id,
                installationId: installationId,
                registeredWithBackend: registeredWithBackend,
                fcmToken: fcmToken,
                createdAt: createdAt,
                lastHeartbeatAt: lastHeartbeatAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InstallationInfosTable, InstallationInfo>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $InstallationInfosTable,
                    InstallationInfo
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InstallationInfosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InstallationInfosTable,
      InstallationInfo,
      $$InstallationInfosTableFilterComposer,
      $$InstallationInfosTableOrderingComposer,
      $$InstallationInfosTableAnnotationComposer,
      $$InstallationInfosTableCreateCompanionBuilder,
      $$InstallationInfosTableUpdateCompanionBuilder,
      (
        InstallationInfo,
        BaseReferences<
          _$AppDatabase,
          $InstallationInfosTable,
          InstallationInfo
        >,
      ),
      InstallationInfo,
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
  $$TrackedGitHubPlayersTableTableManager get trackedGitHubPlayers =>
      $$TrackedGitHubPlayersTableTableManager(_db, _db.trackedGitHubPlayers);
  $$HistoricalSnapshotsTableTableManager get historicalSnapshots =>
      $$HistoricalSnapshotsTableTableManager(_db, _db.historicalSnapshots);
  $$CachedAnnouncementsTableTableManager get cachedAnnouncements =>
      $$CachedAnnouncementsTableTableManager(_db, _db.cachedAnnouncements);
  $$InstallationInfosTableTableManager get installationInfos =>
      $$InstallationInfosTableTableManager(_db, _db.installationInfos);
}
