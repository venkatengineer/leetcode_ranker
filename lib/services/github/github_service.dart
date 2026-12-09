import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../models/github_profile.dart';
import 'github_analytics_calculator.dart';
import 'github_exceptions.dart';

abstract class GitHubService {
  Future<GitHubPlayer> fetchProfile(
    String username, {
    String? backendBaseUrl,
  });
}

/// Real GitHub integration:
/// 1. When a self-hosted CODE CLASH backend URL is configured, queries
///    `/api/v1/github/profile/{username}` so server-side GitHub GraphQL
///    returns full contribution calendars, streaks, PRs, issues, and reviews.
/// 2. Falls back to official public GitHub REST APIs (`api.github.com`)
///    without ever fabricating unavailable GraphQL-only contribution totals.
class GitHubApiService implements GitHubService {
  GitHubApiService({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 12),
  })  : _client = httpClient ?? http.Client(),
        _ownsClient = httpClient == null;

  final http.Client _client;
  final bool _ownsClient;
  final Duration timeout;

  static const Map<String, String> _restHeaders = {
    'Accept': 'application/vnd.github+json',
    'User-Agent': 'CodeClashApp/1.1',
  };

  @override
  Future<GitHubPlayer> fetchProfile(
    String rawUsername, {
    String? backendBaseUrl,
  }) async {
    final username = rawUsername.trim();
    if (username.isEmpty) {
      throw const GitHubUserNotFoundException('');
    }

    // Prefer self-hosted backend proxy when configured
    final cleanBase = backendBaseUrl?.trim() ?? '';
    if (cleanBase.isNotEmpty) {
      try {
        final proxyPlayer = await _fetchFromBackend(cleanBase, username);
        if (proxyPlayer != null) return proxyPlayer;
      } on GitHubUserNotFoundException {
        rethrow;
      } catch (_) {
        // Fall back to direct GitHub public REST API if backend is temporarily unreachable
      }
    }

    return _fetchFromPublicRest(username);
  }

  Future<GitHubPlayer?> _fetchFromBackend(
    String baseUrl,
    String username,
  ) async {
    final normalized = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final uri = Uri.parse(
      '$normalized/api/v1/github/profile/${Uri.encodeComponent(username)}',
    );
    final resp = await _client.get(uri).timeout(timeout);
    if (resp.statusCode == 404) {
      throw GitHubUserNotFoundException(username);
    }
    if (resp.statusCode == 429) {
      throw const GitHubRateLimitException();
    }
    if (resp.statusCode != 200) return null;

    final decoded = jsonDecode(resp.body);
    if (decoded is! Map<String, dynamic>) return null;
    return parseBackendJson(decoded);
  }

  static GitHubPlayer parseBackendJson(Map<String, dynamic> json) {
    final dailyRaw = json['daily_contributions'];
    final daily = <String, int>{};
    if (dailyRaw is Map) {
      dailyRaw.forEach((k, v) {
        final val = v is int ? v : int.tryParse(v.toString());
        if (val != null) daily[k.toString()] = val;
      });
    }

    final langsRaw = json['language_distribution'];
    final langs = <String, int>{};
    if (langsRaw is Map) {
      langsRaw.forEach((k, v) {
        final val = v is int ? v : int.tryParse(v.toString());
        if (val != null) langs[k.toString()] = val;
      });
    }

    final reposRaw = json['top_repositories'];
    final repos = reposRaw is List
        ? reposRaw
            .whereType<Map<String, dynamic>>()
            .map(GitHubRepoSummary.fromJson)
            .toList()
        : <GitHubRepoSummary>[];

    final eventsRaw = json['recent_events'];
    final events = eventsRaw is List
        ? eventsRaw
            .whereType<Map<String, dynamic>>()
            .map(GitHubRecentEvent.fromJson)
            .toList()
        : <GitHubRecentEvent>[];

    final streak = GitHubAnalyticsCalculator.computeStreaks(daily);
    final totalContrib = (json['total_contributions'] as num?)?.toInt();

    return GitHubPlayer(
      username: json['username']?.toString() ?? '',
      displayName: json['display_name']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      bio: json['bio']?.toString(),
      publicRepos: (json['public_repos'] as num?)?.toInt() ?? 0,
      followers: (json['followers'] as num?)?.toInt() ?? 0,
      following: (json['following'] as num?)?.toInt() ?? 0,
      totalStars: (json['total_stars'] as num?)?.toInt() ?? 0,
      totalForks: (json['total_forks'] as num?)?.toInt() ?? 0,
      totalContributions: totalContrib,
      weeklyContributions: (json['weekly_contributions'] as num?)?.toInt(),
      monthlyContributions: (json['monthly_contributions'] as num?)?.toInt(),
      yearlyContributions:
          (json['yearly_contributions'] as num?)?.toInt() ?? totalContrib,
      currentStreak:
          (json['current_streak'] as num?)?.toInt() ??
              (daily.isNotEmpty ? streak.currentStreak : null),
      longestStreak:
          (json['longest_streak'] as num?)?.toInt() ??
              (daily.isNotEmpty ? streak.longestStreak : null),
      mostActiveDay: json['most_active_day']?.toString() ?? streak.mostActiveDay,
      avgContributionsPerActiveDay:
          (json['avg_contributions_per_active_day'] as num?)?.toDouble() ??
              (daily.isNotEmpty ? streak.averagePerActiveDay : null),
      activeDaysLastYear:
          (json['active_days_last_year'] as num?)?.toInt() ??
              (daily.isNotEmpty ? streak.activeDays : null),
      pullRequestsOpened: (json['pull_requests_opened'] as num?)?.toInt(),
      pullRequestsMerged: (json['pull_requests_merged'] as num?)?.toInt(),
      issuesOpened: (json['issues_opened'] as num?)?.toInt(),
      issuesClosed: (json['issues_closed'] as num?)?.toInt(),
      reviewsSubmitted: (json['reviews_submitted'] as num?)?.toInt(),
      languageDistribution: langs,
      dailyContributions: daily,
      topRepositories: repos,
      recentEvents: events,
      lastSyncedAt: DateTime.now(),
      sourceNote: json['source_note']?.toString(),
    );
  }

  Future<GitHubPlayer> _fetchFromPublicRest(String username) async {
    final userUri =
        Uri.parse('https://api.github.com/users/${Uri.encodeComponent(username)}');
    final userResp = await _safeGet(userUri);

    if (userResp.statusCode == 404) {
      throw GitHubUserNotFoundException(username);
    }
    if (userResp.statusCode == 403 || userResp.statusCode == 429) {
      throw const GitHubRateLimitException();
    }
    if (userResp.statusCode != 200) {
      throw GitHubNetworkException(
        'GitHub returned HTTP ${userResp.statusCode}.',
      );
    }

    final userJson = jsonDecode(userResp.body);
    if (userJson is! Map<String, dynamic>) {
      throw const GitHubInvalidResponseException();
    }

    final canonical = userJson['login']?.toString() ?? username;

    // Fetch public repositories (non-fork first, stars, forks, languages)
    var totalStars = 0;
    var totalForks = 0;
    final langs = <String, int>{};
    final topRepos = <GitHubRepoSummary>[];

    try {
      final reposUri = Uri.parse(
        'https://api.github.com/users/${Uri.encodeComponent(canonical)}/repos?per_page=100&sort=updated',
      );
      final reposResp = await _safeGet(reposUri);
      if (reposResp.statusCode == 200) {
        final decodedRepos = jsonDecode(reposResp.body);
        if (decodedRepos is List) {
          for (final item in decodedRepos) {
            if (item is! Map<String, dynamic>) continue;
            final stars = (item['stargazers_count'] as num?)?.toInt() ?? 0;
            final forks = (item['forks_count'] as num?)?.toInt() ?? 0;
            final lang = item['language']?.toString();
            totalStars += stars;
            totalForks += forks;
            if (lang != null && lang.isNotEmpty) {
              langs[lang] = (langs[lang] ?? 0) + 1;
            }
            topRepos.add(
              GitHubRepoSummary(
                name: item['name']?.toString() ?? '',
                stars: stars,
                forks: forks,
                openIssues: (item['open_issues_count'] as num?)?.toInt() ?? 0,
                pushedAt: item['pushed_at'] != null
                    ? DateTime.tryParse(item['pushed_at'].toString())
                    : null,
                language: lang,
                description: item['description']?.toString(),
              ),
            );
          }
          topRepos.sort((a, b) => b.stars.compareTo(a.stars));
        }
      }
    } catch (_) {}

    // Fetch public events for recent activity timeline (never claiming public events == full yearly contributions)
    final recentEvents = <GitHubRecentEvent>[];
    try {
      final eventsUri = Uri.parse(
        'https://api.github.com/users/${Uri.encodeComponent(canonical)}/events/public?per_page=30',
      );
      final eventsResp = await _safeGet(eventsUri);
      if (eventsResp.statusCode == 200) {
        final decodedEvents = jsonDecode(eventsResp.body);
        if (decodedEvents is List) {
          for (final item in decodedEvents.take(15)) {
            if (item is! Map<String, dynamic>) continue;
            final type = item['type']?.toString() ?? 'Event';
            final repoMap = item['repo'] is Map<String, dynamic>
                ? item['repo'] as Map<String, dynamic>
                : null;
            final repoName = repoMap?['name']?.toString() ?? '';
            final created = DateTime.tryParse(
                  item['created_at']?.toString() ?? '',
                ) ??
                DateTime.now();
            recentEvents.add(
              GitHubRecentEvent(
                id: item['id']?.toString() ?? '',
                type: type,
                repoName: repoName,
                summary: _describeEvent(type, repoName),
                createdAt: created,
              ),
            );
          }
        }
      }
    } catch (_) {}

    // Query search counts for PRs & Issues (official GitHub REST search API)
    final prOpened = await _searchTotalCount(
      'author:$canonical+type:pr',
    );
    final prMerged = await _searchTotalCount(
      'author:$canonical+type:pr+is:merged',
    );
    final issuesOpened = await _searchTotalCount(
      'author:$canonical+type:issue',
    );
    final issuesClosed = await _searchTotalCount(
      'author:$canonical+type:issue+is:closed',
    );

    return GitHubPlayer(
      username: canonical,
      displayName: _nonEmptyOrNull(userJson['name']?.toString()),
      avatarUrl: _nonEmptyOrNull(userJson['avatar_url']?.toString()),
      bio: _nonEmptyOrNull(userJson['bio']?.toString()),
      publicRepos: (userJson['public_repos'] as num?)?.toInt() ?? 0,
      followers: (userJson['followers'] as num?)?.toInt() ?? 0,
      following: (userJson['following'] as num?)?.toInt() ?? 0,
      totalStars: totalStars,
      totalForks: totalForks,
      pullRequestsOpened: prOpened,
      pullRequestsMerged: prMerged,
      issuesOpened: issuesOpened,
      issuesClosed: issuesClosed,
      languageDistribution: langs,
      topRepositories: topRepos.take(8).toList(),
      recentEvents: recentEvents,
      lastSyncedAt: DateTime.now(),
      sourceNote:
          'Public REST mode: connect self-hosted backend for GraphQL contribution calendar, streaks & reviews.',
    );
  }

  Future<int?> _searchTotalCount(String query) async {
    try {
      final uri = Uri.parse('https://api.github.com/search/issues?q=$query&per_page=1');
      final resp = await _safeGet(uri);
      if (resp.statusCode != 200) return null;
      final decoded = jsonDecode(resp.body);
      if (decoded is Map<String, dynamic>) {
        return (decoded['total_count'] as num?)?.toInt();
      }
    } catch (_) {}
    return null;
  }

  Future<http.Response> _safeGet(Uri uri) async {
    try {
      return await _client.get(uri, headers: _restHeaders).timeout(timeout);
    } on TimeoutException {
      throw const GitHubNetworkException(
        'Request to GitHub timed out. Please try again.',
      );
    } on SocketException {
      throw const GitHubNetworkException(
        'No internet connection. Unable to reach GitHub.',
      );
    } on http.ClientException catch (e) {
      throw GitHubNetworkException('Network error: ${e.message}');
    }
  }

  String? _nonEmptyOrNull(String? s) {
    if (s == null || s.trim().isEmpty) return null;
    return s.trim();
  }

  String _describeEvent(String type, String repoName) {
    switch (type) {
      case 'PushEvent':
        return 'Pushed commits to $repoName';
      case 'PullRequestEvent':
        return 'Pull request activity in $repoName';
      case 'IssuesEvent':
        return 'Issue activity in $repoName';
      case 'CreateEvent':
        return 'Created branch/repository in $repoName';
      case 'WatchEvent':
        return 'Starred $repoName';
      default:
        return '$type on $repoName';
    }
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
