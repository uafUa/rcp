import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

enum AppTagVariant { primary, success, warning, info }

class AppTag extends StatelessWidget {
  final String label;
  final AppTagVariant variant;
  final Color? color;
  final VoidCallback? onTap;

  const AppTag({
    super.key,
    required this.label,
    this.variant = AppTagVariant.primary,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;

    // Use custom color if provided, otherwise use variant
    if (color != null) {
      backgroundColor = color!;
      textColor = Colors.white;
    } else {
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
    }

    final tag = Container(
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

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: AppRadius.smallRadius,
        child: tag,
      );
    }

    return tag;
  }
}
