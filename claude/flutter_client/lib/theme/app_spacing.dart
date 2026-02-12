class AppSpacing {
  // Base spacing unit: 4px
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double base = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;

  AppSpacing._();
}

class ComponentSpacing {
  // Card Padding
  static const double cardPaddingDesktop = AppSpacing.lg; // 24px
  static const double cardPaddingMobile = AppSpacing.base; // 16px

  // Section Margins
  static const double sectionMargin = AppSpacing.xl; // 32px

  // Element Gaps
  static const double elementGap = AppSpacing.base; // 16px
  static const double listItemGap = AppSpacing.md; // 12px

  // Page Padding
  static const double pagePaddingDesktop = AppSpacing.xl; // 32px
  static const double pagePaddingMobile = AppSpacing.lg; // 24px

  ComponentSpacing._();
}
