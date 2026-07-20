import 'package:fixnum/fixnum.dart';
import 'dart:async';
import 'dart:typed_data';
import '../models/recipe.dart';
import '../models/ingredient.dart';
import '../models/baking_form.dart';
import '../models/measurement_unit.dart';
import '../models/taxonomy_node.dart';
import '../generated/recipe.pbgrpc.dart' as pb;
import '../generated/recipe.pb.dart' as pbmsg;
import '../generated/recipe.pbenum.dart' as pbenum;
import 'grpc_service.dart';
import 'proto_mappers.dart' as mappers;

/// Shopping list item that holds a recipe reference and quantity.
class ShoppingListItem {
  final String recipeId;
  final String recipeName;
  final int quantity;
  final String? targetFormId;
  final double scalingFactor;

  const ShoppingListItem({
    required this.recipeId,
    required this.recipeName,
    this.quantity = 1,
    this.targetFormId,
    this.scalingFactor = 1.0,
  });

  ShoppingListItem copyWith({
    String? recipeId,
    String? recipeName,
    int? quantity,
    String? targetFormId,
    double? scalingFactor,
  }) {
    return ShoppingListItem(
      recipeId: recipeId ?? this.recipeId,
      recipeName: recipeName ?? this.recipeName,
      quantity: quantity ?? this.quantity,
      targetFormId: targetFormId ?? this.targetFormId,
      scalingFactor: scalingFactor ?? this.scalingFactor,
    );
  }
}

/// Consolidated ingredient for shopping lists.
class ConsolidatedIngredient {
  final String name;
  final double totalQuantity;
  final String unit;
  final String category;
  final List<String> sourceRecipes;
  final int? unitId;
  final MeasurementUnit? measurementUnit;
  bool isChecked;

  ConsolidatedIngredient({
    required this.name,
    required this.totalQuantity,
    required this.unit,
    this.category = '',
    this.sourceRecipes = const [],
    this.isChecked = false,
    this.unitId,
    this.measurementUnit,
  });
}

/// Scaled recipe result from the scaling workspace.
class ScaledRecipeResult {
  final Recipe originalRecipe;
  final BakingForm? originalForm;
  final BakingForm? targetForm;
  final double scalingFactor;
  final List<RecipeIngredient> scaledIngredients;
  final int? adjustedBakeTimeMinutes;
  final int? adjustedTemperature;
  final List<String> warnings;

  const ScaledRecipeResult({
    required this.originalRecipe,
    this.originalForm,
    this.targetForm,
    required this.scalingFactor,
    required this.scaledIngredients,
    this.adjustedBakeTimeMinutes,
    this.adjustedTemperature,
    this.warnings = const [],
  });
}

/// Business logic layer that mediates between the UI (providers) and the
/// data source (gRPC server or local mock data).
///
/// When proto-generated client stubs are ready, the _useMockData flag can
/// be toggled to false and the gRPC calls will be executed instead.
class RecipeService {
  final GrpcService _grpcService;
  bool _useMockData = true;
  pb.RecipeServiceClient? _client;

  RecipeService(this._grpcService);

  /// Get or create the gRPC client stub (lazy init after connect).
  pb.RecipeServiceClient get _grpcClient {
    _client ??= pb.RecipeServiceClient(_grpcService.channel);
    return _client!;
  }

  /// Toggle between mock data and live gRPC calls.
  void setUseMockData(bool value) {
    _useMockData = value;
  }

  // ---------------------------------------------------------------------------
  // Recipe Operations
  // ---------------------------------------------------------------------------

  Future<List<Recipe>> listRecipes({int? limit, int? offset}) async {
    if (_useMockData) {
      return _applyPagination(mockRecipes, limit: limit, offset: offset);
    }

    final request = pbmsg.ListRecipesRequest();
    if (limit != null) request.limit = limit;
    if (offset != null) request.offset = offset;
    final response = await _grpcClient.listRecipes(request);
    if (response.hasError()) throw Exception(response.error);
    return response.recipes.recipes.map(mappers.recipeFromSummary).toList();
  }

  Future<Recipe?> getRecipe(String id) async {
    if (_useMockData) {
      try {
        return mockRecipes.firstWhere((r) => r.id == id);
      } catch (_) {
        return null;
      }
    }

    final request = pbmsg.GetRecipeRequest()..id = Int64(int.parse(id));
    final response = await _grpcClient.getRecipe(request);
    if (response.hasError()) return null;
    return mappers.recipeFromProto(response.recipe.recipe);
  }

  Future<int> createRecipe(pbmsg.Recipe recipe) async {
    if (_useMockData) {
      throw UnsupportedError(
          'Recipe import requires live gRPC mode (mock mode is enabled).');
    }

    final response = await _grpcClient.createRecipe(recipe);
    if (response.hasError()) throw Exception(response.error);
    return response.id.toInt();
  }

  Future<bool> updateRecipe(pbmsg.Recipe recipe) async {
    if (_useMockData) {
      throw UnsupportedError(
          'Recipe import requires live gRPC mode (mock mode is enabled).');
    }
    if (!recipe.hasId()) {
      throw ArgumentError('updateRecipe requires recipe.id.');
    }

    final response = await _grpcClient.updateRecipe(recipe);
    if (response.hasError()) throw Exception(response.error);
    return response.success;
  }

  Future<List<Recipe>> searchRecipes({
    String? query,
    List<String>? categories,
    List<String>? difficulties,
    List<String>? tags,
    List<int>? categoryIds,
    List<int>? tagIds,
  }) async {
    if (_useMockData) {
      var results = List<Recipe>.from(mockRecipes);

      if (query != null && query.isNotEmpty) {
        final lowerQuery = query.toLowerCase();
        results = results.where((r) {
          return r.title.toLowerCase().contains(lowerQuery) ||
              r.description.toLowerCase().contains(lowerQuery) ||
              r.tags.any((t) => t.toLowerCase().contains(lowerQuery));
        }).toList();
      }

      if (categories != null && categories.isNotEmpty) {
        if (!categories.contains('all')) {
          results = results
              .where((r) => categories.contains(r.category.toLowerCase()))
              .toList();
        }
      }

      if (difficulties != null && difficulties.isNotEmpty) {
        results =
            results.where((r) => difficulties.contains(r.difficulty)).toList();
      }

      if (tags != null && tags.isNotEmpty) {
        results =
            results.where((r) => r.tags.any((t) => tags.contains(t))).toList();
      }

      return results;
    }

    final request = pbmsg.SearchRequest();
    if (query != null) request.textQuery = query;
    if (categories != null) request.categories.addAll(categories);
    if (difficulties != null) request.difficultyLevels.addAll(difficulties);
    if (tags != null) request.tags.addAll(tags);
    if (categoryIds != null) {
      request.categoryIds.addAll(categoryIds.map((id) => Int64(id)));
    }
    if (tagIds != null) {
      request.tagIds.addAll(tagIds.map((id) => Int64(id)));
    }
    final response = await _grpcClient.searchRecipes(request);
    if (response.hasError()) throw Exception(response.error);
    return response.results.recipes
        .map((r) => mappers.recipeFromSummary(r.recipe))
        .toList();
  }

  // ---------------------------------------------------------------------------
  // Ingredient Operations
  // ---------------------------------------------------------------------------

  Future<List<Ingredient>> listIngredients({
    String? category,
    String? search,
    List<int>? taxonomyIds,
  }) async {
    if (_useMockData) {
      var results = List<Ingredient>.from(mockIngredients);

      if (category != null && category.isNotEmpty && category != 'all') {
        results = results
            .where((i) => i.category.toLowerCase() == category.toLowerCase())
            .toList();
      }

      if (search != null && search.isNotEmpty) {
        final lowerSearch = search.toLowerCase();
        results = results
            .where((i) => i.name.toLowerCase().contains(lowerSearch))
            .toList();
      }

      return results;
    }

    final request = pbmsg.ListMasterIngredientsRequest();
    if (category != null) request.category = category;
    if (search != null) request.searchQuery = search;
    if (taxonomyIds != null) {
      request.taxonomyIds.addAll(taxonomyIds.map(Int64.new));
    }
    final response = await _grpcClient.listMasterIngredients(request);
    if (response.hasError()) throw Exception(response.error);
    return response.ingredients.ingredients
        .map(mappers.ingredientFromProto)
        .toList();
  }

  Future<Ingredient?> getIngredient(String id) async {
    if (_useMockData) {
      try {
        return mockIngredients.firstWhere((i) => i.id == id);
      } catch (_) {
        return null;
      }
    }

    final request = pbmsg.GetMasterIngredientRequest()
      ..id = Int64(int.parse(id));
    final response = await _grpcClient.getMasterIngredient(request);
    if (response.hasError()) return null;
    return mappers.ingredientFromProto(response.ingredient);
  }

  Future<int> createMasterIngredient(pbmsg.MasterIngredient ingredient) async {
    if (_useMockData) {
      throw UnsupportedError(
          'Recipe import requires live gRPC mode (mock mode is enabled).');
    }

    final response = await _grpcClient.createMasterIngredient(ingredient);
    if (response.hasError()) throw Exception(response.error);
    return response.id.toInt();
  }

  Future<bool> updateMasterIngredient(pbmsg.MasterIngredient ingredient) async {
    if (_useMockData) {
      throw UnsupportedError(
          'Recipe import requires live gRPC mode (mock mode is enabled).');
    }

    final response = await _grpcClient.updateMasterIngredient(ingredient);
    if (response.hasError()) throw Exception(response.error);
    return response.success;
  }

  Future<pbmsg.RecipePhoto> uploadPhoto({
    required int recipeId,
    required String originalFilename,
    required List<int> bytes,
    String? description,
    int chunkSize = 64 * 1024,
  }) async {
    if (_useMockData) {
      throw UnsupportedError(
          'Photo upload requires live gRPC mode (mock mode is enabled).');
    }
    if (bytes.isEmpty) {
      throw ArgumentError('Photo upload bytes are empty.');
    }
    if (chunkSize <= 0) {
      throw ArgumentError('chunkSize must be > 0.');
    }

    Stream<pbmsg.PhotoUploadChunk> chunkStream() async* {
      final totalChunks = (bytes.length + chunkSize - 1) ~/ chunkSize;
      for (var i = 0; i < totalChunks; i++) {
        final start = i * chunkSize;
        final end = (start + chunkSize > bytes.length)
            ? bytes.length
            : start + chunkSize;
        final data = bytes.sublist(start, end);
        final chunk = pbmsg.PhotoUploadChunk()
          ..recipeId = Int64(recipeId)
          ..originalFilename = originalFilename
          ..chunkData = data
          ..chunkIndex = i
          ..isFinalChunk = (i == totalChunks - 1);
        if (description != null && description.isNotEmpty) {
          chunk.description = description;
        }
        yield chunk;
      }
    }

    final response = await _grpcClient.uploadPhoto(chunkStream());
    if (response.hasError()) throw Exception(response.error);
    if (!response.hasPhoto()) {
      throw Exception('Upload photo failed: missing photo payload.');
    }
    return response.photo;
  }

  Future<bool> setPrimaryPhoto({
    required int recipeId,
    required int photoId,
  }) async {
    if (_useMockData) {
      throw UnsupportedError(
          'Setting primary photo requires live gRPC mode (mock mode is enabled).');
    }

    final request = pbmsg.SetPrimaryPhotoRequest()
      ..recipeId = Int64(recipeId)
      ..photoId = Int64(photoId);
    final response = await _grpcClient.setPrimaryPhoto(request);
    if (response.hasError()) throw Exception(response.error);
    return response.success;
  }

  Future<Uint8List?> getPhotoBytes({
    required int photoId,
    bool thumbnail = true,
  }) async {
    if (_useMockData) return null;

    final request = pbmsg.GetPhotoRequest()
      ..photoId = Int64(photoId)
      ..thumbnail = thumbnail;
    final stream = _grpcClient.getPhoto(request);

    final chunks = <int>[];
    await for (final piece in stream) {
      chunks.addAll(piece.chunkData);
    }
    if (chunks.isEmpty) return null;
    return Uint8List.fromList(chunks);
  }

  Future<List<pbmsg.RecipePhoto>> listRecipePhotos({
    required int recipeId,
  }) async {
    if (_useMockData) return const [];

    final request = pbmsg.GetRecipeRequest()..id = Int64(recipeId);
    final response = await _grpcClient.getRecipe(request);
    if (response.hasError()) throw Exception(response.error);
    if (!response.hasRecipe()) return const [];
    return response.recipe.photos.toList(growable: false);
  }

  Future<bool> deletePhoto({
    required int photoId,
  }) async {
    if (_useMockData) {
      throw UnsupportedError(
          'Deleting photos requires live gRPC mode (mock mode is enabled).');
    }

    final request = pbmsg.DeletePhotoRequest()..photoId = Int64(photoId);
    final response = await _grpcClient.deletePhoto(request);
    if (response.hasError()) throw Exception(response.error);
    return response.success;
  }

  // ---------------------------------------------------------------------------
  // Baking Form Operations
  // ---------------------------------------------------------------------------

  Future<List<BakingForm>> listBakingForms({bool? standardOnly}) async {
    if (_useMockData) {
      if (standardOnly == true) {
        return mockBakingForms.where((f) => f.isStandard).toList();
      }
      return List<BakingForm>.from(mockBakingForms);
    }

    final request = pbmsg.ListBakingFormsRequest();
    if (standardOnly != null) request.standardOnly = standardOnly;
    final response = await _grpcClient.listBakingForms(request);
    if (response.hasError()) throw Exception(response.error);
    return response.forms.forms.map(mappers.bakingFormFromProto).toList();
  }

  Future<BakingForm?> getBakingForm(String id) async {
    if (_useMockData) {
      try {
        return mockBakingForms.firstWhere((f) => f.id == id);
      } catch (_) {
        return null;
      }
    }

    final request = pbmsg.GetBakingFormRequest()..id = Int64(int.parse(id));
    final response = await _grpcClient.getBakingForm(request);
    if (response.hasError()) return null;
    return mappers.bakingFormFromProto(response.form);
  }

  // ---------------------------------------------------------------------------
  // Measurement Unit Operations
  // ---------------------------------------------------------------------------

  List<MeasurementUnit>? _muCache;

  Future<List<MeasurementUnit>> listMeasurementUnits(
      {PhysicalEntity? filter}) async {
    if (_useMockData) {
      _muCache ??= List.from(mockMeasurementUnits);
      if (filter != null) {
        return _muCache!.where((u) => u.physicalEntity == filter).toList();
      }
      return List.from(_muCache!);
    }
    final request = pbmsg.ListMeasurementUnitsRequest();
    if (filter != null) {
      request.physicalEntity = mappers.physicalEntityToProto(filter);
    }
    final response = await _grpcClient.listMeasurementUnits(request);
    if (response.hasError()) throw Exception(response.error);
    final units =
        response.units.units.map(mappers.measurementUnitFromProto).toList();
    _muCache = List.from(units);
    return units;
  }

  Future<MeasurementUnit?> getMeasurementUnit(int id) async {
    if (_useMockData) {
      _muCache ??= List.from(mockMeasurementUnits);
      try {
        return _muCache!.firstWhere((u) => u.id == id);
      } catch (_) {
        return null;
      }
    }
    final request = pbmsg.GetMeasurementUnitRequest()..id = Int64(id);
    final response = await _grpcClient.getMeasurementUnit(request);
    if (response.hasError()) return null;
    return mappers.measurementUnitFromProto(response.unit);
  }

  Future<int> createMeasurementUnit(MeasurementUnit unit) async {
    if (_useMockData) {
      _muCache ??= List.from(mockMeasurementUnits);
      final nextId = (_muCache!
              .map((u) => u.id ?? 0)
              .fold<int>(0, (a, b) => a > b ? a : b)) +
          1;
      _muCache!.add(unit.copyWith(id: nextId));
      return nextId;
    }
    final proto = mappers.measurementUnitToProto(unit);
    final response = await _grpcClient.createMeasurementUnit(proto);
    if (response.hasError()) throw Exception(response.error);
    return response.id.toInt();
  }

  Future<bool> updateMeasurementUnit(MeasurementUnit unit) async {
    if (_useMockData) {
      _muCache ??= List.from(mockMeasurementUnits);
      final idx = _muCache!.indexWhere((u) => u.id == unit.id);
      if (idx == -1) return false;
      _muCache![idx] = unit;
      return true;
    }
    final proto = mappers.measurementUnitToProto(unit);
    final response = await _grpcClient.updateMeasurementUnit(proto);
    if (response.hasError()) throw Exception(response.error);
    return response.success;
  }

  Future<bool> deleteMeasurementUnit(int id) async {
    if (_useMockData) {
      _muCache ??= List.from(mockMeasurementUnits);
      _muCache!.removeWhere((u) => u.id == id);
      return true;
    }
    final request = pbmsg.DeleteMeasurementUnitRequest()..id = Int64(id);
    final response = await _grpcClient.deleteMeasurementUnit(request);
    if (response.hasError()) throw Exception(response.error);
    return response.success;
  }

  /// Convert an amount between two measurement units (local computation).
  double convertUnit(double amount, MeasurementUnit from, MeasurementUnit to) {
    return from.convertTo(amount, to);
  }

  /// Look up a measurement unit by abbreviation from the cache.
  MeasurementUnit? resolveUnit(String abbreviation) {
    _muCache ??= List.from(mockMeasurementUnits);
    try {
      return _muCache!.firstWhere((u) => u.abbreviation == abbreviation);
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Taxonomy Operations
  // ---------------------------------------------------------------------------

  Future<List<TaxonomyNode>> listTaxonomies({
    required TaxonomyType taxonomyType,
    int? parentId,
    bool includeTree = false,
    bool includeCounts = false,
  }) async {
    if (_useMockData) return [];

    final request = pbmsg.ListTaxonomiesRequest()
      ..taxonomyType = _taxonomyTypeToProto(taxonomyType)
      ..includeTree = includeTree
      ..includeCounts = includeCounts;
    if (parentId != null) request.parentId = Int64(parentId);
    final response = await _grpcClient.listTaxonomies(request);
    if (response.hasError()) throw Exception(response.error);
    return response.taxonomies.nodes
        .map(mappers.taxonomyNodeFromProto)
        .toList();
  }

  Future<TaxonomyNode?> getTaxonomy(
    int id, {
    bool includeAncestors = false,
    bool includeChildren = false,
  }) async {
    if (_useMockData) return null;

    final request = pbmsg.GetTaxonomyRequest()
      ..id = Int64(id)
      ..includeAncestors = includeAncestors
      ..includeChildren = includeChildren;
    final response = await _grpcClient.getTaxonomy(request);
    if (response.hasError()) return null;
    return mappers.taxonomyNodeFromProto(response.taxonomy);
  }

  Future<int> createTaxonomy(TaxonomyNode node) async {
    if (_useMockData) return -1;

    final request = pbmsg.CreateTaxonomyRequest()
      ..taxonomy = mappers.taxonomyNodeToProto(node);
    final response = await _grpcClient.createTaxonomy(request);
    if (response.hasError()) throw Exception(response.error);
    return response.id.toInt();
  }

  Future<bool> updateTaxonomy(TaxonomyNode node) async {
    if (_useMockData) return false;

    final request = pbmsg.UpdateTaxonomyRequest()
      ..taxonomy = mappers.taxonomyNodeToProto(node);
    final response = await _grpcClient.updateTaxonomy(request);
    if (response.hasError()) throw Exception(response.error);
    return response.success;
  }

  Future<bool> deleteTaxonomy(
    int id, {
    DeleteTaxonomyStrategy strategy = DeleteTaxonomyStrategy.reparent,
  }) async {
    if (_useMockData) return false;

    final request = pbmsg.DeleteTaxonomyRequest()
      ..id = Int64(id)
      ..strategy = mappers.deleteTaxonomyStrategyToProto(strategy);
    final response = await _grpcClient.deleteTaxonomy(request);
    if (response.hasError()) throw Exception(response.error);
    return response.success;
  }

  Future<bool> moveTaxonomy(int id,
      {int? newParentId, int? newSortOrder}) async {
    if (_useMockData) return false;

    final request = pbmsg.MoveTaxonomyRequest()..id = Int64(id);
    if (newParentId != null) request.newParentId = Int64(newParentId);
    if (newSortOrder != null) request.newSortOrder = newSortOrder;
    final response = await _grpcClient.moveTaxonomy(request);
    if (response.hasError()) throw Exception(response.error);
    return response.success;
  }

  pbenum.TaxonomyType _taxonomyTypeToProto(TaxonomyType tt) {
    switch (tt) {
      case TaxonomyType.category:
        return pbenum.TaxonomyType.TAXONOMY_TYPE_CATEGORY;
      case TaxonomyType.ingredient:
        return pbenum.TaxonomyType.TAXONOMY_TYPE_INGREDIENT;
      case TaxonomyType.tag:
        return pbenum.TaxonomyType.TAXONOMY_TYPE_TAG;
      case TaxonomyType.unspecified:
        return pbenum.TaxonomyType.TAXONOMY_TYPE_UNSPECIFIED;
    }
  }

  // ---------------------------------------------------------------------------
  // Scaling Operations
  // ---------------------------------------------------------------------------

  Future<ScaledRecipeResult> scaleRecipe({
    required String recipeId,
    required String targetFormId,
    double? customScalingFactor,
  }) async {
    if (_useMockData) {
      final recipe = mockRecipes.firstWhere((r) => r.id == recipeId);
      final targetForm =
          mockBakingForms.firstWhere((f) => f.id == targetFormId);

      // Simple volume-based scaling (the Rust server does this more precisely)
      final double factor;
      if (customScalingFactor != null) {
        factor = customScalingFactor;
      } else {
        // Assume a default original form volume; real implementation reads from recipe
        const defaultOriginalVolume = 2200; // 20cm round
        factor = targetForm.volumeML / defaultOriginalVolume;
      }

      final scaledIngredients =
          recipe.ingredients.map((i) => i.scaled(factor)).toList();

      final warnings = <String>[];
      if (factor > 2.0) {
        warnings.add(
            'Scaling factor is greater than 2x. Results may need manual adjustment.');
      }
      if (factor < 0.5) {
        warnings.add(
            'Scaling factor is less than 0.5x. Bake time should be reduced significantly.');
      }

      return ScaledRecipeResult(
        originalRecipe: recipe,
        targetForm: targetForm,
        scalingFactor: factor,
        scaledIngredients: scaledIngredients,
        adjustedBakeTimeMinutes: recipe.bakeTimeMinutes != null
            ? (recipe.bakeTimeMinutes! * (factor > 1 ? 1.1 : 0.9)).round()
            : null,
        adjustedTemperature: recipe.bakeTemperature,
        warnings: warnings,
      );
    }

    final request = pbmsg.ScaleRecipeRequest()
      ..recipeId = Int64(int.parse(recipeId))
      ..targetFormId = Int64(int.parse(targetFormId));
    if (customScalingFactor != null) {
      request.customScalingFactor = customScalingFactor;
    }
    final response = await _grpcClient.scaleRecipe(request);
    if (response.hasError()) throw Exception(response.error);
    final scaled = response.scaledRecipe;
    final originalRecipe = mappers.recipeFromProto(scaled.originalRecipe);
    final scaledIngredients = scaled.scaledIngredientSets
        .expand((set) => set.ingredients)
        .map(mappers.recipeIngredientFromProto)
        .toList();
    return ScaledRecipeResult(
      originalRecipe: originalRecipe,
      originalForm: scaled.hasOriginalForm()
          ? mappers.bakingFormFromProto(scaled.originalForm)
          : null,
      targetForm: scaled.hasTargetForm()
          ? mappers.bakingFormFromProto(scaled.targetForm)
          : null,
      scalingFactor: scaled.scalingFactor,
      scaledIngredients: scaledIngredients,
      adjustedBakeTimeMinutes: scaled.hasBakingAdjustments() &&
              scaled.bakingAdjustments.hasAdjustedBakeTimeMinutes()
          ? scaled.bakingAdjustments.adjustedBakeTimeMinutes
          : null,
      adjustedTemperature: scaled.hasBakingAdjustments() &&
              scaled.bakingAdjustments.hasAdjustedTemperature()
          ? scaled.bakingAdjustments.adjustedTemperature
          : null,
      warnings: scaled.warnings.toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // Shopping List Operations
  // ---------------------------------------------------------------------------

  Future<List<ConsolidatedIngredient>> generateShoppingList(
    List<ShoppingListItem> items,
  ) async {
    if (_useMockData) {
      final consolidated = <String, ConsolidatedIngredient>{};

      for (final item in items) {
        Recipe? recipe;
        try {
          recipe = mockRecipes.firstWhere((r) => r.id == item.recipeId);
        } catch (_) {
          continue;
        }

        final scaling = item.scalingFactor * item.quantity;
        final seenIds = <String>{item.recipeId};
        _expandIngredients(
          recipe.ingredients,
          scaling,
          recipe.title,
          consolidated,
          seenIds,
          0,
        );
      }

      return consolidated.values.toList()
        ..sort((a, b) => a.name.compareTo(b.name));
    }

    final request = pbmsg.ShoppingListRequest();
    for (final item in items) {
      final protoItem = pbmsg.ShoppingListRecipeItem()
        ..recipeId = Int64(int.parse(item.recipeId))
        ..quantity = item.quantity;
      if (item.targetFormId != null) {
        protoItem.targetFormId = Int64(int.parse(item.targetFormId!));
      }
      request.recipes.add(protoItem);
    }
    final response = await _grpcClient.generateShoppingList(request);
    if (response.hasError()) throw Exception(response.error);
    return response.shoppingList.consolidatedIngredients.map((ci) {
      return ConsolidatedIngredient(
        name: ci.name,
        totalQuantity: ci.totalQuantity,
        unit: ci.unit,
        category: ci.category,
        sourceRecipes: ci.sourceRecipes.toList(),
        isChecked: ci.isChecked,
        unitId: ci.hasUnitId() ? ci.unitId.toInt() : null,
        measurementUnit: ci.hasMeasurementUnit()
            ? mappers.measurementUnitFromProto(ci.measurementUnit)
            : null,
      );
    }).toList();
  }

  /// Recursively expand ingredients, rolling up sub-recipes.
  void _expandIngredients(
    List<RecipeIngredient> ingredients,
    double scaling,
    String sourceName,
    Map<String, ConsolidatedIngredient> consolidated,
    Set<String> seenIds,
    int depth,
  ) {
    if (depth > 10) return;

    for (final ingredient in ingredients) {
      if (ingredient.isSubRecipe && ingredient.subRecipeId != null) {
        final subId = ingredient.subRecipeId!;
        if (seenIds.contains(subId)) continue; // circular reference guard
        seenIds.add(subId);

        Recipe? subRecipe;
        try {
          subRecipe = mockRecipes.firstWhere((r) => r.id == subId);
        } catch (_) {
          seenIds.remove(subId);
          continue;
        }

        final subServings = (subRecipe.servings ?? 1).toDouble();
        final subScaling = scaling *
            ingredient.quantity /
            subServings.clamp(1, double.infinity);
        final chain = '$sourceName > ${subRecipe.title}';

        _expandIngredients(
          subRecipe.ingredients,
          subScaling,
          chain,
          consolidated,
          seenIds,
          depth + 1,
        );
        seenIds.remove(subId);
      } else {
        final amount = ingredient.amount is num
            ? (ingredient.amount as num).toDouble()
            : double.tryParse(ingredient.amount.toString()) ?? 0;
        final scaledAmount = amount * scaling;

        final key = '${ingredient.name.toLowerCase()}_${ingredient.unit}';

        if (consolidated.containsKey(key)) {
          final existing = consolidated[key]!;
          final sources = List<String>.from(existing.sourceRecipes);
          if (!sources.contains(sourceName)) sources.add(sourceName);
          consolidated[key] = ConsolidatedIngredient(
            name: existing.name,
            totalQuantity: existing.totalQuantity + scaledAmount,
            unit: existing.unit,
            category: existing.category,
            sourceRecipes: sources,
            unitId: existing.unitId,
            measurementUnit: existing.measurementUnit,
          );
        } else {
          consolidated[key] = ConsolidatedIngredient(
            name: ingredient.name,
            totalQuantity: scaledAmount,
            unit: ingredient.unit,
            sourceRecipes: [sourceName],
            unitId: ingredient.unitId,
            measurementUnit: ingredient.measurementUnit,
          );
        }
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  List<T> _applyPagination<T>(
    List<T> items, {
    int? limit,
    int? offset,
  }) {
    final start = offset ?? 0;
    final end = limit != null ? start + limit : items.length;
    if (start >= items.length) return [];
    return items.sublist(start, end.clamp(0, items.length));
  }
}
