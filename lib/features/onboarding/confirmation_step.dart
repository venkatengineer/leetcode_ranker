import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/leetcode_profile.dart';
import '../../shared/widgets/common/clash_button.dart';
import '../../shared/widgets/common/editorial_badge.dart';

class ConfirmationStep extends StatelessWidget {
  const ConfirmationStep({
    super.key,
    required this.currentUser,
    required this.friends,
    required this.isSubmitting,
    required this.onEnterArena,
    required this.onBack,
    this.hapticsEnabled = true,
    this.reduceMotion = false,
  });

  final LeetCodeProfile currentUser;
  final List<LeetCodeProfile> friends;
  final bool isSubmitting;
  final VoidCallback onEnterArena;
  final VoidCallback onBack;
  final bool hapticsEnabled;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const EditorialBadge(
          text: 'STEP 04 // BRACKET LOCKED',
          leadingDotColor: AppColors.championshipGold,
        ),
        const SizedBox(height: 12),
        Text(
          'THE COMPETITION\nBEGINS.',
          style: AppTypography.displayHero(
            fontSize: 44,
            color: AppColors.championshipGold,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR LEETCODE PROFILE',
                style: AppTypography.statLabel(
                  fontSize: 10,
                  color: AppColors.textMuted,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '@${currentUser.username}',
                      style: AppTypography.editorialTitle(
                        fontSize: 19,
                        color: AppColors.offWhite,
                      ),
                    ),
                  ),
                  EditorialBadge(
                    text: '${currentUser.clashPoints} PTS',
                    backgroundColor: const Color(0x2EE94343),
                    borderColor: AppColors.vermilionRed,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(height: 1, color: AppColors.borderSubtle),
              const SizedBox(height: 14),
              Text(
                'FRIENDS ADDED: ${friends.length}',
                style: AppTypography.statLabel(
                  fontSize: 10.5,
                  color: AppColors.championshipGold,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              if (friends.isEmpty)
                Text(
                  'Solo start — you can add rivals anytime in the Friends tab.',
                  style: AppTypography.bodySmall(fontSize: 12.5),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: friends
                      .map(
                        (f) => EditorialBadge(
                          text: '@${f.username} (${f.clashPoints} PTS)',
                          backgroundColor: AppColors.surfaceCard,
                          borderColor: AppColors.accentBlue,
                          textColor: AppColors.offWhite,
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            ClashButton(
              label: 'BACK',
              icon: Icons.arrow_back_sharp,
              backgroundColor: AppColors.surfaceCard,
              borderColor: AppColors.borderStrong,
              onPressed: isSubmitting ? null : onBack,
              hapticsEnabled: hapticsEnabled,
              reduceMotion: reduceMotion,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ClashButton(
                label: isSubmitting ? 'ENTERING...' : 'ENTER THE ARENA',
                icon: Icons.sports_mma_sharp,
                isLoading: isSubmitting,
                onPressed: onEnterArena,
                hapticsEnabled: hapticsEnabled,
                reduceMotion: reduceMotion,
              ),
            ),
          ],
        ),
      ],
    );

    if (reduceMotion) return body;
    return body
        .animate()
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.04, end: 0, duration: 300.ms);
  }
}
