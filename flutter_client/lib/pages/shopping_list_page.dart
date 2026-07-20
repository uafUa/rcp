import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recipe_provider.dart';
import '../providers/shopping_list_provider.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';
import '../utils/responsive.dart';
import '../services/recipe_service.dart';

class ShoppingListPage extends StatefulWidget {
  const ShoppingListPage({super.key});

  @override
  State<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends State<ShoppingListPage> {
  final Set<String> _selectedRecipeIds = {};

  @override
  void initState() {
    super.initState();
    // Load recipes for selection
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecipeProvider>().loadRecipes();
    });
  }

  void _generateShoppingList() {
    final recipeProvider = context.read<RecipeProvider>();
    final selectedRecipes = recipeProvider.recipes
        .where((recipe) => _selectedRecipeIds.contains(recipe.id))
        .toList();

    if (selectedRecipes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one recipe'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    context.read<ShoppingListProvider>().generateShoppingList(selectedRecipes);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final isDesktop = ResponsiveHelper.isDesktop(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundGray,
      body: SafeArea(
        child: isDesktop
            ? _buildDesktopLayout(context)
            : _buildMobileLayout(context, isMobile),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context, bool isMobile) {
    return Column(
      children: [
        _buildHeader(context, isMobile),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? AppSpacing.base : AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildRecipeSelector(context, isMobile),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Generate Shopping List',
                  variant: AppButtonVariant.primary,
                  icon: Icons.list,
                  onPressed: _generateShoppingList,
                ),
                const SizedBox(height: AppSpacing.lg),
                _buildShoppingList(context, isMobile),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left side: Recipe selector
        Expanded(
          flex: 1,
          child: Column(
            children: [
              _buildHeader(context, false),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildRecipeSelector(context, false),
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        label: 'Generate Shopping List',
                        variant: AppButtonVariant.primary,
                        icon: Icons.list,
                        onPressed: _generateShoppingList,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        // Right side: Shopping list
        Expanded(
          flex: 1,
          child: Container(
            color: Colors.white,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.borderGray),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.shopping_cart, color: AppColors.skyBlue),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Shopping List',
                        style: AppTypography.h2Desktop(context),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: _buildShoppingList(context, false),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, bool isMobile) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(isMobile ? AppSpacing.base : AppSpacing.lg),
      child: Row(
        children: [
          const Icon(Icons.shopping_cart, color: AppColors.skyBlue, size: 32),
          const SizedBox(width: AppSpacing.sm),
          Text(
            'Shopping Lists',
            style: isMobile
                ? AppTypography.h2Mobile(context)
                : AppTypography.h1Desktop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeSelector(BuildContext context, bool isMobile) {
    return Consumer<RecipeProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.skyBlue),
          );
        }

        if (provider.recipes.isEmpty) {
          return AppCard(
            child: Text(
              'No recipes available',
              style: AppTypography.bodyMedium(context)
                  .copyWith(color: AppColors.mediumGray),
            ),
          );
        }

        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Recipes',
                style: isMobile
                    ? AppTypography.h3Mobile(context)
                    : AppTypography.h2Desktop(context),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Choose recipes to combine into a shopping list',
                style: AppTypography.bodySmall(context)
                    .copyWith(color: AppColors.mediumGray),
              ),
              const SizedBox(height: AppSpacing.base),
              ...provider.recipes.map((recipe) {
                final isSelected = _selectedRecipeIds.contains(recipe.id);
                return CheckboxListTile(
                  value: isSelected,
                  onChanged: (bool? value) {
                    setState(() {
                      if (value == true) {
                        _selectedRecipeIds.add(recipe.id);
                      } else {
                        _selectedRecipeIds.remove(recipe.id);
                      }
                    });
                  },
                  title: Text(
                    recipe.title,
                    style: AppTypography.bodyMedium(context),
                  ),
                  subtitle: Text(
                    '${recipe.servings} servings',
                    style: AppTypography.bodySmall(context)
                        .copyWith(color: AppColors.mediumGray),
                  ),
                  activeColor: AppColors.skyBlue,
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShoppingList(BuildContext context, bool isMobile) {
    return Consumer<ShoppingListProvider>(
      builder: (context, provider, child) {
        final ingredients = provider.consolidatedIngredients;
        if (ingredients.isEmpty) {
          return AppCard(
            child: Column(
              children: [
                Icon(
                  Icons.shopping_basket,
                  size: 64,
                  color: AppColors.mediumGray.withValues(alpha: 0.5),
                ),
                const SizedBox(height: AppSpacing.base),
                Text(
                  'No shopping list generated',
                  style: AppTypography.bodyLarge(context)
                      .copyWith(color: AppColors.mediumGray),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Select recipes and click Generate',
                  style: AppTypography.bodySmall(context)
                      .copyWith(color: AppColors.mediumGray),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        // Group by category
        final Map<String, List<int>> categoryIndices = {};
        for (var i = 0; i < ingredients.length; i++) {
          final cat = ingredients[i].category.isEmpty
              ? 'Other'
              : ingredients[i].category;
          categoryIndices.putIfAbsent(cat, () => []).add(i);
        }
        final categories = categoryIndices.keys.toList()..sort();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary
            AppCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Items',
                        style: AppTypography.bodySmall(context)
                            .copyWith(color: AppColors.mediumGray),
                      ),
                      Text(
                        '${ingredients.length}',
                        style: AppTypography.h2Desktop(context)
                            .copyWith(color: AppColors.skyBlue),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Categories',
                        style: AppTypography.bodySmall(context)
                            .copyWith(color: AppColors.mediumGray),
                      ),
                      Text(
                        '${categories.length}',
                        style: AppTypography.h2Desktop(context)
                            .copyWith(color: AppColors.sageGreen),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.base),

            // Items by category
            ...categories.map((category) {
              final indices = categoryIndices[category]!;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.base),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.skyBlue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(AppRadius.small),
                            ),
                            child: const Icon(
                              Icons.category,
                              size: 18,
                              color: AppColors.skyBlue,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            category,
                            style: isMobile
                                ? AppTypography.h3Mobile(context)
                                : AppTypography.h2Desktop(context),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.sageGreen.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(AppRadius.small),
                            ),
                            child: Text(
                              '${indices.length}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.sageGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.base),
                      ...indices.map((idx) {
                        final item = ingredients[idx];
                        return _buildIngredientRow(
                            context, provider, item, idx, isMobile);
                      }),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildIngredientRow(
    BuildContext context,
    ShoppingListProvider provider,
    ConsolidatedIngredient item,
    int index,
    bool isMobile,
  ) {
    final qtyStr = item.totalQuantity == item.totalQuantity.roundToDouble()
        ? item.totalQuantity.toInt().toString()
        : item.totalQuantity.toStringAsFixed(1);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Checkbox
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: item.isChecked,
              onChanged: (_) => provider.toggleIngredientChecked(index),
              activeColor: AppColors.sageGreen,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$qtyStr ${item.unit} ${item.name}',
                  style: AppTypography.bodyMedium(context).copyWith(
                    decoration:
                        item.isChecked ? TextDecoration.lineThrough : null,
                  ),
                ),
                // Source chain
                if (item.sourceRecipes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: _buildSourceChain(context, item.sourceRecipes, isMobile),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSourceChain(
      BuildContext context, List<String> sources, bool isMobile) {
    if (sources.length == 1) {
      return Row(
        children: [
          Icon(Icons.link,
              size: isMobile ? 10 : 12, color: AppColors.mediumGray),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              sources.first,
              style: TextStyle(
                fontSize: isMobile ? 11 : 12,
                color: AppColors.mediumGray,
                fontStyle: FontStyle.italic,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    // Multiple sources — show badge
    return InkWell(
      onTap: () => _showSourcesDialog(context, sources),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
    );
  }

  void _showSourcesDialog(BuildContext context, List<String> sources) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          padding: const EdgeInsets.all(16),
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Used in recipes:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkCharcoal,
                ),
              ),
              const SizedBox(height: 12),
              ...sources.map((source) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.link,
                            size: 14, color: AppColors.mediumGray),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            source,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.mediumGray,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
