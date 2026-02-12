import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';
import 'app_radius.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    // Base
    useMaterial3: true,
    brightness: Brightness.light,

    // Colors
    primaryColor: AppColors.skyBlue,
    scaffoldBackgroundColor: AppColors.white,
    colorScheme: const ColorScheme.light(
      primary: AppColors.skyBlue,
      secondary: AppColors.sageGreen,
      error: AppColors.error,
      surface: AppColors.white,
      onPrimary: AppColors.white,
      onSecondary: AppColors.white,
      onSurface: AppColors.darkCharcoal,
      onError: AppColors.white,
    ),

    // Typography
    fontFamily: AppTypography.sansSerifFont,
    textTheme: TextTheme(
      displayLarge: AppTypography.desktopH1,
      displayMedium: AppTypography.desktopH2,
      displaySmall: AppTypography.desktopH3,
      bodyLarge: AppTypography.desktopBody,
      bodyMedium: AppTypography.desktopBodySmall,
      bodySmall: AppTypography.desktopCaption,
    ),

    // Card Theme
    cardTheme: CardThemeData(
      color: AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.largeRadius,
        side: const BorderSide(
          color: AppColors.lightBlueGray,
          width: 2,
        ),
      ),
      margin: EdgeInsets.zero,
    ),

    // Input Decoration Theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      border: OutlineInputBorder(
        borderRadius: AppRadius.mediumRadius,
        borderSide: const BorderSide(
          color: AppColors.lightBlueGray,
          width: 2,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.mediumRadius,
        borderSide: const BorderSide(
          color: AppColors.lightBlueGray,
          width: 2,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.mediumRadius,
        borderSide: const BorderSide(
          color: AppColors.skyBlue,
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppRadius.mediumRadius,
        borderSide: const BorderSide(
          color: AppColors.error,
          width: 2,
        ),
      ),
      hintStyle: const TextStyle(
        color: AppColors.mediumGray,
        fontSize: 16,
      ),
    ),

    // Elevated Button Theme
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.skyBlue,
        foregroundColor: AppColors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mediumRadius,
        ),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        minimumSize: const Size(0, 44),
      ),
    ),

    // Icon Theme
    iconTheme: const IconThemeData(
      color: AppColors.mediumGray,
      size: 20,
    ),

    // Divider Theme
    dividerTheme: const DividerThemeData(
      color: AppColors.lightBlueGray,
      thickness: 2,
      space: 0,
    ),
  );
}
