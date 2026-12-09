import 'package:code_clash/app.dart';
import 'package:code_clash/core/animations/clash_opening_overlay.dart';
import 'package:code_clash/data/local_database/app_database.dart';
import 'package:code_clash/data/repositories/arena_repository.dart';
import 'package:code_clash/features/arena/arena_controller.dart';
import 'package:code_clash/models/leetcode_profile.dart';
import 'package:code_clash/services/leetcode/leetcode_exceptions.dart';
import 'package:code_clash/services/leetcode/leetcode_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubLeetCodeService implements LeetCodeService {
  _StubLeetCodeService({Map<String, LeetCodeProfile>? initialProfiles})
      : profiles = Map<String, LeetCodeProfile>.from(initialProfiles ?? {});

  final Map<String, LeetCodeProfile> profiles;
  bool failAllRequests = false;

  @override
  Future<LeetCodeProfile> fetchProfile(String username) async {
    if (failAllRequests) {
      throw const LeetCodeNetworkException('Simulated offline failure');
    }
    final key = username.trim().toLowerCase();
    final match = profiles[key];
    if (match == null) {
      throw LeetCodeUserNotFoundException(username);
    }
    return match;
  }
}

LeetCodeProfile _makeProfile({
  required String username,
  required int easy,
  required int medium,
  required int hard,
  int? streakDays = 4,
  Map<int, int>? calendar,
  List<LeetCodeSubmission> submissions = const [],
}) {
  return LeetCodeProfile(
    username: username,
    realName: username.toUpperCase(),
    globalRanking: 5000,
    easySolved: easy,
    mediumSolved: medium,
    hardSolved: hard,
    totalSolved: easy + medium + hard,
    totalSubmissions: easy + medium + hard + 10,
    streakDays: streakDays,
    totalActiveDays: 12,
    submissionCalendar: calendar,
    recentSubmissions: submissions,
  );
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

  testWidgets(
      'First launch opens onboarding, validates profile & friends, rejects duplicates/self, and enters Arena',
      (WidgetTester tester) async {
    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final service = _StubLeetCodeService(
      initialProfiles: {
        'alice_dev': _makeProfile(
          username: 'alice_dev',
          easy: 10,
          medium: 5,
          hard: 2,
          calendar: {nowSec: 3},
          submissions: [
            LeetCodeSubmission(
              id: 'sub1',
              title: '1. Two Sum',
              titleSlug: 'two-sum',
              timestampSeconds: nowSec - 120,
              language: 'dart',
            ),
          ],
        ),
        'bob_cp': _makeProfile(
          username: 'bob_cp',
          easy: 12,
          medium: 8,
          hard: 4,
          calendar: {nowSec: 5},
        ),
      },
    );

    final db = AppDatabase.inMemory();
    final controller = ArenaController(
      repository: ArenaRepository(database: db, leetCodeService: service),
    );
    await controller.initialize();
    addTearDown(() async {
      controller.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      CodeClashApp(controller: controller, showOpeningOnLaunch: false),
    );
    await tester.pumpAndSettle();

    // Screen 1: Welcome
    expect(
      find.text('YOUR FRIENDS.\nYOUR RIVALS.\nONE LEADERBOARD.'),
      findsOneWidget,
    );
    await tester.tap(find.text('GET STARTED'));
    await tester.pumpAndSettle();

    // Screen 2: Profile validation error then success
    await tester.enterText(find.byType(TextField), 'unknown_user');
    await tester.tap(find.text('VERIFY PROFILE'));
    await tester.pumpAndSettle();
    expect(
      find.text('LeetCode user "unknown_user" was not found.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'alice_dev');
    await tester.tap(find.text('VERIFY PROFILE'));
    await tester.pumpAndSettle();
    expect(find.text('@alice_dev'), findsOneWidget);
    // Score: 10*1 + 5*3 + 2*5 = 35 PTS
    expect(find.text('35 PTS'), findsOneWidget);

    await tester.tap(find.text('NEXT: ADD RIVALS'));
    await tester.pumpAndSettle();

    // Screen 3: Reject own username, add friend, reject duplicate
    await tester.enterText(find.byType(TextField), 'alice_dev');
    await tester.tap(find.text('ADD'));
    await tester.pumpAndSettle();
    expect(
      find.text('You cannot add your own username as a friend.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'bob_cp');
    await tester.tap(find.text('ADD'));
    await tester.pumpAndSettle();
    expect(find.text('@bob_cp'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'bob_cp');
    await tester.tap(find.text('ADD'));
    await tester.pumpAndSettle();
    expect(find.text('@bob_cp has already been added.'), findsOneWidget);

    await tester.tap(find.text('CONTINUE (1 ADDED)'));
    await tester.pumpAndSettle();

    // Screen 4: Confirmation
    expect(find.text('THE COMPETITION\nBEGINS.'), findsOneWidget);
    expect(find.text('FRIENDS ADDED: 1'), findsOneWidget);

    await tester.tap(find.text('ENTER THE ARENA'));
    await tester.pumpAndSettle();

    // Arena screen renders real persisted rankings: bob_cp (56 pts) #1, alice_dev (35 pts) #2
    expect(find.text('YOUR STANDING'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('@bob_cp'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('@bob_cp'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('@alice_dev'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('@alice_dev'), findsOneWidget);
    expect(controller.players.first.username, 'bob_cp');
    expect(controller.players.first.totalPoints, 56);
    expect(controller.players[1].username, 'alice_dev');
    expect(controller.players[1].totalPoints, 35);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Onboarding can be completed with zero friends',
      (WidgetTester tester) async {
    final service = _StubLeetCodeService(
      initialProfiles: {
        'solo_coder': _makeProfile(
          username: 'solo_coder',
          easy: 5,
          medium: 2,
          hard: 1,
        ),
      },
    );
    final db = AppDatabase.inMemory();
    final controller = ArenaController(
      repository: ArenaRepository(database: db, leetCodeService: service),
    );
    await controller.initialize();
    addTearDown(() async {
      controller.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      CodeClashApp(controller: controller, showOpeningOnLaunch: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('GET STARTED'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'solo_coder');
    await tester.tap(find.text('VERIFY PROFILE'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('NEXT: ADD RIVALS'));
    await tester.pumpAndSettle();

    expect(find.text('CONTINUE (0 FRIENDS)'), findsOneWidget);
    await tester.tap(find.text('CONTINUE (0 FRIENDS)'));
    await tester.pumpAndSettle();

    expect(find.text('FRIENDS ADDED: 0'), findsOneWidget);
    await tester.tap(find.text('ENTER THE ARENA'));
    await tester.pumpAndSettle();

    expect(find.text('YOUR STANDING'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('@solo_coder'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('@solo_coder'), findsOneWidget);
    expect(controller.players.length, 1);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets(
      'Subsequent launch skips onboarding, preserves cache on failed refresh, and handles ties consistently',
      (WidgetTester tester) async {
    final service = _StubLeetCodeService(
      initialProfiles: {
        'tied_a': _makeProfile(username: 'tied_a', easy: 5, medium: 2, hard: 1), // 16 pts
        'tied_b': _makeProfile(username: 'tied_b', easy: 5, medium: 2, hard: 1), // 16 pts
      },
    );

    final db = AppDatabase.inMemory();
    final repo = ArenaRepository(database: db, leetCodeService: service);
    await repo.completeOnboarding(
      currentUserProfile: service.profiles['tied_a']!,
      friendProfiles: [service.profiles['tied_b']!],
    );

    // Simulate fresh app restart using the persisted DB
    final restartedController = ArenaController(repository: repo);
    await restartedController.initialize();
    addTearDown(() async {
      restartedController.dispose();
      await db.close();
    });

    expect(restartedController.launchStage, AppLaunchStage.arena);
    expect(restartedController.players[0].rank, 1);
    expect(restartedController.players[1].rank, 1);
    expect(restartedController.players[0].isTied, isTrue);

    await tester.pumpWidget(
      CodeClashApp(controller: restartedController, showOpeningOnLaunch: false),
    );
    await tester.pumpAndSettle();

    // Skipped onboarding directly into Arena
    expect(find.text('YOUR STANDING'), findsOneWidget);
    expect(find.text('TIED #1'), findsNWidgets(2));

    // Simulate network failure on manual refresh -> cached snapshots preserved + warning shown
    service.failAllRequests = true;
    await tester.tap(find.text('REFRESH LEADERBOARD'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Showing cached snapshot.'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('@tied_a'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('@tied_a'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('@tied_b'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('@tied_b'), findsOneWidget);
  });

  testWidgets(
      'Compact 320x640 and Tablet 1024x768 render without overflow and opening overlay dismisses cleanly',
      (WidgetTester tester) async {
    final service = _StubLeetCodeService(
      initialProfiles: {
        'alice_dev': _makeProfile(
          username: 'alice_dev',
          easy: 20,
          medium: 10,
          hard: 5,
        ),
      },
    );
    final db = AppDatabase.inMemory();
    final repo = ArenaRepository(database: db, leetCodeService: service);
    await repo.completeOnboarding(
      currentUserProfile: service.profiles['alice_dev']!,
      friendProfiles: const [],
    );

    SharedPreferences.setMockInitialValues(<String, Object>{
      'cc_reduced_motion': false,
    });
    final controller = ArenaController(repository: repo);
    await controller.initialize();
    addTearDown(() async {
      controller.dispose();
      await db.close();
    });

    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      CodeClashApp(controller: controller, showOpeningOnLaunch: true),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('OUTCODE YOUR RIVALS'), findsOneWidget);

    await tester.tap(find.byType(ClashOpeningOverlay));
    await tester.pumpAndSettle();
    expect(find.text('OUTCODE YOUR RIVALS'), findsNothing);
    expect(tester.takeException(), isNull);

    // Resize to tablet viewport
    tester.view.physicalSize = const Size(1024, 768);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Settings displays GitHub, Instagram, and GitHub Issues prompt',
      (WidgetTester tester) async {
    final service = _StubLeetCodeService(
      initialProfiles: {
        'alice_dev': _makeProfile(
          username: 'alice_dev',
          easy: 10,
          medium: 5,
          hard: 2,
        ),
      },
    );
    final db = AppDatabase.inMemory();
    final repo = ArenaRepository(database: db, leetCodeService: service);
    await repo.completeOnboarding(
      currentUserProfile: service.profiles['alice_dev']!,
      friendProfiles: const [],
    );

    final controller = ArenaController(repository: repo);
    await controller.initialize();
    addTearDown(() async {
      controller.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      CodeClashApp(controller: controller, showOpeningOnLaunch: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('SETTINGS'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('OPEN GITHUB ISSUES'),
      250,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('@venkatengineer'), findsOneWidget);
    expect(find.text('@venkat__engineer'), findsOneWidget);
    expect(find.text('OPEN GITHUB ISSUES'), findsOneWidget);
    expect(find.text('SELF-HOSTED BACKEND URL'), findsNothing);
    expect(
      find.textContaining('venkatengineer/leetcode_ranker'),
      findsOneWidget,
    );
  });
}
