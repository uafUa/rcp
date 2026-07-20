import 'package:flutter/foundation.dart';
import '../models/recipe.dart';
import '../services/recipe_service.dart';

/// Manages the shopping list state, including adding/removing recipes,
/// adjusting quantities, and generating consolidated ingredient lists.
class ShoppingListProvider extends ChangeNotifier {
  final RecipeService _recipeService;

  ShoppingListProvider(this._recipeService);

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  final List<ShoppingListItem> _items = [];
  List<ConsolidatedIngredient> _consolidatedIngredients = [];
  bool _isLoading = false;
  String? _error;
  String _listName = 'My Shopping List';

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------

  List<ShoppingListItem> get items => List.unmodifiable(_items);
  List<ConsolidatedIngredient> get consolidatedIngredients =>
      _consolidatedIngredients;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get listName => _listName;
  int get totalItems => _items.length;
  int get checkedCount =>
      _consolidatedIngredients.where((i) => i.isChecked).length;

  /// Shopping list organized by category (for UI display).
  Map<String, List<String>>? get shoppingList {
    if (_consolidatedIngredients.isEmpty) return null;

    final Map<String, List<String>> result = {};
    for (final ingredient in _consolidatedIngredients) {
      final category = ingredient.category.isEmpty ? 'Other' : ingredient.category;
      if (!result.containsKey(category)) {
        result[category] = [];
      }
      result[category]!.add(
        '${ingredient.totalQuantity.toStringAsFixed(1)} ${ingredient.unit} ${ingredient.name}',
      );
    }
    return result;
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  /// Add a recipe to the shopping list.
  void addRecipe({
    required String recipeId,
    required String recipeName,
    int quantity = 1,
    String? targetFormId,
    double scalingFactor = 1.0,
  }) {
    // Check if recipe already exists in the list
    final existingIndex = _items.indexWhere((i) => i.recipeId == recipeId);
    if (existingIndex >= 0) {
      // Increment quantity
      final existing = _items[existingIndex];
      _items[existingIndex] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      _items.add(ShoppingListItem(
        recipeId: recipeId,
        recipeName: recipeName,
        quantity: quantity,
        targetFormId: targetFormId,
        scalingFactor: scalingFactor,
      ));
    }
    notifyListeners();
  }

  /// Remove a recipe from the shopping list.
  void removeRecipe(String recipeId) {
    _items.removeWhere((i) => i.recipeId == recipeId);
    notifyListeners();
  }

  /// Update the quantity for a recipe in the list.
  void updateQuantity(String recipeId, int quantity) {
    final index = _items.indexWhere((i) => i.recipeId == recipeId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index] = _items[index].copyWith(quantity: quantity);
      }
      notifyListeners();
    }
  }

  /// Update the scaling factor for a recipe in the list.
  void updateScalingFactor(String recipeId, double factor) {
    final index = _items.indexWhere((i) => i.recipeId == recipeId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(scalingFactor: factor);
      notifyListeners();
    }
  }

  /// Generate the consolidated shopping list from all items.
  Future<void> generateList() async {
    if (_items.isEmpty) {
      _consolidatedIngredients = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _consolidatedIngredients =
          await _recipeService.generateShoppingList(_items);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Generate shopping list from a list of recipes (convenience method for UI).
  Future<void> generateShoppingList(List<Recipe> recipes) async {
    // Clear existing items
    _items.clear();

    // Add each recipe to the list
    for (final recipe in recipes) {
      _items.add(ShoppingListItem(
        recipeId: recipe.id,
        recipeName: recipe.title,
        quantity: 1,
        scalingFactor: 1.0,
      ));
    }

    // Generate the consolidated list
    await generateList();
  }

  /// Toggle the checked state of a consolidated ingredient.
  void toggleIngredientChecked(int index) {
    if (index >= 0 && index < _consolidatedIngredients.length) {
      _consolidatedIngredients[index].isChecked =
          !_consolidatedIngredients[index].isChecked;
      notifyListeners();
    }
  }

  /// Check all ingredients.
  void checkAll() {
    for (final ingredient in _consolidatedIngredients) {
      ingredient.isChecked = true;
    }
    notifyListeners();
  }

  /// Uncheck all ingredients.
  void uncheckAll() {
    for (final ingredient in _consolidatedIngredients) {
      ingredient.isChecked = false;
    }
    notifyListeners();
  }

  /// Update the list name.
  void setListName(String name) {
    _listName = name;
    notifyListeners();
  }

  /// Clear the entire shopping list.
  void clearList() {
    _items.clear();
    _consolidatedIngredients.clear();
    notifyListeners();
  }

  /// Clear any error state.
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
