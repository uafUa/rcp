import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTypography {
  // Font Families
  static const String serifFont = 'Merriweather';
  static const String sansSerifFont = 'Inter';

  // Desktop/Tablet Typography (Serif headings)
  static TextStyle desktopH1 = const TextStyle(
    fontFamily: serifFont,
    fontSize: 36,
    fontWeight: FontWeight.w400,
    color: AppColors.darkCharcoal,
    height: 1.2,
  );

  static TextStyle desktopH2 = const TextStyle(
    fontFamily: serifFont,
    fontSize: 24,
    fontWeight: FontWeight.w400,
    color: AppColors.darkCharcoal,
    height: 1.2,
  );

  static TextStyle desktopH3 = const TextStyle(
    fontFamily: serifFont,
    fontSize: 20,
    fontWeight: FontWeight.w400,
    color: AppColors.darkCharcoal,
    height: 1.2,
  );

  static TextStyle desktopBody = const TextStyle(
    fontFamily: sansSerifFont,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.darkCharcoal,
    height: 1.5,
  );

  static TextStyle desktopBodySmall = const TextStyle(
    fontFamily: sansSerifFont,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.mediumGray,
    height: 1.5,
  );

  static TextStyle desktopCaption = const TextStyle(
    fontFamily: sansSerifFont,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.mediumGray,
    height: 1.5,
  );

  // Mobile Typography (Sans-serif for all)
  static TextStyle mobileH1 = const TextStyle(
    fontFamily: sansSerifFont,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: AppColors.darkCharcoal,
    height: 1.2,
  );

  static TextStyle mobileH2 = const TextStyle(
    fontFamily: sansSerifFont,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.darkCharcoal,
    height: 1.2,
  );

  static TextStyle mobileH3 = const TextStyle(
    fontFamily: sansSerifFont,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: AppColors.darkCharcoal,
    height: 1.2,
  );

  static TextStyle mobileBody = const TextStyle(
    fontFamily: sansSerifFont,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.darkCharcoal,
    height: 1.5,
  );

  static TextStyle mobileBodySmall = const TextStyle(
    fontFamily: sansSerifFont,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.mediumGray,
    height: 1.5,
  );

  static TextStyle mobileCaption = const TextStyle(
    fontFamily: sansSerifFont,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.mediumGray,
    height: 1.5,
  );

  // Method-style accessors for consistency with page code
  static TextStyle h1Desktop(BuildContext context) => desktopH1;
  static TextStyle h2Desktop(BuildContext context) => desktopH2;
  static TextStyle h3Desktop(BuildContext context) => desktopH3;
  static TextStyle h4Desktop(BuildContext context) => desktopH3; // h4 maps to h3

  static TextStyle h1Mobile(BuildContext context) => mobileH1;
  static TextStyle h2Mobile(BuildContext context) => mobileH2;
  static TextStyle h3Mobile(BuildContext context) => mobileH3;
  static TextStyle h4Mobile(BuildContext context) => mobileH3; // h4 maps to h3

  static TextStyle bodyLarge(BuildContext context) => desktopBody;
  static TextStyle bodyMedium(BuildContext context) => desktopBody;
  static TextStyle bodySmall(BuildContext context) => desktopBodySmall;

  AppTypography._();
}

/// Helper to get appropriate text style based on screen size
class ResponsiveText {
  static TextStyle h1(BuildContext context) {
    return _isMobile(context)
        ? AppTypography.mobileH1
        : AppTypography.desktopH1;
  }

  static TextStyle h2(BuildContext context) {
    return _isMobile(context)
        ? AppTypography.mobileH2
        : AppTypography.desktopH2;
  }

  static TextStyle h3(BuildContext context) {
    return _isMobile(context)
        ? AppTypography.mobileH3
        : AppTypography.desktopH3;
  }

  static TextStyle body(BuildContext context) {
    return _isMobile(context)
        ? AppTypography.mobileBody
        : AppTypography.desktopBody;
  }

  static TextStyle bodySmall(BuildContext context) {
    return _isMobile(context)
        ? AppTypography.mobileBodySmall
        : AppTypography.desktopBodySmall;
  }

  static TextStyle caption(BuildContext context) {
    return _isMobile(context)
        ? AppTypography.mobileCaption
        : AppTypography.desktopCaption;
  }

  static bool _isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 768;
  }
}
