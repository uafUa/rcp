import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/recipe.dart';
import '../models/baking_form.dart';
import '../providers/ingredient_provider.dart';
import '../providers/recipe_provider.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_tag.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';
import '../utils/responsive.dart';
import '../widgets/sub_recipe_ingredient.dart';

class RecipeDetailPage extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailPage({
    super.key,
    required this.recipe,
  });

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  BakingForm? _selectedForm;
  double _scalingFactor = 1.0;
  Recipe? _resolvedRecipe;
  bool _isLoadingDetails = false;
  String? _detailsError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ingredientProvider = context.read<IngredientProvider>();
      if (ingredientProvider.bakingForms.isEmpty) {
        ingredientProvider.loadBakingForms();
      }

      // Always fetch full details for this recipe ID (ingredients/instructions).
      _fetchRecipeDetails();
    });
  }

  Future<void> _fetchRecipeDetails() async {
    if (!mounted) return;
    setState(() {
      _isLoadingDetails = true;
      _detailsError = null;
    });

    try {
      final recipe =
          await context.read<RecipeProvider>().fetchRecipe(widget.recipe.id);
      if (!mounted) return;
      setState(() {
        if (recipe != null) {
          _resolvedRecipe = recipe;
        } else if (widget.recipe.ingredients.isEmpty &&
            widget.recipe.instructions.isEmpty) {
          _detailsError = 'Recipe details not found.';
        }
        _isLoadingDetails = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingDetails = false;
        _detailsError = e.toString();
      });
    }
  }

  BakingForm? _findOriginalForm(List<BakingForm> forms, Recipe recipe) {
    if (recipe.originalFormId == null) return null;
    for (final f in forms) {
      if (f.id == recipe.originalFormId) return f;
    }
    return null;
  }

  void _onFormChanged(
      BakingForm? form, List<BakingForm> allForms, Recipe recipe) {
    final originalForm = _findOriginalForm(allForms, recipe);
    setState(() {
      _selectedForm = form;
      if (form == null || originalForm == null || form.id == originalForm.id) {
        _scalingFactor = 1.0;
      } else {
        _scalingFactor = form.volumeMl / originalForm.volumeMl;
      }
    });
  }

  bool get _isScaled => _scalingFactor != 1.0;

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final recipe = _resolvedRecipe ?? widget.recipe;
    final waitingForDetails = _isLoadingDetails &&
        _resolvedRecipe == null &&
        widget.recipe.ingredients.isEmpty &&
        widget.recipe.instructions.isEmpty;
    final hasBlockingError = _detailsError != null &&
        _resolvedRecipe == null &&
        widget.recipe.ingredients.isEmpty &&
        widget.recipe.instructions.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.backgroundGray,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context, isMobile, recipe),
          if (waitingForDetails)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.skyBlue,
                ),
              ),
            )
          else if (hasBlockingError)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: AppColors.errorRed,
                        size: 48,
                      ),
                      const SizedBox(height: AppSpacing.base),
                      Text(
                        'Failed to load recipe details',
                        style: AppTypography.bodyLarge(context),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _detailsError!,
                        style: AppTypography.bodySmall(context).copyWith(
                          color: AppColors.mediumGray,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.base),
                      ElevatedButton(
                        onPressed: _fetchRecipeDetails,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: isDesktop
                  ? _buildDesktopLayout(context, recipe)
                  : _buildMobileLayout(context, isMobile, recipe),
            ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, bool isMobile, Recipe recipe) {
    return SliverAppBar(
      expandedHeight: isMobile ? 200 : 300,
      pinned: true,
      backgroundColor: AppColors.darkCharcoal,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/');
          }
        },
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: _buildHeroImage(context, recipe),
      ),
    );
  }

  Widget _buildHeroImage(BuildContext context, Recipe recipe) {
    if (recipe.primaryPhotoId != null) {
      return FutureBuilder<Uint8List?>(
        future: context.read<RecipeProvider>().fetchPhotoBytes(
              recipe.primaryPhotoId!,
              thumbnail: false,
            ),
        builder: (context, snapshot) {
          final bytes = snapshot.data;
          if (bytes != null && bytes.isNotEmpty) {
            return Image.memory(
              bytes,
              fit: BoxFit.cover,
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container(
              color: AppColors.paleSky,
              child: const Center(
                child: CircularProgressIndicator(
                  color: AppColors.skyBlue,
                ),
              ),
            );
          }
          return _fallbackHeroImage(recipe);
        },
      );
    }
    return _fallbackHeroImage(recipe);
  }

  Widget _fallbackHeroImage(Recipe recipe) {
    if (recipe.imageUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: recipe.imageUrl,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          color: AppColors.paleSky,
          child: const Center(
            child: CircularProgressIndicator(
              color: AppColors.skyBlue,
            ),
          ),
        ),
        errorWidget: (context, url, error) => Container(
          color: AppColors.paleSky,
          child: const Center(
            child: Icon(
              Icons.restaurant_menu,
              size: 64,
              color: AppColors.skyBlue,
            ),
          ),
        ),
      );
    }

    return Container(
      color: AppColors.paleSky,
      child: const Center(
        child: Icon(
          Icons.restaurant_menu,
          size: 64,
          color: AppColors.skyBlue,
        ),
      ),
    );
  }

  Widget _buildMobileLayout(
      BuildContext context, bool isMobile, Recipe recipe) {
    return Padding(
      padding: EdgeInsets.all(isMobile ? AppSpacing.base : AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, isMobile, recipe),
          const SizedBox(height: AppSpacing.lg),
          _buildActions(context),
          const SizedBox(height: AppSpacing.lg),
          _buildIngredients(context, isMobile, recipe),
          const SizedBox(height: AppSpacing.lg),
          _buildInstructions(context, isMobile, recipe),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, Recipe recipe) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, false, recipe),
                const SizedBox(height: AppSpacing.lg),
                _buildActions(context),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIngredients(context, false, recipe),
                const SizedBox(height: AppSpacing.lg),
                _buildInstructions(context, false, recipe),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isMobile, Recipe recipe) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          recipe.title,
          style: isMobile
              ? AppTypography.h2Mobile(context)
              : AppTypography.h1Desktop(context),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (recipe.description.isNotEmpty) ...[
          Text(
            recipe.description,
            style: AppTypography.bodyLarge(context)
                .copyWith(color: AppColors.mediumGray),
          ),
          const SizedBox(height: AppSpacing.base),
        ],
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            // Categories from taxonomy (or legacy)
            if (recipe.categories.isNotEmpty)
              ...recipe.categories.map((cat) => AppTag(
                    label: cat.fullPath ?? cat.name,
                    color: AppColors.skyBlue,
                  ))
            else if (recipe.category.isNotEmpty)
              AppTag(label: recipe.category, color: AppColors.skyBlue),
            // Difficulty
            AppTag(label: recipe.difficulty, color: AppColors.sageGreen),
            // Tags from taxonomy (or legacy)
            if (recipe.taxonomyTags.isNotEmpty)
              ...recipe.taxonomyTags.map((tag) => AppTag(label: tag.name))
            else
              ...recipe.tags.map((tag) => AppTag(label: tag)),
          ],
        ),
        const SizedBox(height: AppSpacing.base),
        Row(
          children: [
            const Icon(Icons.access_time,
                size: 20, color: AppColors.mediumGray),
            const SizedBox(width: AppSpacing.xs),
            Text(
              '${recipe.prepTime + recipe.bakeTime} min',
              style: AppTypography.bodyMedium(context)
                  .copyWith(color: AppColors.mediumGray),
            ),
            const SizedBox(width: AppSpacing.base),
            const Icon(Icons.room_service,
                size: 20, color: AppColors.mediumGray),
            const SizedBox(width: AppSpacing.xs),
            Text(
              '${recipe.servings ?? '-'} servings',
              style: AppTypography.bodyMedium(context)
                  .copyWith(color: AppColors.mediumGray),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: 'Add to Shopping List',
          variant: AppButtonVariant.secondary,
          icon: Icons.shopping_cart,
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Added to shopping list'),
                duration: Duration(seconds: 2),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFormSelector(BuildContext context, Recipe recipe) {
    return Consumer<IngredientProvider>(
      builder: (context, provider, child) {
        final forms = provider.bakingForms;
        if (forms.isEmpty && !provider.isLoading) {
          return const SizedBox.shrink();
        }

        final originalForm = _findOriginalForm(forms, recipe);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.transform, size: 18, color: AppColors.skyBlue),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Scale to form:',
                  style: AppTypography.bodyMedium(context)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (provider.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.base),
                  child: CircularProgressIndicator(color: AppColors.skyBlue),
                ),
              )
            else
              InputDecorator(
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.small),
                    borderSide: const BorderSide(color: AppColors.borderGray),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.small),
                    borderSide: const BorderSide(color: AppColors.borderGray),
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<BakingForm>(
                    value: _selectedForm,
                    isExpanded: true,
                    hint: const Text(
                      'Select target form...',
                      style: TextStyle(
                        color: AppColors.mediumGray,
                        fontSize: 14,
                      ),
                    ),
                    items: forms.map((form) {
                      final isOriginal =
                          originalForm != null && form.id == originalForm.id;
                      return DropdownMenuItem<BakingForm>(
                        value: form,
                        child: Text(
                          '${form.name} (${form.volumeMl.toStringAsFixed(0)}ml)${isOriginal ? '  (original form)' : ''}',
                          style: AppTypography.bodyMedium(context).copyWith(
                            fontWeight:
                                isOriginal ? FontWeight.w700 : FontWeight.w400,
                            color: isOriginal
                                ? AppColors.skyBlue
                                : AppColors.darkCharcoal,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (BakingForm? value) =>
                        _onFormChanged(value, forms, recipe),
                  ),
                ),
              ),
            if (_isScaled && originalForm != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  const Icon(Icons.info_outline,
                      size: 14, color: AppColors.mediumGray),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Original form: ${originalForm.name}',
                      style: AppTypography.bodySmall(context).copyWith(
                        color: AppColors.mediumGray,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.skyBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.small),
                    ),
                    child: Text(
                      '${_scalingFactor.toStringAsFixed(2)}x',
                      style: AppTypography.bodySmall(context).copyWith(
                        color: AppColors.skyBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (_selectedForm != null &&
                originalForm != null &&
                _selectedForm!.id == originalForm.id) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Showing original quantities',
                style: AppTypography.bodySmall(context).copyWith(
                  color: AppColors.sageGreen,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildIngredients(BuildContext context, bool isMobile, Recipe recipe) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ingredients',
            style: isMobile
                ? AppTypography.h3Mobile(context)
                : AppTypography.h2Desktop(context),
          ),
          const SizedBox(height: AppSpacing.base),

          // Form selector for scaling
          if (recipe.originalFormId != null) ...[
            _buildFormSelector(context, recipe),
            const SizedBox(height: AppSpacing.base),
            const Divider(color: AppColors.lightBlueGray, thickness: 1),
            const SizedBox(height: AppSpacing.base),
          ],

          // Ingredient list
          ...recipe.ingredients.map((ingredient) {
            // Sub-recipe: render expandable card
            if (ingredient.isSubRecipe) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: SubRecipeIngredient(
                  ingredient: ingredient,
                  scalingFactor: _scalingFactor,
                  isMobile: isMobile,
                ),
              );
            }

            // Regular ingredient
            final scaledQty = ingredient.quantity * _scalingFactor;
            final displayQty = _isScaled ? scaledQty : ingredient.quantity;

            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(
                      top: 8,
                      right: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color:
                          _isScaled ? AppColors.sageGreen : AppColors.skyBlue,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: AppTypography.bodyMedium(context),
                        children: [
                          TextSpan(
                            text:
                                '${_formatQuantity(displayQty)} ${ingredient.unit}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: _isScaled
                                  ? AppColors.sageGreen
                                  : AppColors.darkCharcoal,
                            ),
                          ),
                          TextSpan(
                            text: ' ${ingredient.name}',
                            style: const TextStyle(
                              color: AppColors.darkCharcoal,
                            ),
                          ),
                          if (ingredient.notes != null)
                            TextSpan(
                              text: ' (${ingredient.notes})',
                              style: const TextStyle(
                                color: AppColors.mediumGray,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          if (_isScaled)
                            TextSpan(
                              text:
                                  '  [was ${_formatQuantity(ingredient.quantity)}]',
                              style: const TextStyle(
                                color: AppColors.mediumGray,
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  String _formatQuantity(double qty) {
    if (qty == qty.roundToDouble()) {
      return qty.toInt().toString();
    }
    return qty.toStringAsFixed(1);
  }

  Widget _buildInstructions(
      BuildContext context, bool isMobile, Recipe recipe) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Instructions',
            style: isMobile
                ? AppTypography.h3Mobile(context)
                : AppTypography.h2Desktop(context),
          ),
          const SizedBox(height: AppSpacing.base),
          ...recipe.instructions.asMap().entries.map((entry) {
            final index = entry.key;
            final instruction = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.base),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    margin: const EdgeInsets.only(right: AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.skyBlue,
                      borderRadius: BorderRadius.circular(AppRadius.small),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      instruction,
                      style: AppTypography.bodyMedium(context),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
