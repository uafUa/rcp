import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/ingredient.dart';
import '../providers/ingredient_provider.dart';
import '../providers/taxonomy_provider.dart';
import '../widgets/search_field.dart';
import '../widgets/app_card.dart';
import '../widgets/app_tag.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';
import '../utils/responsive.dart';

class IngredientLibraryPage extends StatefulWidget {
  const IngredientLibraryPage({super.key});

  @override
  State<IngredientLibraryPage> createState() => _IngredientLibraryPageState();
}

class _IngredientLibraryPageState extends State<IngredientLibraryPage> {
  String _searchQuery = '';
  final Set<int> _selectedTaxonomyIds = <int>{};

  @override
  void initState() {
    super.initState();
    // Load ingredients on page init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<IngredientProvider>().loadMasterIngredients();
      context.read<TaxonomyProvider>().loadIngredients();
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _applyFilters();
  }

  void _applyFilters() {
    context.read<IngredientProvider>().filterIngredients(
          searchQuery: _searchQuery,
          category: 'all',
          taxonomyIds: _selectedTaxonomyIds.toList(),
        );
  }

  void _toggleTaxonomyFilter(int? taxonomyId) {
    setState(() {
      if (taxonomyId == null) {
        _selectedTaxonomyIds.clear();
      } else if (_selectedTaxonomyIds.contains(taxonomyId)) {
        _selectedTaxonomyIds.remove(taxonomyId);
      } else {
        _selectedTaxonomyIds.add(taxonomyId);
      }
    });
    _applyFilters();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final isDesktop = ResponsiveHelper.isDesktop(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundGray,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, isMobile),
            _buildFilters(context, isMobile),
            Expanded(
              child: _buildIngredientList(context, isMobile, isDesktop),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isMobile) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(isMobile ? AppSpacing.base : AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.kitchen, color: AppColors.sageGreen, size: 32),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Ingredient Library',
                style: isMobile
                    ? AppTypography.h2Mobile(context)
                    : AppTypography.h1Desktop(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.base),
          SearchField(
            hintText: 'Search ingredients...',
            onChanged: _onSearchChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(BuildContext context, bool isMobile) {
    return Consumer<TaxonomyProvider>(builder: (context, taxonomyProvider, _) {
      final ingredientTaxonomies = taxonomyProvider.allIngredientsFlat
          .where((node) => node.id != null)
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));

      return Container(
        color: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? AppSpacing.base : AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: AppTag(
                  label: 'All',
                  color: _selectedTaxonomyIds.isEmpty
                      ? AppColors.sageGreen
                      : AppColors.lightGray,
                  onTap: () => _toggleTaxonomyFilter(null),
                ),
              ),
              ...ingredientTaxonomies.map(
                (taxonomy) => Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: AppTag(
                    label: taxonomy.name,
                    color: _selectedTaxonomyIds.contains(taxonomy.id)
                        ? AppColors.sageGreen
                        : AppColors.lightGray,
                    onTap: () => _toggleTaxonomyFilter(taxonomy.id),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildIngredientList(
      BuildContext context, bool isMobile, bool isDesktop) {
    return Consumer<IngredientProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.sageGreen),
          );
        }

        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: AppColors.errorRed,
                ),
                const SizedBox(height: AppSpacing.base),
                Text(
                  'Error loading ingredients',
                  style: AppTypography.bodyLarge(context),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  provider.error!,
                  style: AppTypography.bodySmall(context)
                      .copyWith(color: AppColors.mediumGray),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                ElevatedButton(
                  onPressed: () => provider.loadMasterIngredients(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final ingredients = provider.filteredIngredients;

        if (ingredients.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.search_off,
                  size: 64,
                  color: AppColors.mediumGray,
                ),
                const SizedBox(height: AppSpacing.base),
                Text(
                  'No ingredients found',
                  style: AppTypography.bodyLarge(context),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Try adjusting your search or filters',
                  style: AppTypography.bodySmall(context)
                      .copyWith(color: AppColors.mediumGray),
                ),
              ],
            ),
          );
        }

        // Desktop: 2-column list
        if (isDesktop) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.lg,
              children: ingredients.map((ingredient) {
                return SizedBox(
                  width: (MediaQuery.of(context).size.width -
                          240 -
                          AppSpacing.xl * 3) /
                      2,
                  child: _buildIngredientCard(context, ingredient, isMobile),
                );
              }).toList(),
            ),
          );
        }

        // Mobile/Tablet: List
        return ListView.separated(
          padding: EdgeInsets.all(isMobile ? AppSpacing.base : AppSpacing.lg),
          itemCount: ingredients.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.base),
          itemBuilder: (context, index) {
            return _buildIngredientCard(context, ingredients[index], isMobile);
          },
        );
      },
    );
  }

  Widget _buildIngredientCard(
      BuildContext context, Ingredient ingredient, bool isMobile) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.sageGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.small),
                ),
                child: const Icon(
                  Icons.inventory_2,
                  color: AppColors.sageGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ingredient.name,
                      style: isMobile
                          ? AppTypography.h4Mobile(context)
                          : AppTypography.h3Desktop(context),
                    ),
                    if (ingredient.category.isNotEmpty)
                      Text(
                        ingredient.category,
                        style: AppTypography.bodySmall(context)
                            .copyWith(color: AppColors.mediumGray),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (ingredient.description != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              ingredient.description!,
              style: AppTypography.bodySmall(context)
                  .copyWith(color: AppColors.mediumGray),
            ),
          ],
          if (ingredient.substitutions != null &&
              ingredient.substitutions!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            const Divider(color: AppColors.borderGray),
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.swap_horiz,
                  size: 16,
                  color: AppColors.mediumGray,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Substitutions:',
                        style: AppTypography.bodySmall(context).copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkCharcoal,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      ...ingredient.substitutions!.map((sub) => Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.xs),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 4,
                                  height: 4,
                                  margin: const EdgeInsets.only(
                                    top: 6,
                                    right: AppSpacing.xs,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: AppColors.mediumGray,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    sub,
                                    style: AppTypography.bodySmall(context)
                                        .copyWith(color: AppColors.mediumGray),
                                  ),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
