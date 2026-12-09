import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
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
    required this.onOpenFriends,
    this.onBackendSyncRequested,
  });

  final ArenaController controller;
  final VoidCallback onOpenFriends;
  final VoidCallback? onBackendSyncRequested;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _backendUrlController = TextEditingController();
  bool _editingProfile = false;
  bool _isUpdatingProfile = false;
  String? _profileError;
  String? _backendSavedNotice;

  @override
  void initState() {
    super.initState();
    _backendUrlController.text = widget.controller.settings.backendBaseUrl;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _backendUrlController.dispose();
    super.dispose();
  }

  Future<void> _openUrl(String url) async {
    MotionUtils.lightTap(enabled: widget.controller.hapticsEnabled);
    final uri = Uri.parse(url);
    var launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      launched = false;
    }

    if (!launched && mounted) {
      await Clipboard.setData(ClipboardData(text: url));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surfaceCard,
          content: Text(
            'Copied link: $url',
            style: AppTypography.bodySmall(color: AppColors.offWhite),
          ),
        ),
      );
    }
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
        const SizedBox(height: 20),
        const DiagonalDivider(
          label: 'CROSS-PLATFORM SCORE WEIGHTS',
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
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final preset in const [
                (50, 50, '50% LC / 50% GH'),
                (60, 40, '60% LC / 40% GH'),
                (40, 60, '40% LC / 60% GH'),
              ])
                GestureDetector(
                  onTap: () {
                    MotionUtils.lightTap(enabled: widget.controller.hapticsEnabled);
                    widget.controller.setCrossPlatformWeights(
                      preset.$1,
                      preset.$2,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: widget.controller.settings.leetCodeWeightPercent ==
                              preset.$1
                          ? AppColors.championshipGold
                          : AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Text(
                      preset.$3,
                      style: AppTypography.statLabel(
                        fontSize: 10,
                        color: widget.controller.settings.leetCodeWeightPercent ==
                                preset.$1
                            ? AppColors.obsidianBlack
                            : AppColors.offWhite,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const DiagonalDivider(
          label: 'COMMUNITY SERVER & PRIVACY',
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SELF-HOSTED BACKEND URL',
                style: AppTypography.statLabel(
                  fontSize: 10,
                  color: AppColors.accentBlue,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _backendUrlController,
                      style: AppTypography.body(
                        fontSize: 13.5,
                        color: AppColors.offWhite,
                      ),
                      decoration: InputDecoration(
                        hintText: 'https://api.your-domain.com',
                        hintStyle: AppTypography.bodySmall(
                          color: AppColors.textMuted,
                        ),
                        filled: true,
                        fillColor: AppColors.obsidianBlack,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        enabledBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: AppColors.borderSubtle),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: AppColors.accentBlue),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ClashButton(
                    label: 'SAVE',
                    backgroundColor: AppColors.accentBlue,
                    borderColor: AppColors.accentBlue,
                    onPressed: () async {
                      await widget.controller.setBackendBaseUrl(
                        _backendUrlController.text,
                      );
                      widget.onBackendSyncRequested?.call();
                      if (mounted) {
                        setState(() {
                          _backendSavedNotice = 'Backend URL saved.';
                        });
                      }
                    },
                    hapticsEnabled: widget.controller.hapticsEnabled,
                    reduceMotion: reduce,
                    compact: true,
                  ),
                ],
              ),
              if (_backendSavedNotice != null) ...[
                const SizedBox(height: 6),
                Text(
                  _backendSavedNotice!,
                  style: AppTypography.statLabel(
                    fontSize: 10,
                    color: AppColors.championshipGold,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        _SettingsToggleTile(
          title: 'PUSH NOTIFICATIONS (FCM)',
          subtitle: 'Receive official announcements and APK update alerts.',
          value: widget.controller.settings.notificationsEnabled,
          onChanged: (v) {
            MotionUtils.lightTap(enabled: widget.controller.hapticsEnabled);
            widget.controller.setNotificationsEnabled(v);
          },
        ),
        const SizedBox(height: 8),
        _SettingsToggleTile(
          title: 'OPT OUT OF NON-ESSENTIAL ANALYTICS',
          subtitle: 'Disable anonymous heartbeat & feature usage telemetry.',
          value: widget.controller.settings.analyticsOptOut,
          onChanged: (v) {
            MotionUtils.lightTap(enabled: widget.controller.hapticsEnabled);
            widget.controller.setAnalyticsOptOut(v);
          },
        ),
        const SizedBox(height: 20),
        const DiagonalDivider(
          label: 'DEVELOPER & ISSUES',
          accentColor: AppColors.vermilionRed,
        ),
        const SizedBox(height: 10),
        _DeveloperLinkTile(
          label: 'GITHUB',
          handle: '@venkatengineer',
          url: 'https://github.com/venkatengineer',
          accent: AppColors.offWhite,
          onTap: () => _openUrl('https://github.com/venkatengineer'),
        ),
        const SizedBox(height: 8),
        _DeveloperLinkTile(
          label: 'INSTAGRAM',
          handle: '@venkat__engineer',
          url: 'https://instagram.com/venkat__engineer',
          accent: AppColors.championshipGold,
          onTap: () => _openUrl('https://instagram.com/venkat__engineer'),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: AppColors.vermilionRed.withValues(alpha: 0.7),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FOUND A BUG OR ISSUE?',
                style: AppTypography.statLabel(
                  fontSize: 11,
                  color: AppColors.vermilionRed,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'If you run into any bugs or issues, please report them on the GitHub Issues page of the venkatengineer/leetcode_ranker repository.',
                style: AppTypography.bodySmall(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ClashButton(
                  label: 'OPEN GITHUB ISSUES',
                  icon: Icons.bug_report_sharp,
                  backgroundColor: AppColors.surfaceCard,
                  foregroundColor: AppColors.offWhite,
                  borderColor: AppColors.vermilionRed,
                  onPressed: () => _openUrl(
                    'https://github.com/venkatengineer/leetcode_ranker/issues',
                  ),
                  hapticsEnabled: widget.controller.hapticsEnabled,
                  reduceMotion: reduce,
                  compact: true,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DeveloperLinkTile extends StatelessWidget {
  const _DeveloperLinkTile({
    required this.label,
    required this.handle,
    required this.url,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final String handle;
  final String url;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          children: [
            Container(width: 4, height: 32, color: accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTypography.statLabel(
                      fontSize: 9.5,
                      color: AppColors.textMuted,
                      letterSpacing: 1.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    handle,
                    style: AppTypography.editorialTitle(
                      fontSize: 15,
                      color: AppColors.offWhite,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.open_in_new_sharp,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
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
