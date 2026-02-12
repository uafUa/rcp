import 'package:flutter/foundation.dart';
import '../models/recipe.dart';
import '../services/recipe_import_service.dart';
import '../services/recipe_service.dart';

/// Manages recipe state for the entire application.
class RecipeProvider extends ChangeNotifier {
  final RecipeService _recipeService;
  final RecipeImportService _importService;

  RecipeProvider(this._recipeService)
      : _importService = RecipeImportService(_recipeService);

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  List<Recipe> _recipes = [];
  Recipe? _selectedRecipe;
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _selectedCategory = 'all';
  String _selectedDifficulty = 'all';
  ScaledRecipeResult? _scaledResult;
  final Map<String, Uint8List?> _photoCache = {};

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------

  List<Recipe> get recipes => _recipes;
  Recipe? get selectedRecipe => _selectedRecipe;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  ScaledRecipeResult? get scaledResult => _scaledResult;

  /// Filtered recipes based on current search query, category, and difficulty.
  List<Recipe> get filteredRecipes {
    var results = List<Recipe>.from(_recipes);

    if (_selectedCategory != 'all') {
      results = results
          .where((r) => r.category.toLowerCase().contains(_selectedCategory))
          .toList();
    }

    if (_selectedDifficulty != 'all') {
      results = results
          .where((r) => r.difficulty.toLowerCase() == _selectedDifficulty)
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      final lower = _searchQuery.toLowerCase();
      results = results.where((r) {
        return r.title.toLowerCase().contains(lower) ||
            r.description.toLowerCase().contains(lower) ||
            r.tags.any((t) => t.toLowerCase().contains(lower));
      }).toList();
    }

    return results;
  }

  /// All unique categories across loaded recipes.
  List<String> get categories {
    final cats = <String>{'all'};
    for (final recipe in _recipes) {
      cats.add(recipe.category.toLowerCase());
    }
    return cats.toList()..sort();
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  /// Load all recipes from the service.
  Future<void> loadRecipes() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _recipes = await _recipeService.listRecipes();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Load a single recipe by ID.
  Future<void> selectRecipe(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedRecipe = await _recipeService.getRecipe(id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Fetch a single recipe by ID without mutating provider state.
  ///
  /// Useful for screens that need local detail loading and should not
  /// overwrite shared `selectedRecipe` state.
  Future<Recipe?> fetchRecipe(String id) {
    return _recipeService.getRecipe(id);
  }

  Future<Uint8List?> fetchPhotoBytes(
    int photoId, {
    bool thumbnail = true,
  }) async {
    final key = '$photoId:${thumbnail ? 'thumb' : 'full'}';
    if (_photoCache.containsKey(key)) {
      return _photoCache[key];
    }
    try {
      final bytes = await _recipeService.getPhotoBytes(
        photoId: photoId,
        thumbnail: thumbnail,
      );
      _photoCache[key] = bytes;
      return bytes;
    } catch (_) {
      _photoCache[key] = null;
      return null;
    }
  }

  /// Analyze a JSON import file and return a dry-run preview.
  Future<RecipeImportPreview> previewRecipeImport(String filePath) {
    return _importService.previewJsonFile(filePath);
  }

  /// Import recipe data from JSON/JSONL.
  Future<RecipeImportResult> importRecipeFromJson(
    String filePath, {
    Map<String, RecipeConflictResolution> conflictResolutions = const {},
    ImportUpdateMediaPolicy updateMediaPolicy = ImportUpdateMediaPolicy.skip,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _importService.importJsonFile(
        filePath,
        conflictResolutions: conflictResolutions,
        updateMediaPolicy: updateMediaPolicy,
      );
      if (result.success) {
        _recipes = await _recipeService.listRecipes();
      } else {
        _error = result.message;
      }
      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return RecipeImportResult.failure(
        message: e.toString(),
        preview: RecipeImportPreview(
          filePath: filePath,
          recipeName: '',
          ingredientSetCount: 0,
          ingredientCount: 0,
          instructionCount: 0,
          canImport: false,
        ),
      );
    }
  }

  /// Clear the currently selected recipe.
  void clearSelectedRecipe() {
    _selectedRecipe = null;
    notifyListeners();
  }

  /// Update the search query and notify listeners.
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Update the selected category filter.
  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  /// Filter recipes by search query, category, and difficulty.
  void filterRecipes({
    String? searchQuery,
    String? category,
    String? difficulty,
  }) {
    _searchQuery = searchQuery ?? '';
    _selectedCategory = category?.toLowerCase() ?? 'all';
    _selectedDifficulty = difficulty?.toLowerCase() ?? 'all';
    notifyListeners();
  }

  /// Scale a recipe to a target baking form.
  Future<void> scaleRecipe({
    required String recipeId,
    required String targetFormId,
    double? customScalingFactor,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _scaledResult = await _recipeService.scaleRecipe(
        recipeId: recipeId,
        targetFormId: targetFormId,
        customScalingFactor: customScalingFactor,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Clear the scaling result.
  void clearScaledResult() {
    _scaledResult = null;
    notifyListeners();
  }

  /// Clear any error state.
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
