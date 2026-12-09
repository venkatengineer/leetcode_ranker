import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/animations/rank_impact_banner.dart';
import '../../data/local_database/settings_store.dart';
import '../../data/repositories/arena_repository.dart';
import '../../models/activity_event.dart';
import '../../models/leetcode_profile.dart';
import '../../models/player.dart';
import '../../services/leetcode/leetcode_exceptions.dart';

enum AppLaunchStage { booting, onboarding, arena }

class ArenaController extends ChangeNotifier {
  ArenaController({
    required ArenaRepository repository,
    SettingsStore? settingsStore,
  })  : _repo = repository,
        _settingsStore = settingsStore ?? SettingsStore();

  final ArenaRepository _repo;
  final SettingsStore _settingsStore;

  AppLaunchStage _launchStage = AppLaunchStage.booting;
  List<Player> _players = const [];
  List<ActivityEvent> _activities = const [];
  DateTime? _lastSyncAt;
  String? _syncWarning;
  bool _isSyncing = false;
  bool _syncCompletedBanner = false;
  AppSettingsData _settings = const AppSettingsData();
  RankImpactNotice? _activeRankNotice;
  Timer? _noticeTimer;
  Timer? _syncDoneTimer;

  AppLaunchStage get launchStage => _launchStage;
  List<Player> get players => _players;
  List<ActivityEvent> get activities => _activities;
  DateTime? get lastSyncAt => _lastSyncAt;
  String? get syncWarning => _syncWarning;
  bool get isSyncing => _isSyncing;
  bool get syncCompletedBanner => _syncCompletedBanner;
  AppSettingsData get settings => _settings;
  RankImpactNotice? get activeRankNotice => _activeRankNotice;

  bool get reducedMotionOverride => _settings.reducedMotionOverride;
  bool get hapticsEnabled => _settings.hapticsEnabled;
  bool get showComparisonAlerts => _settings.showComparisonAlerts;
  String get weeklyTarget => _settings.weeklyTarget;

  Player? get currentUser {
    for (final p in _players) {
      if (p.isCurrentUser) return p;
    }
    return null;
  }

  int get totalParticipants => _players.length;

  int get squadWeeklySolves {
    var sum = 0;
    for (final p in _players) {
      final weekly = p.computeWeeklySolves();
      if (weekly != null) {
        sum += weekly.fold<int>(0, (a, b) => a + b);
      }
    }
    return sum;
  }

  Future<void> initialize() async {
    _settings = await _settingsStore.load();
    final snapshot = await _repo.loadSnapshot();
    _applySnapshot(snapshot);
    _launchStage = snapshot.onboardingCompleted && _players.isNotEmpty
        ? AppLaunchStage.arena
        : AppLaunchStage.onboarding;
    notifyListeners();
  }

  Future<LeetCodeProfile> validateLeetCodeUsername(String username) {
    return _repo.validateUsername(username);
  }

  Future<void> finishOnboarding({
    required LeetCodeProfile currentUserProfile,
    required List<LeetCodeProfile> friendProfiles,
  }) async {
    final snapshot = await _repo.completeOnboarding(
      currentUserProfile: currentUserProfile,
      friendProfiles: friendProfiles,
    );
    _applySnapshot(snapshot);
    _launchStage = AppLaunchStage.arena;
    notifyListeners();

    // Perform a live sync pass on entry so rankings & timestamps are fresh.
    await refreshArena(silentIfFresh: false);
  }

  Future<void> refreshArena({bool silentIfFresh = false}) async {
    if (_isSyncing) return;
    _isSyncing = true;
    _syncCompletedBanner = false;
    notifyListeners();

    final result = await _repo.syncAll();
    _applySnapshot(result.snapshot);
    _isSyncing = false;

    if (!result.hasFailures) {
      _syncWarning = null;
      _syncCompletedBanner = true;
      _syncDoneTimer?.cancel();
      _syncDoneTimer = Timer(const Duration(milliseconds: 2200), () {
        _syncCompletedBanner = false;
        notifyListeners();
      });
    } else {
      _syncWarning = result.errorMessage;
      _syncCompletedBanner = false;
    }

    if (_settings.showComparisonAlerts) {
      _detectRankImpactNotice();
    }

    notifyListeners();
  }

  void _detectRankImpactNotice() {
    Player? moved;
    for (final p in _players) {
      if (p.rankDelta != 0) {
        if (moved == null || p.isCurrentUser) {
          moved = p;
        }
      }
    }
    if (moved == null || moved.previousRank == null) return;

    _activeRankNotice = RankImpactNotice(
      username: moved.username,
      newRank: moved.rank,
      oldRank: moved.previousRank!,
      isRankUp: moved.rankDelta > 0,
    );
    _noticeTimer?.cancel();
    _noticeTimer = Timer(const Duration(milliseconds: 3600), () {
      _activeRankNotice = null;
      notifyListeners();
    });
  }

  void dismissRankNotice() {
    _noticeTimer?.cancel();
    _activeRankNotice = null;
    notifyListeners();
  }

  /// Validates and adds a friend from the Friends screen.
  /// Returns null on success, or a human-readable error message.
  Future<String?> addFriendByUsername(String rawUsername) async {
    final normalized = rawUsername.trim();
    if (normalized.isEmpty) {
      return 'Enter a LeetCode username.';
    }
    final me = currentUser;
    if (me != null && me.username.toLowerCase() == normalized.toLowerCase()) {
      return 'You cannot add your own username as a friend.';
    }
    final duplicate = _players.any(
      (p) => p.username.toLowerCase() == normalized.toLowerCase(),
    );
    if (duplicate) {
      return '@$normalized is already in your leaderboard.';
    }

    try {
      final profile = await _repo.validateUsername(normalized);
      if (me != null &&
          me.username.toLowerCase() == profile.username.toLowerCase()) {
        return 'You cannot add your own username as a friend.';
      }
      final duplicateCanonical = _players.any(
        (p) => p.username.toLowerCase() == profile.username.toLowerCase(),
      );
      if (duplicateCanonical) {
        return '@${profile.username} is already in your leaderboard.';
      }

      final snapshot = await _repo.addFriend(profile);
      _applySnapshot(snapshot);
      notifyListeners();
      return null;
    } on LeetCodeException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to verify @$normalized right now.';
    }
  }

  Future<void> removeFriend(String username) async {
    final snapshot = await _repo.removeFriend(username);
    _applySnapshot(snapshot);
    notifyListeners();
  }

  Future<String?> updateCurrentUserProfile(String rawUsername) async {
    final normalized = rawUsername.trim();
    if (normalized.isEmpty) {
      return 'Enter a LeetCode username.';
    }
    try {
      final profile = await _repo.validateUsername(normalized);
      final snapshot = await _repo.replaceCurrentUser(profile);
      _applySnapshot(snapshot);
      notifyListeners();
      return null;
    } on LeetCodeException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to verify @$normalized right now.';
    }
  }

  Future<void> restartOnboarding() async {
    await _repo.resetOnboarding();
    _players = const [];
    _activities = const [];
    _lastSyncAt = null;
    _syncWarning = null;
    _launchStage = AppLaunchStage.onboarding;
    notifyListeners();
  }

  Future<void> setReducedMotionOverride(bool value) async {
    _settings = _settings.copyWith(reducedMotionOverride: value);
    notifyListeners();
    await _settingsStore.save(_settings);
  }

  Future<void> setHapticsEnabled(bool value) async {
    _settings = _settings.copyWith(hapticsEnabled: value);
    notifyListeners();
    await _settingsStore.save(_settings);
  }

  Future<void> setShowComparisonAlerts(bool value) async {
    _settings = _settings.copyWith(showComparisonAlerts: value);
    notifyListeners();
    await _settingsStore.save(_settings);
  }

  Future<void> setAnalyticsOptOut(bool value) async {
    _settings = _settings.copyWith(analyticsOptOut: value);
    notifyListeners();
    await _settingsStore.save(_settings);
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _settings = _settings.copyWith(notificationsEnabled: value);
    notifyListeners();
    await _settingsStore.save(_settings);
  }

  Future<void> setBackendBaseUrl(String url) async {
    _settings = _settings.copyWith(backendBaseUrl: url.trim());
    notifyListeners();
    await _settingsStore.save(_settings);
  }

  Future<void> setCrossPlatformWeights(int leetCodePercent, int gitHubPercent) async {
    _settings = _settings.copyWith(
      leetCodeWeightPercent: leetCodePercent,
      gitHubWeightPercent: gitHubPercent,
    );
    notifyListeners();
    await _settingsStore.save(_settings);
  }

  Future<void> setWeeklyTarget(String target) async {
    _settings = _settings.copyWith(weeklyTarget: target);
    notifyListeners();
    await _settingsStore.save(_settings);
  }

  void _applySnapshot(ArenaSnapshot snapshot) {
    _players = snapshot.players;
    _activities = snapshot.activities;
    _lastSyncAt = snapshot.lastSyncAt;
    _syncWarning = snapshot.lastSyncError;
  }

  @override
  void dispose() {
    _noticeTimer?.cancel();
    _syncDoneTimer?.cancel();
    super.dispose();
  }
}
