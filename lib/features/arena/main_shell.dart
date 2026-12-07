import 'package:flutter/material.dart';
import '../../core/animations/clash_opening_overlay.dart';
import '../../core/animations/motion_utils.dart';
import '../../core/theme/app_colors.dart';
import '../../models/player.dart';
import '../../shared/widgets/backgrounds/arena_background.dart';
import '../../shared/widgets/navigation/clash_bottom_nav.dart';
import '../activity/activity_screen.dart';
import '../friends/friends_screen.dart';
import '../player_details/player_details_screen.dart';
import '../settings/settings_screen.dart';
import 'arena_controller.dart';
import 'arena_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.controller,
    this.showOpeningOnLaunch = true,
  });

  final ArenaController controller;
  final bool showOpeningOnLaunch;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  late bool _showOpening;

  @override
  void initState() {
    super.initState();
    _showOpening = widget.showOpeningOnLaunch;
  }

  void _openPlayerDetails(Player player, {String? heroPrefix}) {
    final reduce = MotionUtils.reduceMotion(
      context,
      override: widget.controller.reducedMotionOverride,
    );
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: reduce
            ? Duration.zero
            : const Duration(milliseconds: 340),
        reverseTransitionDuration: reduce
            ? Duration.zero
            : const Duration(milliseconds: 260),
        pageBuilder: (context, animation, secondaryAnimation) {
          return PlayerDetailsScreen(
            player: player,
            currentUser: widget.controller.currentUser,
            heroTag: '${heroPrefix ?? 'player_avatar'}_${player.id}',
            hapticsEnabled: widget.controller.hapticsEnabled,
            reduceMotion: widget.controller.reducedMotionOverride,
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

  Color _accentForTab(int idx) {
    switch (idx) {
      case 0:
        return AppColors.vermilionRed;
      case 1:
        return AppColors.accentBlue;
      case 2:
        return AppColors.championshipGold;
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
        onOpenActivityTab: () => setState(() => _tabIndex = 2),
        onOpenFriendsTab: () => setState(() => _tabIndex = 1),
      ),
      FriendsScreen(
        key: const ValueKey('tab_friends'),
        controller: widget.controller,
        onOpenPlayer: (p) => _openPlayerDetails(p, heroPrefix: 'friend_avatar'),
      ),
      ActivityScreen(
        key: const ValueKey('tab_activity'),
        controller: widget.controller,
      ),
      SettingsScreen(
        key: const ValueKey('tab_settings'),
        controller: widget.controller,
        onReplayOpening: () => setState(() => _showOpening = true),
        onOpenFriends: () => setState(() => _tabIndex = 1),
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
                duration: reduce
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: screens[_tabIndex],
              ),
            ),
          ),
          bottomNavigationBar: ClashBottomNav(
            currentIndex: _tabIndex,
            hapticsEnabled: widget.controller.hapticsEnabled,
            reduceMotion: widget.controller.reducedMotionOverride,
            onSelect: (idx) => setState(() => _tabIndex = idx),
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
