import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class EditorialBadge extends StatelessWidget {
  const EditorialBadge({
    super.key,
    required this.text,
    this.backgroundColor = AppColors.surfaceHighlight,
    this.textColor = AppColors.offWhite,
    this.borderColor = AppColors.borderSubtle,
    this.leadingDotColor,
  });

  final String text;
  final Color backgroundColor;
  final Color textColor;
  final Color borderColor;
  final Color? leadingDotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor, width: 1),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingDotColor != null) ...[
            Container(
              width: 6,
              height: 6,
              color: leadingDotColor,
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.statLabel(
                fontSize: 10,
                color: textColor,
                letterSpacing: 1.3,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
