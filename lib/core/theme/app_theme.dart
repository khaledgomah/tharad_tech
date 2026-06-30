import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    return ThemeData(
      fontFamily: 'Tajawal',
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
