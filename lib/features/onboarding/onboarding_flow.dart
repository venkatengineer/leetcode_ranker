import 'package:flutter/material.dart';
import '../../core/animations/motion_utils.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/leetcode_profile.dart';
import '../../shared/widgets/backgrounds/arena_background.dart';
import '../arena/arena_controller.dart';
import 'confirmation_step.dart';
import 'friends_step.dart';
import 'profile_step.dart';
import 'welcome_step.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({
    super.key,
    required this.controller,
  });

  final ArenaController controller;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int _stepIndex = 0;
  LeetCodeProfile? _currentUser;
  List<LeetCodeProfile> _friends = const [];
  bool _isSubmitting = false;

  void _goToStep(int next) {
    MotionUtils.lightTap(enabled: widget.controller.hapticsEnabled);
    setState(() => _stepIndex = next.clamp(0, 3));
  }

  Future<void> _completeOnboarding() async {
    final user = _currentUser;
    if (user == null || _isSubmitting) return;
    setState(() => _isSubmitting = true);
    MotionUtils.heavyClash(enabled: widget.controller.hapticsEnabled);

    await widget.controller.finishOnboarding(
      currentUserProfile: user,
      friendProfiles: _friends,
    );

    if (mounted) {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MotionUtils.reduceMotion(
      context,
      override: widget.controller.reducedMotionOverride,
    );

    final accent = switch (_stepIndex) {
      0 => AppColors.vermilionRed,
      1 => AppColors.championshipGold,
      2 => AppColors.accentBlue,
      _ => AppColors.championshipGold,
    };

    Widget stepWidget;
    switch (_stepIndex) {
      case 0:
        stepWidget = WelcomeStep(
          key: const ValueKey('onb_step_0'),
          hapticsEnabled: widget.controller.hapticsEnabled,
          reduceMotion: reduce,
          onGetStarted: () => _goToStep(1),
        );
        break;
      case 1:
        stepWidget = ProfileStep(
          key: const ValueKey('onb_step_1'),
          initialProfile: _currentUser,
          onValidateUsername: widget.controller.validateLeetCodeUsername,
          onProfileConfirmed: (profile) {
            setState(() => _currentUser = profile);
            _goToStep(2);
          },
          onBack: () => _goToStep(0),
          hapticsEnabled: widget.controller.hapticsEnabled,
          reduceMotion: reduce,
        );
        break;
      case 2:
        stepWidget = FriendsStep(
          key: const ValueKey('onb_step_2'),
          currentUser: _currentUser!,
          initialFriends: _friends,
          onValidateUsername: widget.controller.validateLeetCodeUsername,
          onFriendsChanged: (list) => setState(() => _friends = list),
          onNext: () => _goToStep(3),
          onBack: () => _goToStep(1),
          hapticsEnabled: widget.controller.hapticsEnabled,
          reduceMotion: reduce,
        );
        break;
      default:
        stepWidget = ConfirmationStep(
          key: const ValueKey('onb_step_3'),
          currentUser: _currentUser!,
          friends: _friends,
          isSubmitting: _isSubmitting,
          onEnterArena: _completeOnboarding,
          onBack: () => _goToStep(2),
          hapticsEnabled: widget.controller.hapticsEnabled,
          reduceMotion: reduce,
        );
    }

    return Scaffold(
      backgroundColor: AppColors.obsidianBlack,
      body: ArenaBackground(
        accentColor: accent,
        child: SafeArea(
          child: Column(
            children: [
              _OnboardingProgressBar(
                stepIndex: _stepIndex,
                reduceMotion: reduce,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                  child: AnimatedSwitcher(
                    duration: reduce
                        ? Duration.zero
                        : const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, anim) {
                      if (reduce) return child;
                      return FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.06, 0),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      );
                    },
                    child: stepWidget,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingProgressBar extends StatelessWidget {
  const _OnboardingProgressBar({
    required this.stepIndex,
    required this.reduceMotion,
  });

  final int stepIndex;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final labels = ['WELCOME', 'PROFILE', 'RIVALS', 'CONFIRM'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'STAGE 0${stepIndex + 1} / 04',
                style: AppTypography.statLabel(
                  fontSize: 10,
                  color: AppColors.championshipGold,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              Text(
                labels[stepIndex],
                style: AppTypography.statLabel(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List<Widget>.generate(4, (i) {
              final active = i <= stepIndex;
              return Expanded(
                child: AnimatedContainer(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 260),
                  height: 4,
                  margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                  decoration: BoxDecoration(
                    color: active
                        ? (i == stepIndex
                            ? AppColors.vermilionRed
                            : AppColors.championshipGold)
                        : AppColors.surfaceHighlight,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
