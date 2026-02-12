import 'dart:convert';
import 'dart:io';

import 'package:fixnum/fixnum.dart';

import '../generated/recipe.pb.dart' as pbmsg;
import '../generated/recipe.pbenum.dart' as pbenum;
import '../models/measurement_unit.dart';
import '../models/taxonomy_node.dart';
import 'recipe_service.dart';

class RecipeImportPreview {
  final String filePath;
  final String recipeName;
  final int ingredientSetCount;
  final int ingredientCount;
  final int instructionCount;
  final int mediaCount;
  final List<String> categoriesToCreate;
  final List<String> tagsToCreate;
  final List<String> ingredientTaxonomiesToCreate;
  final List<String> masterIngredientsToCreate;
  final List<String> normalizedUnits;
  final List<String> unresolvedUnits;
  final List<String> warnings;
  final bool canImport;

  const RecipeImportPreview({
    required this.filePath,
    required this.recipeName,
    required this.ingredientSetCount,
    required this.ingredientCount,
    required this.instructionCount,
    this.mediaCount = 0,
    this.categoriesToCreate = const [],
    this.tagsToCreate = const [],
    this.ingredientTaxonomiesToCreate = const [],
    this.masterIngredientsToCreate = const [],
    this.normalizedUnits = const [],
    this.unresolvedUnits = const [],
    this.warnings = const [],
    this.canImport = true,
  });
}

class RecipeImportResult {
  final bool success;
  final String message;
  final int? recipeId;
  final RecipeImportPreview preview;
  final List<String> createdCategories;
  final List<String> createdTags;
  final List<String> createdIngredientTaxonomies;
  final List<String> createdMasterIngredients;
  final int uploadedPhotoCount;
  final List<String> mediaWarnings;

  const RecipeImportResult({
    required this.success,
    required this.message,
    required this.preview,
    this.recipeId,
    this.createdCategories = const [],
    this.createdTags = const [],
    this.createdIngredientTaxonomies = const [],
    this.createdMasterIngredients = const [],
    this.uploadedPhotoCount = 0,
    this.mediaWarnings = const [],
  });

  factory RecipeImportResult.failure({
    required String message,
    required RecipeImportPreview preview,
  }) {
    return RecipeImportResult(
      success: false,
      message: message,
      preview: preview,
    );
  }
}

class RecipeImportService {
  final RecipeService _recipeService;

  RecipeImportService(this._recipeService);

  Future<RecipeImportPreview> previewJsonFile(String filePath) async {
    final parsed = await _loadImportRecipe(filePath);
    final refs = await _loadReferences();
    return _buildPreview(parsed, refs);
  }

  Future<RecipeImportResult> importJsonFile(String filePath) async {
    final parsed = await _loadImportRecipe(filePath);
    final refs = await _loadReferences();
    final preview = _buildPreview(parsed, refs);

    if (!preview.canImport) {
      return RecipeImportResult.failure(
        message: 'Import blocked. Please fix preview issues first.',
        preview: preview,
      );
    }

    final createdCategories = <String>[];
    final createdTags = <String>[];
    final createdIngredientTaxonomies = <String>[];
    final createdMasterIngredients = <String>[];

    final categoryMap = Map<String, TaxonomyNode>.from(refs.categoriesByKey);
    final tagMap = Map<String, TaxonomyNode>.from(refs.tagsByKey);
    final ingredientTaxMap =
        Map<String, TaxonomyNode>.from(refs.ingredientTaxonomiesByKey);
    final masterIngredientIdByKey = Map<String, int>.from(refs.masterByNameKey);

    for (final categoryName in parsed.categoryNames) {
      await _ensureTaxonomy(
        taxonomyType: TaxonomyType.category,
        name: categoryName,
        cache: categoryMap,
        created: createdCategories,
      );
    }
    for (final tagName in parsed.tagNames) {
      await _ensureTaxonomy(
        taxonomyType: TaxonomyType.tag,
        name: tagName,
        cache: tagMap,
        created: createdTags,
      );
    }
    for (final taxName in parsed.ingredientTaxonomyNames) {
      await _ensureTaxonomy(
        taxonomyType: TaxonomyType.ingredient,
        name: taxName,
        cache: ingredientTaxMap,
        created: createdIngredientTaxonomies,
      );
    }

    for (final item in parsed.allIngredients) {
      final key = _key(item.masterIngredientName);
      if (masterIngredientIdByKey.containsKey(key)) {
        continue;
      }

      final proto = pbmsg.MasterIngredient()..name = item.masterIngredientName;
      if (item.masterLegacyCategory != null &&
          item.masterLegacyCategory!.trim().isNotEmpty) {
        proto.category = item.masterLegacyCategory!.trim();
      } else if (item.masterTaxonomies.isNotEmpty) {
        proto.category = item.masterTaxonomies.first;
      }

      for (final taxonomyName in item.masterTaxonomies) {
        final taxonomyNode = await _ensureTaxonomy(
          taxonomyType: TaxonomyType.ingredient,
          name: taxonomyName,
          cache: ingredientTaxMap,
          created: createdIngredientTaxonomies,
        );
        if (taxonomyNode.id != null) {
          proto.ingredientTaxonomies.add(
            pbmsg.TaxonomyNode()
              ..id = Int64(taxonomyNode.id!)
              ..taxonomyType = pbenum.TaxonomyType.TAXONOMY_TYPE_INGREDIENT
              ..name = taxonomyNode.name,
          );
        }
      }

      final createdId = await _recipeService.createMasterIngredient(proto);
      masterIngredientIdByKey[key] = createdId;
      createdMasterIngredients.add(item.masterIngredientName);
    }

    final recipe = pbmsg.Recipe()..name = parsed.name;
    if (parsed.description != null && parsed.description!.isNotEmpty) {
      recipe.description = parsed.description!;
    }
    if (parsed.prepTimeMinutes != null) {
      recipe.prepTimeMinutes = parsed.prepTimeMinutes!;
    }
    if (parsed.bakeTimeMinutes != null) {
      recipe.bakeTimeMinutes = parsed.bakeTimeMinutes!;
    }
    if (parsed.bakeTemperature != null) {
      recipe.bakeTemperature = parsed.bakeTemperature!;
    }
    if (parsed.servings != null) {
      recipe.servings = parsed.servings!;
    }
    if (parsed.difficulty != null && parsed.difficulty!.isNotEmpty) {
      recipe.difficulty = parsed.difficulty!;
    }
    if (parsed.yieldDescription != null &&
        parsed.yieldDescription!.isNotEmpty) {
      recipe.yieldDescription = parsed.yieldDescription!;
    }

    final categoryField = parsed.categoryLegacy ??
        (parsed.categoryNames.isNotEmpty ? parsed.categoryNames.first : null);
    if (categoryField != null && categoryField.isNotEmpty) {
      recipe.category = categoryField;
    }

    final legacyTags =
        parsed.tagsLegacy.isNotEmpty ? parsed.tagsLegacy : parsed.tagNames;
    if (legacyTags.isNotEmpty) {
      recipe.tags.addAll(legacyTags);
    }

    for (final name in parsed.categoryNames) {
      final node = categoryMap[_key(name)];
      if (node?.id != null) {
        recipe.categories.add(
          pbmsg.TaxonomyNode()
            ..id = Int64(node!.id!)
            ..taxonomyType = pbenum.TaxonomyType.TAXONOMY_TYPE_CATEGORY
            ..name = node.name,
        );
      }
    }

    for (final name in parsed.tagNames) {
      final node = tagMap[_key(name)];
      if (node?.id != null) {
        recipe.taxonomyTags.add(
          pbmsg.TaxonomyNode()
            ..id = Int64(node!.id!)
            ..taxonomyType = pbenum.TaxonomyType.TAXONOMY_TYPE_TAG
            ..name = node.name,
        );
      }
    }

    for (final set in parsed.ingredientSets) {
      final protoSet = pbmsg.IngredientSet();
      if (set.name != null && set.name!.trim().isNotEmpty) {
        protoSet.name = set.name!.trim();
      }

      for (final ingredient in set.ingredients) {
        final unitLookup = _normalizeUnit(ingredient.unit);
        final resolvedUnit = refs.unitsByKey[unitLookup] ??
            refs.unitsByKey[_key(ingredient.unit)];
        final unitText = resolvedUnit?.abbreviation ?? ingredient.unit;

        final protoIng = pbmsg.Ingredient()
          ..name = ingredient.name
          ..quantity = ingredient.quantity
          ..unit = unitText;

        final masterId =
            masterIngredientIdByKey[_key(ingredient.masterIngredientName)];
        if (masterId != null) {
          protoIng.masterIngredientId = Int64(masterId);
        }
        if (resolvedUnit?.id != null) {
          protoIng.unitId = Int64(resolvedUnit!.id!);
        }
        if (ingredient.notes != null && ingredient.notes!.trim().isNotEmpty) {
          protoIng.notes = ingredient.notes!.trim();
        }
        if (ingredient.isSubRecipe) {
          protoIng.isSubRecipe = true;
        }

        protoSet.ingredients.add(protoIng);
      }

      recipe.ingredientSets.add(protoSet);
    }

    for (final step in parsed.instructions) {
      final protoStep = pbmsg.Instruction()
        ..stepNumber = step.stepNumber
        ..description = step.description;
      if (step.durationMinutes != null) {
        protoStep.durationMinutes = step.durationMinutes!;
      }
      recipe.instructions.add(protoStep);
    }

    final recipeId = await _recipeService.createRecipe(recipe);

    final mediaWarnings = <String>[];
    var uploadedPhotoCount = 0;
    int? firstPhotoId;
    for (final media in parsed.media) {
      if (_key(media.type) != 'image') {
        mediaWarnings.add('Skipped non-image media type "${media.type}".');
        continue;
      }

      final mediaFile = _resolveMediaFile(
        importFilePath: parsed.filePath,
        relativeMediaPath: media.filePath,
      );
      if (mediaFile == null || !mediaFile.existsSync()) {
        mediaWarnings
            .add('Media file not found: ${media.filePath} (skipped upload).');
        continue;
      }

      final originalFilename = _extractFileName(media.filePath);
      try {
        final bytes = await mediaFile.readAsBytes();
        final uploaded = await _recipeService.uploadPhoto(
          recipeId: recipeId,
          originalFilename: originalFilename,
          bytes: bytes,
          description: media.description,
        );
        uploadedPhotoCount += 1;
        if (firstPhotoId == null && uploaded.id > 0) {
          firstPhotoId = uploaded.id.toInt();
        }
      } catch (e) {
        mediaWarnings.add('Failed to upload media "${media.filePath}": $e');
      }
    }

    if (firstPhotoId != null) {
      try {
        await _recipeService.setPrimaryPhoto(
          recipeId: recipeId,
          photoId: firstPhotoId,
        );
      } catch (e) {
        mediaWarnings.add('Uploaded photos but failed to set primary: $e');
      }
    }

    final messageSuffix = uploadedPhotoCount > 0
        ? ' Uploaded $uploadedPhotoCount image(s).'
        : (parsed.media.isNotEmpty
            ? ' No images were uploaded.'
            : ' No media to upload.');

    return RecipeImportResult(
      success: true,
      message: 'Imported "${parsed.name}" successfully.$messageSuffix',
      recipeId: recipeId,
      preview: preview,
      createdCategories: createdCategories,
      createdTags: createdTags,
      createdIngredientTaxonomies: createdIngredientTaxonomies,
      createdMasterIngredients: createdMasterIngredients,
      uploadedPhotoCount: uploadedPhotoCount,
      mediaWarnings: mediaWarnings,
    );
  }

  RecipeImportPreview _buildPreview(
    _ImportRecipeData parsed,
    _ReferenceData refs,
  ) {
    final categoriesToCreate = parsed.categoryNames
        .where((name) => !refs.categoriesByKey.containsKey(_key(name)))
        .toSet()
        .toList()
      ..sort();
    final tagsToCreate = parsed.tagNames
        .where((name) => !refs.tagsByKey.containsKey(_key(name)))
        .toSet()
        .toList()
      ..sort();
    final ingredientTaxonomiesToCreate = parsed.ingredientTaxonomyNames
        .where(
            (name) => !refs.ingredientTaxonomiesByKey.containsKey(_key(name)))
        .toSet()
        .toList()
      ..sort();
    final masterIngredientsToCreate = parsed.masterIngredientNames
        .where((name) => !refs.masterByNameKey.containsKey(_key(name)))
        .toSet()
        .toList()
      ..sort();

    final normalized = <String>{};
    final unresolved = <String>{};
    final warnings = <String>[];
    for (final ingredient in parsed.allIngredients) {
      final original = ingredient.unit.trim();
      if (original.isEmpty) {
        unresolved.add('(empty unit)');
        continue;
      }
      final normalizedUnit = _normalizeUnit(original);
      if (normalizedUnit != _key(original)) {
        normalized.add('$original -> $normalizedUnit');
      }
      if (!refs.unitsByKey.containsKey(normalizedUnit) &&
          !refs.unitsByKey.containsKey(_key(original))) {
        unresolved.add(original);
      }
      if (ingredient.isSubRecipe || ingredient.subRecipeRef != null) {
        warnings.add(
            'Sub-recipe refs are ignored in this import slice: ingredient "${ingredient.name}".');
      }
    }

    if (parsed.name.trim().isEmpty) {
      warnings.add('Recipe name is missing.');
    }
    if (parsed.ingredientSets.isEmpty) {
      warnings.add('No ingredient sets found.');
    }
    if (parsed.allIngredients.isEmpty) {
      warnings.add('No ingredients found.');
    }
    if (parsed.instructions.isEmpty) {
      warnings.add('No instructions found.');
    }
    if (unresolved.isNotEmpty) {
      warnings.add(
          'Some units are unknown and will remain text-only (no unit_id): ${unresolved.join(', ')}');
    }

    for (final media in parsed.media) {
      if (_key(media.type) != 'image') {
        warnings.add(
            'Unsupported media type "${media.type}" in import file; item will be skipped.');
        continue;
      }

      final mediaFile = _resolveMediaFile(
        importFilePath: parsed.filePath,
        relativeMediaPath: media.filePath,
      );
      if (mediaFile == null || !mediaFile.existsSync()) {
        warnings.add('Media file not found: ${media.filePath}');
      }
    }

    final hasCriticalIssues = parsed.name.trim().isEmpty ||
        parsed.ingredientSets.isEmpty ||
        parsed.allIngredients.isEmpty;

    return RecipeImportPreview(
      filePath: parsed.filePath,
      recipeName: parsed.name,
      ingredientSetCount: parsed.ingredientSets.length,
      ingredientCount: parsed.allIngredients.length,
      instructionCount: parsed.instructions.length,
      mediaCount: parsed.media.length,
      categoriesToCreate: categoriesToCreate,
      tagsToCreate: tagsToCreate,
      ingredientTaxonomiesToCreate: ingredientTaxonomiesToCreate,
      masterIngredientsToCreate: masterIngredientsToCreate,
      normalizedUnits: normalized.toList()..sort(),
      unresolvedUnits: unresolved.toList()..sort(),
      warnings: warnings,
      canImport: !hasCriticalIssues,
    );
  }

  Future<TaxonomyNode> _ensureTaxonomy({
    required TaxonomyType taxonomyType,
    required String name,
    required Map<String, TaxonomyNode> cache,
    required List<String> created,
  }) async {
    final key = _key(name);
    final existing = cache[key];
    if (existing != null) return existing;

    final trimmed = name.trim();
    final newId = await _recipeService.createTaxonomy(
      TaxonomyNode(
        taxonomyType: taxonomyType,
        name: trimmed,
      ),
    );
    final createdNode = TaxonomyNode(
      id: newId,
      taxonomyType: taxonomyType,
      name: trimmed,
    );
    cache[key] = createdNode;
    created.add(trimmed);
    return createdNode;
  }

  Future<_ReferenceData> _loadReferences() async {
    final categories = await _recipeService.listTaxonomies(
      taxonomyType: TaxonomyType.category,
      includeTree: true,
    );
    final tags = await _recipeService.listTaxonomies(
      taxonomyType: TaxonomyType.tag,
      includeTree: true,
    );
    final ingredientTaxonomies = await _recipeService.listTaxonomies(
      taxonomyType: TaxonomyType.ingredient,
      includeTree: true,
    );
    final ingredients = await _recipeService.listIngredients();
    final units = await _recipeService.listMeasurementUnits();

    final flatCategories = _flattenTaxonomies(categories);
    final flatTags = _flattenTaxonomies(tags);
    final flatIngredientTaxonomies = _flattenTaxonomies(ingredientTaxonomies);

    final masterByNameKey = <String, int>{};
    for (final ingredient in ingredients) {
      final parsedId = int.tryParse(ingredient.id);
      if (parsedId != null) {
        masterByNameKey[_key(ingredient.name)] = parsedId;
      }
    }

    return _ReferenceData(
      categoriesByKey: {
        for (final node in flatCategories) _key(node.name): node,
      },
      tagsByKey: {
        for (final node in flatTags) _key(node.name): node,
      },
      ingredientTaxonomiesByKey: {
        for (final node in flatIngredientTaxonomies) _key(node.name): node,
      },
      masterByNameKey: masterByNameKey,
      unitsByKey: {
        for (final unit in units) _key(unit.abbreviation): unit,
      },
    );
  }

  List<TaxonomyNode> _flattenTaxonomies(List<TaxonomyNode> roots) {
    final out = <TaxonomyNode>[];
    void walk(TaxonomyNode node) {
      out.add(node);
      for (final child in node.children) {
        walk(child);
      }
    }

    for (final root in roots) {
      walk(root);
    }
    return out;
  }

  Future<_ImportRecipeData> _loadImportRecipe(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('Import file not found: $filePath');
    }

    final text = await file.readAsString();
    final decoded = jsonDecode(text);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Import JSON root must be an object.');
    }
    final recipeObj = decoded['recipe'];
    if (recipeObj is! Map<String, dynamic>) {
      throw const FormatException('Import JSON must contain "recipe" object.');
    }

    final taxonomyObj = recipeObj['taxonomy'];
    final taxonomyMap =
        taxonomyObj is Map<String, dynamic> ? taxonomyObj : <String, dynamic>{};
    final categoryNames = _toStringList(taxonomyMap['categories']);
    final tagNames = _toStringList(taxonomyMap['tags']);
    final categoryLegacy = _asTrimmedString(recipeObj['category_legacy']);
    final tagsLegacy = _toStringList(recipeObj['tags_legacy']);

    if (categoryNames.isEmpty &&
        categoryLegacy != null &&
        categoryLegacy.isNotEmpty) {
      categoryNames.add(categoryLegacy);
    }
    if (tagNames.isEmpty && tagsLegacy.isNotEmpty) {
      tagNames.addAll(tagsLegacy);
    }

    final media = <_ImportMediaData>[];
    final mediaList = recipeObj['media'];
    if (mediaList is List) {
      for (final mediaAny in mediaList) {
        if (mediaAny is! Map<String, dynamic>) continue;
        final type = _asTrimmedString(mediaAny['type']) ?? 'image';
        final file = _asTrimmedString(mediaAny['file']);
        if (file == null || file.isEmpty) continue;
        final description = _asTrimmedString(mediaAny['description']);
        media.add(_ImportMediaData(
          type: type,
          filePath: file,
          description: description,
        ));
      }
    }

    final ingredientSets = <_ImportIngredientSetData>[];
    final ingredientSetList = recipeObj['ingredient_sets'];
    if (ingredientSetList is List) {
      for (final setAny in ingredientSetList) {
        if (setAny is! Map<String, dynamic>) continue;
        final setName = _asTrimmedString(setAny['name']);
        final setIngredients = <_ImportIngredientData>[];
        final ingredientList = setAny['ingredients'];
        if (ingredientList is List) {
          for (final ingAny in ingredientList) {
            if (ingAny is! Map<String, dynamic>) continue;
            final masterObj = ingAny['master_ingredient'];
            final masterMap = masterObj is Map<String, dynamic>
                ? masterObj
                : <String, dynamic>{};

            final ingredientName = _asTrimmedString(ingAny['name']) ?? '';
            final quantity = _toDouble(ingAny['quantity']) ?? 0;
            final unit = _asTrimmedString(ingAny['unit']) ?? '';
            final notes = _asTrimmedString(ingAny['notes']);
            final isSubRecipe = ingAny['is_sub_recipe'] == true;
            final subRecipeRef = _asTrimmedString(ingAny['sub_recipe_ref']);

            final masterName =
                _asTrimmedString(masterMap['name']) ?? ingredientName;
            final masterTax = _toStringList(masterMap['taxonomy']);
            final masterLegacy = _asTrimmedString(masterMap['legacy_category']);

            setIngredients.add(_ImportIngredientData(
              name: ingredientName,
              quantity: quantity,
              unit: unit,
              notes: notes,
              isSubRecipe: isSubRecipe,
              subRecipeRef: subRecipeRef,
              masterIngredientName: masterName,
              masterTaxonomies: masterTax,
              masterLegacyCategory: masterLegacy,
            ));
          }
        }

        ingredientSets.add(_ImportIngredientSetData(
          name: setName,
          ingredients: setIngredients,
        ));
      }
    }

    final instructions = <_ImportInstructionData>[];
    final instructionList = recipeObj['instructions'];
    if (instructionList is List) {
      for (var index = 0; index < instructionList.length; index++) {
        final item = instructionList[index];
        if (item is! Map<String, dynamic>) continue;
        final stepNumber = _toInt(item['step_number']) ?? (index + 1);
        final description = _asTrimmedString(item['description']) ?? '';
        if (description.isEmpty) continue;
        final duration = _toInt(item['duration_minutes']);
        instructions.add(_ImportInstructionData(
          stepNumber: stepNumber,
          description: description,
          durationMinutes: duration,
        ));
      }
    }

    return _ImportRecipeData(
      filePath: filePath,
      name: _asTrimmedString(recipeObj['name']) ?? '',
      description: _asTrimmedString(recipeObj['description']),
      prepTimeMinutes: _toInt(recipeObj['prep_time_minutes']),
      bakeTimeMinutes: _toInt(recipeObj['bake_time_minutes']),
      bakeTemperature: _toInt(recipeObj['bake_temperature']),
      servings: _toInt(recipeObj['servings']),
      difficulty: _asTrimmedString(recipeObj['difficulty']),
      yieldDescription: _asTrimmedString(recipeObj['yield_description']),
      categoryLegacy: categoryLegacy,
      tagsLegacy: tagsLegacy,
      categoryNames: categoryNames,
      tagNames: tagNames,
      media: media,
      ingredientSets: ingredientSets,
      instructions: instructions,
    );
  }

  String _normalizeUnit(String unit) {
    final base = _key(unit);
    const aliases = <String, String>{
      'count': 'pc',
      'piece': 'pc',
      'pieces': 'pc',
      'pcs': 'pc',
      'l': 'l',
      'liter': 'l',
      'litre': 'l',
      'tablespoon': 'tbsp',
      'tablespoons': 'tbsp',
      'teaspoon': 'tsp',
      'teaspoons': 'tsp',
    };
    return aliases[base] ?? base;
  }

  File? _resolveMediaFile({
    required String importFilePath,
    required String relativeMediaPath,
  }) {
    final path = relativeMediaPath.trim();
    if (path.isEmpty) return null;

    final direct = File(path);
    if (direct.isAbsolute && direct.existsSync()) {
      return direct;
    }

    final importFile = File(importFilePath);
    final baseDir = importFile.parent;
    final candidates = <Directory>[
      baseDir,
      baseDir.parent,
      baseDir.parent.parent,
    ];

    for (final dir in candidates) {
      final candidate = File(_joinPath(dir.path, path));
      if (candidate.existsSync()) return candidate;
    }

    return null;
  }

  String _joinPath(String dir, String child) {
    final normalizedDir = dir.replaceAll('\\', '/');
    final normalizedChild = child.replaceAll('\\', '/');
    if (normalizedChild.startsWith('/')) {
      return normalizedChild;
    }
    if (normalizedDir.endsWith('/')) {
      return '$normalizedDir$normalizedChild';
    }
    return '$normalizedDir/$normalizedChild';
  }

  String _extractFileName(String filePath) {
    final normalized = filePath.replaceAll('\\', '/');
    final parts = normalized.split('/');
    return parts.isEmpty ? filePath : parts.last;
  }

  String _key(String value) => value.trim().toLowerCase();

  String? _asTrimmedString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  List<String> _toStringList(dynamic value) {
    if (value is! List) return <String>[];
    return value.map((v) => _asTrimmedString(v)).whereType<String>().toList();
  }

  double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value == null) return null;
    return double.tryParse(value.toString());
  }

  int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value == null) return null;
    return int.tryParse(value.toString());
  }
}

class _ReferenceData {
  final Map<String, TaxonomyNode> categoriesByKey;
  final Map<String, TaxonomyNode> tagsByKey;
  final Map<String, TaxonomyNode> ingredientTaxonomiesByKey;
  final Map<String, int> masterByNameKey;
  final Map<String, MeasurementUnit> unitsByKey;

  const _ReferenceData({
    required this.categoriesByKey,
    required this.tagsByKey,
    required this.ingredientTaxonomiesByKey,
    required this.masterByNameKey,
    required this.unitsByKey,
  });
}

class _ImportRecipeData {
  final String filePath;
  final String name;
  final String? description;
  final int? prepTimeMinutes;
  final int? bakeTimeMinutes;
  final int? bakeTemperature;
  final int? servings;
  final String? difficulty;
  final String? yieldDescription;
  final String? categoryLegacy;
  final List<String> tagsLegacy;
  final List<String> categoryNames;
  final List<String> tagNames;
  final List<_ImportMediaData> media;
  final List<_ImportIngredientSetData> ingredientSets;
  final List<_ImportInstructionData> instructions;

  const _ImportRecipeData({
    required this.filePath,
    required this.name,
    this.description,
    this.prepTimeMinutes,
    this.bakeTimeMinutes,
    this.bakeTemperature,
    this.servings,
    this.difficulty,
    this.yieldDescription,
    this.categoryLegacy,
    this.tagsLegacy = const [],
    this.categoryNames = const [],
    this.tagNames = const [],
    this.media = const [],
    this.ingredientSets = const [],
    this.instructions = const [],
  });

  List<_ImportIngredientData> get allIngredients =>
      ingredientSets.expand((set) => set.ingredients).toList(growable: false);

  List<String> get masterIngredientNames =>
      allIngredients.map((e) => e.masterIngredientName).toSet().toList();

  List<String> get ingredientTaxonomyNames =>
      allIngredients.expand((e) => e.masterTaxonomies).toSet().toList();
}

class _ImportIngredientSetData {
  final String? name;
  final List<_ImportIngredientData> ingredients;

  const _ImportIngredientSetData({
    required this.name,
    this.ingredients = const [],
  });
}

class _ImportMediaData {
  final String type;
  final String filePath;
  final String? description;

  const _ImportMediaData({
    required this.type,
    required this.filePath,
    this.description,
  });
}

class _ImportIngredientData {
  final String name;
  final double quantity;
  final String unit;
  final String? notes;
  final bool isSubRecipe;
  final String? subRecipeRef;
  final String masterIngredientName;
  final List<String> masterTaxonomies;
  final String? masterLegacyCategory;

  const _ImportIngredientData({
    required this.name,
    required this.quantity,
    required this.unit,
    this.notes,
    this.isSubRecipe = false,
    this.subRecipeRef,
    required this.masterIngredientName,
    this.masterTaxonomies = const [],
    this.masterLegacyCategory,
  });
}

class _ImportInstructionData {
  final int stepNumber;
  final String description;
  final int? durationMinutes;

  const _ImportInstructionData({
    required this.stepNumber,
    required this.description,
    this.durationMinutes,
  });
}
