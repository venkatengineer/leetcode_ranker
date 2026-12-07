import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../models/player.dart';

class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({
    super.key,
    required this.player,
    this.size = 48,
    this.heroTag,
    this.highlightGold = false,
  });

  final Player player;
  final double size;
  final String? heroTag;
  final bool highlightGold;

  Color _accentForStyle(int index) {
    switch (index % 4) {
      case 0:
        return AppColors.championshipGold;
      case 1:
        return AppColors.vermilionRed;
      case 2:
        return AppColors.accentBlue;
      default:
        return AppColors.offWhite;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = highlightGold || player.rank == 1
        ? AppColors.championshipGold
        : (player.isCurrentUser
            ? AppColors.vermilionRed
            : _accentForStyle(player.avatarStyleIndex));

    final avatarBox = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.obsidianBlack,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: accent,
          width: player.rank == 1 || player.isCurrentUser ? 1.8 : 1.2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _AvatarCrestPainter(
                accent: accent,
                variant: player.avatarStyleIndex,
              ),
            ),
            Center(
              child: Text(
                player.avatarCode,
                style: AppTypography.displayHero(
                  fontSize: size * 0.44,
                  color: AppColors.offWhite,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            if (player.rank == 1)
              Positioned(
                top: 3,
                right: 3,
                child: Container(
                  width: 6,
                  height: 6,
                  color: AppColors.championshipGold,
                ),
              ),
          ],
        ),
      ),
    );

    if (heroTag == null) return avatarBox;

    return Hero(
      tag: heroTag!,
      child: Material(
        type: MaterialType.transparency,
        child: avatarBox,
      ),
    );
  }
}

class _AvatarCrestPainter extends CustomPainter {
  const _AvatarCrestPainter({
    required this.accent,
    required this.variant,
  });

  final Color accent;
  final int variant;

  @override
  void paint(Canvas canvas, Size size) {
    final slashPaint = Paint()
      ..color = accent.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;

    final path = Path();
    if (variant.isEven) {
      path
        ..moveTo(0, size.height)
        ..lineTo(size.width * 0.65, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width * 0.35, size.height)
        ..close();
    } else {
      path
        ..moveTo(0, 0)
        ..lineTo(size.width * 0.45, 0)
        ..lineTo(size.width, size.height)
        ..lineTo(size.width * 0.55, size.height)
        ..close();
    }
    canvas.drawPath(path, slashPaint);

    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 3, size.width, 3),
      Paint()..color = accent.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant _AvatarCrestPainter oldDelegate) {
    return oldDelegate.accent != accent || oldDelegate.variant != variant;
  }
}
