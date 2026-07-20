import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// An expandable card that displays a sub-recipe ingredient in a recipe detail.
/// Shows a sky-blue bordered card with the sub-recipe name, and expands to
/// reveal the sub-recipe's own ingredients plus a "View Full Recipe" link.
class SubRecipeIngredient extends StatefulWidget {
  final RecipeIngredient ingredient;
  final double scalingFactor;
  final bool isMobile;

  const SubRecipeIngredient({
    super.key,
    required this.ingredient,
    this.scalingFactor = 1.0,
    this.isMobile = false,
  });

  @override
  State<SubRecipeIngredient> createState() => _SubRecipeIngredientState();
}

class _SubRecipeIngredientState extends State<SubRecipeIngredient> {
  bool _isExpanded = false;
  Recipe? _subRecipe;

  @override
  void initState() {
    super.initState();
    _loadSubRecipe();
  }

  void _loadSubRecipe() {
    if (widget.ingredient.subRecipeId == null) return;
    final provider = context.read<RecipeProvider>();
    final found = provider.recipes
        .where((r) => r.id == widget.ingredient.subRecipeId)
        .firstOrNull;
    if (found != null) {
      setState(() => _subRecipe = found);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.isMobile ? AppColors.paleSky : AppColors.white,
        border: Border.all(color: AppColors.skyBlue, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          borderRadius: BorderRadius.circular(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: EdgeInsets.all(widget.isMobile ? 12 : 16),
                child: Row(
                  children: [
                    Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_down
                          : Icons.keyboard_arrow_right,
                      color: AppColors.skyBlue,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text('\u{1F517}',
                                  style: TextStyle(fontSize: 18)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  widget.ingredient.subRecipeName ??
                                      widget.ingredient.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.darkCharcoal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_formatQty(widget.ingredient.quantity * widget.scalingFactor)} ${widget.ingredient.unit}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.mediumGray,
                            ),
                          ),
                          if (_subRecipe != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.paleSky,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    _subRecipe!.category,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.skyBlue,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                if (_subRecipe!.servings != null)
                                  Text(
                                    '\u00B7 ${_subRecipe!.servings} servings',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.mediumGray,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Expanded content
              if (_isExpanded && _subRecipe != null) ...[
                const Divider(
                    color: AppColors.lightBlueGray,
                    thickness: 2,
                    height: 0),
                Padding(
                  padding: const EdgeInsets.fromLTRB(48, 16, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sub-recipe ingredients
                      ..._subRecipe!.ingredients.map((ing) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  margin:
                                      const EdgeInsets.only(top: 6, right: 8),
                                  decoration: const BoxDecoration(
                                    color: AppColors.lightBlueGray,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    '${_formatQty(ing.quantity)} ${ing.unit} ${ing.name}${ing.notes != null ? " (${ing.notes})" : ""}',
                                    style: AppTypography.bodySmall(context)
                                        .copyWith(color: AppColors.mediumGray),
                                  ),
                                ),
                              ],
                            ),
                          )),

                      const SizedBox(height: AppSpacing.md),

                      // View full recipe link
                      InkWell(
                        onTap: () {
                          context.push('/recipe-detail', extra: _subRecipe);
                        },
                        child: const Row(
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

  String _formatQty(double qty) {
    if (qty == qty.roundToDouble()) return qty.toInt().toString();
    return qty.toStringAsFixed(1);
  }
}
