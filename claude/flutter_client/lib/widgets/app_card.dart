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
    final cardPadding = padding ??
        EdgeInsets.all(
          isMobile ? AppSpacing.base : AppSpacing.lg,
        );
    final borderRadius =
        isMobile ? AppRadius.mediumRadius : AppRadius.largeRadius;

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
