import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// CODE CLASH typography system:
/// - Bebas Neue: dramatic headings, rank numbers, tournament callouts
/// - Space Grotesk: statistics, editorial tags, buttons, labels
/// - Inter: body copy, submission details, readable descriptions
abstract final class AppTypography {
  static TextStyle displayHero({
    double fontSize = 48,
    Color color = AppColors.textPrimary,
    double letterSpacing = 2.0,
    double height = 0.95,
  }) {
    return GoogleFonts.bebasNeue(
      fontSize: fontSize,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  static TextStyle rankNumber({
    double fontSize = 42,
    Color color = AppColors.textPrimary,
  }) {
    return GoogleFonts.bebasNeue(
      fontSize: fontSize,
      color: color,
      letterSpacing: 1.0,
      height: 0.9,
    );
  }

  static TextStyle statLarge({
    double fontSize = 26,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w700,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: -0.5,
      height: 1.05,
    );
  }

  static TextStyle statLabel({
    double fontSize = 11,
    Color color = AppColors.textSecondary,
    FontWeight fontWeight = FontWeight.w600,
    double letterSpacing = 1.4,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: 1.2,
    );
  }

  static TextStyle editorialTitle({
    double fontSize = 18,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w700,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: 0.3,
      height: 1.2,
    );
  }

  static TextStyle body({
    double fontSize = 14,
    Color color = AppColors.textPrimary,
    FontWeight fontWeight = FontWeight.w400,
    double height = 1.45,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  static TextStyle bodySmall({
    double fontSize = 12,
    Color color = AppColors.textSecondary,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: 1.35,
    );
  }
}
