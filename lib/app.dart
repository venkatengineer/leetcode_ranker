import 'dart:async';
import 'package:flutter/material.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'data/local_database/app_database.dart';
import 'data/local_database/settings_store.dart';
import 'data/repositories/arena_repository.dart';
import 'data/repositories/community_repository.dart';
import 'data/repositories/github_repository.dart';
import 'features/announcements/announcements_controller.dart';
import 'features/arena/arena_controller.dart';
import 'features/arena/main_shell.dart';
import 'features/github_arena/github_controller.dart';
import 'features/onboarding/onboarding_flow.dart';
import 'services/analytics/installation_service.dart';
import 'services/backend/backend_api_client.dart';
import 'services/github/github_service.dart';
import 'services/leetcode/leetcode_service.dart';
import 'services/notifications/push_notification_service.dart';

class CodeClashApp extends StatefulWidget {
  const CodeClashApp({
    super.key,
    this.controller,
    this.gitHubController,
    this.announcementsController,
    this.showOpeningOnLaunch = true,
  });

  final ArenaController? controller;
  final GitHubController? gitHubController;
  final AnnouncementsController? announcementsController;
  final bool showOpeningOnLaunch;

  @override
  State<CodeClashApp> createState() => _CodeClashAppState();
}

class _CodeClashAppState extends State<CodeClashApp>
    with WidgetsBindingObserver {
  late final ArenaController _controller;
  late final GitHubController _gitHubController;
  late final AnnouncementsController _announcementsController;
  late final bool _ownsControllers;

  AppDatabase? _ownedDb;
  LeetCodeGraphqlService? _ownedLcService;
  GitHubApiService? _ownedGhService;
  BackendApiClient? _ownedBackendClient;
  InstallationService? _ownedInstallationService;
  PushNotificationService? _ownedPushService;

  NotificationActionPayload? _pendingDeepLink;
  NotificationActionPayload? _foregroundBanner;
  Timer? _backendPollTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ownsControllers = widget.controller == null;
    if (widget.controller != null) {
      _controller = widget.controller!;
      final fallbackDb = AppDatabase.inMemory();
      _ownedDb = fallbackDb;
      _gitHubController = widget.gitHubController ??
          GitHubController(
            repository: GitHubRepository(
              database: fallbackDb,
              gitHubService: GitHubApiService(),
            ),
          );
      _announcementsController = widget.announcementsController ??
          AnnouncementsController(
            repository: CommunityRepository(
              database: fallbackDb,
              apiClient: BackendApiClient(),
              installationService: InstallationService(
                database: fallbackDb,
                apiClient: BackendApiClient(),
              ),
            ),
          );
      if (widget.gitHubController == null) {
        _gitHubController.initialize();
      }
      if (widget.announcementsController == null) {
        _announcementsController.initialize(backendBaseUrl: '');
      }
    } else {
      final db = AppDatabase();
      final lc = LeetCodeGraphqlService();
      final gh = GitHubApiService();
      final backend = BackendApiClient();
      final install = InstallationService(database: db, apiClient: backend);
      final push = PushNotificationService();

      _ownedDb = db;
      _ownedLcService = lc;
      _ownedGhService = gh;
      _ownedBackendClient = backend;
      _ownedInstallationService = install;
      _ownedPushService = push;

      _controller = ArenaController(
        repository: ArenaRepository(database: db, leetCodeService: lc),
        settingsStore: SettingsStore(),
      );
      _gitHubController = GitHubController(
        repository: GitHubRepository(database: db, gitHubService: gh),
      );
      _announcementsController = AnnouncementsController(
        repository: CommunityRepository(
          database: db,
          apiClient: backend,
          installationService: install,
        ),
        onNewNotification: _handleIncomingNotification,
      );

      _bootstrapRealApp();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _ownsControllers) {
      _syncBackendState();
      _startBackendPollTimer();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _backendPollTimer?.cancel();
      _backendPollTimer = null;
    }
  }

  void _startBackendPollTimer() {
    _backendPollTimer?.cancel();
    _backendPollTimer = Timer.periodic(
      const Duration(seconds: 45),
      (_) {
        if (mounted && _ownsControllers) {
          _syncBackendState();
        }
      },
    );
  }

  void _handleIncomingNotification(NotificationActionPayload payload) {
    if (!_controller.settings.notificationsEnabled) return;
    if (mounted) {
      setState(() => _foregroundBanner = payload);
    }
    _ownedPushService?.showLocalNotification(payload);
  }

  Future<void> _bootstrapRealApp() async {
    await _controller.initialize();
    try {
      await _gitHubController.initialize();
    } catch (_) {}

    // Initialize local system notifications BEFORE syncing so newly fetched
    // announcements/notifications immediately trigger a notification in the tray.
    await _ownedPushService?.initLocalNotifications(
      enabled: _controller.settings.notificationsEnabled,
      onNotificationTap: (payload) {
        if (mounted) {
          setState(() => _pendingDeepLink = payload);
        }
      },
    );

    // Register installation & pull announcements immediately (never wait on Firebase).
    await _syncBackendState();
    _startBackendPollTimer();

    // Optionally bind FCM if google-services.json / FirebaseOptions is present.
    await _ownedPushService?.initializeFcm(
      enabled: _controller.settings.notificationsEnabled,
      onForegroundMessage: (payload) {
        if (mounted) {
          setState(() => _foregroundBanner = payload);
        }
      },
      onNotificationTap: (payload) {
        if (mounted) {
          setState(() => _pendingDeepLink = payload);
        }
      },
      onTokenRefresh: (token) {
        _ownedInstallationService?.syncRegistrationAndHeartbeat(
          backendBaseUrl: _controller.settings.backendBaseUrl,
          analyticsOptOut: _controller.settings.analyticsOptOut,
          fcmToken: token,
        );
      },
    );
  }

  Future<void> _syncBackendState() async {
    final baseUrl = _controller.settings.backendBaseUrl;
    if (baseUrl.trim().isEmpty) return;

    try {
      await _ownedInstallationService?.syncRegistrationAndHeartbeat(
        backendBaseUrl: baseUrl,
        analyticsOptOut: _controller.settings.analyticsOptOut,
        fcmToken: _ownedPushService?.cachedToken,
      );
    } catch (_) {}

    try {
      await _announcementsController.refresh(backendBaseUrl: baseUrl);
    } catch (_) {}
  }

  @override
  void dispose() {
    _backendPollTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    if (_ownsControllers) {
      _controller.dispose();
      _gitHubController.dispose();
      _announcementsController.dispose();
      _ownedLcService?.dispose();
      _ownedGhService?.dispose();
      _ownedBackendClient?.dispose();
    }
    _ownedDb?.close();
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
              return Stack(
                children: [
                  MainShell(
                    controller: _controller,
                    gitHubController: _gitHubController,
                    announcementsController: _announcementsController,
                    pendingDeepLink: _pendingDeepLink,
                    onBackendSyncRequested: _syncBackendState,
                    showOpeningOnLaunch: widget.showOpeningOnLaunch,
                  ),
                  if (_foregroundBanner != null)
                    Positioned(
                      top: MediaQuery.paddingOf(context).top + 8,
                      left: 14,
                      right: 14,
                      child: Material(
                        color: Colors.transparent,
                        child: GestureDetector(
                          onTap: () {
                            final banner = _foregroundBanner!;
                            setState(() {
                              _foregroundBanner = null;
                              _pendingDeepLink = banner;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCard,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: AppColors.championshipGold,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.notifications_active_sharp,
                                  color: AppColors.championshipGold,
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _foregroundBanner!.title,
                                        style: const TextStyle(
                                          color: AppColors.offWhite,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        _foregroundBanner!.body,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      setState(() => _foregroundBanner = null),
                                  icon: const Icon(
                                    Icons.close,
                                    size: 16,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
          }
        },
      ),
    );
  }
}
