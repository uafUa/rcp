import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/recipe.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

/// Modal dialog for selecting a sub-recipe and specifying portions.
class SubRecipePicker extends StatefulWidget {
  final List<Recipe> availableRecipes;
  final void Function(Recipe recipe, int portions) onRecipeSelected;

  const SubRecipePicker({
    super.key,
    required this.availableRecipes,
    required this.onRecipeSelected,
  });

  @override
  State<SubRecipePicker> createState() => _SubRecipePickerState();
}

class _SubRecipePickerState extends State<SubRecipePicker> {
  String _searchQuery = '';
  Recipe? _selectedRecipe;
  final Map<String, int> _portions = {};

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    final filtered = widget.availableRecipes
        .where((r) => r.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Container(
        width: isMobile ? double.infinity : 600,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          children: [
            // Header
            Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.lightBlueGray, width: 2),
                ),
              ),
              child: Row(
                children: [
                  const Text(
                    'Add Sub-Recipe',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w400,
                      color: AppColors.darkCharcoal,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Search
            Padding(
              padding: const EdgeInsets.all(24),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search recipes...',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
            ),

            // Recipe list
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final recipe = filtered[index];
                  final portions = _portions[recipe.id] ?? 1;
                  final isSelected = _selectedRecipe?.id == recipe.id;

                  return _RecipeCard(
                    recipe: recipe,
                    portions: portions,
                    isSelected: isSelected,
                    onTap: () => setState(() => _selectedRecipe = recipe),
                    onPortionsChanged: (v) {
                      setState(() => _portions[recipe.id] = v);
                    },
                  );
                },
              ),
            ),

            // Footer
            Container(
              height: 72,
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.lightBlueGray, width: 2),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _selectedRecipe != null
                          ? () {
                              final portions =
                                  _portions[_selectedRecipe!.id] ?? 1;
                              widget.onRecipeSelected(
                                  _selectedRecipe!, portions);
                              Navigator.pop(context);
                            }
                          : null,
                      child: const Text('Add'),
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
  final ValueChanged<int> onPortionsChanged;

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
      borderRadius: AppRadius.mediumRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mediumRadius,
        child: Container(
          height: 88,
          padding: const EdgeInsets.all(AppSpacing.base),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? AppColors.skyBlue : AppColors.lightBlueGray,
              width: 2,
            ),
            borderRadius: AppRadius.mediumRadius,
          ),
          child: Row(
            children: [
              // Thumbnail
              ClipRRect(
                borderRadius: AppRadius.smallRadius,
                child: recipe.imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: recipe.imageUrl,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => _placeholderImage(),
                      )
                    : _placeholderImage(),
              ),
              const SizedBox(width: AppSpacing.base),

              // Recipe info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      recipe.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkCharcoal,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.paleSky,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        recipe.category,
                        style: const TextStyle(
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
                  decoration: const InputDecoration(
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

  Widget _placeholderImage() {
    return Container(
      width: 56,
      height: 56,
      color: AppColors.paleSky,
      child: const Icon(
        Icons.restaurant_menu,
        size: 24,
        color: AppColors.skyBlue,
      ),
    );
  }
}
