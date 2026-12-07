import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/leetcode_profile.dart';
import '../../services/leetcode/leetcode_exceptions.dart';
import '../../shared/widgets/common/clash_button.dart';
import '../../shared/widgets/common/difficulty_bar.dart';
import '../../shared/widgets/common/editorial_badge.dart';

class ProfileStep extends StatefulWidget {
  const ProfileStep({
    super.key,
    required this.initialProfile,
    required this.onValidateUsername,
    required this.onProfileConfirmed,
    required this.onBack,
    this.hapticsEnabled = true,
    this.reduceMotion = false,
  });

  final LeetCodeProfile? initialProfile;
  final Future<LeetCodeProfile> Function(String username) onValidateUsername;
  final ValueChanged<LeetCodeProfile> onProfileConfirmed;
  final VoidCallback onBack;
  final bool hapticsEnabled;
  final bool reduceMotion;

  @override
  State<ProfileStep> createState() => _ProfileStepState();
}

class _ProfileStepState extends State<ProfileStep> {
  late final TextEditingController _controller;
  LeetCodeProfile? _validatedProfile;
  bool _isValidating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _validatedProfile = widget.initialProfile;
    _controller = TextEditingController(
      text: widget.initialProfile?.username ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _verifyProfile() async {
    final raw = _controller.text.trim();
    if (raw.isEmpty) {
      setState(() {
        _errorMessage = 'Enter your public LeetCode username.';
        _validatedProfile = null;
      });
      return;
    }

    setState(() {
      _isValidating = true;
      _errorMessage = null;
    });

    try {
      final profile = await widget.onValidateUsername(raw);
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      setState(() {
        _validatedProfile = profile;
        _isValidating = false;
      });
    } on LeetCodeException catch (e) {
      if (!mounted) return;
      setState(() {
        _validatedProfile = null;
        _isValidating = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _validatedProfile = null;
        _isValidating = false;
        _errorMessage = 'Unable to reach LeetCode right now. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = _validatedProfile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const EditorialBadge(
          text: 'STEP 02 // PLAYER REGISTRATION',
          leadingDotColor: AppColors.championshipGold,
        ),
        const SizedBox(height: 12),
        Text(
          'CLAIM YOUR\nLEETCODE HANDLE',
          style: AppTypography.displayHero(
            fontSize: 40,
            color: AppColors.offWhite,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Enter your public LeetCode username. No password, cookie, or login is ever required.',
          style: AppTypography.body(
            fontSize: 13.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: _errorMessage != null
                  ? AppColors.vermilionRed
                  : AppColors.borderStrong,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'LEETCODE USERNAME',
                style: AppTypography.statLabel(
                  fontSize: 10.5,
                  color: AppColors.championshipGold,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _controller,
                enabled: !_isValidating,
                style: AppTypography.body(
                  fontSize: 15,
                  color: AppColors.offWhite,
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _verifyProfile(),
                onChanged: (val) {
                  if (_errorMessage != null ||
                      (_validatedProfile != null &&
                          val.trim().toLowerCase() !=
                              _validatedProfile!.username.toLowerCase())) {
                    setState(() {
                      _errorMessage = null;
                      _validatedProfile = null;
                    });
                  }
                },
                decoration: InputDecoration(
                  hintText: 'e.g. neal_wu',
                  hintStyle: AppTypography.body(
                    fontSize: 14,
                    color: AppColors.textMuted,
                  ),
                  prefixText: '@ ',
                  prefixStyle: AppTypography.statLabel(
                    fontSize: 14,
                    color: AppColors.vermilionRed,
                  ),
                  filled: true,
                  fillColor: AppColors.obsidianBlack,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 13,
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(3)),
                    borderSide: BorderSide(color: AppColors.borderSubtle),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(3)),
                    borderSide: BorderSide(
                      color: AppColors.championshipGold,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ClashButton(
                  label: _isValidating ? 'VALIDATING...' : 'VERIFY PROFILE',
                  icon: Icons.verified_user_sharp,
                  isLoading: _isValidating,
                  backgroundColor: AppColors.accentBlue,
                  borderColor: AppColors.accentBlue,
                  onPressed: _verifyProfile,
                  hapticsEnabled: widget.hapticsEnabled,
                  reduceMotion: widget.reduceMotion,
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 10),
                Text(
                  _errorMessage!,
                  style: AppTypography.bodySmall(
                    fontSize: 12.5,
                    color: AppColors.vermilionRed,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (profile != null) ...[
          const SizedBox(height: 16),
          _ValidatedProfilePreviewCard(
            profile: profile,
            reduceMotion: widget.reduceMotion,
          ),
        ],
        const SizedBox(height: 22),
        Row(
          children: [
            ClashButton(
              label: 'BACK',
              icon: Icons.arrow_back_sharp,
              backgroundColor: AppColors.surfaceCard,
              borderColor: AppColors.borderStrong,
              onPressed: _isValidating ? null : widget.onBack,
              hapticsEnabled: widget.hapticsEnabled,
              reduceMotion: widget.reduceMotion,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ClashButton(
                label: 'NEXT: ADD RIVALS',
                icon: Icons.arrow_forward_sharp,
                onPressed: (profile != null && !_isValidating)
                    ? () => widget.onProfileConfirmed(profile)
                    : null,
                hapticsEnabled: widget.hapticsEnabled,
                reduceMotion: widget.reduceMotion,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ValidatedProfilePreviewCard extends StatelessWidget {
  const _ValidatedProfilePreviewCard({
    required this.profile,
    required this.reduceMotion,
  });

  final LeetCodeProfile profile;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.championshipGold, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_sharp,
                size: 16,
                color: AppColors.championshipGold,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  '@${profile.username}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.editorialTitle(
                    fontSize: 17,
                    color: AppColors.offWhite,
                  ),
                ),
              ),
              EditorialBadge(
                text: '${profile.clashPoints} PTS',
                backgroundColor: const Color(0x28F5C84C),
                textColor: AppColors.championshipGold,
                borderColor: AppColors.championshipGold,
              ),
            ],
          ),
          if (profile.realName != null) ...[
            const SizedBox(height: 3),
            Text(
              profile.realName!,
              style: AppTypography.bodySmall(fontSize: 12),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '${profile.totalSolved} SOLVED',
                style: AppTypography.statLarge(
                  fontSize: 18,
                  color: AppColors.offWhite,
                ),
              ),
              const Spacer(),
              if (profile.globalRanking != null)
                Text(
                  'GLOBAL #${profile.globalRanking}',
                  style: AppTypography.statLabel(
                    fontSize: 10.5,
                    color: AppColors.accentBlue,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          DifficultyBreakdownBar(
            easy: profile.easySolved,
            medium: profile.mediumSolved,
            hard: profile.hardSolved,
          ),
        ],
      ),
    );

    if (reduceMotion) return card;
    return card
        .animate()
        .fadeIn(duration: 280.ms)
        .slideY(begin: 0.06, end: 0, duration: 280.ms);
  }
}
