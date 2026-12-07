import 'package:flutter/material.dart';
import '../../core/animations/motion_utils.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/backgrounds/diagonal_divider.dart';
import '../../shared/widgets/common/clash_button.dart';
import '../../shared/widgets/common/editorial_badge.dart';
import '../arena/arena_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.onReplayOpening,
    required this.onOpenFriends,
  });

  final ArenaController controller;
  final VoidCallback onReplayOpening;
  final VoidCallback onOpenFriends;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _usernameController = TextEditingController();
  bool _editingProfile = false;
  bool _isUpdatingProfile = false;
  String? _profileError;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _saveNewUsername() async {
    if (_isUpdatingProfile) return;
    setState(() {
      _isUpdatingProfile = true;
      _profileError = null;
    });

    final err = await widget.controller.updateCurrentUserProfile(
      _usernameController.text,
    );

    if (!mounted) return;
    if (err != null) {
      setState(() {
        _isUpdatingProfile = false;
        _profileError = err;
      });
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isUpdatingProfile = false;
      _editingProfile = false;
      _profileError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MotionUtils.reduceMotion(
      context,
      override: widget.controller.reducedMotionOverride,
    );
    final targets = ['15 PROBLEMS', '20 PROBLEMS', '35 PROBLEMS'];
    final currentHandle = widget.controller.currentUser?.username ?? '—';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Row(
          children: [
            Container(width: 6, height: 32, color: AppColors.offWhite),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ARENA // SETTINGS',
                    style: AppTypography.displayHero(
                      fontSize: 34,
                      color: AppColors.offWhite,
                      letterSpacing: 2.0,
                    ),
                  ),
                  Text(
                    'PROFILE, FRIENDS & PREFERENCES',
                    style: AppTypography.statLabel(
                      fontSize: 9.5,
                      color: AppColors.textMuted,
                      letterSpacing: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            const EditorialBadge(
              text: 'LOCAL SYNC',
              borderColor: AppColors.borderStrong,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const DiagonalDivider(
          label: 'YOUR PROFILE & SQUAD',
          accentColor: AppColors.championshipGold,
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ACTIVE LEETCODE HANDLE',
                          style: AppTypography.statLabel(
                            fontSize: 9.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '@$currentHandle',
                          style: AppTypography.editorialTitle(
                            fontSize: 17,
                            color: AppColors.offWhite,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ClashButton(
                    label: _editingProfile ? 'CANCEL' : 'EDIT HANDLE',
                    backgroundColor: AppColors.surfaceCard,
                    borderColor: AppColors.borderStrong,
                    onPressed: () {
                      setState(() {
                        _editingProfile = !_editingProfile;
                        _profileError = null;
                        _usernameController.text =
                            widget.controller.currentUser?.username ?? '';
                      });
                    },
                    hapticsEnabled: widget.controller.hapticsEnabled,
                    reduceMotion: reduce,
                    compact: true,
                  ),
                ],
              ),
              if (_editingProfile) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _usernameController,
                        enabled: !_isUpdatingProfile,
                        style: AppTypography.body(
                          fontSize: 14,
                          color: AppColors.offWhite,
                        ),
                        decoration: InputDecoration(
                          prefixText: '@ ',
                          prefixStyle: AppTypography.statLabel(
                            fontSize: 13,
                            color: AppColors.vermilionRed,
                          ),
                          filled: true,
                          fillColor: AppColors.obsidianBlack,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          enabledBorder: const OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(3)),
                            borderSide: BorderSide(color: AppColors.borderSubtle),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(3)),
                            borderSide: BorderSide(
                              color: AppColors.championshipGold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ClashButton(
                      label: _isUpdatingProfile ? 'VERIFYING' : 'SAVE',
                      isLoading: _isUpdatingProfile,
                      onPressed: _saveNewUsername,
                      hapticsEnabled: widget.controller.hapticsEnabled,
                      reduceMotion: reduce,
                      compact: true,
                    ),
                  ],
                ),
                if (_profileError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _profileError!,
                    style: AppTypography.bodySmall(
                      fontSize: 12,
                      color: AppColors.vermilionRed,
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ClashButton(
                    label: 'MANAGE FRIENDS',
                    icon: Icons.groups_sharp,
                    backgroundColor: AppColors.surfaceCard,
                    borderColor: AppColors.accentBlue,
                    foregroundColor: AppColors.accentBlue,
                    onPressed: widget.onOpenFriends,
                    hapticsEnabled: widget.controller.hapticsEnabled,
                    reduceMotion: reduce,
                    compact: true,
                  ),
                  ClashButton(
                    label: 'RESET ONBOARDING',
                    icon: Icons.restart_alt_sharp,
                    backgroundColor: AppColors.surfaceCard,
                    borderColor: AppColors.vermilionRed,
                    foregroundColor: AppColors.vermilionRed,
                    onPressed: widget.controller.restartOnboarding,
                    hapticsEnabled: widget.controller.hapticsEnabled,
                    reduceMotion: reduce,
                    compact: true,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const DiagonalDivider(
          label: 'MOTION & FEEDBACK',
          accentColor: AppColors.vermilionRed,
        ),
        const SizedBox(height: 10),
        _SettingsToggleTile(
          title: 'REDUCED MOTION MODE',
          subtitle: 'Disable splash wipe, staggered slides, and burst particles.',
          value: widget.controller.reducedMotionOverride,
          onChanged: (v) {
            MotionUtils.lightTap(enabled: widget.controller.hapticsEnabled);
            widget.controller.setReducedMotionOverride(v);
          },
        ),
        const SizedBox(height: 8),
        _SettingsToggleTile(
          title: 'TACTILE HAPTIC FEEDBACK',
          subtitle: 'Vibrate on rank shifts, button presses, and navigation.',
          value: widget.controller.hapticsEnabled,
          onChanged: (v) {
            widget.controller.setHapticsEnabled(v);
            MotionUtils.lightTap(enabled: v);
          },
        ),
        const SizedBox(height: 8),
        _SettingsToggleTile(
          title: 'RIVAL OVERTAKE ALERTS',
          subtitle: 'Highlight rank-up and rank-down impact banners on sync.',
          value: widget.controller.showComparisonAlerts,
          onChanged: (v) {
            MotionUtils.lightTap(enabled: widget.controller.hapticsEnabled);
            widget.controller.setShowComparisonAlerts(v);
          },
        ),
        const SizedBox(height: 20),
        const DiagonalDivider(
          label: 'WEEKLY SPRINT TARGET',
          accentColor: AppColors.accentBlue,
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: targets.map((t) {
              final selected = widget.controller.weeklyTarget == t;
              return GestureDetector(
                onTap: () {
                  MotionUtils.lightTap(enabled: widget.controller.hapticsEnabled);
                  widget.controller.setWeeklyTarget(t);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.championshipGold
                        : AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(
                      color: selected
                          ? AppColors.championshipGold
                          : AppColors.borderSubtle,
                    ),
                  ),
                  child: Text(
                    t,
                    style: AppTypography.statLabel(
                      fontSize: 10.5,
                      color: selected
                          ? AppColors.obsidianBlack
                          : AppColors.offWhite,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: ClashButton(
            label: 'REPLAY INTRO OVERLAY',
            icon: Icons.play_arrow_sharp,
            backgroundColor: AppColors.surfaceCard,
            borderColor: AppColors.borderStrong,
            onPressed: widget.onReplayOpening,
            hapticsEnabled: widget.controller.hapticsEnabled,
            reduceMotion: reduce,
            compact: true,
          ),
        ),
      ],
    );
  }
}

class _SettingsToggleTile extends StatelessWidget {
  const _SettingsToggleTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: value ? AppColors.vermilionRed : AppColors.borderSubtle,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.statLabel(
                    fontSize: 11.5,
                    color: AppColors.offWhite,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: AppTypography.bodySmall(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.offWhite,
            activeTrackColor: AppColors.vermilionRed,
            inactiveThumbColor: AppColors.textSecondary,
            inactiveTrackColor: AppColors.surfaceCard,
          ),
        ],
      ),
    );
  }
}
