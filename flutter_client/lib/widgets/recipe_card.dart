import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/responsive.dart';
import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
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
    final nonEmptyTags = recipe.allTagNames
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList(growable: false);
    final visibleTags = nonEmptyTags.take(1).toList(growable: false);
    final extraTagCount = nonEmptyTags.length - visibleTags.length;

    return AppCard(
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final imageHeight =
              (constraints.maxHeight * 0.42).clamp(90.0, 140.0).toDouble();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              ClipRRect(
                borderRadius: AppRadius.mediumRadius,
                child: _RecipeImage(
                  recipe: recipe,
                  height: imageHeight,
                  width: double.infinity,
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
                  const Icon(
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
                  const Icon(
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

              const SizedBox(height: AppSpacing.sm),

              // Category + Tags (single-line height to prevent card overflow)
              SizedBox(
                height: 30,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      if (recipe.primaryCategory.isNotEmpty) ...[
                        AppTag(
                          label: recipe.primaryCategory,
                          variant: AppTagVariant.info,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      ...visibleTags.map((tag) => Row(
                            children: [
                              AppTag(label: tag),
                              const SizedBox(width: AppSpacing.sm),
                            ],
                          )),
                      if (extraTagCount > 0) AppTag(label: '+$extraTagCount'),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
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
            child: _RecipeImage(
              recipe: recipe,
              width: 80,
              height: 80,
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
                  '${recipe.totalTime} \u2022 ${recipe.difficulty}',
                  style: AppTypography.mobileBodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (recipe.primaryCategory.isNotEmpty)
                      AppTag(
                        label: recipe.primaryCategory,
                        variant: AppTagVariant.info,
                      ),
                    ...recipe.allTagNames.take(1).map((tag) {
                      return AppTag(label: tag);
                    }),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipeImage extends StatelessWidget {
  final Recipe recipe;
  final double width;
  final double height;

  const _RecipeImage({
    required this.recipe,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (recipe.primaryPhotoId != null) {
      return FutureBuilder(
        future: context.read<RecipeProvider>().fetchPhotoBytes(
              recipe.primaryPhotoId!,
              thumbnail: true,
            ),
        builder: (context, snapshot) {
          final bytes = snapshot.data;
          if (bytes != null && bytes.isNotEmpty) {
            return Image.memory(
              bytes,
              width: width,
              height: height,
              fit: BoxFit.cover,
            );
          }
          return _placeholder();
        },
      );
    }

    if (recipe.imageUrl.isNotEmpty) {
      return Image.network(
        recipe.imageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    }

    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: AppColors.paleSky,
      child: Center(
        child: Icon(
          Icons.restaurant_menu,
          size: width >= 120 ? 48 : 32,
          color: AppColors.skyBlue,
        ),
      ),
    );
  }
}
