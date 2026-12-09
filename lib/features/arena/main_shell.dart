import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/animations/clash_opening_overlay.dart';
import '../../core/animations/motion_utils.dart';
import '../../core/theme/app_colors.dart';
import '../../models/github_profile.dart';
import '../../models/player.dart';
import '../../services/notifications/push_notification_service.dart';
import '../../shared/widgets/backgrounds/arena_background.dart';
import '../../shared/widgets/navigation/clash_bottom_nav.dart';
import '../activity/activity_screen.dart';
import '../announcements/announcements_controller.dart';
import '../announcements/announcements_screen.dart';
import '../comparison/comparison_screen.dart';
import '../friends/friends_screen.dart';
import '../github_arena/github_arena_screen.dart';
import '../github_arena/github_controller.dart';
import '../github_arena/github_player_profile_screen.dart';
import '../player_details/player_details_screen.dart';
import '../settings/settings_screen.dart';
import 'arena_controller.dart';
import 'arena_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.controller,
    required this.gitHubController,
    required this.announcementsController,
    this.pendingDeepLink,
    this.onBackendSyncRequested,
    this.showOpeningOnLaunch = true,
  });

  final ArenaController controller;
  final GitHubController gitHubController;
  final AnnouncementsController announcementsController;
  final NotificationActionPayload? pendingDeepLink;
  final VoidCallback? onBackendSyncRequested;
  final bool showOpeningOnLaunch;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  FriendsPlatformTab _friendsTab = FriendsPlatformTab.leetcode;
  late bool _showOpening;

  @override
  void initState() {
    super.initState();
    _showOpening = widget.showOpeningOnLaunch;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onBackendSyncRequested?.call();
      if (widget.pendingDeepLink != null) {
        _handleNotificationNavigation(widget.pendingDeepLink!);
      }
    });
  }

  @override
  void didUpdateWidget(covariant MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pendingDeepLink != null &&
        widget.pendingDeepLink != oldWidget.pendingDeepLink) {
      _handleNotificationNavigation(widget.pendingDeepLink!);
    }
  }

  void _handleNotificationNavigation(NotificationActionPayload payload) {
    final ext = payload.externalUrl;
    if (ext != null && NotificationActionPayload.isTrustedExternalUrl(ext)) {
      final uri = Uri.tryParse(ext);
      if (uri != null) {
        launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return;
    }

    _handleInternalRoute(payload.internalRoute ?? '');
  }

  void _handleInternalRoute(String route) {
    final r = route.trim().toLowerCase();
    if (r == 'github_arena' || r == 'github') {
      setState(() => _tabIndex = 1);
    } else if (r == 'friends') {
      setState(() => _tabIndex = 2);
    } else if (r == 'activity') {
      setState(() => _tabIndex = 3);
    } else if (r.startsWith('announcement')) {
      setState(() => _tabIndex = 4);
    } else if (r == 'settings') {
      setState(() => _tabIndex = 5);
    } else if (r == 'leetcode_arena' || r == 'arena') {
      setState(() => _tabIndex = 0);
    }
  }

  void _openComparison({
    required ComparisonScope scope,
    String? leftUsername,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ComparisonScreen(
          arenaController: widget.controller,
          gitHubController: widget.gitHubController,
          initialScope: scope,
          initialLeftUsername: leftUsername,
        ),
      ),
    );
  }

  void _openPlayerDetails(Player player, {String? heroPrefix}) {
    final reduce = MotionUtils.reduceMotion(
      context,
      override: widget.controller.reducedMotionOverride,
    );
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration:
            reduce ? Duration.zero : const Duration(milliseconds: 340),
        reverseTransitionDuration:
            reduce ? Duration.zero : const Duration(milliseconds: 260),
        pageBuilder: (context, animation, secondaryAnimation) {
          return PlayerDetailsScreen(
            player: player,
            currentUser: widget.controller.currentUser,
            heroTag: '${heroPrefix ?? 'player_avatar'}_${player.id}',
            hapticsEnabled: widget.controller.hapticsEnabled,
            reduceMotion: widget.controller.reducedMotionOverride,
            onComparePressed: () => _openComparison(
              scope: ComparisonScope.leetcode,
              leftUsername: player.username,
            ),
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          if (reduce) return child;
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.08, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _openGitHubProfile(GitHubPlayer player) {
    final reduce = MotionUtils.reduceMotion(
      context,
      override: widget.controller.reducedMotionOverride,
    );
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration:
            reduce ? Duration.zero : const Duration(milliseconds: 300),
        pageBuilder: (context, animation, secondaryAnimation) {
          return GitHubPlayerProfileScreen(
            player: player,
            controller: widget.gitHubController,
            hapticsEnabled: widget.controller.hapticsEnabled,
            reduceMotion: widget.controller.reducedMotionOverride,
            onComparePressed: () => _openComparison(
              scope: ComparisonScope.github,
              leftUsername: player.username,
            ),
          );
        },
      ),
    );
  }

  Color _accentForTab(int idx) {
    switch (idx) {
      case 0:
        return AppColors.vermilionRed;
      case 1:
        return AppColors.accentBlue;
      case 2:
        return AppColors.accentBlue;
      case 3:
        return AppColors.championshipGold;
      case 4:
        return AppColors.vermilionRed;
      default:
        return AppColors.offWhite;
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MotionUtils.reduceMotion(
      context,
      override: widget.controller.reducedMotionOverride,
    );

    final screens = <Widget>[
      ArenaScreen(
        key: const ValueKey('tab_arena'),
        controller: widget.controller,
        onOpenPlayer: (p) => _openPlayerDetails(p, heroPrefix: 'player_avatar'),
        onOpenActivityTab: () => setState(() => _tabIndex = 3),
        onOpenFriendsTab: () => setState(() {
          _friendsTab = FriendsPlatformTab.leetcode;
          _tabIndex = 2;
        }),
      ),
      ListenableBuilder(
        key: const ValueKey('tab_github'),
        listenable: widget.gitHubController,
        builder: (context, _) {
          return GitHubArenaScreen(
            controller: widget.gitHubController,
            backendBaseUrl: widget.controller.settings.backendBaseUrl,
            hapticsEnabled: widget.controller.hapticsEnabled,
            reduceMotion: widget.controller.reducedMotionOverride,
            onOpenProfile: _openGitHubProfile,
            onOpenComparison: () => _openComparison(
              scope: ComparisonScope.crossPlatform,
            ),
            onManageGitHubFriends: () => setState(() {
              _friendsTab = FriendsPlatformTab.github;
              _tabIndex = 2;
            }),
          );
        },
      ),
      ListenableBuilder(
        key: const ValueKey('tab_friends'),
        listenable: Listenable.merge([
          widget.controller,
          widget.gitHubController,
        ]),
        builder: (context, _) {
          return FriendsScreen(
            controller: widget.controller,
            gitHubController: widget.gitHubController,
            initialTab: _friendsTab,
            onOpenLeetCodePlayer: (p) =>
                _openPlayerDetails(p, heroPrefix: 'friend_avatar'),
            onOpenGitHubPlayer: _openGitHubProfile,
          );
        },
      ),
      ActivityScreen(
        key: const ValueKey('tab_activity'),
        controller: widget.controller,
      ),
      ListenableBuilder(
        key: const ValueKey('tab_notices'),
        listenable: widget.announcementsController,
        builder: (context, _) {
          return AnnouncementsScreen(
            controller: widget.announcementsController,
            backendBaseUrl: widget.controller.settings.backendBaseUrl,
            hapticsEnabled: widget.controller.hapticsEnabled,
            reduceMotion: widget.controller.reducedMotionOverride,
            onInternalRoute: _handleInternalRoute,
          );
        },
      ),
      SettingsScreen(
        key: const ValueKey('tab_settings'),
        controller: widget.controller,
        onOpenFriends: () => setState(() => _tabIndex = 2),
      ),
    ];

    return Stack(
      children: [
        Scaffold(
          backgroundColor: AppColors.obsidianBlack,
          body: ArenaBackground(
            accentColor: _accentForTab(_tabIndex),
            child: SafeArea(
              bottom: false,
              child: AnimatedSwitcher(
                duration:
                    reduce ? Duration.zero : const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: screens[_tabIndex],
              ),
            ),
          ),
          bottomNavigationBar: ListenableBuilder(
            listenable: widget.announcementsController,
            builder: (context, _) {
              return ClashBottomNav(
                currentIndex: _tabIndex,
                unreadNotices: widget.announcementsController.unreadCount,
                updateAvailable:
                    widget.announcementsController.updateInfo?.updateAvailable ??
                        false,
                hapticsEnabled: widget.controller.hapticsEnabled,
                reduceMotion: widget.controller.reducedMotionOverride,
                onSelect: (idx) {
                  setState(() => _tabIndex = idx);
                  if (idx == 4) {
                    widget.onBackendSyncRequested?.call();
                  }
                },
              );
            },
          ),
        ),
        if (_showOpening)
          Positioned.fill(
            child: ClashOpeningOverlay(
              reduceMotion: widget.controller.reducedMotionOverride,
              onFinished: () {
                if (mounted) {
                  setState(() => _showOpening = false);
                }
              },
            ),
          ),
      ],
    );
  }
}
