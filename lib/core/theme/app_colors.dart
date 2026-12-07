import 'package:flutter/material.dart';

/// Strict CODE CLASH color system.
///
/// Built exclusively from the five core palette tokens and carefully tuned
/// surface/opacity derivations between Obsidian Black and Off White.
abstract final class AppColors {
  // Core 5 Palette Tokens
  static const Color obsidianBlack = Color(0xFF111318);
  static const Color offWhite = Color(0xFFF4F0E8);
  static const Color vermilionRed = Color(0xFFE94343);
  static const Color championshipGold = Color(0xFFF5C84C);
  static const Color accentBlue = Color(0xFF7188F5);

  // Derived surface tiers (strictly lerped between Obsidian Black & Off White)
  static const Color surfaceBase = obsidianBlack;
  static const Color surfaceElevated = Color(0xFF181B22);
  static const Color surfaceCard = Color(0xFF1E222B);
  static const Color surfaceHighlight = Color(0xFF252A35);

  // Editorial text hierarchy (Off White opacity variants)
  static const Color textPrimary = offWhite;
  static const Color textSecondary = Color(0xFFB8B4AC);
  static const Color textMuted = Color(0xFF787670);

  // Borders & hairlines
  static const Color borderSubtle = Color(0x24F4F0E8);
  static const Color borderStrong = Color(0x52F4F0E8);

  // Difficulty semantic mapping inside strict palette
  static const Color difficultyEasy = accentBlue;
  static const Color difficultyMedium = championshipGold;
  static const Color difficultyHard = vermilionRed;
}
