import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
import '../providers/taxonomy_provider.dart';
import '../services/recipe_import_service.dart';
import '../widgets/search_field.dart';
import '../widgets/recipe_card.dart';
import '../widgets/app_tag.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/responsive.dart';

class _ImportDialogResult {
  final Map<String, RecipeConflictResolution> conflictResolutions;
  final ImportUpdateMediaPolicy updateMediaPolicy;

  const _ImportDialogResult({
    required this.conflictResolutions,
    required this.updateMediaPolicy,
  });
}

class RecipeListPage extends StatefulWidget {
  const RecipeListPage({super.key});

  @override
  State<RecipeListPage> createState() => _RecipeListPageState();
}

class _RecipeListPageState extends State<RecipeListPage> {
  String _searchQuery = '';
  String? _selectedCategory;
  int? _selectedCategoryId;
  String? _selectedDifficulty;
  bool _isImporting = false;

  final List<String> _difficulties = [
    'All',
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  @override
  void initState() {
    super.initState();
    // Load recipes on page init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecipeProvider>().loadRecipes();
      final taxProvider = context.read<TaxonomyProvider>();
      if (taxProvider.categoryTree.isEmpty) {
        taxProvider.loadCategories();
      }
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _applyFilters();
  }

  void _onCategoryChanged(String? category, int? categoryId) {
    setState(() {
      _selectedCategory = category;
      _selectedCategoryId = categoryId;
    });
    _applyFilters();
  }

  void _onDifficultyChanged(String? difficulty) {
    setState(() {
      _selectedDifficulty = difficulty == 'All' ? null : difficulty;
    });
    _applyFilters();
  }

  void _applyFilters() {
    context.read<RecipeProvider>().filterRecipes(
          searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
          category: _selectedCategory,
          difficulty: _selectedDifficulty,
        );
  }

  Future<void> _onImportJsonPressed() async {
    if (_isImporting) return;
    final provider = context.read<RecipeProvider>();

    final selected = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: const ['json', 'jsonl'],
      dialogTitle: 'Select recipe import JSON/JSONL file',
    );
    final path = selected?.files.single.path;
    if (path == null || path.isEmpty) return;

    setState(() {
      _isImporting = true;
    });

    try {
      final preview = await provider.previewRecipeImport(path);
      if (!mounted) return;

      final decision = await _showImportPreviewDialog(preview);
      if (!mounted || decision == null) return;

      final result = await provider.importRecipeFromJson(
        path,
        conflictResolutions: decision.conflictResolutions,
        updateMediaPolicy: decision.updateMediaPolicy,
      );
      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);
      if (result.success) {
        final mediaWarningSuffix = result.mediaWarnings.isNotEmpty
            ? '\nMedia warnings: ${result.mediaWarnings.length}'
            : '';
        final subRecipeWarningSuffix = result.unresolvedSubRecipeRefs.isNotEmpty
            ? '\nUnresolved sub-recipes: ${result.unresolvedSubRecipeRefs.length}'
            : '';
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              '${result.message}$mediaWarningSuffix$subRecipeWarningSuffix',
            ),
            backgroundColor: Colors.green.shade700,
          ),
        );
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Import failed: ${result.message}'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Import failed: $e'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isImporting = false;
        });
      }
    }
  }

  Future<_ImportDialogResult?> _showImportPreviewDialog(
    RecipeImportPreview preview,
  ) {
    final fileName = _fileNameFromPath(preview.filePath);
    final resolutions = <String, RecipeConflictResolution>{
      for (final conflict in preview.recipeConflicts)
        conflict.conflictId:
            const RecipeConflictResolution(action: RecipeConflictAction.update),
    };
    final renameByConflictId = <String, String>{
      for (final conflict in preview.recipeConflicts)
        conflict.conflictId: conflict.suggestedRename,
    };

    var updateMediaPolicy = ImportUpdateMediaPolicy.skip;

    return showDialog<_ImportDialogResult>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Import Preview'),
              content: SizedBox(
                width: 620,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('File: $fileName'),
                      const SizedBox(height: AppSpacing.sm),
                      Text('Recipes: ${preview.recipeCount}'),
                      _buildPreviewSection('Recipe names', preview.recipeNames),
                      Text(
                          'Ingredient sets: ${preview.ingredientSetCount}, ingredients: ${preview.ingredientCount}, instructions: ${preview.instructionCount}'),
                      Text('Media items: ${preview.mediaCount}'),
                      const SizedBox(height: AppSpacing.base),
                      if (preview.recipeConflicts.isNotEmpty) ...[
                        Text(
                          'Conflicts',
                          style: AppTypography.bodyLarge(context),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ...preview.recipeConflicts.map((conflict) {
                          final selectedAction =
                              resolutions[conflict.conflictId]?.action ??
                                  RecipeConflictAction.update;
                          return Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.base),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Incoming: ${conflict.incomingRecipeName}',
                                  style: AppTypography.bodyMedium(context),
                                ),
                                Text(
                                  'Existing: ${conflict.existingRecipeName}'
                                  '${conflict.existingRecipeId != null ? ' (ID ${conflict.existingRecipeId})' : ''}',
                                  style: AppTypography.bodySmall(context),
                                ),
                                const SizedBox(height: 6),
                                DropdownButton<RecipeConflictAction>(
                                  value: selectedAction,
                                  items: RecipeConflictAction.values
                                      .map(
                                        (action) => DropdownMenuItem<
                                            RecipeConflictAction>(
                                          value: action,
                                          child: Text(action.label),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    if (value == null) return;
                                    setDialogState(() {
                                      resolutions[conflict.conflictId] =
                                          RecipeConflictResolution(
                                        action: value,
                                        renameTo: renameByConflictId[
                                            conflict.conflictId],
                                      );
                                    });
                                  },
                                ),
                                if (selectedAction ==
                                    RecipeConflictAction.rename)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: TextFormField(
                                      key: ValueKey(
                                          'rename_${conflict.conflictId}'),
                                      initialValue: renameByConflictId[
                                          conflict.conflictId],
                                      decoration: const InputDecoration(
                                        labelText: 'New recipe name',
                                        border: OutlineInputBorder(),
                                      ),
                                      onChanged: (value) {
                                        renameByConflictId[
                                            conflict.conflictId] = value;
                                        resolutions[conflict.conflictId] =
                                            RecipeConflictResolution(
                                          action: RecipeConflictAction.rename,
                                          renameTo: value,
                                        );
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'If action is "Update", media policy:',
                          style: AppTypography.bodyMedium(context),
                        ),
                        const SizedBox(height: 6),
                        DropdownButton<ImportUpdateMediaPolicy>(
                          value: updateMediaPolicy,
                          items: ImportUpdateMediaPolicy.values
                              .map((policy) =>
                                  DropdownMenuItem<ImportUpdateMediaPolicy>(
                                    value: policy,
                                    child: Text(policy.label),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setDialogState(() {
                              updateMediaPolicy = value;
                            });
                          },
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      _buildPreviewSection(
                          'Categories to create', preview.categoriesToCreate),
                      _buildPreviewSection(
                          'Tags to create', preview.tagsToCreate),
                      _buildPreviewSection('Ingredient taxonomies to create',
                          preview.ingredientTaxonomiesToCreate),
                      _buildPreviewSection('Master ingredients to create',
                          preview.masterIngredientsToCreate),
                      _buildPreviewSection(
                          'Normalized units', preview.normalizedUnits),
                      _buildPreviewSection('Unresolved units (text only)',
                          preview.unresolvedUnits),
                      _buildPreviewSection('Warnings', preview.warnings),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: preview.canImport
                      ? () {
                          final finalResolutions =
                              <String, RecipeConflictResolution>{};
                          for (final conflict in preview.recipeConflicts) {
                            final current = resolutions[conflict.conflictId] ??
                                const RecipeConflictResolution(
                                  action: RecipeConflictAction.update,
                                );
                            finalResolutions[conflict.conflictId] =
                                RecipeConflictResolution(
                              action: current.action,
                              renameTo: renameByConflictId[conflict.conflictId],
                            );
                          }
                          Navigator.of(context).pop(
                            _ImportDialogResult(
                              conflictResolutions: finalResolutions,
                              updateMediaPolicy: updateMediaPolicy,
                            ),
                          );
                        }
                      : null,
                  child: const Text('Import'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildPreviewSection(String title, List<String> items) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Text('$title: none'),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$title:'),
          const SizedBox(height: 4),
          ...items.map((item) => Text('- $item')),
        ],
      ),
    );
  }

  String _fileNameFromPath(String path) {
    final parts = path.split(RegExp(r'[\\/]'));
    return parts.isEmpty ? path : parts.last;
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
              child: _buildRecipeList(context, isMobile, isDesktop),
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
              Expanded(
                child: Text(
                  'Recipes',
                  style: isMobile
                      ? AppTypography.h2Mobile(context)
                      : AppTypography.h1Desktop(context),
                ),
              ),
              isMobile
                  ? IconButton(
                      onPressed: _isImporting ? null : _onImportJsonPressed,
                      tooltip: 'Import JSON/JSONL',
                      icon: _isImporting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.upload_file),
                    )
                  : FilledButton.icon(
                      onPressed: _isImporting ? null : _onImportJsonPressed,
                      icon: _isImporting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.upload_file),
                      label: Text(
                          _isImporting ? 'Importing...' : 'Import JSON/JSONL'),
                    ),
            ],
          ),
          const SizedBox(height: AppSpacing.base),
          SearchField(
            hintText: 'Search recipes...',
            onChanged: _onSearchChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(BuildContext context, bool isMobile) {
    return Consumer<TaxonomyProvider>(
      builder: (context, taxProvider, child) {
        final categoryNodes = taxProvider.allCategoriesFlat;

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
                // "All" category chip
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: AppTag(
                    label: 'All',
                    color: _selectedCategory == null
                        ? AppColors.skyBlue
                        : AppColors.lightGray,
                    onTap: () => _onCategoryChanged(null, null),
                  ),
                ),
                // Dynamic category chips from taxonomy
                ...categoryNodes.map((node) => Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: AppTag(
                        label: node.name,
                        color: _selectedCategoryId == node.id
                            ? AppColors.skyBlue
                            : AppColors.lightGray,
                        onTap: () => _onCategoryChanged(
                            node.name.toLowerCase(), node.id),
                      ),
                    )),
                const SizedBox(width: AppSpacing.base),
                // Difficulty chips
                ..._difficulties.map((difficulty) => Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: AppTag(
                        label: difficulty,
                        color: _selectedDifficulty == difficulty ||
                                (difficulty == 'All' &&
                                    _selectedDifficulty == null)
                            ? AppColors.sageGreen
                            : AppColors.lightGray,
                        onTap: () => _onDifficultyChanged(difficulty),
                      ),
                    )),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecipeList(BuildContext context, bool isMobile, bool isDesktop) {
    return Consumer<RecipeProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.skyBlue,
            ),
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
                  'Error loading recipes',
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
                  onPressed: () => provider.loadRecipes(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final recipes = provider.filteredRecipes;

        if (recipes.isEmpty) {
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
                  'No recipes found',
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

        // Desktop: Grid layout
        if (isDesktop) {
          return GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.lg),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: AppSpacing.lg,
              mainAxisSpacing: AppSpacing.lg,
              childAspectRatio: 0.85,
            ),
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              return RecipeCard(
                recipe: recipes[index],
                onTap: () => _navigateToDetail(recipes[index]),
              );
            },
          );
        }

        // Mobile/Tablet: List layout
        return ListView.separated(
          padding: EdgeInsets.all(isMobile ? AppSpacing.base : AppSpacing.lg),
          itemCount: recipes.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.base),
          itemBuilder: (context, index) {
            return RecipeCard(
              recipe: recipes[index],
              onTap: () => _navigateToDetail(recipes[index]),
            );
          },
        );
      },
    );
  }

  void _navigateToDetail(Recipe recipe) {
    context.push('/recipe-detail', extra: recipe);
  }
}
