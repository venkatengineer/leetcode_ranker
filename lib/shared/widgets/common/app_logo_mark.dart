import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AppLogoMark extends StatelessWidget {
  const AppLogoMark({
    super.key,
    this.size = 40,
    this.borderColor = AppColors.borderStrong,
    this.borderRadius = 6,
  });

  final double size;
  final Color borderColor;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.obsidianBlack,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius - 1),
        child: Image.asset(
          'assets/images/code_clash_logo.png',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
