import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    return ThemeData(
      fontFamily: 'Tajawal',
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 1,
          color: AppColors.textDark,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 16,
          fontWeight: FontWeight.w700,
          height: 1,
          color: AppColors.textDark,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 1,
          color: AppColors.textDark,
        ),
        titleSmall: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 14,
          fontWeight: FontWeight.bold,
          height: 1,
          color: AppColors.textDark,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          height: 1,
          color: AppColors.textSecondary,
        ),
        bodySmall: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 10,
          fontWeight: FontWeight.w400,
          height: 1,
          color: AppColors.primaryDark,
        ),
        labelMedium: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 12,
          fontWeight: FontWeight.w400,
          height: 1,
        ),
        labelSmall: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 10,
          fontWeight: FontWeight.w500,
          height: 1,
          color: AppColors.textDark,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: const TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 10,
          fontWeight: FontWeight.w400,
          height: 1,
          color: AppColors.primaryDark,
        ),
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.primary,
        onPrimary: AppColors.scaffoldBackground,
        secondary: AppColors.primaryMedium,
        onSecondary: AppColors.scaffoldBackground,
        error: AppColors.error,
        onError: AppColors.scaffoldBackground,
        surface: AppColors.scaffoldBackground,
        onSurface: AppColors.textDark,
      ),
      scaffoldBackgroundColor: AppColors.sheetsBackground,
      cardColor: AppColors.scaffoldBackground,
      dividerColor: AppColors.border,
      canvasColor: AppColors.scaffoldBackground,
      disabledColor: AppColors.textMuted,
      useMaterial3: true,
    );
  }
}
