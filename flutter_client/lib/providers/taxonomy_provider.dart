import 'package:flutter/foundation.dart';
import '../models/taxonomy_node.dart';
import '../services/recipe_service.dart';

/// Manages taxonomy state (categories and tags) for the entire application.
class TaxonomyProvider extends ChangeNotifier {
  final RecipeService _recipeService;

  TaxonomyProvider(this._recipeService);

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  List<TaxonomyNode> _categoryTree = [];
  List<TaxonomyNode> _ingredientTree = [];
  List<TaxonomyNode> _tagTree = [];
  bool _isLoading = false;
  String? _error;

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------

  List<TaxonomyNode> get categoryTree => _categoryTree;
  List<TaxonomyNode> get ingredientTree => _ingredientTree;
  List<TaxonomyNode> get tagTree => _tagTree;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Flat list of all categories (root-level only).
  List<TaxonomyNode> get rootCategories => _categoryTree;

  /// Flat list of all tags (root-level only).
  List<TaxonomyNode> get rootTags => _tagTree;

  /// Flat list of all ingredient taxonomies (root-level only).
  List<TaxonomyNode> get rootIngredients => _ingredientTree;

  /// All categories flattened (including children) for selection.
  List<TaxonomyNode> get allCategoriesFlat => _flattenNodes(_categoryTree);

  /// All ingredient taxonomies flattened (including children) for selection.
  List<TaxonomyNode> get allIngredientsFlat => _flattenNodes(_ingredientTree);

  /// All tags flattened (including children) for selection.
  List<TaxonomyNode> get allTagsFlat => _flattenNodes(_tagTree);

  List<TaxonomyNode> _flattenNodes(List<TaxonomyNode> nodes) {
    final result = <TaxonomyNode>[];
    for (final node in nodes) {
      result.add(node);
      if (node.children.isNotEmpty) {
        result.addAll(_flattenNodes(node.children));
      }
    }
    return result;
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  /// Load both category and tag trees from the server.
  Future<void> loadAll() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _recipeService.listTaxonomies(
          taxonomyType: TaxonomyType.category,
          includeTree: true,
          includeCounts: true,
        ),
        _recipeService.listTaxonomies(
          taxonomyType: TaxonomyType.tag,
          includeTree: true,
          includeCounts: true,
        ),
        _recipeService.listTaxonomies(
          taxonomyType: TaxonomyType.ingredient,
          includeTree: true,
          includeCounts: true,
        ),
      ]);
      _categoryTree = results[0];
      _tagTree = results[1];
      _ingredientTree = results[2];
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Load only category tree.
  Future<void> loadCategories() async {
    try {
      _categoryTree = await _recipeService.listTaxonomies(
        taxonomyType: TaxonomyType.category,
        includeTree: true,
        includeCounts: true,
      );
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Load only tag tree.
  Future<void> loadTags() async {
    try {
      _tagTree = await _recipeService.listTaxonomies(
        taxonomyType: TaxonomyType.tag,
        includeTree: true,
        includeCounts: true,
      );
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Load only ingredient taxonomy tree.
  Future<void> loadIngredients() async {
    try {
      _ingredientTree = await _recipeService.listTaxonomies(
        taxonomyType: TaxonomyType.ingredient,
        includeTree: true,
        includeCounts: true,
      );
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Create a new taxonomy node and refresh the relevant tree.
  Future<int?> createNode(TaxonomyNode node) async {
    try {
      final id = await _recipeService.createTaxonomy(node);
      await _reloadForType(node.taxonomyType);
      return id;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Update an existing taxonomy node and refresh.
  Future<bool> updateNode(TaxonomyNode node) async {
    try {
      final success = await _recipeService.updateTaxonomy(node);
      if (success) {
        await _reloadForType(node.taxonomyType);
      }
      return success;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete a taxonomy node and refresh.
  Future<bool> deleteNode(
    int id,
    TaxonomyType type, {
    DeleteTaxonomyStrategy strategy = DeleteTaxonomyStrategy.reparent,
  }) async {
    try {
      final success =
          await _recipeService.deleteTaxonomy(id, strategy: strategy);
      if (success) {
        await _reloadForType(type);
      }
      return success;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Move a taxonomy node to a new parent and/or sort order.
  Future<bool> moveNode(int id, TaxonomyType type,
      {int? newParentId, int? newSortOrder}) async {
    try {
      final success = await _recipeService.moveTaxonomy(
        id,
        newParentId: newParentId,
        newSortOrder: newSortOrder,
      );
      if (success) {
        await _reloadForType(type);
      }
      return success;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> _reloadForType(TaxonomyType type) {
    switch (type) {
      case TaxonomyType.category:
        return loadCategories();
      case TaxonomyType.tag:
        return loadTags();
      case TaxonomyType.ingredient:
        return loadIngredients();
      case TaxonomyType.unspecified:
        return Future.value();
    }
  }
}
