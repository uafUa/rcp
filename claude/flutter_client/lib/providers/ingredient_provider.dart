import 'package:flutter/foundation.dart';
import '../models/ingredient.dart';
import '../models/baking_form.dart';
import '../models/measurement_unit.dart';
import '../services/recipe_service.dart';

/// Manages ingredient and baking form state.
class IngredientProvider extends ChangeNotifier {
  final RecipeService _recipeService;

  IngredientProvider(this._recipeService);

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  List<Ingredient> _ingredients = [];
  List<BakingForm> _bakingForms = [];
  List<MeasurementUnit> _measurementUnits = [];
  Ingredient? _selectedIngredient;
  BakingForm? _selectedBakingForm;
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _selectedCategory = 'all';
  List<int> _selectedIngredientTaxonomyIds = const [];

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------

  List<Ingredient> get ingredients => _ingredients;
  List<BakingForm> get bakingForms => _bakingForms;
  List<MeasurementUnit> get measurementUnits => _measurementUnits;
  Ingredient? get selectedIngredient => _selectedIngredient;
  BakingForm? get selectedBakingForm => _selectedBakingForm;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  List<int> get selectedIngredientTaxonomyIds => _selectedIngredientTaxonomyIds;

  /// Filtered ingredients based on current search and category.
  List<Ingredient> get filteredIngredients {
    var results = List<Ingredient>.from(_ingredients);

    if (_selectedCategory != 'all') {
      results = results
          .where((i) =>
              i.category.toLowerCase() == _selectedCategory.toLowerCase())
          .toList();
    }

    if (_selectedIngredientTaxonomyIds.isNotEmpty) {
      results = results.where((ingredient) {
        final taxonomyIds = ingredient.ingredientTaxonomies
            .map((t) => t.id)
            .whereType<int>()
            .toSet();
        return _selectedIngredientTaxonomyIds
            .any((selectedId) => taxonomyIds.contains(selectedId));
      }).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final lower = _searchQuery.toLowerCase();
      results =
          results.where((i) => i.name.toLowerCase().contains(lower)).toList();
    }

    return results;
  }

  /// All unique ingredient categories.
  List<String> get ingredientCategories {
    final cats = <String>{'all'};
    for (final ingredient in _ingredients) {
      cats.add(ingredient.category);
    }
    return cats.toList()..sort();
  }

  /// All unique baking form types.
  List<String> get formTypes {
    final types = <String>{};
    for (final form in _bakingForms) {
      types.add(form.type);
    }
    return types.toList()..sort();
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  /// Load all ingredients from the service.
  Future<void> loadIngredients() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _ingredients = await _recipeService.listIngredients();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Alias for loadIngredients to match page usage.
  Future<void> loadMasterIngredients() => loadIngredients();

  /// Load all baking forms from the service.
  Future<void> loadBakingForms() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _bakingForms = await _recipeService.listBakingForms();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Select an ingredient for detail view.
  void selectIngredient(Ingredient ingredient) {
    _selectedIngredient = ingredient;
    notifyListeners();
  }

  /// Clear selected ingredient.
  void clearSelectedIngredient() {
    _selectedIngredient = null;
    notifyListeners();
  }

  /// Select a baking form.
  void selectBakingForm(BakingForm form) {
    _selectedBakingForm = form;
    notifyListeners();
  }

  /// Clear selected baking form.
  void clearSelectedBakingForm() {
    _selectedBakingForm = null;
    notifyListeners();
  }

  /// Update search query.
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Update selected category filter.
  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  /// Update selected ingredient taxonomy filter IDs.
  void setSelectedIngredientTaxonomyIds(List<int> taxonomyIds) {
    _selectedIngredientTaxonomyIds = List<int>.from(taxonomyIds);
    notifyListeners();
  }

  /// Filter ingredients by search query and category.
  void filterIngredients({
    String? searchQuery,
    String? category,
    List<int>? taxonomyIds,
  }) {
    if (searchQuery != null) {
      _searchQuery = searchQuery;
    }
    if (category != null) {
      _selectedCategory = category.toLowerCase();
    }
    if (taxonomyIds != null) {
      _selectedIngredientTaxonomyIds = List<int>.from(taxonomyIds);
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Measurement Unit Actions
  // ---------------------------------------------------------------------------

  /// Load all measurement units from the service.
  Future<void> loadMeasurementUnits() async {
    try {
      _measurementUnits = await _recipeService.listMeasurementUnits();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Get measurement units filtered by physical entity.
  List<MeasurementUnit> unitsForEntity(PhysicalEntity entity) {
    return _measurementUnits.where((u) => u.physicalEntity == entity).toList();
  }

  /// All unique physical entities in the loaded units.
  List<PhysicalEntity> get physicalEntities {
    final entities = <PhysicalEntity>{};
    for (final unit in _measurementUnits) {
      entities.add(unit.physicalEntity);
    }
    return entities.toList()..sort((a, b) => a.name.compareTo(b.name));
  }

  /// Filtered measurement units based on current search query.
  List<MeasurementUnit> get filteredMeasurementUnits {
    if (_searchQuery.isEmpty) return _measurementUnits;
    final lower = _searchQuery.toLowerCase();
    return _measurementUnits
        .where((u) =>
            u.name.toLowerCase().contains(lower) ||
            u.abbreviation.toLowerCase().contains(lower))
        .toList();
  }

  Future<int> createMeasurementUnit(MeasurementUnit unit) async {
    final id = await _recipeService.createMeasurementUnit(unit);
    await loadMeasurementUnits();
    return id;
  }

  Future<bool> updateMeasurementUnit(MeasurementUnit unit) async {
    final success = await _recipeService.updateMeasurementUnit(unit);
    if (success) await loadMeasurementUnits();
    return success;
  }

  Future<bool> deleteMeasurementUnit(int id) async {
    final success = await _recipeService.deleteMeasurementUnit(id);
    if (success) await loadMeasurementUnits();
    return success;
  }

  /// Clear any error state.
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
