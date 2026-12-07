import 'package:flutter/material.dart';
import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData buildDarkTheme() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.obsidianBlack,
      canvasColor: AppColors.obsidianBlack,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.vermilionRed,
        secondary: AppColors.championshipGold,
        tertiary: AppColors.accentBlue,
        surface: AppColors.surfaceElevated,
        onPrimary: AppColors.offWhite,
        onSecondary: AppColors.obsidianBlack,
        onSurface: AppColors.offWhite,
        error: AppColors.vermilionRed,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      dividerColor: AppColors.borderSubtle,
      splashColor: AppColors.vermilionRed.withValues(alpha: 0.14),
      highlightColor: Colors.transparent,
    );
  }
}
