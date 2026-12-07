import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/common/app_logo_mark.dart';
import '../../shared/widgets/common/clash_button.dart';
import '../../shared/widgets/common/editorial_badge.dart';
import 'onboarding_illustration.dart';

class WelcomeStep extends StatelessWidget {
  const WelcomeStep({
    super.key,
    required this.onGetStarted,
    this.hapticsEnabled = true,
    this.reduceMotion = false,
  });

  final VoidCallback onGetStarted;
  final bool hapticsEnabled;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const EditorialBadge(
          text: 'COMPETITIVE LEETCODE ARENA',
          leadingDotColor: AppColors.vermilionRed,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const AppLogoMark(
              size: 46,
              borderColor: AppColors.vermilionRed,
              borderRadius: 8,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'CODE ',
                      style: AppTypography.displayHero(
                        fontSize: 50,
                        color: AppColors.offWhite,
                        letterSpacing: 3.0,
                      ),
                    ),
                    TextSpan(
                      text: 'CLASH',
                      style: AppTypography.displayHero(
                        fontSize: 50,
                        color: AppColors.championshipGold,
                        letterSpacing: 3.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        OnboardingIllustration(reduceMotion: reduceMotion, height: 180),
        const SizedBox(height: 18),
        Text(
          'YOUR FRIENDS.\nYOUR RIVALS.\nONE LEADERBOARD.',
          style: AppTypography.displayHero(
            fontSize: 38,
            color: AppColors.offWhite,
            letterSpacing: 1.6,
            height: 0.98,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Track your LeetCode journey, compete with your friends and fight for the number one position.',
          style: AppTypography.body(
            fontSize: 14.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ClashButton(
            label: 'GET STARTED',
            icon: Icons.arrow_forward_sharp,
            onPressed: onGetStarted,
            hapticsEnabled: hapticsEnabled,
            reduceMotion: reduceMotion,
          ),
        ),
      ],
    );

    if (reduceMotion) return content;

    return content
        .animate()
        .fadeIn(duration: 340.ms)
        .slideY(begin: 0.04, end: 0, duration: 360.ms, curve: Curves.easeOutCubic);
  }
}
