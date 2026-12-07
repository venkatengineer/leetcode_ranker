import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/animations/motion_utils.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/activity_event.dart';
import '../../shared/widgets/backgrounds/diagonal_divider.dart';
import '../../shared/widgets/common/editorial_badge.dart';
import '../arena/arena_controller.dart';

enum _ActivityFilter { all, solves, ranks }

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({
    super.key,
    required this.controller,
  });

  final ArenaController controller;

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  _ActivityFilter _filter = _ActivityFilter.all;

  List<ActivityEvent> _filtered(List<ActivityEvent> all) {
    switch (_filter) {
      case _ActivityFilter.all:
        return all;
      case _ActivityFilter.solves:
        return all
            .where((e) => e.type == ActivityEventType.solvedSubmission)
            .toList();
      case _ActivityFilter.ranks:
        return all
            .where((e) => e.type == ActivityEventType.rankChange)
            .toList();
    }
  }

  Color _accentFor(ActivityEvent event) {
    switch (event.type) {
      case ActivityEventType.solvedSubmission:
        return AppColors.accentBlue;
      case ActivityEventType.rankChange:
        return (event.rankDelta ?? 0) >= 0
            ? AppColors.championshipGold
            : AppColors.vermilionRed;
    }
  }

  IconData _iconFor(ActivityEvent event) {
    switch (event.type) {
      case ActivityEventType.solvedSubmission:
        return Icons.code_sharp;
      case ActivityEventType.rankChange:
        return (event.rankDelta ?? 0) >= 0
            ? Icons.trending_up_sharp
            : Icons.trending_down_sharp;
    }
  }

  @override
  Widget build(BuildContext context) {
    final events = _filtered(widget.controller.activities);
    final reduce = MotionUtils.reduceMotion(
      context,
      override: widget.controller.reducedMotionOverride,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Row(
          children: [
            Container(width: 6, height: 32, color: AppColors.championshipGold),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ARENA // TIMELINE',
                    style: AppTypography.displayHero(
                      fontSize: 34,
                      color: AppColors.offWhite,
                      letterSpacing: 2.0,
                    ),
                  ),
                  Text(
                    'REAL SUBMISSIONS & RANK MOVEMENTS',
                    style: AppTypography.statLabel(
                      fontSize: 9.5,
                      color: AppColors.textMuted,
                      letterSpacing: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            EditorialBadge(
              text: '${widget.controller.squadWeeklySolves} WK SUBS',
              backgroundColor: AppColors.surfaceCard,
              borderColor: AppColors.championshipGold,
              textColor: AppColors.championshipGold,
            ),
          ],
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChip(
                label: 'ALL EVENTS',
                selected: _filter == _ActivityFilter.all,
                onTap: () => _selectFilter(_ActivityFilter.all),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'SOLVES',
                selected: _filter == _ActivityFilter.solves,
                onTap: () => _selectFilter(_ActivityFilter.solves),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'RANK SHIFTS',
                selected: _filter == _ActivityFilter.ranks,
                onTap: () => _selectFilter(_ActivityFilter.ranks),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const DiagonalDivider(
          label: 'CHRONOLOGICAL LOG',
          accentColor: AppColors.championshipGold,
        ),
        const SizedBox(height: 12),
        if (events.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NO ACTIVITY RECORDED YET',
                  style: AppTypography.displayHero(
                    fontSize: 24,
                    color: AppColors.championshipGold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'New LeetCode accepted submissions and rank shifts detected during syncs will appear here.',
                  style: AppTypography.bodySmall(fontSize: 12.5),
                ),
              ],
            ),
          )
        else
          for (var i = 0; i < events.length; i++)
            _TimelineItem(
              event: events[i],
              accent: _accentFor(events[i]),
              icon: _iconFor(events[i]),
              isLast: i == events.length - 1,
              index: i,
              reduceMotion: reduce,
            ),
      ],
    );
  }

  void _selectFilter(_ActivityFilter f) {
    MotionUtils.lightTap(enabled: widget.controller.hapticsEnabled);
    setState(() => _filter = f);
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.vermilionRed : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(
            color: selected ? AppColors.vermilionRed : AppColors.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.statLabel(
            fontSize: 10.5,
            color: selected ? AppColors.offWhite : AppColors.textSecondary,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.event,
    required this.accent,
    required this.icon,
    required this.isLast,
    required this.index,
    required this.reduceMotion,
  });

  final ActivityEvent event;
  final Color accent;
  final IconData icon;
  final bool isLast;
  final int index;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final content = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.obsidianBlack,
                    border: Border.all(color: accent, width: 1.5),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Icon(icon, size: 13, color: accent),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      color: AppColors.borderSubtle,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: EditorialBadge(
                          text: event.accentTag,
                          backgroundColor: accent.withValues(alpha: 0.14),
                          textColor: accent,
                          borderColor: accent.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        event.formatRelativeTime(),
                        style: AppTypography.statLabel(
                          fontSize: 9.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    event.title,
                    style: AppTypography.editorialTitle(
                      fontSize: 14.5,
                      color: AppColors.offWhite,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.subtitle,
                    style: AppTypography.bodySmall(fontSize: 12.5),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '@${event.username}',
                    style: AppTypography.statLabel(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    if (reduceMotion) return content;
    return content
        .animate()
        .fadeIn(duration: 260.ms, delay: (index * 50).clamp(0, 300).ms)
        .slideY(
          begin: 0.04,
          end: 0,
          duration: 260.ms,
          delay: (index * 50).clamp(0, 300).ms,
        );
  }
}
