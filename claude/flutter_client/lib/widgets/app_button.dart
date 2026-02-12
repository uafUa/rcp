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
      return Semantics(
        label: label ?? 'Icon button',
        button: true,
        child: Material(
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
          height: 48,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.mediumRadius,
            border:
                borderSide != null ? Border.fromBorderSide(borderSide) : null,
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
