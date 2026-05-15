import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static TextTheme textTheme() {
    return const TextTheme(
      displaySmall: TextStyle(
        fontSize: 34,
        height: 1.1,
        fontWeight: FontWeight.w900,
        color: AppColors.primaryText,
        letterSpacing: -1.2,
      ),
      headlineLarge: TextStyle(
        fontSize: 30,
        height: 1.15,
        fontWeight: FontWeight.w800,
        color: AppColors.primaryText,
        letterSpacing: -0.8,
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        height: 1.2,
        fontWeight: FontWeight.w800,
        color: AppColors.primaryText,
        letterSpacing: -0.6,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        height: 1.25,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryText,
        letterSpacing: -0.4,
      ),
      titleMedium: TextStyle(
        fontSize: 18,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryText,
      ),
      titleSmall: TextStyle(
        fontSize: 16,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryText,
      ),
      bodyLarge: TextStyle(
        fontSize: 17,
        height: 1.5,
        fontWeight: FontWeight.w500,
        color: AppColors.primaryText,
      ),
      bodyMedium: TextStyle(
        fontSize: 15,
        height: 1.5,
        fontWeight: FontWeight.w500,
        color: AppColors.secondaryText,
      ),
      bodySmall: TextStyle(
        fontSize: 13,
        height: 1.5,
        fontWeight: FontWeight.w500,
        color: AppColors.secondaryText,
      ),
      labelLarge: TextStyle(
        fontSize: 15,
        height: 1.1,
        fontWeight: FontWeight.w700,
        color: AppColors.cardSurface,
        letterSpacing: 0.1,
      ),
      labelMedium: TextStyle(
        fontSize: 13,
        height: 1.1,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryText,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        height: 1.1,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryText,
        letterSpacing: 0.5,
      ),
    );
  }
}
