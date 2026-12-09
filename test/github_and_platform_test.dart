import 'dart:convert';
import 'package:code_clash/app.dart';
import 'package:code_clash/data/local_database/app_database.dart';
import 'package:code_clash/data/local_database/settings_store.dart';
import 'package:code_clash/data/repositories/arena_repository.dart';
import 'package:code_clash/data/repositories/community_repository.dart';
import 'package:code_clash/data/repositories/github_repository.dart';
import 'package:code_clash/features/announcements/announcements_controller.dart';
import 'package:code_clash/features/arena/arena_controller.dart';
import 'package:code_clash/features/github_arena/github_controller.dart';
import 'package:code_clash/models/announcement.dart';
import 'package:code_clash/models/github_profile.dart';
import 'package:code_clash/models/leetcode_profile.dart';
import 'package:code_clash/services/analytics/installation_service.dart';
import 'package:code_clash/services/backend/backend_api_client.dart';
import 'package:code_clash/services/github/github_analytics_calculator.dart';
import 'package:code_clash/services/github/github_exceptions.dart';
import 'package:code_clash/services/github/github_service.dart';
import 'package:code_clash/services/leetcode/leetcode_exceptions.dart';
import 'package:code_clash/services/leetcode/leetcode_service.dart';
import 'package:code_clash/services/notifications/push_notification_service.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLcService implements LeetCodeService {
  @override
  Future<LeetCodeProfile> fetchProfile(String username) async {
    if (username == 'lc_a') {
      return const LeetCodeProfile(
        username: 'lc_a',
        easySolved: 10,
        mediumSolved: 5,
        hardSolved: 2,
        totalSolved: 17,
      );
    }
    throw LeetCodeUserNotFoundException(username);
  }
}

class _FakeGhService implements GitHubService {
  @override
  Future<GitHubPlayer> fetchProfile(
    String username, {
    String? backendBaseUrl,
  }) async {
    final lower = username.trim().toLowerCase();
    if (lower == 'gh_alpha') {
      return GitHubPlayer(
        username: 'gh_alpha',
        displayName: 'Alpha Dev',
        publicRepos: 18,
        followers: 40,
        following: 12,
        totalStars: 120,
        totalForks: 15,
        totalContributions: 410,
        weeklyContributions: 18,
        monthlyContributions: 75,
        currentStreak: 9,
        longestStreak: 22,
        pullRequestsOpened: 30,
        pullRequestsMerged: 24,
        issuesOpened: 10,
        issuesClosed: 8,
        languageDistribution: const {'Dart': 10, 'Python': 8},
        dailyContributions: const {'2026-12-08': 4, '2026-12-09': 6},
        lastSyncedAt: DateTime.now(),
      );
    }
    if (lower == 'gh_beta') {
      return GitHubPlayer(
        username: 'gh_beta',
        displayName: 'Beta Dev',
        publicRepos: 10,
        followers: 20,
        following: 5,
        totalStars: 250,
        totalForks: 30,
        totalContributions: 260,
        weeklyContributions: 10,
        monthlyContributions: 45,
        currentStreak: 4,
        longestStreak: 14,
        pullRequestsOpened: 12,
        pullRequestsMerged: 10,
        issuesOpened: 4,
        issuesClosed: 3,
        languageDistribution: const {'TypeScript': 7, 'Go': 3},
        lastSyncedAt: DateTime.now(),
      );
    }
    throw GitHubUserNotFoundException(username);
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'cc_reduced_motion': true,
    });
  });

  test('GitHubAnalyticsCalculator computes exact streaks and averages', () {
    final now = DateTime.utc(2026, 12, 9);
    final stats = GitHubAnalyticsCalculator.computeStreaks(
      {
        '2026-12-03': 2,
        '2026-12-04': 5,
        '2026-12-05': 3,
        '2026-12-06': 0,
        '2026-12-07': 4,
        '2026-12-08': 7,
        '2026-12-09': 1,
      },
      referenceNow: now,
    );

    expect(stats.currentStreak, 3);
    expect(stats.longestStreak, 3);
    expect(stats.activeDays, 6);
    expect(stats.mostActiveDay, '2026-12-08');
    expect(stats.averagePerActiveDay, closeTo(22 / 6, 0.01));
  });

  test('GitHubApiService parses REST and handles 404 without fabricating calendar',
      () async {
    final client = MockClient((req) async {
      if (req.url.path == '/users/octocat') {
        return http.Response(
          jsonEncode({
            'login': 'octocat',
            'name': 'The Octocat',
            'public_repos': 8,
            'followers': 100,
            'following': 2,
          }),
          200,
        );
      }
      if (req.url.path == '/users/octocat/repos') {
        return http.Response(
          jsonEncode([
            {
              'name': 'Hello-World',
              'stargazers_count': 42,
              'forks_count': 5,
              'open_issues_count': 1,
              'language': 'Dart',
            },
          ]),
          200,
        );
      }
      if (req.url.path.contains('/search/issues')) {
        return http.Response(jsonEncode({'total_count': 7}), 200);
      }
      if (req.url.path == '/users/missing_gh') {
        return http.Response('Not Found', 404);
      }
      return http.Response('[]', 200);
    });

    final service = GitHubApiService(httpClient: client);
    final gh = await service.fetchProfile('octocat');

    expect(gh.username, 'octocat');
    expect(gh.totalStars, 42);
    expect(gh.totalContributions, isNull); // Never fabricated
    expect(gh.pullRequestsOpened, 7);
    expect(gh.languageDistribution['Dart'], 1);

    expect(
      () => service.fetchProfile('missing_gh'),
      throwsA(isA<GitHubUserNotFoundException>()),
    );
  });

  test('AppUpdateInfo compares semver versions and enforces minimum version', () {
    expect(AppUpdateInfo.compareSemver('1.2.9', '1.3.0'), lessThan(0));
    expect(AppUpdateInfo.compareSemver('1.3.0', '1.3.0'), equals(0));
    expect(AppUpdateInfo.compareSemver('1.4.0', '1.3.0'), greaterThan(0));

    final info = AppUpdateInfo.fromJson(
      {
        'latest_version': '1.4.0',
        'minimum_supported_version': '1.3.5',
        'release_title': 'CODE CLASH 1.4.0',
        'release_notes': 'Notes',
        'github_release_url': 'https://github.com/venkatengineer/leetcode_ranker/releases',
        'apk_download_url': '',
        'is_mandatory': false,
      },
      currentVersion: '1.3.0',
    );
    expect(info.updateAvailable, isTrue);
    expect(info.isMandatory, isTrue);
  });

  test('Push notification validates trusted HTTPS external URLs only', () {
    expect(
      NotificationActionPayload.isTrustedExternalUrl(
        'https://github.com/venkatengineer/leetcode_ranker/releases',
      ),
      isTrue,
    );
    expect(
      NotificationActionPayload.isTrustedExternalUrl(
        'https://evil.example.com/apk',
      ),
      isFalse,
    );
    expect(
      NotificationActionPayload.isTrustedExternalUrl('http://github.com/a'),
      isFalse,
    );
  });

  test('InstallationService generates UUID once and respects analytics opt-out',
      () async {
    final db = AppDatabase.inMemory();
    var registerCalled = false;
    var eventCalled = false;
    final client = MockClient((req) async {
      if (req.url.path.endsWith('/installations/register')) {
        registerCalled = true;
        return http.Response(jsonEncode({'registered': true}), 200);
      }
      if (req.url.path.endsWith('/analytics/event')) {
        eventCalled = true;
        return http.Response(jsonEncode({'accepted': true}), 200);
      }
      return http.Response('{}', 200);
    });

    final service = InstallationService(
      database: db,
      apiClient: BackendApiClient(httpClient: client),
    );
    final info1 = await service.ensureInstallationId();
    final info2 = await service.ensureInstallationId();
    expect(info1.installationId, equals(info2.installationId));

    await service.syncRegistrationAndHeartbeat(
      backendBaseUrl: 'https://api.codeclash.app',
      analyticsOptOut: false,
    );
    expect(registerCalled, isTrue);

    await service.trackEvent(
      backendBaseUrl: 'https://api.codeclash.app',
      analyticsOptOut: true,
      eventName: 'ignored_event',
    );
    expect(eventCalled, isFalse);

    await db.close();
  });

  testWidgets(
      'GitHub Arena tracks user & friends, sorts by stars, compares players, and Announcements marks read',
      (WidgetTester tester) async {
    final db = AppDatabase.inMemory();
    final lcRepo = ArenaRepository(database: db, leetCodeService: _FakeLcService());
    await lcRepo.completeOnboarding(
      currentUserProfile: await _FakeLcService().fetchProfile('lc_a'),
      friendProfiles: const [],
    );

    final ghRepo = GitHubRepository(database: db, gitHubService: _FakeGhService());
    final backend = BackendApiClient(
      httpClient: MockClient((req) async {
        if (req.url.path == '/api/v1/announcements') {
          return http.Response(
            jsonEncode([
              {
                'id': 'ann_1',
                'title': 'GITHUB ARENA SEASON 1',
                'summary': 'Compare stars, streaks & contributions.',
                'body': 'Full season bulletin.',
                'category': 'feature_release',
                'priority': 'high',
                'published_at': DateTime.now().toIso8601String(),
                'version_tag': '1.3.0',
              },
            ]),
            200,
          );
        }
        return http.Response('{}', 200);
      }),
    );
    final install = InstallationService(database: db, apiClient: backend);
    final commRepo = CommunityRepository(
      database: db,
      apiClient: backend,
      installationService: install,
    );

    final lcCtrl = ArenaController(repository: lcRepo);
    await lcCtrl.initialize();
    await lcCtrl.setBackendBaseUrl('https://api.codeclash.app');

    final ghCtrl = GitHubController(repository: ghRepo);
    await ghCtrl.initialize();

    final annCtrl = AnnouncementsController(repository: commRepo);
    await annCtrl.initialize(backendBaseUrl: 'https://api.codeclash.app');

    addTearDown(() async {
      lcCtrl.dispose();
      ghCtrl.dispose();
      annCtrl.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      CodeClashApp(
        controller: lcCtrl,
        gitHubController: ghCtrl,
        announcementsController: annCtrl,
        showOpeningOnLaunch: false,
      ),
    );
    await tester.pumpAndSettle();

    // Navigate to GitHub Arena (clean leaderboard matching LeetCode page)
    await tester.tap(find.text('GITHUB'));
    await tester.pumpAndSettle();
    expect(find.text('GITHUB ARENA READY'), findsOneWidget);

    // Jump to Friends -> GitHub tab to set handle and add friends
    await tester.tap(find.text('OPEN FRIENDS // GITHUB'));
    await tester.pumpAndSettle();

    expect(find.text('YOUR GITHUB HANDLE'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'gh_alpha');
    await tester.tap(find.text('SET MINE'));
    await tester.pumpAndSettle();

    expect(find.textContaining('@gh_alpha'), findsWidgets);

    // Add GitHub friend gh_beta right inside Friends -> GitHub tab
    await tester.enterText(find.byType(TextField).first, 'gh_beta');
    await tester.tap(find.text('ADD FRIEND'));
    await tester.pumpAndSettle();

    expect(ghCtrl.allPlayers.length, 2);
    // Default sort by totalContributions -> gh_alpha (410) #1
    expect(ghCtrl.allPlayers.first.username, 'gh_alpha');

    // Switch back to GITHUB leaderboard page and sort by STARS -> gh_beta (250 stars) becomes #1
    await tester.tap(find.text('GITHUB'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('STARS'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('STARS'));
    await tester.pumpAndSettle();
    expect(ghCtrl.allPlayers.first.username, 'gh_beta');

    // Historical snapshots persisted in Drift
    final history = await ghRepo.loadGitHubHistory('gh_alpha');
    expect(history.length, 1);
    expect(history.first.primaryScore, 410);

    // Open Head-to-Head Comparison
    await tester.scrollUntilVisible(
      find.text('HEAD-TO-HEAD'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('HEAD-TO-HEAD'));
    await tester.pumpAndSettle();
    expect(find.text('RIVAL COMPARISON'), findsOneWidget);
    expect(find.text('NORMALIZED DEVELOPER SCORE'), findsOneWidget);

    await tester.tap(find.text('BACK'));
    await tester.pumpAndSettle();

    // Navigate to Notices (Announcements)
    await tester.tap(find.text('NOTICES'));
    await tester.pumpAndSettle();
    expect(find.text('GITHUB ARENA SEASON 1'), findsOneWidget);
    expect(annCtrl.unreadCount, 1);

    await tester.tap(find.text('GITHUB ARENA SEASON 1'));
    await tester.pumpAndSettle();
    expect(annCtrl.unreadCount, 0);

    // Verify LEETCODE tab label exists
    await tester.tap(find.text('BACK'));
    await tester.pumpAndSettle();
    expect(find.text('LEETCODE'), findsOneWidget);
  });

  test('Drift historical snapshots store LeetCode daily records cleanly', () async {
    final db = AppDatabase.inMemory();
    await db.upsertDailySnapshot(
      HistoricalSnapshotsCompanion.insert(
        platform: 'leetcode',
        username: 'tester',
        snapshotDate: '2026-12-09',
        primaryScore: const Value(120),
        secondaryCount: const Value(45),
        syncedAt: DateTime.now(),
      ),
    );
    final rows = await db.getSnapshotsForUser(
      platform: 'leetcode',
      username: 'tester',
    );
    expect(rows.length, 1);
    expect(rows.first.primaryScore, 120);
    await db.close();
  });

  test('SettingsStore ignores stale cc_backend_url when defaultCompiledApiUrl is set',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'cc_backend_url': 'http://10.0.2.2:8000',
    });
    final store = SettingsStore();
    final loaded = await store.load();
    expect(loaded.backendBaseUrl, 'https://codeclash.venkatengineer.site');
  });

  test('AnnouncementsController reports backend errors and clears them on success',
      () async {
    final db = AppDatabase.inMemory();
    var fail = true;
    final api = BackendApiClient(
      httpClient: MockClient((req) async {
        if (req.url.path == '/api/v1/announcements') {
          if (fail) return http.Response('error', 503);
          return http.Response(
            jsonEncode([
              {
                'id': 'a1',
                'title': 'Notice',
                'summary': 'Sum',
                'body': 'Body',
                'category': 'general',
                'priority': 'normal',
                'published_at': DateTime.now().toIso8601String(),
              },
            ]),
            200,
          );
        }
        return http.Response('{}', 200);
      }),
    );
    final repo = CommunityRepository(
      database: db,
      apiClient: api,
      installationService: InstallationService(database: db, apiClient: api),
    );
    final ctrl = AnnouncementsController(repository: repo);

    await ctrl.refresh(backendBaseUrl: 'https://codeclash.venkatengineer.site');
    expect(ctrl.statusMessage, contains('HTTP 503'));
    expect(ctrl.items, isEmpty);

    fail = false;
    await ctrl.refresh(backendBaseUrl: 'https://codeclash.venkatengineer.site');
    expect(ctrl.statusMessage, isNull);
    expect(ctrl.items.length, 1);

    ctrl.dispose();
    await db.close();
  });
}
