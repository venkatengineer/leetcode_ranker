import 'package:flutter/material.dart';
import '../../../core/animations/motion_utils.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class ClashNavDestination {
  const ClashNavDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.code,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String code;
}

class ClashBottomNav extends StatelessWidget {
  const ClashBottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelect,
    this.hapticsEnabled = true,
    this.reduceMotion = false,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final bool hapticsEnabled;
  final bool reduceMotion;

  static const destinations = <ClashNavDestination>[
    ClashNavDestination(
      label: 'ARENA',
      icon: Icons.leaderboard_outlined,
      activeIcon: Icons.leaderboard_sharp,
      code: '01',
    ),
    ClashNavDestination(
      label: 'FRIENDS',
      icon: Icons.groups_outlined,
      activeIcon: Icons.groups_sharp,
      code: '02',
    ),
    ClashNavDestination(
      label: 'ACTIVITY',
      icon: Icons.timeline_outlined,
      activeIcon: Icons.timeline_sharp,
      code: '03',
    ),
    ClashNavDestination(
      label: 'SETTINGS',
      icon: Icons.tune_outlined,
      activeIcon: Icons.tune_sharp,
      code: '04',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final reduce = MotionUtils.reduceMotion(context, override: reduceMotion);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceElevated,
        border: Border(
          top: BorderSide(color: AppColors.borderStrong, width: 1.0),
        ),
      ),
      padding: EdgeInsets.only(
        left: 8,
        right: 8,
        top: 6,
        bottom: bottomInset > 0 ? bottomInset : 8,
      ),
      child: Row(
        children: List<Widget>.generate(destinations.length, (index) {
          final item = destinations[index];
          final active = index == currentIndex;
          return Expanded(
            child: _NavTabButton(
              destination: item,
              active: active,
              reduceMotion: reduce,
              onTap: () {
                if (index != currentIndex) {
                  MotionUtils.lightTap(enabled: hapticsEnabled);
                }
                onSelect(index);
              },
            ),
          );
        }),
      ),
    );
  }
}

class _NavTabButton extends StatefulWidget {
  const _NavTabButton({
    required this.destination,
    required this.active,
    required this.reduceMotion,
    required this.onTap,
  });

  final ClashNavDestination destination;
  final bool active;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  State<_NavTabButton> createState() => _NavTabButtonState();
}

class _NavTabButtonState extends State<_NavTabButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.active;
    final reduce = widget.reduceMotion;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: (_pressed && !reduce) ? 0.94 : 1.0,
        duration: reduce ? Duration.zero : const Duration(milliseconds: 90),
        child: AnimatedContainer(
          duration: reduce ? Duration.zero : const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
          decoration: BoxDecoration(
            color: active
                ? AppColors.vermilionRed.withValues(alpha: 0.12)
                : Colors.transparent,
            border: Border(
              top: BorderSide(
                color: active ? AppColors.vermilionRed : Colors.transparent,
                width: 2.2,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    active
                        ? widget.destination.activeIcon
                        : widget.destination.icon,
                    size: 19,
                    color: active
                        ? AppColors.offWhite
                        : AppColors.textSecondary,
                  ),
                  if (active) ...[
                    const SizedBox(width: 4),
                    Text(
                      widget.destination.code,
                      style: AppTypography.statLabel(
                        fontSize: 9,
                        color: AppColors.championshipGold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                widget.destination.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.statLabel(
                  fontSize: 10,
                  color: active ? AppColors.offWhite : AppColors.textMuted,
                  letterSpacing: 1.2,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
