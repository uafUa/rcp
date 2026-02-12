# Pastry Recipe Management App - Design System for Flutter Implementation

> **AI Assistant Instructions**: This document is structured for AI-assisted Flutter development. Each section contains exact specifications, code examples, and implementation patterns. Use these as direct references for generating Flutter/Dart code.

---

## Table of Contents

1. [Color System](#color-system)
2. [Typography System](#typography-system)
3. [Spacing & Sizing](#spacing--sizing)
4. [Border Radius](#border-radius)
5. [Theme Configuration](#theme-configuration)
6. [Responsive Breakpoints](#responsive-breakpoints)
7. [Navigation Structure](#navigation-structure)
8. [Component Library](#component-library)
9. [Page Layouts](#page-layouts)
10. [Data Models](#data-models)
11. [NEW FEATURES (2024 Update)](#new-features-2024-update)
    - [Feature 1: Measurement Units Library](#feature-1-measurement-units-library)
    - [Feature 2: Unit Selector Component](#feature-2-unit-selector-component)
    - [Feature 3: Sub-Recipe Picker Modal](#feature-3-sub-recipe-picker-modal)
    - [Feature 4: Sub-Recipe Display](#feature-4-sub-recipe-display-expandable-cards)
    - [Feature 5: Shopping List Roll-Up](#feature-5-shopping-list-roll-up)
12. [Animation Specifications](#animation-specifications)
13. [Accessibility Requirements](#accessibility-requirements)

---

## Color System

### Complete Color Palette (Flutter Constants)

```dart
// lib/theme/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color skyBlue = Color(0xFF7BA9D6);
  static const Color sageGreen = Color(0xFF87B39F);
  
  // Neutral Colors
  static const Color darkCharcoal = Color(0xFF2C3A42);
  static const Color mediumGray = Color(0xFF6B7A82);
  static const Color lightBlueGray = Color(0xFFD9E5EC);
  static const Color paleSky = Color(0xFFE8F2F9);
  static const Color paleBackground = Color(0xFFFAFBFC); // Very light blue-gray background
  static const Color softMint = Color(0xFFEDF5F1); // Light sage green background
  static const Color white = Color(0xFFFFFFFF);
  
  // Semantic Colors
  static const Color success = sageGreen;
  static const Color warning = Color(0xFFD4A574);
  static const Color error = Color(0xFFC85C5C);
  static const Color info = skyBlue;
  
  // Derived Colors for States
  static const Color skyBlueDark = Color(0xFF6B9AC7);  // hover state
  static const Color skyBlueDarker = Color(0xFF5A89B7); // active state
  
  AppColors._(); // Private constructor to prevent instantiation
}
```

### Color Usage Map

```dart
// Component-to-Color Mapping
const Map<String, Color> colorUsage = {
  // Text
  'text_primary': AppColors.darkCharcoal,
  'text_secondary': AppColors.mediumGray,
  'text_on_primary': AppColors.white,
  
  // Backgrounds
  'background_app': AppColors.paleBackground,      // #FAFBFC - main app background
  'background_card': AppColors.white,
  'background_hover': AppColors.paleBackground,     // #FAFBFC - hover state
  'background_ingredient': AppColors.paleBackground,// #FAFBFC - ingredient cards
  'background_success': AppColors.softMint,        // #EDF5F1 - success/sage accents
  
  // Borders
  'border_default': AppColors.lightBlueGray,
  'border_focus': AppColors.skyBlue,
  
  // Buttons
  'button_primary_bg': AppColors.skyBlue,
  'button_primary_text': AppColors.white,
  'button_secondary_bg': AppColors.paleSky,
  'button_secondary_text': AppColors.darkCharcoal,
  
  // Tags/Badges
  'tag_bg': AppColors.paleSky,
  'tag_text': AppColors.skyBlue,
};
```

### Quick Color Reference Table

| Color Name | Hex Code | Usage |
|------------|----------|-------|
| **Sky Blue** | `#7BA9D6` | Primary buttons, links, focus states, icons |
| **Sage Green** | `#87B39F` | Success states, accents, checkboxes |
| **Dark Charcoal** | `#2C3A42` | Primary text, headings |
| **Medium Gray** | `#6B7A82` | Secondary text, labels, icons |
| **Light Blue Gray** | `#D9E5EC` | Borders, dividers |
| **Pale Sky** | `#E8F2F9` | Tag backgrounds, secondary buttons |
| **Pale Background** | `#FAFBFC` | App background, hover states, ingredient cards |
| **Soft Mint** | `#EDF5F1` | Success backgrounds, sage accents |
| **White** | `#FFFFFF` | Cards, surfaces |

---

## Typography System

### Font Configuration

```dart
// lib/theme/app_typography.dart
import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTypography {
  // Font Families
  static const String serifFont = 'Merriweather'; // or 'Playfair Display', 'Lora'
  static const String sansSerifFont = 'Inter'; // or 'Open Sans', system default
  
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
  
  AppTypography._();
}
```

### Responsive Typography Helper

```dart
// Helper to get appropriate text style based on screen size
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
```

---

## Spacing & Sizing

### Spacing Constants

```dart
// lib/theme/app_spacing.dart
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
```

### Component-Specific Spacing

```dart
class ComponentSpacing {
  // Card Padding
  static const double cardPaddingDesktop = AppSpacing.lg;  // 24px
  static const double cardPaddingMobile = AppSpacing.base;  // 16px
  
  // Section Margins
  static const double sectionMargin = AppSpacing.xl;  // 32px
  
  // Element Gaps
  static const double elementGap = AppSpacing.base;  // 16px
  static const double listItemGap = AppSpacing.md;   // 12px
  
  // Page Padding
  static const double pagePaddingDesktop = AppSpacing.xl;  // 32px
  static const double pagePaddingMobile = AppSpacing.lg;   // 24px
  
  ComponentSpacing._();
}
```

---

## Border Radius

### Border Radius Constants

```dart
// lib/theme/app_radius.dart
import 'package:flutter/material.dart';

class AppRadius {
  static const double small = 8.0;
  static const double medium = 12.0;
  static const double large = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  
  // BorderRadius objects (commonly used)
  static BorderRadius smallRadius = BorderRadius.circular(small);
  static BorderRadius mediumRadius = BorderRadius.circular(medium);
  static BorderRadius largeRadius = BorderRadius.circular(large);
  static BorderRadius xlRadius = BorderRadius.circular(xl);
  static BorderRadius xxlRadius = BorderRadius.circular(xxl);
  
  AppRadius._();
}
```

### Component-to-Radius Mapping

```dart
const Map<String, double> radiusUsage = {
  'button': AppRadius.medium,           // 12px
  'input_field': AppRadius.medium,      // 12px
  'tag': AppRadius.small,               // 8px
  'card_desktop': AppRadius.large,      // 16px
  'card_mobile': AppRadius.medium,      // 12px
  'modal': AppRadius.xl,                // 20px
  'image_in_card': AppRadius.medium,    // 12px
  'hero_image': AppRadius.large,        // 16px
};
```

---

## Theme Configuration

### Complete Theme Setup

```dart
// lib/theme/app_theme.dart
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
    cardTheme: CardTheme(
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
```

---

## Responsive Breakpoints

### Breakpoint Constants

```dart
// lib/utils/responsive.dart
import 'package:flutter/material.dart';

class Breakpoints {
  static const double mobile = 768;
  static const double tablet = 1024;
  static const double desktop = 1440;
  
  Breakpoints._();
}

class ResponsiveHelper {
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < Breakpoints.mobile;
  }
  
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= Breakpoints.mobile && width < Breakpoints.tablet;
  }
  
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= Breakpoints.tablet;
  }
  
  // Helper to get responsive value
  static T responsive<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    if (isDesktop(context) && desktop != null) return desktop;
    if (isTablet(context) && tablet != null) return tablet;
    return mobile;
  }
}
```

### Usage Example

```dart
// Responsive padding example
double padding = ResponsiveHelper.responsive(
  context,
  mobile: 16.0,
  tablet: 24.0,
  desktop: 32.0,
);

// Responsive grid columns
int columns = ResponsiveHelper.responsive(
  context,
  mobile: 1,
  tablet: 2,
  desktop: 3,
);
```

---

## Navigation Structure

### Navigation Data Model

```dart
// lib/models/nav_item.dart
import 'package:flutter/material.dart';

class NavItem {
  final String id;
  final String label;
  final IconData icon;
  final String route;
  
  const NavItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.route,
  });
}

// Navigation items configuration
final List<NavItem> navItems = [
  const NavItem(
    id: 'recipes',
    label: 'Recipes',
    icon: Icons.restaurant_menu,  // or use lucide_icons package
    route: '/recipes',
  ),
  const NavItem(
    id: 'scaling',
    label: 'Scaling',
    icon: Icons.analytics_outlined,
    route: '/scaling',
  ),
  const NavItem(
    id: 'shopping',
    label: 'Shopping List',
    icon: Icons.shopping_cart_outlined,
    route: '/shopping',
  ),
  const NavItem(
    id: 'ingredients',
    label: 'Ingredients',
    icon: Icons.eco_outlined,
    route: '/ingredients',
  ),
  const NavItem(
    id: 'forms',
    label: 'Forms',
    icon: Icons.layers_outlined,
    route: '/forms',
  ),
];
```

### Desktop Sidebar Implementation

```dart
// lib/widgets/desktop_sidebar.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_radius.dart';
import '../models/nav_item.dart';

class DesktopSidebar extends StatelessWidget {
  final String currentRoute;
  final Function(String) onNavigate;
  
  const DesktopSidebar({
    super.key,
    required this.currentRoute,
    required this.onNavigate,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          right: BorderSide(
            color: AppColors.lightBlueGray,
            width: 2,
          ),
        ),
      ),
      child: Column(
        children: [
          // Logo Area
          Container(
            height: 64,
            padding: const EdgeInsets.all(AppSpacing.base),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.skyBlue,
                    borderRadius: AppRadius.mediumRadius,
                  ),
                  child: const Icon(
                    Icons.restaurant_menu,
                    color: AppColors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                const Text(
                  'Pastry App',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkCharcoal,
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(height: 1),
          
          // Navigation Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: navItems.map((item) {
                final isActive = currentRoute == item.route;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: _SidebarNavItem(
                    item: item,
                    isActive: isActive,
                    onTap: () => onNavigate(item.route),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarNavItem extends StatelessWidget {
  final NavItem item;
  final bool isActive;
  final VoidCallback onTap;
  
  const _SidebarNavItem({
    required this.item,
    required this.isActive,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mediumRadius,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.base,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: isActive ? AppColors.skyBlue : Colors.transparent,
            borderRadius: AppRadius.mediumRadius,
          ),
          child: Row(
            children: [
              Icon(
                item.icon,
                size: 20,
                color: isActive ? AppColors.white : AppColors.mediumGray,
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                item.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isActive ? AppColors.white : AppColors.mediumGray,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### Mobile Bottom Navigation Bar

```dart
// lib/widgets/mobile_bottom_nav.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/nav_item.dart';

class MobileBottomNav extends StatelessWidget {
  final String currentRoute;
  final Function(String) onNavigate;
  
  const MobileBottomNav({
    super.key,
    required this.currentRoute,
    required this.onNavigate,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.lightBlueGray,
            width: 2,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: navItems.map((item) {
          final isActive = currentRoute == item.route;
          return _BottomNavItem(
            item: item,
            isActive: isActive,
            onTap: () => onNavigate(item.route),
          );
        }).toList(),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final NavItem item;
  final bool isActive;
  final VoidCallback onTap;
  
  const _BottomNavItem({
    required this.item,
    required this.isActive,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              item.icon,
              size: 24,
              color: isActive ? AppColors.skyBlue : AppColors.mediumGray,
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isActive ? AppColors.skyBlue : AppColors.mediumGray,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## Component Library

### 1. Primary Button

```dart
// lib/widgets/app_button.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

enum AppButtonVariant { primary, secondary, ghost, icon }

class AppButton extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  
  const AppButton({
    super.key,
    this.label,
    this.icon,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
  });
  
  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color foregroundColor;
    BorderSide? borderSide;
    
    switch (variant) {
      case AppButtonVariant.primary:
        backgroundColor = AppColors.skyBlue;
        foregroundColor = AppColors.white;
        borderSide = null;
        break;
      case AppButtonVariant.secondary:
        backgroundColor = AppColors.paleSky;
        foregroundColor = AppColors.darkCharcoal;
        borderSide = const BorderSide(
          color: AppColors.lightBlueGray,
          width: 2,
        );
        break;
      case AppButtonVariant.ghost:
        backgroundColor = Colors.transparent;
        foregroundColor = AppColors.darkCharcoal;
        borderSide = null;
        break;
      case AppButtonVariant.icon:
        backgroundColor = Colors.transparent;
        foregroundColor = AppColors.mediumGray;
        borderSide = null;
        break;
    }
    
    if (variant == AppButtonVariant.icon) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: AppRadius.mediumRadius,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: AppRadius.mediumRadius,
            ),
            child: Icon(
              icon,
              size: 20,
              color: foregroundColor,
            ),
          ),
        ),
      );
    }
    
    return Material(
      color: backgroundColor,
      borderRadius: AppRadius.mediumRadius,
      child: InkWell(
        onTap: onPressed,
        borderRadius: AppRadius.mediumRadius,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.mediumRadius,
            border: borderSide != null ? Border.fromBorderSide(borderSide) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(foregroundColor),
                  ),
                )
              else ...[
                if (icon != null) ...[
                  Icon(icon, size: 20, color: foregroundColor),
                  if (label != null) const SizedBox(width: AppSpacing.sm),
                ],
                if (label != null)
                  Text(
                    label!,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: foregroundColor,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
```

### 2. App Card

```dart
// lib/widgets/app_card.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../utils/responsive.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final bool showHoverEffect;
  
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.showHoverEffect = true,
  });
  
  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final cardPadding = padding ?? EdgeInsets.all(
      isMobile ? AppSpacing.base : AppSpacing.lg,
    );
    final borderRadius = isMobile 
      ? AppRadius.mediumRadius 
      : AppRadius.largeRadius;
    
    return Material(
      color: AppColors.white,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        hoverColor: showHoverEffect ? AppColors.paleSky : null,
        child: Container(
          padding: cardPadding,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: Border.all(
              color: AppColors.lightBlueGray,
              width: 2,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
```

### 3. App Tag/Badge

```dart
// lib/widgets/app_tag.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

enum AppTagVariant { primary, success, warning, info }

class AppTag extends StatelessWidget {
  final String label;
  final AppTagVariant variant;
  
  const AppTag({
    super.key,
    required this.label,
    this.variant = AppTagVariant.primary,
  });
  
  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    
    switch (variant) {
      case AppTagVariant.primary:
        backgroundColor = AppColors.paleSky;
        textColor = AppColors.skyBlue;
        break;
      case AppTagVariant.success:
        backgroundColor = const Color(0xFFE8F4F0);
        textColor = AppColors.sageGreen;
        break;
      case AppTagVariant.warning:
        backgroundColor = const Color(0xFFF9F0E8);
        textColor = AppColors.warning;
        break;
      case AppTagVariant.info:
        backgroundColor = AppColors.paleSky;
        textColor = AppColors.skyBlue;
        break;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.smallRadius,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }
}
```

### 4. Recipe Card Component

```dart
// lib/widgets/recipe_card.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/responsive.dart';
import '../models/recipe.dart';
import 'app_card.dart';
import 'app_tag.dart';

class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback? onTap;
  
  const RecipeCard({
    super.key,
    required this.recipe,
    this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    
    return isMobile 
      ? _MobileRecipeCard(recipe: recipe, onTap: onTap)
      : _DesktopRecipeCard(recipe: recipe, onTap: onTap);
  }
}

class _DesktopRecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback? onTap;
  
  const _DesktopRecipeCard({
    required this.recipe,
    this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          ClipRRect(
            borderRadius: AppRadius.mediumRadius,
            child: Image.network(
              recipe.imageUrl,
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 160,
                  color: AppColors.paleSky,
                  child: const Icon(
                    Icons.restaurant_menu,
                    size: 48,
                    color: AppColors.skyBlue,
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: AppSpacing.base),
          
          // Title
          Text(
            recipe.title,
            style: AppTypography.desktopH3,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          
          const SizedBox(height: AppSpacing.sm),
          
          // Metadata
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 16,
                color: AppColors.mediumGray,
              ),
              const SizedBox(width: 4),
              Text(
                recipe.totalTime,
                style: AppTypography.desktopBodySmall,
              ),
              const SizedBox(width: AppSpacing.base),
              Icon(
                Icons.trending_up,
                size: 16,
                color: AppColors.mediumGray,
              ),
              const SizedBox(width: 4),
              Text(
                recipe.difficulty,
                style: AppTypography.desktopBodySmall,
              ),
            ],
          ),
          
          const SizedBox(height: AppSpacing.md),
          
          // Tags
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: recipe.tags.take(3).map((tag) {
              return AppTag(label: tag);
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _MobileRecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback? onTap;
  
  const _MobileRecipeCard({
    required this.recipe,
    this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.base),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          ClipRRect(
            borderRadius: AppRadius.mediumRadius,
            child: Image.network(
              recipe.imageUrl,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 80,
                  height: 80,
                  color: AppColors.paleSky,
                  child: const Icon(
                    Icons.restaurant_menu,
                    size: 32,
                    color: AppColors.skyBlue,
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(width: AppSpacing.base),
          
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.title,
                  style: AppTypography.mobileH3,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                
                const SizedBox(height: AppSpacing.sm),
                
                Text(
                  '${recipe.totalTime} • ${recipe.difficulty}',
                  style: AppTypography.mobileBodySmall,
                ),
                
                const SizedBox(height: AppSpacing.sm),
                
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: recipe.tags.take(2).map((tag) {
                    return AppTag(label: tag);
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

### 5. Search Input Field

```dart
// lib/widgets/search_field.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

class SearchField extends StatelessWidget {
  final String hintText;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  
  const SearchField({
    super.key,
    this.hintText = 'Search...',
    this.onChanged,
    this.controller,
  });
  
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: const TextStyle(
        fontSize: 16,
        color: AppColors.darkCharcoal,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          color: AppColors.mediumGray,
        ),
        prefixIcon: const Icon(
          Icons.search,
          color: AppColors.mediumGray,
          size: 20,
        ),
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.md,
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
      ),
    );
  }
}
```

---

## Page Layouts

### Recipe List Page Structure

```dart
// lib/pages/recipe_list_page.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/responsive.dart';
import '../widgets/search_field.dart';
import '../widgets/recipe_card.dart';
import '../widgets/app_button.dart';
import '../models/recipe.dart';

class RecipeListPage extends StatefulWidget {
  const RecipeListPage({super.key});
  
  @override
  State<RecipeListPage> createState() => _RecipeListPageState();
}

class _RecipeListPageState extends State<RecipeListPage> {
  String searchQuery = '';
  String selectedCategory = 'all';
  
  final List<String> categories = [
    'all',
    'bread',
    'pastry',
    'cake',
    'dessert',
  ];
  
  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: isMobile 
          ? _buildMobileLayout() 
          : _buildDesktopLayout(),
      ),
    );
  }
  
  Widget _buildDesktopLayout() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.skyBlue,
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                child: const Icon(
                  Icons.restaurant_menu,
                  color: AppColors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recipe Library',
                      style: AppTypography.desktopH1,
                    ),
                    Text(
                      '${recipes.length} recipes available',
                      style: AppTypography.desktopBodySmall,
                    ),
                  ],
                ),
              ),
              AppButton(
                label: 'Add Recipe',
                icon: Icons.add,
                variant: AppButtonVariant.primary,
                onPressed: () {},
              ),
            ],
          ),
          
          const SizedBox(height: AppSpacing.xl),
          
          // Search
          SearchField(
            hintText: 'Search recipes...',
            onChanged: (value) {
              setState(() => searchQuery = value);
            },
          ),
          
          const SizedBox(height: AppSpacing.base),
          
          // Category Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((category) {
                final isSelected = selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: AppButton(
                    label: category.toUpperCase(),
                    variant: isSelected 
                      ? AppButtonVariant.primary 
                      : AppButtonVariant.secondary,
                    onPressed: () {
                      setState(() => selectedCategory = category);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          
          const SizedBox(height: AppSpacing.xl),
          
          // Grid
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.75,
                crossAxisSpacing: AppSpacing.lg,
                mainAxisSpacing: AppSpacing.lg,
              ),
              itemCount: recipes.length,
              itemBuilder: (context, index) {
                return RecipeCard(
                  recipe: recipes[index],
                  onTap: () {
                    // Navigate to detail
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildMobileLayout() {
    return Column(
      children: [
        // Search Header
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recipes',
                style: AppTypography.mobileH1,
              ),
              const SizedBox(height: AppSpacing.base),
              SearchField(
                hintText: 'Search recipes...',
                onChanged: (value) {
                  setState(() => searchQuery = value);
                },
              ),
              const SizedBox(height: AppSpacing.base),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: categories.map((category) {
                    final isSelected = selectedCategory == category;
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: AppButton(
                        label: category.toUpperCase(),
                        variant: isSelected 
                          ? AppButtonVariant.primary 
                          : AppButtonVariant.secondary,
                        onPressed: () {
                          setState(() => selectedCategory = category);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        
        // List
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            itemCount: recipes.length,
            separatorBuilder: (context, index) => 
              const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              return RecipeCard(
                recipe: recipes[index],
                onTap: () {
                  // Navigate to detail
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
```

---

## Data Models

### Recipe Model

```dart
// lib/models/recipe.dart
class Recipe {
  final String id;
  final String title;
  final String category;
  final String difficulty;
  final String totalTime;
  final String yield;
  final List<String> tags;
  final String description;
  final List<RecipeIngredient> ingredients;
  final List<String> instructions;
  final String? notes;
  final String imageUrl;
  
  const Recipe({
    required this.id,
    required this.title,
    required this.category,
    required this.difficulty,
    required this.totalTime,
    required this.yield,
    required this.tags,
    required this.description,
    required this.ingredients,
    required this.instructions,
    this.notes,
    required this.imageUrl,
  });
  
  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      difficulty: json['difficulty'] as String,
      totalTime: json['totalTime'] as String,
      yield: json['yield'] as String,
      tags: List<String>.from(json['tags'] as List),
      description: json['description'] as String,
      ingredients: (json['ingredients'] as List)
          .map((i) => RecipeIngredient.fromJson(i))
          .toList(),
      instructions: List<String>.from(json['instructions'] as List),
      notes: json['notes'] as String?,
      imageUrl: json['imageUrl'] as String,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'difficulty': difficulty,
      'totalTime': totalTime,
      'yield': yield,
      'tags': tags,
      'description': description,
      'ingredients': ingredients.map((i) => i.toJson()).toList(),
      'instructions': instructions,
      'notes': notes,
      'imageUrl': imageUrl,
    };
  }
}

class RecipeIngredient {
  final String name;
  final dynamic amount;  // Can be int, double, or string
  final String unit;
  final String? preparation;
  final bool isSubRecipe;        // NEW: Indicates if this is a sub-recipe
  final String? subRecipeId;     // NEW: ID of the linked sub-recipe
  final int? portions;           // NEW: Number of portions for sub-recipe
  
  const RecipeIngredient({
    required this.name,
    required this.amount,
    required this.unit,
    this.preparation,
    this.isSubRecipe = false,
    this.subRecipeId,
    this.portions,
  });
  
  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      name: json['name'] as String,
      amount: json['amount'],
      unit: json['unit'] as String,
      preparation: json['preparation'] as String?,
      isSubRecipe: json['isSubRecipe'] as bool? ?? false,
      subRecipeId: json['subRecipeId'] as String?,
      portions: json['portions'] as int?,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'amount': amount,
      'unit': unit,
      'preparation': preparation,
      'isSubRecipe': isSubRecipe,
      'subRecipeId': subRecipeId,
      'portions': portions,
    };
  }
}
```

### Ingredient Model

```dart
// lib/models/ingredient.dart
class Ingredient {
  final String id;
  final String name;
  final String category;
  final Map<String, String>? properties;
  final List<String>? substitutes;
  
  const Ingredient({
    required this.id,
    required this.name,
    required this.category,
    this.properties,
    this.substitutes,
  });
  
  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      properties: json['properties'] != null 
        ? Map<String, String>.from(json['properties']) 
        : null,
      substitutes: json['substitutes'] != null 
        ? List<String>.from(json['substitutes']) 
        : null,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'properties': properties,
      'substitutes': substitutes,
    };
  }
}
```

### Baking Form Model

```dart
// lib/models/baking_form.dart
class BakingForm {
  final String id;
  final String name;
  final String type;
  final String dimensions;
  final int volumeML;
  final String imageUrl;
  
  const BakingForm({
    required this.id,
    required this.name,
    required this.type,
    required this.dimensions,
    required this.volumeML,
    required this.imageUrl,
  });
  
  factory BakingForm.fromJson(Map<String, dynamic> json) {
    return BakingForm(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      dimensions: json['dimensions'] as String,
      volumeML: json['volumeML'] as int,
      imageUrl: json['imageUrl'] as String,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'dimensions': dimensions,
      'volumeML': volumeML,
      'imageUrl': imageUrl,
    };
  }
}
```

### Measurement Unit Model

```dart
// lib/models/measurement_unit.dart
class MeasurementUnit {
  final String id;
  final String name;
  final String abbreviation;
  final String category;  // 'volume', 'weight', 'length', 'temperature', 'quantity'
  final String system;    // 'metric', 'imperial', 'universal'
  final double? conversionToBase;  // Conversion factor to base unit in category
  final String? baseUnit;          // Base unit for conversion (e.g., 'ml' for volume)
  
  const MeasurementUnit({
    required this.id,
    required this.name,
    required this.abbreviation,
    required this.category,
    required this.system,
    this.conversionToBase,
    this.baseUnit,
  });
  
  factory MeasurementUnit.fromJson(Map<String, dynamic> json) {
    return MeasurementUnit(
      id: json['id'] as String,
      name: json['name'] as String,
      abbreviation: json['abbreviation'] as String,
      category: json['category'] as String,
      system: json['system'] as String,
      conversionToBase: json['conversionToBase'] as double?,
      baseUnit: json['baseUnit'] as String?,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'abbreviation': abbreviation,
      'category': category,
      'system': system,
      'conversionToBase': conversionToBase,
      'baseUnit': baseUnit,
    };
  }
}
```

### Shopping List Item Model

```dart
// lib/models/shopping_list_item.dart
class ShoppingListItem {
  final String id;
  final String ingredientId;
  final String ingredientName;
  final double amount;
  final String unit;
  final bool isPurchased;
  final List<ShoppingListSource> sources;  // NEW: Roll-up source tracking
  
  const ShoppingListItem({
    required this.id,
    required this.ingredientId,
    required this.ingredientName,
    required this.amount,
    required this.unit,
    this.isPurchased = false,
    this.sources = const [],
  });
  
  factory ShoppingListItem.fromJson(Map<String, dynamic> json) {
    return ShoppingListItem(
      id: json['id'] as String,
      ingredientId: json['ingredientId'] as String,
      ingredientName: json['ingredientName'] as String,
      amount: (json['amount'] as num).toDouble(),
      unit: json['unit'] as String,
      isPurchased: json['isPurchased'] as bool? ?? false,
      sources: (json['sources'] as List?)
          ?.map((s) => ShoppingListSource.fromJson(s))
          .toList() ?? const [],
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ingredientId': ingredientId,
      'ingredientName': ingredientName,
      'amount': amount,
      'unit': unit,
      'isPurchased': isPurchased,
      'sources': sources.map((s) => s.toJson()).toList(),
    };
  }
}

// NEW: Tracks where ingredients come from (recipe chain)
class ShoppingListSource {
  final String recipeId;
  final String recipeName;
  final double amount;
  final String? parentRecipeId;    // For sub-recipe tracking
  final String? parentRecipeName;  // For sub-recipe tracking
  
  const ShoppingListSource({
    required this.recipeId,
    required this.recipeName,
    required this.amount,
    this.parentRecipeId,
    this.parentRecipeName,
  });
  
  factory ShoppingListSource.fromJson(Map<String, dynamic> json) {
    return ShoppingListSource(
      recipeId: json['recipeId'] as String,
      recipeName: json['recipeName'] as String,
      amount: (json['amount'] as num).toDouble(),
      parentRecipeId: json['parentRecipeId'] as String?,
      parentRecipeName: json['parentRecipeName'] as String?,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'recipeId': recipeId,
      'recipeName': recipeName,
      'amount': amount,
      'parentRecipeId': parentRecipeId,
      'parentRecipeName': parentRecipeName,
    };
  }
}
```

---

## NEW FEATURES (2024 Update)

### Feature 1: Measurement Units Library

A comprehensive library for managing measurement units with full CRUD operations.

#### UI Specifications

**Desktop Layout:**
- Full-width table with 5 columns: Name, Abbreviation, Category, System, Actions
- Search bar (top-left) and filter dropdowns (Category, System)
- "Add Unit" button (top-right, primary style)
- Row height: 56px
- Hover state: `background_hover` (#FAFBFC)
- Border bottom: 2px #D9E5EC between rows

**Mobile Layout:**
- Searchable list with cards
- Card height: auto (min 88px)
- Card background: white with 2px #D9E5EC border
- Bottom sheet modal for add/edit

**Color Usage:**
- Category badges: `tag_bg` (#E8F2F9) with `tag_text` (#7BA9D6)
- System badges: `background_success` (#EDF5F1) with Sage Green text
- Action icons: Medium Gray (#6B7A82)

**Categories:**
- Volume (blue badge)
- Weight (blue badge)
- Length (blue badge)
- Temperature (blue badge)
- Quantity (blue badge)

**Systems:**
- Metric (green badge)
- Imperial (green badge)
- Universal (gray badge)

#### Component Implementation

```dart
// lib/pages/measurement_units_library.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/measurement_unit.dart';
import '../widgets/unit_selector.dart';

class MeasurementUnitsLibrary extends StatefulWidget {
  const MeasurementUnitsLibrary({super.key});

  @override
  State<MeasurementUnitsLibrary> createState() => _MeasurementUnitsLibraryState();
}

class _MeasurementUnitsLibraryState extends State<MeasurementUnitsLibrary> {
  String searchQuery = '';
  String? categoryFilter;
  String? systemFilter;
  List<MeasurementUnit> units = []; // Load from database
  
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    
    return Scaffold(
      backgroundColor: AppColors.paleBackground,
      appBar: isMobile ? AppBar(
        title: const Text('Measurement Units'),
        backgroundColor: AppColors.white,
      ) : null,
      body: Column(
        children: [
          // Header with search and filters
          _buildHeader(isMobile),
          
          // Table (desktop) or List (mobile)
          Expanded(
            child: isMobile ? _buildMobileList() : _buildDesktopTable(),
          ),
        ],
      ),
      floatingActionButton: isMobile ? FloatingActionButton(
        onPressed: () => _showAddUnitModal(context),
        child: const Icon(Icons.add),
      ) : null,
    );
  }
  
  Widget _buildHeader(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(24),
      color: AppColors.white,
      child: isMobile ? Column(
        children: [
          // Search
          TextField(
            decoration: InputDecoration(
              hintText: 'Search units...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) => setState(() => searchQuery = value),
          ),
          SizedBox(height: 12),
          // Filters row
          Row(
            children: [
              Expanded(child: _buildCategoryDropdown()),
              SizedBox(width: 12),
              Expanded(child: _buildSystemDropdown()),
            ],
          ),
        ],
      ) : Row(
        children: [
          // Search
          SizedBox(
            width: 320,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search units...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => searchQuery = value),
            ),
          ),
          SizedBox(width: 16),
          _buildCategoryDropdown(),
          SizedBox(width: 16),
          _buildSystemDropdown(),
          Spacer(),
          ElevatedButton.icon(
            onPressed: () => _showAddUnitModal(context),
            icon: Icon(Icons.add),
            label: Text('Add Unit'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      value: categoryFilter,
      decoration: InputDecoration(labelText: 'Category'),
      items: ['All', 'Volume', 'Weight', 'Length', 'Temperature', 'Quantity']
          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
          .toList(),
      onChanged: (value) => setState(() => categoryFilter = value),
    );
  }
  
  // ... similar implementations for other methods
}
```

### Feature 2: Unit Selector Component

A reusable dropdown component for selecting measurement units with search and custom unit support.

#### UI Specifications

**Appearance:**
- Height: 44px (mobile), 48px (desktop)
- Border: 2px #D9E5EC
- Border radius: 12px
- Padding: 12px horizontal
- Font size: 14px (mobile), 16px (desktop)

**States:**
- Default: White background, gray border
- Focus: Sky Blue (#7BA9D6) border
- Dropdown open: Shows search input at top

**Dropdown Content:**
- Max height: 280px (scrollable)
- Search input: 40px height, sticky top
- Unit items: 44px height each
- Grouped by category with headers
- Header: 32px height, pale background (#FAFBFC)

**Special Features:**
- "Custom Unit" option at bottom (italic text)
- Shows unit abbreviation in parentheses
- Category badge next to unit name

#### Component Implementation

```dart
// lib/widgets/unit_selector.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/measurement_unit.dart';

class UnitSelector extends StatefulWidget {
  final String? selectedUnitId;
  final List<MeasurementUnit> units;
  final Function(String unitId) onUnitSelected;
  final bool allowCustom;
  
  const UnitSelector({
    super.key,
    this.selectedUnitId,
    required this.units,
    required this.onUnitSelected,
    this.allowCustom = true,
  });

  @override
  State<UnitSelector> createState() => _UnitSelectorState();
}

class _UnitSelectorState extends State<UnitSelector> {
  String searchQuery = '';
  
  @override
  Widget build(BuildContext context) {
    final selectedUnit = widget.units.firstWhere(
      (u) => u.id == widget.selectedUnitId,
      orElse: () => widget.units.first,
    );
    
    return DropdownButtonFormField<String>(
      value: widget.selectedUnitId,
      decoration: InputDecoration(
        labelText: 'Unit',
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.lightBlueGray, width: 2),
        ),
      ),
      items: _buildDropdownItems(),
      onChanged: (value) {
        if (value != null) {
          widget.onUnitSelected(value);
        }
      },
    );
  }
  
  List<DropdownMenuItem<String>> _buildDropdownItems() {
    // Group units by category
    final grouped = <String, List<MeasurementUnit>>{};
    for (var unit in widget.units) {
      grouped.putIfAbsent(unit.category, () => []).add(unit);
    }
    
    final items = <DropdownMenuItem<String>>[];
    
    grouped.forEach((category, units) {
      // Category header (disabled item)
      items.add(DropdownMenuItem(
        value: null,
        enabled: false,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          color: AppColors.paleBackground,
          child: Text(
            category.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.mediumGray,
            ),
          ),
        ),
      ));
      
      // Units in category
      for (var unit in units) {
        items.add(DropdownMenuItem(
          value: unit.id,
          child: Row(
            children: [
              Text('${unit.name} (${unit.abbreviation})'),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.paleSky,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  unit.system,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.skyBlue,
                  ),
                ),
              ),
            ],
          ),
        ));
      }
    });
    
    // Custom unit option
    if (widget.allowCustom) {
      items.add(DropdownMenuItem(
        value: 'custom',
        child: Text(
          'Custom Unit',
          style: TextStyle(fontStyle: FontStyle.italic),
        ),
      ));
    }
    
    return items;
  }
}
```

### Feature 3: Sub-Recipe Picker Modal

A modal dialog for selecting sub-recipes and specifying portions.

#### UI Specifications

**Modal Dimensions:**
- Desktop: 600px wide, max 80vh height
- Mobile: Full screen bottom sheet
- Border radius: 20px (top corners on mobile)

**Header:**
- Height: 64px
- Title: "Add Sub-Recipe" (H2 style)
- Close button: top-right, icon only

**Search Section:**
- Search input: Full width, 48px height
- Placeholder: "Search recipes..."
- Icon: Magnifying glass (left)

**Recipe List:**
- Scrollable area: Remaining height
- Card height: 88px each
- Card padding: 16px
- Gap between cards: 12px
- Hover: Pale background (#FAFBFC)

**Recipe Card Content:**
- Left: Recipe thumbnail (56x56px, rounded 8px)
- Middle: Recipe name (bold), category badge
- Right: Portions input (64px wide)

**Footer:**
- Height: 72px
- Padding: 16px
- Border top: 2px #D9E5EC
- Buttons: Cancel (secondary), Add (primary)

**Portions Input:**
- Width: 64px
- Height: 36px
- Type: Number spinner
- Min: 1
- Default: 1

#### Component Implementation

```dart
// lib/widgets/sub_recipe_picker.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/recipe.dart';

class SubRecipePicker extends StatefulWidget {
  final List<Recipe> availableRecipes;
  final Function(Recipe recipe, int portions) onRecipeSelected;
  
  const SubRecipePicker({
    super.key,
    required this.availableRecipes,
    required this.onRecipeSelected,
  });

  @override
  State<SubRecipePicker> createState() => _SubRecipePickerState();
}

class _SubRecipePickerState extends State<SubRecipePicker> {
  String searchQuery = '';
  Map<String, int> selectedPortions = {};
  Recipe? selectedRecipe;
  
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    final filteredRecipes = widget.availableRecipes
        .where((r) => r.title.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();
    
    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: isMobile ? double.infinity : 600,
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
        child: Column(
          children: [
            // Header
            Container(
              height: 64,
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.lightBlueGray, width: 2),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    'Add Sub-Recipe',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w400,
                      color: AppColors.darkCharcoal,
                    ),
                  ),
                  Spacer(),
                  IconButton(
                    icon: Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            
            // Search
            Padding(
              padding: EdgeInsets.all(24),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search recipes...',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) => setState(() => searchQuery = value),
              ),
            ),
            
            // Recipe list
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 24),
                itemCount: filteredRecipes.length,
                separatorBuilder: (_, __) => SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final recipe = filteredRecipes[index];
                  final portions = selectedPortions[recipe.id] ?? 1;
                  final isSelected = selectedRecipe?.id == recipe.id;
                  
                  return _RecipeCard(
                    recipe: recipe,
                    portions: portions,
                    isSelected: isSelected,
                    onTap: () => setState(() => selectedRecipe = recipe),
                    onPortionsChanged: (value) {
                      setState(() => selectedPortions[recipe.id] = value);
                    },
                  );
                },
              ),
            ),
            
            // Footer
            Container(
              height: 72,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.lightBlueGray, width: 2),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel'),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: selectedRecipe != null
                          ? () {
                              final portions = selectedPortions[selectedRecipe!.id] ?? 1;
                              widget.onRecipeSelected(selectedRecipe!, portions);
                              Navigator.pop(context);
                            }
                          : null,
                      child: Text('Add'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final int portions;
  final bool isSelected;
  final VoidCallback onTap;
  final Function(int) onPortionsChanged;
  
  const _RecipeCard({
    required this.recipe,
    required this.portions,
    required this.isSelected,
    required this.onTap,
    required this.onPortionsChanged,
  });
  
  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.paleSky : AppColors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 88,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? AppColors.skyBlue : AppColors.lightBlueGray,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              // Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  recipe.imageUrl,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: 16),
              
              // Recipe info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      recipe.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkCharcoal,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.paleSky,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        recipe.category,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.skyBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Portions input
              SizedBox(
                width: 64,
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'x',
                    contentPadding: EdgeInsets.symmetric(horizontal: 8),
                  ),
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  controller: TextEditingController(text: portions.toString()),
                  onChanged: (value) {
                    final parsed = int.tryParse(value);
                    if (parsed != null && parsed > 0) {
                      onPortionsChanged(parsed);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### Feature 4: Sub-Recipe Display (Expandable Cards)

Sub-recipes appear as special expandable ingredient cards in recipe details.

#### UI Specifications

**Desktop Card:**
- Border: 2px #7BA9D6 (sky blue)
- Border-left: 4px #7BA9D6 (emphasis)
- Border radius: 12px
- Padding: 16px
- Background: White

**Mobile Card:**
- Border: 2px #7BA9D6
- Border radius: 12px
- Padding: 12px
- Background: #E8F2F9 (pale sky)

**Card Header (Collapsed):**
- Icon: 🔗 emoji (left)
- Chevron: Right (collapsed) / Down (expanded)
- Title: Sub-recipe name (bold)
- Amount: "1x" or portions
- Badge: Category (pale sky background)
- Yield info: Secondary text

**Expanded Content:**
- Top border: 2px #D9E5EC separator
- Padding-left: 32px (indented)
- Ingredients list: Bullet points (1.5px circle, #D9E5EC)
- Link: "View Full Recipe" with external link icon

**Interaction:**
- Click anywhere on card to expand/collapse
- "View Full Recipe" navigates to sub-recipe
- Breadcrumb: Back button shows parent recipe name

#### Component Implementation

```dart
// lib/widgets/sub_recipe_ingredient.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/recipe.dart';

class SubRecipeIngredient extends StatefulWidget {
  final RecipeIngredient ingredient;
  final String parentRecipeId;
  final bool isMobile;
  
  const SubRecipeIngredient({
    super.key,
    required this.ingredient,
    required this.parentRecipeId,
    this.isMobile = false,
  });

  @override
  State<SubRecipeIngredient> createState() => _SubRecipeIngredientState();
}

class _SubRecipeIngredientState extends State<SubRecipeIngredient> {
  bool isExpanded = false;
  Recipe? subRecipe;  // Load from database using widget.ingredient.subRecipeId
  
  @override
  void initState() {
    super.initState();
    _loadSubRecipe();
  }
  
  void _loadSubRecipe() {
    // Load sub-recipe from database
    // setState(() => subRecipe = ...);
  }
  
  @override
  Widget build(BuildContext context) {
    if (subRecipe == null) return SizedBox.shrink();
    
    if (widget.isMobile) {
      return _buildMobileCard();
    }
    return _buildDesktopCard();
  }
  
  Widget _buildDesktopCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.skyBlue, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => isExpanded = !isExpanded),
          borderRadius: BorderRadius.circular(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      isExpanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_right,
                      color: AppColors.skyBlue,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('🔗', style: TextStyle(fontSize: 20)),
                              SizedBox(width: 8),
                              Text(
                                widget.ingredient.name,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkCharcoal,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Text(
                            '${widget.ingredient.amount} ${widget.ingredient.unit}',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.mediumGray,
                            ),
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.paleSky,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  subRecipe!.category,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.skyBlue,
                                  ),
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                '· ${subRecipe!.yield}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.mediumGray,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Expanded content
              if (isExpanded) ...[
                Divider(color: AppColors.lightBlueGray, thickness: 2),
                Padding(
                  padding: EdgeInsets.fromLTRB(48, 16, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Ingredients list
                      ...subRecipe!.ingredients.map((ing) => Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              margin: EdgeInsets.only(top: 6, right: 8),
                              decoration: BoxDecoration(
                                color: AppColors.lightBlueGray,
                                shape: BoxShape.circle,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                '${ing.amount} ${ing.unit} ${ing.name}${ing.preparation != null ? " (${ing.preparation})" : ""}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.mediumGray,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                      
                      SizedBox(height: 12),
                      
                      // View full recipe link
                      InkWell(
                        onTap: () {
                          // Navigate to sub-recipe with parent reference
                          Navigator.pushNamed(
                            context,
                            '/recipe/${subRecipe!.id}',
                            arguments: {'from': widget.parentRecipeId},
                          );
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'View Full Recipe',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.skyBlue,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              Icons.open_in_new,
                              size: 16,
                              color: AppColors.skyBlue,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildMobileCard() {
    // Similar structure to desktop but with mobile-specific styling
    return Container(
      decoration: BoxDecoration(
        color: AppColors.paleSky,
        border: Border.all(color: AppColors.skyBlue, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => isExpanded = !isExpanded),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Simplified mobile header...
                // Similar to desktop but more compact
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

### Feature 5: Shopping List Roll-Up

Shopping list items now track their recipe sources and display a source chain for items from sub-recipes.

#### UI Specifications

**Source Indicator (Desktop):**
- Position: Below ingredient name, indented
- Icon: Small chain link (12px) + arrow
- Text: "from [Recipe Name] → [Parent Recipe]"
- Font size: 12px
- Color: Medium Gray (#6B7A82)
- Format: Italic

**Source Indicator (Mobile):**
- Same styling but on separate line
- Icon size: 10px
- Font size: 11px

**Multiple Sources:**
- Show "from 2 recipes" link
- Click opens popover with full source list
- Popover: White background, rounded 12px, shadow

**Color Coding:**
- Direct recipe: Regular text
- Sub-recipe: Italic with chain icon
- Multiple sources: Badge with count

#### Component Implementation

```dart
// lib/widgets/shopping_list_item_card.dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/shopping_list_item.dart';

class ShoppingListItemCard extends StatelessWidget {
  final ShoppingListItem item;
  final Function(bool?) onCheckChanged;
  
  const ShoppingListItemCard({
    super.key,
    required this.item,
    required this.onCheckChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.lightBlueGray, width: 2),
        ),
      ),
      child: Row(
        children: [
          Checkbox(
            value: item.isPurchased,
            onChanged: onCheckChanged,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.ingredientName,
                  style: TextStyle(
                    fontSize: isMobile ? 14 : 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkCharcoal,
                    decoration: item.isPurchased ? TextDecoration.lineThrough : null,
                  ),
                ),
                SizedBox(height: 4),
                
                // Source chain
                if (item.sources.isNotEmpty)
                  _buildSourceChain(item.sources, isMobile),
              ],
            ),
          ),
          Text(
            '${item.amount} ${item.unit}',
            style: TextStyle(
              fontSize: isMobile ? 14 : 16,
              color: AppColors.mediumGray,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSourceChain(List<ShoppingListSource> sources, bool isMobile) {
    if (sources.length == 1) {
      final source = sources.first;
      return Padding(
        padding: EdgeInsets.only(left: isMobile ? 0 : 4),
        child: Row(
          children: [
            Icon(Icons.link, size: isMobile ? 10 : 12, color: AppColors.mediumGray),
            SizedBox(width: 4),
            Flexible(
              child: Text(
                _buildSourceText(source),
                style: TextStyle(
                  fontSize: isMobile ? 11 : 12,
                  color: AppColors.mediumGray,
                  fontStyle: FontStyle.italic,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }
    
    // Multiple sources
    return InkWell(
      onTap: () => _showSourcesPopover(context, sources),
      child: Padding(
        padding: EdgeInsets.only(left: isMobile ? 0 : 4),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.paleSky,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'from ${sources.length} recipes',
                style: TextStyle(
                  fontSize: isMobile ? 10 : 11,
                  color: AppColors.skyBlue,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  String _buildSourceText(ShoppingListSource source) {
    if (source.parentRecipeName != null) {
      return 'from ${source.recipeName} → ${source.parentRecipeName}';
    }
    return 'from ${source.recipeName}';
  }
  
  void _showSourcesPopover(BuildContext context, List<ShoppingListSource> sources) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Used in recipes:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkCharcoal,
                ),
              ),
              SizedBox(height: 12),
              ...sources.map((source) => Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(Icons.link, size: 14, color: AppColors.mediumGray),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _buildSourceText(source),
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.mediumGray,
                        ),
                      ),
                    ),
                    Text(
                      '${source.amount}',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.mediumGray,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )),
              SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### Navigation Flow for Sub-Recipes

**Breadcrumb Pattern:**
```dart
// When navigating from parent to sub-recipe
Navigator.pushNamed(
  context,
  '/recipe/${subRecipeId}',
  arguments: {'from': parentRecipeId},
);

// In sub-recipe page, show back button:
// "Back to [Parent Recipe Name]" (instead of generic "Back")

// Example back button widget:
Widget buildBackButton(String? fromRecipeId) {
  if (fromRecipeId != null) {
    final parentRecipe = getRecipe(fromRecipeId);  // Load from DB
    return TextButton.icon(
      icon: Icon(Icons.arrow_back),
      label: Text('Back to ${parentRecipe.title}'),
      onPressed: () => Navigator.pop(context),
    );
  }
  return TextButton.icon(
    icon: Icon(Icons.arrow_back),
    label: Text('Back to recipes'),
    onPressed: () => Navigator.pushNamed(context, '/recipes'),
  );
}
```

---

## Animation Specifications

### Animation Constants

```dart
// lib/theme/app_animations.dart
class AppAnimations {
  // Durations
  static const Duration fast = Duration(milliseconds: 100);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);
  
  // Curves
  static const Curve standard = Curves.easeInOut;
  static const Curve entrance = Curves.easeOut;
  static const Curve exit = Curves.easeIn;
  
  AppAnimations._();
}
```

### Page Transition

```dart
// lib/utils/page_transitions.dart
import 'package:flutter/material.dart';
import '../theme/app_animations.dart';

class FadeSlidePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  
  FadeSlidePageRoute({required this.page})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: AppAnimations.slow,
        reverseTransitionDuration: AppAnimations.slow,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.05, 0.0);
          const end = Offset.zero;
          final tween = Tween(begin: begin, end: end);
          final offsetAnimation = animation.drive(tween);
          
          final fadeTween = Tween<double>(begin: 0.0, end: 1.0);
          final fadeAnimation = animation.drive(fadeTween);
          
          return FadeTransition(
            opacity: fadeAnimation,
            child: SlideTransition(
              position: offsetAnimation,
              child: child,
            ),
          );
        },
      );
}
```

---

## Accessibility Requirements

### Minimum Touch Targets

```dart
// All interactive elements must have minimum 44x44 logical pixels
const double kMinTouchTarget = 44.0;

// Example usage in buttons
Container(
  constraints: const BoxConstraints(
    minWidth: kMinTouchTarget,
    minHeight: kMinTouchTarget,
  ),
  child: YourButton(),
)
```

### Semantic Labels

```dart
// Always provide semantic labels for screen readers
Semantics(
  label: 'Add new recipe',
  button: true,
  child: IconButton(
    icon: const Icon(Icons.add),
    onPressed: () {},
  ),
)
```

---

## Mock Data Example

```dart
// lib/data/mock_recipes.dart
import '../models/recipe.dart';

final List<Recipe> mockRecipes = [
  Recipe(
    id: 'rec-1',
    title: 'Classic Sourdough Bread',
    category: 'bread',
    difficulty: 'Advanced',
    totalTime: '24 hours',
    yield: '1 loaf',
    tags: ['sourdough', 'artisan', 'fermented'],
    description: 'A crusty, tangy sourdough with an open crumb structure.',
    ingredients: [
      RecipeIngredient(
        name: 'Bread flour',
        amount: 500,
        unit: 'g',
      ),
      RecipeIngredient(
        name: 'Water',
        amount: 350,
        unit: 'ml',
      ),
      RecipeIngredient(
        name: 'Sourdough starter',
        amount: 100,
        unit: 'g',
        preparation: 'active and bubbly',
      ),
      RecipeIngredient(
        name: 'Salt',
        amount: 10,
        unit: 'g',
      ),
    ],
    instructions: [
      'Mix flour, water, and sourdough starter in a large bowl.',
      'Let rest for 30 minutes (autolyse).',
      'Add salt and mix thoroughly.',
      'Perform stretch and folds every 30 minutes for 2 hours.',
      'Bulk fermentation for 4-6 hours at room temperature.',
      'Shape into a boule and place in banneton.',
      'Proof overnight in refrigerator.',
      'Preheat oven to 230°C with Dutch oven inside.',
      'Score the dough and bake covered for 30 minutes.',
      'Bake uncovered for 15 minutes until deep golden.',
    ],
    notes: 'Ensure your starter is active and bubbly before beginning.',
    imageUrl: 'https://images.unsplash.com/photo-1654524069610-31e8242a25c1',
  ),
  // ... more recipes
];
```

---

## File Structure Recommendation

```
lib/
├── main.dart
├── theme/
│   ├── app_theme.dart
│   ├── app_colors.dart
│   ├── app_typography.dart
│   ├── app_spacing.dart
│   ├── app_radius.dart
│   └── app_animations.dart
├── utils/
│   ├── responsive.dart
│   └── page_transitions.dart
├── models/
│   ├── recipe.dart
│   ├── ingredient.dart
│   ├── baking_form.dart
│   └── nav_item.dart
├── widgets/
│   ├── app_button.dart
│   ├── app_card.dart
│   ├── app_tag.dart
│   ├── search_field.dart
│   ├── recipe_card.dart
│   ├── desktop_sidebar.dart
│   └── mobile_bottom_nav.dart
├── pages/
│   ├── recipe_list_page.dart
│   ├── recipe_detail_page.dart
│   ├── scaling_workspace_page.dart
│   ├── shopping_list_page.dart
│   ├── ingredient_library_page.dart
│   └── form_library_page.dart
└── data/
    ├── mock_recipes.dart
    ├── mock_ingredients.dart
    └── mock_forms.dart
```

---

## Flutter Dependencies (pubspec.yaml)

```yaml
name: pastry_recipe_app
description: Pastry recipe management application
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  
  # UI & Icons
  cupertino_icons: ^1.0.2
  # lucide_icons: ^latest  # Optional for Lucide icons
  
  # State Management
  provider: ^6.0.5  # or riverpod, bloc
  
  # Navigation
  go_router: ^14.0.0
  
  # HTTP/Networking
  http: ^1.2.0
  dio: ^5.4.0  # Alternative to http
  
  # Local Storage
  shared_preferences: ^2.2.0
  
  # Image Loading
  cached_network_image: ^3.3.0
  
  # Utilities
  intl: ^0.19.0  # For date/number formatting

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true
  
  # Fonts (if using custom fonts)
  # fonts:
  #   - family: Merriweather
  #     fonts:
  #       - asset: fonts/Merriweather-Regular.ttf
  #       - asset: fonts/Merriweather-Bold.ttf
  #         weight: 700
  #   - family: Inter
  #     fonts:
  #       - asset: fonts/Inter-Regular.ttf
  #       - asset: fonts/Inter-Medium.ttf
  #         weight: 500
  #       - asset: fonts/Inter-SemiBold.ttf
  #         weight: 600
```

---

## Implementation Checklist

### Phase 1: Setup
- [ ] Create new Flutter project
- [ ] Add dependencies to pubspec.yaml
- [ ] Set up folder structure
- [ ] Create theme configuration files
- [ ] Add custom fonts (if needed)

### Phase 2: Theme & Core
- [ ] Implement AppColors
- [ ] Implement AppTypography
- [ ] Implement AppSpacing
- [ ] Implement AppRadius
- [ ] Implement AppTheme
- [ ] Create ResponsiveHelper utility
- [ ] Test theme on sample screen

### Phase 3: Data Models
- [ ] Create Recipe model
- [ ] Create RecipeIngredient model
- [ ] Create Ingredient model
- [ ] Create BakingForm model
- [ ] Create NavItem model
- [ ] Add mock data files

### Phase 4: Reusable Components
- [ ] Implement AppButton (all variants)
- [ ] Implement AppCard
- [ ] Implement AppTag
- [ ] Implement SearchField
- [ ] Implement RecipeCard (desktop & mobile)
- [ ] Test all components

### Phase 5: Navigation
- [ ] Implement DesktopSidebar
- [ ] Implement MobileBottomNav
- [ ] Set up go_router routes
- [ ] Test navigation flow

### Phase 6: Pages
- [ ] Implement RecipeListPage
- [ ] Implement RecipeDetailPage
- [ ] Implement ScalingWorkspacePage
- [ ] Implement ShoppingListPage
- [ ] Implement IngredientLibraryPage
- [ ] Implement FormLibraryPage

### Phase 7: Polish
- [ ] Add page transitions
- [ ] Implement loading states
- [ ] Add error handling
- [ ] Test accessibility
- [ ] Test on multiple screen sizes
- [ ] Performance optimization

---

## AI Assistant Development Tips

### When generating code:
1. **Always import necessary files** at the top of each Dart file
2. **Use const constructors** where possible for better performance
3. **Follow the exact color/spacing/radius constants** defined in this doc
4. **Check screen size** using ResponsiveHelper before rendering layouts
5. **Provide fallback widgets** for loading/error states
6. **Use semantic names** that match this documentation
7. **Add comments** for complex logic
8. **Test responsive behavior** by checking mobile/tablet/desktop conditions

### Common patterns to use:
```dart
// Responsive layout switching
Widget build(BuildContext context) {
  return ResponsiveHelper.isMobile(context)
    ? MobileLayout()
    : DesktopLayout();
}

// Responsive values
final padding = ResponsiveHelper.responsive(
  context,
  mobile: 16.0,
  desktop: 32.0,
);

// Theme color access
Container(
  color: AppColors.skyBlue,
  // ...
)

// Spacing access
SizedBox(height: AppSpacing.lg)

// Border radius access
BorderRadius.circular(AppRadius.medium)
```

---

**Version**: 2.0 (AI-Optimized)  
**Last Updated**: February 10, 2026  
**Target Framework**: Flutter 3.x with Dart 3.x

This documentation is optimized for AI-assisted code generation. All specifications are explicit, complete, and ready for direct implementation.
