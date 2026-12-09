import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/animations/motion_utils.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/announcement.dart';
import '../../shared/widgets/backgrounds/arena_background.dart';
import '../../shared/widgets/backgrounds/diagonal_divider.dart';
import '../../shared/widgets/common/clash_button.dart';
import '../../shared/widgets/common/editorial_badge.dart';
import 'announcements_controller.dart';

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({
    super.key,
    required this.controller,
    required this.backendBaseUrl,
    required this.hapticsEnabled,
    required this.reduceMotion,
    required this.onInternalRoute,
  });

  final AnnouncementsController controller;
  final String backendBaseUrl;
  final bool hapticsEnabled;
  final bool reduceMotion;
  final ValueChanged<String> onInternalRoute;

  Color _priorityColor(AnnouncementPriority p) {
    switch (p) {
      case AnnouncementPriority.critical:
        return AppColors.vermilionRed;
      case AnnouncementPriority.high:
        return AppColors.championshipGold;
      case AnnouncementPriority.normal:
        return AppColors.accentBlue;
      case AnnouncementPriority.low:
        return AppColors.textSecondary;
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _openDetails(BuildContext context, AnnouncementItem item) {
    if (!item.isRead) {
      controller.markRead(item.id, backendBaseUrl: backendBaseUrl);
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _AnnouncementDetailScreen(
          item: item,
          onOpenExternal: _openUrl,
          onInternalRoute: (route) {
            Navigator.of(context).pop();
            onInternalRoute(route);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MotionUtils.reduceMotion(context, override: reduceMotion);
    final update = controller.updateInfo;

    return RefreshIndicator(
      color: AppColors.championshipGold,
      backgroundColor: AppColors.surfaceCard,
      onRefresh: () => controller.refresh(backendBaseUrl: backendBaseUrl),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Row(
            children: [
              Container(width: 6, height: 32, color: AppColors.vermilionRed),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OFFICIAL // BULLETIN',
                      style: AppTypography.displayHero(
                        fontSize: 34,
                        color: AppColors.offWhite,
                        letterSpacing: 2.0,
                      ),
                    ),
                    Text(
                      'COMMUNITY ANNOUNCEMENTS & APP RELEASES',
                      style: AppTypography.statLabel(
                        fontSize: 9.5,
                        color: AppColors.textMuted,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: controller.isLoading
                    ? null
                    : () => controller.refresh(backendBaseUrl: backendBaseUrl),
                tooltip: 'Refresh notices',
                icon: Icon(
                  Icons.refresh_sharp,
                  color: controller.isLoading
                      ? AppColors.textMuted
                      : AppColors.offWhite,
                ),
              ),
              EditorialBadge(
                text: '${controller.unreadCount} UNREAD',
                borderColor: controller.unreadCount > 0
                    ? AppColors.vermilionRed
                    : AppColors.borderStrong,
                textColor: controller.unreadCount > 0
                    ? AppColors.vermilionRed
                    : AppColors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // App Update Card (GitHub Releases APK distribution)
          if (update != null && update.updateAvailable) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: update.isMandatory
                      ? AppColors.vermilionRed
                      : AppColors.championshipGold,
                  width: 1.6,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      EditorialBadge(
                        text: update.isMandatory
                            ? 'MANDATORY UPDATE'
                            : 'UPDATE AVAILABLE',
                        backgroundColor: update.isMandatory
                            ? const Color(0x2EE94343)
                            : const Color(0x28F5C84C),
                        textColor: update.isMandatory
                            ? AppColors.vermilionRed
                            : AppColors.championshipGold,
                        borderColor: update.isMandatory
                            ? AppColors.vermilionRed
                            : AppColors.championshipGold,
                      ),
                      const Spacer(),
                      Text(
                        'v${update.latestVersion}',
                        style: AppTypography.statLabel(
                          fontSize: 12,
                          color: AppColors.championshipGold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    update.releaseTitle,
                    style: AppTypography.editorialTitle(
                      fontSize: 16,
                      color: AppColors.offWhite,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    update.releaseNotes,
                    style: AppTypography.bodySmall(fontSize: 12.5),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ClashButton(
                          label: 'VIEW RELEASE',
                          backgroundColor: AppColors.surfaceElevated,
                          borderColor: AppColors.borderStrong,
                          onPressed: () => _openUrl(update.githubReleaseUrl),
                          hapticsEnabled: hapticsEnabled,
                          reduceMotion: reduce,
                          compact: true,
                        ),
                      ),
                      if (update.apkDownloadUrl.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: ClashButton(
                            label: 'DOWNLOAD APK',
                            icon: Icons.download_sharp,
                            onPressed: () => _openUrl(update.apkDownloadUrl),
                            hapticsEnabled: hapticsEnabled,
                            reduceMotion: reduce,
                            compact: true,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          if (controller.statusMessage != null)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Text(
                controller.statusMessage!,
                style: AppTypography.bodySmall(fontSize: 12.5),
              ),
            ),

          const DiagonalDivider(
            label: 'ANNOUNCEMENT FEED',
            accentColor: AppColors.championshipGold,
          ),
          const SizedBox(height: 10),

          if (controller.isLoading && controller.items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.championshipGold,
                ),
              ),
            )
          else if (controller.items.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Text(
                'No official announcements yet. Pull to refresh once connected to your CODE CLASH server.',
                style: AppTypography.bodySmall(fontSize: 13),
              ),
            )
          else
            for (var i = 0; i < controller.items.length; i++) ...[
              _AnnouncementCard(
                item: controller.items[i],
                accent: _priorityColor(controller.items[i].priority),
                reduceMotion: reduce,
                index: i,
                onTap: () => _openDetails(context, controller.items[i]),
              ),
              if (i < controller.items.length - 1) const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({
    required this.item,
    required this.accent,
    required this.reduceMotion,
    required this.index,
    required this.onTap,
  });

  final AnnouncementItem item;
  final Color accent;
  final bool reduceMotion;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final card = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: item.isRead ? AppColors.borderSubtle : accent,
            width: item.isRead ? 1.0 : 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                EditorialBadge(
                  text: item.category.displayLabel,
                  backgroundColor: accent.withValues(alpha: 0.14),
                  textColor: accent,
                  borderColor: accent,
                ),
                const SizedBox(width: 8),
                if (item.versionTag != null)
                  EditorialBadge(
                    text: 'v${item.versionTag}',
                    borderColor: AppColors.championshipGold,
                    textColor: AppColors.championshipGold,
                  ),
                const Spacer(),
                if (!item.isRead)
                  Container(width: 8, height: 8, color: AppColors.vermilionRed),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              style: AppTypography.editorialTitle(
                fontSize: 16,
                color: AppColors.offWhite,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall(fontSize: 12.5),
            ),
          ],
        ),
      ),
    );

    if (reduceMotion) return card;
    return card
        .animate()
        .fadeIn(duration: 240.ms, delay: (index * 45).clamp(0, 260).ms)
        .slideY(begin: 0.04, end: 0);
  }
}

class _AnnouncementDetailScreen extends StatelessWidget {
  const _AnnouncementDetailScreen({
    required this.item,
    required this.onOpenExternal,
    required this.onInternalRoute,
  });

  final AnnouncementItem item;
  final ValueChanged<String> onOpenExternal;
  final ValueChanged<String> onInternalRoute;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.obsidianBlack,
      body: ArenaBackground(
        accentColor: AppColors.vermilionRed,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: AppColors.borderStrong),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.arrow_back_sharp,
                          size: 16,
                          color: AppColors.offWhite,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'BACK',
                          style: AppTypography.statLabel(
                            fontSize: 10.5,
                            color: AppColors.offWhite,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              EditorialBadge(
                text: item.category.displayLabel,
                borderColor: AppColors.championshipGold,
                textColor: AppColors.championshipGold,
              ),
              const SizedBox(height: 10),
              Text(
                item.title,
                style: AppTypography.displayHero(
                  fontSize: 36,
                  color: AppColors.offWhite,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Text(
                  item.body,
                  style: AppTypography.body(
                    fontSize: 14.5,
                    color: AppColors.offWhite,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (item.externalUrl != null && item.externalUrl!.isNotEmpty)
                ClashButton(
                  label: 'OPEN LINK',
                  icon: Icons.open_in_new_sharp,
                  onPressed: () => onOpenExternal(item.externalUrl!),
                ),
              if (item.internalRoute != null &&
                  item.internalRoute!.isNotEmpty) ...[
                const SizedBox(height: 10),
                ClashButton(
                  label: 'OPEN IN APP',
                  backgroundColor: AppColors.accentBlue,
                  borderColor: AppColors.accentBlue,
                  onPressed: () => onInternalRoute(item.internalRoute!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
