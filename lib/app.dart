import 'package:flutter/material.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'data/local_database/app_database.dart';
import 'data/local_database/settings_store.dart';
import 'data/repositories/arena_repository.dart';
import 'features/arena/arena_controller.dart';
import 'features/arena/main_shell.dart';
import 'features/onboarding/onboarding_flow.dart';
import 'services/leetcode/leetcode_service.dart';

class CodeClashApp extends StatefulWidget {
  const CodeClashApp({
    super.key,
    this.controller,
    this.showOpeningOnLaunch = true,
  });

  final ArenaController? controller;
  final bool showOpeningOnLaunch;

  @override
  State<CodeClashApp> createState() => _CodeClashAppState();
}

class _CodeClashAppState extends State<CodeClashApp> {
  late final ArenaController _controller;
  late final bool _ownsController;
  AppDatabase? _ownedDb;
  LeetCodeGraphqlService? _ownedService;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    if (widget.controller != null) {
      _controller = widget.controller!;
    } else {
      final db = AppDatabase();
      final service = LeetCodeGraphqlService();
      _ownedDb = db;
      _ownedService = service;
      _controller = ArenaController(
        repository: ArenaRepository(
          database: db,
          leetCodeService: service,
        ),
        settingsStore: SettingsStore(),
      );
      _controller.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
      _ownedService?.dispose();
      _ownedDb?.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CODE CLASH',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildDarkTheme(),
      home: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          switch (_controller.launchStage) {
            case AppLaunchStage.booting:
              return const Scaffold(
                backgroundColor: AppColors.obsidianBlack,
                body: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.championshipGold,
                    strokeWidth: 2.5,
                  ),
                ),
              );
            case AppLaunchStage.onboarding:
              return OnboardingFlow(controller: _controller);
            case AppLaunchStage.arena:
              return MainShell(
                controller: _controller,
                showOpeningOnLaunch: widget.showOpeningOnLaunch,
              );
          }
        },
      ),
    );
  }
}
