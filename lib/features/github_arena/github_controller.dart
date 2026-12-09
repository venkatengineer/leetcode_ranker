import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/animations/rank_impact_banner.dart';
import '../../data/repositories/github_repository.dart';
import '../../models/github_profile.dart';
import '../../models/historical_snapshot.dart';
import '../../services/github/github_exceptions.dart';

class GitHubController extends ChangeNotifier {
  GitHubController({required GitHubRepository repository}) : _repo = repository;

  final GitHubRepository _repo;

  List<GitHubPlayer> _players = const [];
  GitHubSortMode _sortMode = GitHubSortMode.totalContributions;
  String _searchQuery = '';
  bool _isSyncing = false;
  bool _syncCompletedBanner = false;
  String? _syncWarning;
  DateTime? _lastSyncAt;
  RankImpactNotice? _activeRankNotice;
  Timer? _noticeTimer;
  Timer? _doneTimer;

  List<GitHubPlayer> get allPlayers => _players;
  GitHubSortMode get sortMode => _sortMode;
  String get searchQuery => _searchQuery;
  bool get isSyncing => _isSyncing;
  bool get syncCompletedBanner => _syncCompletedBanner;
  String? get syncWarning => _syncWarning;
  DateTime? get lastSyncAt => _lastSyncAt;
  RankImpactNotice? get activeRankNotice => _activeRankNotice;

  GitHubPlayer? get currentUser {
    for (final p in _players) {
      if (p.isCurrentUser) return p;
    }
    return null;
  }

  List<GitHubPlayer> get filteredPlayers {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _players;
    return _players
        .where(
          (p) =>
              p.username.toLowerCase().contains(q) ||
              (p.displayName?.toLowerCase().contains(q) ?? false),
        )
        .toList();
  }

  Future<void> initialize() async {
    _players = await _repo.loadPlayers(sortMode: _sortMode);
    if (_players.isNotEmpty) {
      _lastSyncAt = _players
          .map((p) => p.lastSyncedAt)
          .whereType<DateTime>()
          .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortMode(GitHubSortMode mode) {
    _sortMode = mode;
    _players = _repo.sortAndRank(_players, sortMode: mode, preservePrev: true);
    notifyListeners();
  }

  Future<String?> setCurrentGitHubUsername(
    String rawUsername, {
    String? backendBaseUrl,
  }) async {
    final username = rawUsername.trim();
    if (username.isEmpty) return 'Enter a GitHub username.';

    try {
      final profile = await _repo.validateAndFetch(
        username,
        backendBaseUrl: backendBaseUrl,
      );
      _players = await _repo.setCurrentGitHubUser(profile, sortMode: _sortMode);
      _lastSyncAt = DateTime.now();
      _syncWarning = null;
      notifyListeners();
      return null;
    } on GitHubException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to verify @$username on GitHub.';
    }
  }

  Future<String?> addFriendByUsername(
    String rawUsername, {
    String? backendBaseUrl,
  }) async {
    final username = rawUsername.trim();
    if (username.isEmpty) return 'Enter a GitHub username.';

    final me = currentUser;
    if (me != null && me.username.toLowerCase() == username.toLowerCase()) {
      return 'You cannot add your own GitHub username as a friend.';
    }
    final duplicate = _players.any(
      (p) => p.username.toLowerCase() == username.toLowerCase(),
    );
    if (duplicate) {
      return '@$username is already in GitHub Arena.';
    }

    try {
      final profile = await _repo.validateAndFetch(
        username,
        backendBaseUrl: backendBaseUrl,
      );
      if (me != null &&
          me.username.toLowerCase() == profile.username.toLowerCase()) {
        return 'You cannot add your own GitHub username as a friend.';
      }
      final duplicateCanonical = _players.any(
        (p) => p.username.toLowerCase() == profile.username.toLowerCase(),
      );
      if (duplicateCanonical) {
        return '@${profile.username} is already in GitHub Arena.';
      }

      _players = await _repo.addFriend(profile, sortMode: _sortMode);
      _lastSyncAt = DateTime.now();
      notifyListeners();
      return null;
    } on GitHubException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to verify @$username on GitHub.';
    }
  }

  Future<void> removeFriend(String username) async {
    _players = await _repo.removeFriend(username, sortMode: _sortMode);
    notifyListeners();
  }

  Future<void> refreshAll({String? backendBaseUrl}) async {
    if (_isSyncing || _players.isEmpty) return;
    _isSyncing = true;
    _syncCompletedBanner = false;
    notifyListeners();

    final result = await _repo.syncAll(
      backendBaseUrl: backendBaseUrl,
      sortMode: _sortMode,
    );
    _players = result.players;
    _isSyncing = false;
    if (result.lastSyncAt != null) {
      _lastSyncAt = result.lastSyncAt;
    }
    _syncWarning = result.errorMessage;
    _syncCompletedBanner = result.failedCount == 0 && result.updatedCount > 0;

    if (_syncCompletedBanner) {
      _doneTimer?.cancel();
      _doneTimer = Timer(const Duration(milliseconds: 2200), () {
        _syncCompletedBanner = false;
        notifyListeners();
      });
    }

    _detectRankNotice();
    notifyListeners();
  }

  Future<List<HistoricalSnapshotEntry>> loadHistoryFor(String username) {
    return _repo.loadGitHubHistory(username);
  }

  void _detectRankNotice() {
    GitHubPlayer? moved;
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
    _noticeTimer = Timer(const Duration(milliseconds: 3400), () {
      _activeRankNotice = null;
      notifyListeners();
    });
  }

  void dismissRankNotice() {
    _noticeTimer?.cancel();
    _activeRankNotice = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _noticeTimer?.cancel();
    _doneTimer?.cancel();
    super.dispose();
  }
}
