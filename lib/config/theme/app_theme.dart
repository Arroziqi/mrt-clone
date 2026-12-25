import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_style.dart';

class AppTheme {
  static const primaryColor = AppColors.ink;

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: AppTextStyle.fontFamily,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.light(
      primary: AppColors.ink,
      onPrimary: AppColors.surface,
      secondary: AppColors.signal,
      onSecondary: AppColors.surface,
      surface: AppColors.surface,
      error: Colors.red,
    ),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      backgroundColor: AppColors.ink,
      foregroundColor: AppColors.surface,
      elevation: 0,
      titleTextStyle: AppTextStyle.title.copyWith(color: AppColors.surface),
      iconTheme: const IconThemeData(color: AppColors.surface),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: AppTextStyle.button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: const BorderSide(color: AppColors.ink),
        textStyle: AppTextStyle.button.copyWith(color: AppColors.ink),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.ink),
      ),
      hintStyle: AppTextStyle.body.copyWith(color: AppColors.textSecondary),
    ),
    textTheme: TextTheme(
      displayLarge: AppTextStyle.headline,
      titleLarge: AppTextStyle.title,
      bodyLarge: AppTextStyle.body,
      bodyMedium: AppTextStyle.bodySmall,
      labelLarge: AppTextStyle.button,
    ),
  );
}
