import 'package:flutter/material.dart';
import '../../../core/animations/motion_utils.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class ClashButton extends StatefulWidget {
  const ClashButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.backgroundColor = AppColors.vermilionRed,
    this.foregroundColor = AppColors.offWhite,
    this.borderColor,
    this.hapticsEnabled = true,
    this.reduceMotion = false,
    this.compact = false,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final bool hapticsEnabled;
  final bool reduceMotion;
  final bool compact;
  final bool isLoading;

  @override
  State<ClashButton> createState() => _ClashButtonState();
}

class _ClashButtonState extends State<ClashButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null || widget.isLoading;
    final reduce = MotionUtils.reduceMotion(context, override: widget.reduceMotion);

    return GestureDetector(
      onTapDown: disabled
          ? null
          : (_) {
              setState(() => _pressed = true);
              MotionUtils.lightTap(enabled: widget.hapticsEnabled);
            },
      onTapUp: disabled ? null : (_) => setState(() => _pressed = false),
      onTapCancel: disabled ? null : () => setState(() => _pressed = false),
      onTap: disabled ? null : widget.onPressed,
      child: AnimatedScale(
        scale: (_pressed && !reduce) ? 0.95 : 1.0,
        duration: reduce ? Duration.zero : const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: reduce ? Duration.zero : const Duration(milliseconds: 120),
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 12 : 18,
            vertical: widget.compact ? 9 : 13,
          ),
          decoration: BoxDecoration(
            color: disabled
                ? AppColors.surfaceCard
                : (_pressed
                    ? widget.backgroundColor.withValues(alpha: 0.85)
                    : widget.backgroundColor),
            border: Border.all(
              color: widget.borderColor ??
                  (disabled ? AppColors.borderSubtle : widget.backgroundColor),
              width: 1.2,
            ),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.isLoading) ...[
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: widget.foregroundColor,
                  ),
                ),
                const SizedBox(width: 8),
              ] else if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  size: widget.compact ? 15 : 17,
                  color: disabled ? AppColors.textMuted : widget.foregroundColor,
                ),
                const SizedBox(width: 7),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.statLabel(
                    fontSize: widget.compact ? 11 : 12,
                    color: disabled ? AppColors.textMuted : widget.foregroundColor,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w700,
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
