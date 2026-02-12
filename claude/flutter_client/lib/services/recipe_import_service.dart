import 'dart:convert';
import 'dart:io';

import 'package:fixnum/fixnum.dart';

import '../generated/recipe.pb.dart' as pbmsg;
import '../generated/recipe.pbenum.dart' as pbenum;
import '../models/measurement_unit.dart';
import '../models/taxonomy_node.dart';
import 'recipe_service.dart';

enum RecipeConflictAction {
  skip,
  update,
  rename,
}

enum ImportUpdateMediaPolicy {
  skip,
  append,
  replace,
}

extension ImportUpdateMediaPolicyLabel on ImportUpdateMediaPolicy {
  String get label {
    switch (this) {
      case ImportUpdateMediaPolicy.skip:
        return 'Skip media updates';
      case ImportUpdateMediaPolicy.append:
        return 'Append new media';
      case ImportUpdateMediaPolicy.replace:
        return 'Replace existing media';
    }
  }
}

extension RecipeConflictActionLabel on RecipeConflictAction {
  String get label {
    switch (this) {
      case RecipeConflictAction.skip:
        return 'Skip';
      case RecipeConflictAction.update:
        return 'Update existing';
      case RecipeConflictAction.rename:
        return 'Import as renamed';
    }
  }
}

class RecipeConflictResolution {
  final RecipeConflictAction action;
  final String? renameTo;

  const RecipeConflictResolution({
    this.action = RecipeConflictAction.update,
    this.renameTo,
  });
}

class RecipeImportConflict {
  final String conflictId;
  final String incomingRecipeName;
  final int? existingRecipeId;
  final String existingRecipeName;
  final String suggestedRename;

  const RecipeImportConflict({
    required this.conflictId,
    required this.incomingRecipeName,
    this.existingRecipeId,
    required this.existingRecipeName,
    required this.suggestedRename,
  });
}

class RecipeImportPreview {
  final String filePath;
  final String recipeName;
  final List<String> recipeNames;
  final int recipeCount;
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
  final List<RecipeImportConflict> recipeConflicts;
  final bool canImport;

  const RecipeImportPreview({
    required this.filePath,
    required this.recipeName,
    this.recipeNames = const [],
    this.recipeCount = 1,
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
    this.recipeConflicts = const [],
    this.canImport = true,
  });

  bool get hasConflicts => recipeConflicts.isNotEmpty;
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
  final int createdRecipeCount;
  final int updatedRecipeCount;
  final int skippedRecipeCount;
  final List<int> importedRecipeIds;
  final List<String> unresolvedSubRecipeRefs;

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
    this.createdRecipeCount = 0,
    this.updatedRecipeCount = 0,
    this.skippedRecipeCount = 0,
    this.importedRecipeIds = const [],
    this.unresolvedSubRecipeRefs = const [],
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
    final parsedRecipes = await _loadImportRecipes(filePath);
    final refs = await _loadReferences();
    final unitMapping = await _loadUnitMapping(filePath);
    return _buildPreview(filePath, parsedRecipes, refs, unitMapping);
  }

  Future<RecipeImportResult> importJsonFile(
    String filePath, {
    Map<String, RecipeConflictResolution> conflictResolutions = const {},
    ImportUpdateMediaPolicy updateMediaPolicy = ImportUpdateMediaPolicy.skip,
  }) async {
    final parsedRecipes = await _loadImportRecipes(filePath);
    final refs = await _loadReferences();
    final unitMapping = await _loadUnitMapping(filePath);
    final preview = _buildPreview(filePath, parsedRecipes, refs, unitMapping);

    if (!preview.canImport) {
      return RecipeImportResult.failure(
        message: 'Import blocked. Please fix preview issues first.',
        preview: preview,
      );
    }

    final createdCategories = <String>{};
    final createdTags = <String>{};
    final createdIngredientTaxonomies = <String>{};
    final createdMasterIngredients = <String>{};
    final mediaWarnings = <String>[];
    final unresolvedSubRecipeRefs = <String>[];

    final categoryMap = Map<String, TaxonomyNode>.from(refs.categoriesByKey);
    final tagMap = Map<String, TaxonomyNode>.from(refs.tagsByKey);
    final ingredientTaxMap =
        Map<String, TaxonomyNode>.from(refs.ingredientTaxonomiesByKey);
    final masterIngredientIdByKey = Map<String, int>.from(refs.masterByNameKey);
    final recipeByNameKey =
        Map<String, _ExistingRecipeRef>.from(refs.recipesByNameKey);

    final conflictById = {
      for (final conflict in preview.recipeConflicts)
        conflict.conflictId: conflict,
    };

    final importedRecipeIdByRef = <String, int>{};
    final executionEntries = <_ImportedRecipeExecution>[];

    var createdRecipeCount = 0;
    var updatedRecipeCount = 0;
    var skippedRecipeCount = 0;

    for (final parsed in parsedRecipes) {
      final nameKey = _nameKey(parsed.name);
      final conflict = conflictById[parsed.conflictId];
      final resolution = conflict == null
          ? const RecipeConflictResolution(action: RecipeConflictAction.update)
          : (conflictResolutions[conflict.conflictId] ??
              const RecipeConflictResolution(
                  action: RecipeConflictAction.update));

      var finalName = parsed.name;
      var targetRecipe = recipeByNameKey[nameKey];
      var isSkipped = false;

      if (conflict != null) {
        if (resolution.action == RecipeConflictAction.skip) {
          skippedRecipeCount += 1;
          isSkipped = true;
        } else if (resolution.action == RecipeConflictAction.rename) {
          final requested = (resolution.renameTo ?? '').trim();
          finalName = _resolveRename(
            requestedName:
                requested.isEmpty ? conflict.suggestedRename : requested,
            existingByName: recipeByNameKey,
            importedNameKeys:
                executionEntries.map((e) => _nameKey(e.finalName)).toSet(),
          );
          targetRecipe = recipeByNameKey[_nameKey(finalName)];
        } else {
          if (conflict.existingRecipeId != null) {
            targetRecipe = _ExistingRecipeRef(
              id: conflict.existingRecipeId!,
              name: conflict.existingRecipeName,
            );
          }
        }
      }

      if (isSkipped) {
        continue;
      }

      final recipeProto = await _buildRecipeProto(
        parsed: parsed,
        finalRecipeName: finalName,
        refs: refs,
        categoryMap: categoryMap,
        tagMap: tagMap,
        ingredientTaxMap: ingredientTaxMap,
        masterIngredientIdByKey: masterIngredientIdByKey,
        unitMapping: unitMapping,
        createdCategories: createdCategories,
        createdTags: createdTags,
        createdIngredientTaxonomies: createdIngredientTaxonomies,
        createdMasterIngredients: createdMasterIngredients,
        resolveSubRecipes: false,
        importedRecipeIdByRef: importedRecipeIdByRef,
        recipeByNameKey: recipeByNameKey,
        unresolvedSubRecipeRefs: unresolvedSubRecipeRefs,
      );

      int recipeId;
      var importAction = _ImportRecipeAction.create;
      if (targetRecipe != null) {
        recipeProto.id = Int64(targetRecipe.id);
        await _recipeService.updateRecipe(recipeProto);
        recipeId = targetRecipe.id;
        importAction = _ImportRecipeAction.update;
        updatedRecipeCount += 1;
      } else {
        recipeId = await _recipeService.createRecipe(recipeProto);
        importAction = _ImportRecipeAction.create;
        createdRecipeCount += 1;
      }

      for (final refKey in parsed.referenceKeys) {
        importedRecipeIdByRef[refKey] = recipeId;
      }
      recipeByNameKey[_nameKey(finalName)] = _ExistingRecipeRef(
        id: recipeId,
        name: finalName,
      );

      executionEntries.add(_ImportedRecipeExecution(
        parsed: parsed,
        recipeId: recipeId,
        finalName: finalName,
        action: importAction,
      ));
    }

    // Pass 2: resolve and persist sub-recipe links after all recipe IDs are known.
    for (final exec in executionEntries) {
      final recipeProto = await _buildRecipeProto(
        parsed: exec.parsed,
        finalRecipeName: exec.finalName,
        refs: refs,
        categoryMap: categoryMap,
        tagMap: tagMap,
        ingredientTaxMap: ingredientTaxMap,
        masterIngredientIdByKey: masterIngredientIdByKey,
        unitMapping: unitMapping,
        createdCategories: createdCategories,
        createdTags: createdTags,
        createdIngredientTaxonomies: createdIngredientTaxonomies,
        createdMasterIngredients: createdMasterIngredients,
        resolveSubRecipes: true,
        importedRecipeIdByRef: importedRecipeIdByRef,
        recipeByNameKey: recipeByNameKey,
        unresolvedSubRecipeRefs: unresolvedSubRecipeRefs,
      );
      recipeProto.id = Int64(exec.recipeId);
      await _recipeService.updateRecipe(recipeProto);
    }

    var uploadedPhotoCount = 0;

    for (final exec in executionEntries) {
      if (exec.parsed.media.isEmpty) {
        continue;
      }

      if (exec.action == _ImportRecipeAction.update) {
        if (updateMediaPolicy == ImportUpdateMediaPolicy.skip) {
          mediaWarnings.add(
            'Skipped media upload for updated recipe "${exec.finalName}" (policy: skip).',
          );
          continue;
        }

        if (updateMediaPolicy == ImportUpdateMediaPolicy.replace) {
          await _replaceRecipeMedia(
            exec: exec,
            mediaWarnings: mediaWarnings,
          );
          uploadedPhotoCount += await _uploadRecipeMedia(
            exec: exec,
            mediaWarnings: mediaWarnings,
            setPrimaryToFirstUploaded: true,
          );
          continue;
        }

        uploadedPhotoCount += await _uploadRecipeMedia(
          exec: exec,
          mediaWarnings: mediaWarnings,
          setPrimaryToFirstUploaded: false,
        );
        continue;
      }

      uploadedPhotoCount += await _uploadRecipeMedia(
        exec: exec,
        mediaWarnings: mediaWarnings,
        setPrimaryToFirstUploaded: true,
      );
    }

    final importedIds =
        executionEntries.map((e) => e.recipeId).toList(growable: false);
    final summary = 'Import complete. '
        'Created: $createdRecipeCount, '
        'updated: $updatedRecipeCount, '
        'skipped: $skippedRecipeCount, '
        'images uploaded: $uploadedPhotoCount.';

    return RecipeImportResult(
      success: true,
      message: summary,
      recipeId: importedIds.isEmpty ? null : importedIds.first,
      preview: preview,
      createdCategories: createdCategories.toList()..sort(),
      createdTags: createdTags.toList()..sort(),
      createdIngredientTaxonomies: createdIngredientTaxonomies.toList()..sort(),
      createdMasterIngredients: createdMasterIngredients.toList()..sort(),
      uploadedPhotoCount: uploadedPhotoCount,
      mediaWarnings: mediaWarnings,
      createdRecipeCount: createdRecipeCount,
      updatedRecipeCount: updatedRecipeCount,
      skippedRecipeCount: skippedRecipeCount,
      importedRecipeIds: importedIds,
      unresolvedSubRecipeRefs: unresolvedSubRecipeRefs.toSet().toList()..sort(),
    );
  }

  RecipeImportPreview _buildPreview(
    String filePath,
    List<_ImportRecipeData> parsedRecipes,
    _ReferenceData refs,
    _UnitMappingData unitMapping,
  ) {
    final recipeNames =
        parsedRecipes.map((r) => r.name).toList(growable: false);
    final allIngredients = parsedRecipes
        .expand((recipe) => recipe.allIngredients)
        .toList(growable: false);
    final ingredientSetsCount = parsedRecipes
        .map((recipe) => recipe.ingredientSets.length)
        .fold<int>(0, (sum, count) => sum + count);
    final instructionCount = parsedRecipes
        .map((recipe) => recipe.instructions.length)
        .fold<int>(0, (sum, count) => sum + count);
    final mediaCount = parsedRecipes
        .map((recipe) => recipe.media.length)
        .fold<int>(0, (sum, count) => sum + count);

    final categoryNames = parsedRecipes
        .expand((r) => r.categoryNames)
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toSet();
    final tagNames = parsedRecipes
        .expand((r) => r.tagNames)
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toSet();
    final ingredientTaxonomyNames = parsedRecipes
        .expand((r) => r.ingredientTaxonomyNames)
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toSet();
    final masterNames = parsedRecipes
        .expand((r) => r.masterIngredientNames)
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toSet();

    final categoriesToCreate = categoryNames
        .where((name) => !refs.categoriesByKey.containsKey(_nameKey(name)))
        .toList()
      ..sort();
    final tagsToCreate = tagNames
        .where((name) => !refs.tagsByKey.containsKey(_nameKey(name)))
        .toList()
      ..sort();
    final ingredientTaxonomiesToCreate = ingredientTaxonomyNames
        .where((name) =>
            !refs.ingredientTaxonomiesByKey.containsKey(_nameKey(name)))
        .toList()
      ..sort();
    final masterIngredientsToCreate = masterNames
        .where((name) => !refs.masterByNameKey.containsKey(_nameKey(name)))
        .toList()
      ..sort();

    final normalizedUnits = <String>{};
    final unresolvedUnits = <String>{};
    final warnings = <String>[];

    for (final ingredient in allIngredients) {
      final originalUnit = ingredient.unit.trim();
      if (originalUnit.isEmpty) {
        unresolvedUnits.add('(empty unit)');
      } else {
        final unitNormalization = _normalizeUnit(originalUnit, unitMapping);
        if (unitNormalization.normalizedKey != _unitKey(originalUnit)) {
          normalizedUnits.add(
              '$originalUnit -> ${unitNormalization.normalizedAbbreviation}');
        }
        final resolvedUnit = refs.unitsByKey[unitNormalization.normalizedKey];
        if (resolvedUnit == null) {
          unresolvedUnits.add(originalUnit);
        }
      }

      if (ingredient.isSubRecipe &&
          ingredient.subRecipeRef != null &&
          ingredient.subRecipeRef!.trim().isNotEmpty) {
        final refKey = _nameKey(ingredient.subRecipeRef!);
        final knownInImport =
            parsedRecipes.any((r) => r.referenceKeys.contains(refKey));
        final knownInDb = refs.recipesByNameKey.containsKey(refKey);
        if (!knownInImport && !knownInDb) {
          warnings.add(
            'Sub-recipe reference "${ingredient.subRecipeRef}" is unresolved '
            'for ingredient "${ingredient.name}".',
          );
        }
      }
    }

    final conflicts = <RecipeImportConflict>[];
    final seenIncomingByName = <String, String>{};
    final reservedNames = {
      ...refs.recipesByNameKey.keys,
      ...parsedRecipes.map((p) => _nameKey(p.name)),
    };

    for (final parsed in parsedRecipes) {
      final key = _nameKey(parsed.name);
      final existing = refs.recipesByNameKey[key];
      final duplicateIncoming = seenIncomingByName[key];
      if (existing != null || duplicateIncoming != null) {
        conflicts.add(
          RecipeImportConflict(
            conflictId: parsed.conflictId,
            incomingRecipeName: parsed.name,
            existingRecipeId: existing?.id,
            existingRecipeName:
                existing?.name ?? duplicateIncoming ?? parsed.name,
            suggestedRename: _suggestRename(parsed.name, reservedNames),
          ),
        );
      } else {
        seenIncomingByName[key] = parsed.name;
      }
    }

    for (final parsed in parsedRecipes) {
      if (parsed.name.trim().isEmpty) {
        warnings.add('A recipe has an empty name.');
      }
      if (parsed.ingredientSets.isEmpty || parsed.allIngredients.isEmpty) {
        warnings.add('Recipe "${parsed.name}" has no ingredients.');
      }
      if (parsed.instructions.isEmpty) {
        warnings.add('Recipe "${parsed.name}" has no instructions.');
      }

      for (final media in parsed.media) {
        if (_nameKey(media.type) != 'image') {
          warnings.add(
            'Recipe "${parsed.name}" contains unsupported media type "${media.type}".',
          );
          continue;
        }

        final mediaFile = _resolveMediaFile(
          importFilePath: parsed.filePath,
          relativeMediaPath: media.filePath,
        );
        if (mediaFile == null || !mediaFile.existsSync()) {
          warnings.add(
              'Media file not found: ${media.filePath} (recipe "${parsed.name}").');
        }
      }
    }

    if (parsedRecipes.isEmpty) {
      warnings.add('No recipes were found in the selected import file.');
    }

    if (unresolvedUnits.isNotEmpty) {
      warnings.add(
        'Some units are unknown and will remain text-only (unit_id = null): '
        '${(unresolvedUnits.toList()..sort()).join(', ')}',
      );
    }

    final hasCriticalIssues = parsedRecipes.isEmpty ||
        parsedRecipes.any((r) => r.name.trim().isEmpty);

    return RecipeImportPreview(
      filePath: filePath,
      recipeName: parsedRecipes.length == 1
          ? parsedRecipes.first.name
          : 'Batch import (${parsedRecipes.length} recipes)',
      recipeNames: recipeNames,
      recipeCount: parsedRecipes.length,
      ingredientSetCount: ingredientSetsCount,
      ingredientCount: allIngredients.length,
      instructionCount: instructionCount,
      mediaCount: mediaCount,
      categoriesToCreate: categoriesToCreate,
      tagsToCreate: tagsToCreate,
      ingredientTaxonomiesToCreate: ingredientTaxonomiesToCreate,
      masterIngredientsToCreate: masterIngredientsToCreate,
      normalizedUnits: normalizedUnits.toList()..sort(),
      unresolvedUnits: unresolvedUnits.toList()..sort(),
      warnings: warnings,
      recipeConflicts: conflicts,
      canImport: !hasCriticalIssues,
    );
  }

  Future<pbmsg.Recipe> _buildRecipeProto({
    required _ImportRecipeData parsed,
    required String finalRecipeName,
    required _ReferenceData refs,
    required Map<String, TaxonomyNode> categoryMap,
    required Map<String, TaxonomyNode> tagMap,
    required Map<String, TaxonomyNode> ingredientTaxMap,
    required Map<String, int> masterIngredientIdByKey,
    required _UnitMappingData unitMapping,
    required Set<String> createdCategories,
    required Set<String> createdTags,
    required Set<String> createdIngredientTaxonomies,
    required Set<String> createdMasterIngredients,
    required bool resolveSubRecipes,
    required Map<String, int> importedRecipeIdByRef,
    required Map<String, _ExistingRecipeRef> recipeByNameKey,
    required List<String> unresolvedSubRecipeRefs,
  }) async {
    final recipe = pbmsg.Recipe()..name = finalRecipeName;

    final cleanDescription = (parsed.description ?? '').trim();
    if (cleanDescription.isNotEmpty) {
      recipe.description = cleanDescription;
    }

    final importData = _buildImportData(parsed);
    if (importData != null) {
      recipe.importData = importData;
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

    for (final categoryName in parsed.categoryNames) {
      final node = await _ensureTaxonomy(
        taxonomyType: TaxonomyType.category,
        name: categoryName,
        cache: categoryMap,
        created: createdCategories,
      );
      if (node.id != null) {
        recipe.categories.add(
          pbmsg.TaxonomyNode()
            ..id = Int64(node.id!)
            ..taxonomyType = pbenum.TaxonomyType.TAXONOMY_TYPE_CATEGORY
            ..name = node.name,
        );
      }
    }

    for (final tagName in parsed.tagNames) {
      final node = await _ensureTaxonomy(
        taxonomyType: TaxonomyType.tag,
        name: tagName,
        cache: tagMap,
        created: createdTags,
      );
      if (node.id != null) {
        recipe.taxonomyTags.add(
          pbmsg.TaxonomyNode()
            ..id = Int64(node.id!)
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
        final masterId = await _ensureMasterIngredient(
          item: ingredient,
          ingredientTaxMap: ingredientTaxMap,
          masterIngredientIdByKey: masterIngredientIdByKey,
          createdIngredientTaxonomies: createdIngredientTaxonomies,
          createdMasterIngredients: createdMasterIngredients,
        );

        final unitNormalization = _normalizeUnit(ingredient.unit, unitMapping);
        final resolvedUnit = refs.unitsByKey[unitNormalization.normalizedKey];
        final unitText = resolvedUnit?.abbreviation ??
            unitNormalization.normalizedAbbreviation;
        final normalizedQuantity =
            ingredient.quantity * unitNormalization.quantityMultiplier;

        final protoIng = pbmsg.Ingredient()
          ..name = ingredient.name
          ..quantity = normalizedQuantity
          ..unit = unitText;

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
          final resolvedSubRecipe = resolveSubRecipes
              ? _resolveSubRecipeReference(
                  ingredient: ingredient,
                  currentRecipeName: finalRecipeName,
                  importedRecipeIdByRef: importedRecipeIdByRef,
                  recipeByNameKey: recipeByNameKey,
                )
              : null;

          if (resolvedSubRecipe != null) {
            protoIng.subRecipeId = Int64(resolvedSubRecipe.id);
            protoIng.subRecipeName = resolvedSubRecipe.name;
          } else {
            final fallbackName = ingredient.subRecipeRef ?? ingredient.name;
            if (fallbackName.trim().isNotEmpty) {
              protoIng.subRecipeName = fallbackName.trim();
            }
            if (resolveSubRecipes) {
              unresolvedSubRecipeRefs.add(
                '$finalRecipeName: ingredient "${ingredient.name}" -> '
                'sub_recipe_ref "${ingredient.subRecipeRef ?? '(missing)'}"',
              );
            }
          }

          if (ingredient.subRecipeServings != null) {
            protoIng.subRecipeServings = ingredient.subRecipeServings!;
          }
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

    return recipe;
  }

  _ResolvedSubRecipeRef? _resolveSubRecipeReference({
    required _ImportIngredientData ingredient,
    required String currentRecipeName,
    required Map<String, int> importedRecipeIdByRef,
    required Map<String, _ExistingRecipeRef> recipeByNameKey,
  }) {
    final candidates = <String>{};

    if (ingredient.subRecipeRef != null &&
        ingredient.subRecipeRef!.trim().isNotEmpty) {
      candidates.add(_nameKey(ingredient.subRecipeRef!));
    }
    if (ingredient.subRecipeName != null &&
        ingredient.subRecipeName!.trim().isNotEmpty) {
      candidates.add(_nameKey(ingredient.subRecipeName!));
    }
    candidates.add(_nameKey(ingredient.name));

    for (final key in candidates) {
      final importedId = importedRecipeIdByRef[key];
      if (importedId != null) {
        final importedName = recipeByNameKey[key]?.name ??
            ingredient.subRecipeName ??
            ingredient.subRecipeRef ??
            ingredient.name;
        if (_nameKey(importedName) == _nameKey(currentRecipeName)) {
          continue;
        }
        return _ResolvedSubRecipeRef(id: importedId, name: importedName);
      }

      final existing = recipeByNameKey[key];
      if (existing != null) {
        if (_nameKey(existing.name) == _nameKey(currentRecipeName)) {
          continue;
        }
        return _ResolvedSubRecipeRef(id: existing.id, name: existing.name);
      }
    }

    return null;
  }

  Future<int?> _ensureMasterIngredient({
    required _ImportIngredientData item,
    required Map<String, TaxonomyNode> ingredientTaxMap,
    required Map<String, int> masterIngredientIdByKey,
    required Set<String> createdIngredientTaxonomies,
    required Set<String> createdMasterIngredients,
  }) async {
    final masterName = item.masterIngredientName.trim();
    if (masterName.isEmpty) return null;

    final key = _nameKey(masterName);
    final existingId = masterIngredientIdByKey[key];
    if (existingId != null) {
      return existingId;
    }

    final proto = pbmsg.MasterIngredient()..name = masterName;

    if (item.masterLegacyCategory != null &&
        item.masterLegacyCategory!.trim().isNotEmpty) {
      proto.category = item.masterLegacyCategory!.trim();
    } else if (item.masterTaxonomies.isNotEmpty) {
      proto.category = item.masterTaxonomies.first;
    }

    for (final taxonomyName in item.masterTaxonomies) {
      final node = await _ensureTaxonomy(
        taxonomyType: TaxonomyType.ingredient,
        name: taxonomyName,
        cache: ingredientTaxMap,
        created: createdIngredientTaxonomies,
      );
      if (node.id != null) {
        proto.ingredientTaxonomies.add(
          pbmsg.TaxonomyNode()
            ..id = Int64(node.id!)
            ..taxonomyType = pbenum.TaxonomyType.TAXONOMY_TYPE_INGREDIENT
            ..name = node.name,
        );
      }
    }

    final createdId = await _recipeService.createMasterIngredient(proto);
    masterIngredientIdByKey[key] = createdId;
    createdMasterIngredients.add(masterName);
    return createdId;
  }

  Future<TaxonomyNode> _ensureTaxonomy({
    required TaxonomyType taxonomyType,
    required String name,
    required Map<String, TaxonomyNode> cache,
    required Set<String> created,
  }) async {
    final key = _nameKey(name);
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
    final recipes = await _recipeService.listRecipes();

    final flatCategories = _flattenTaxonomies(categories);
    final flatTags = _flattenTaxonomies(tags);
    final flatIngredientTaxonomies = _flattenTaxonomies(ingredientTaxonomies);

    final masterByNameKey = <String, int>{};
    for (final ingredient in ingredients) {
      final parsedId = int.tryParse(ingredient.id);
      if (parsedId != null) {
        masterByNameKey[_nameKey(ingredient.name)] = parsedId;
      }
    }

    final unitsByKey = <String, MeasurementUnit>{};
    for (final unit in units) {
      unitsByKey[_unitKey(unit.abbreviation)] = unit;
      unitsByKey[_unitKey(unit.name)] = unit;
    }

    final recipesByNameKey = <String, _ExistingRecipeRef>{};
    for (final recipe in recipes) {
      final parsedId = int.tryParse(recipe.id);
      if (parsedId == null) continue;
      recipesByNameKey[_nameKey(recipe.title)] = _ExistingRecipeRef(
        id: parsedId,
        name: recipe.title,
      );
    }

    return _ReferenceData(
      categoriesByKey: {
        for (final node in flatCategories) _nameKey(node.name): node,
      },
      tagsByKey: {
        for (final node in flatTags) _nameKey(node.name): node,
      },
      ingredientTaxonomiesByKey: {
        for (final node in flatIngredientTaxonomies) _nameKey(node.name): node,
      },
      masterByNameKey: masterByNameKey,
      unitsByKey: unitsByKey,
      recipesByNameKey: recipesByNameKey,
    );
  }

  Future<List<_ImportRecipeData>> _loadImportRecipes(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('Import file not found: $filePath');
    }

    final text = await file.readAsString();
    final ext = _extractFileExtension(filePath);

    if (ext == 'jsonl') {
      final lines = LineSplitter.split(text)
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList(growable: false);
      final out = <_ImportRecipeData>[];
      for (var i = 0; i < lines.length; i++) {
        final decoded = jsonDecode(lines[i]);
        if (decoded is! Map<String, dynamic>) {
          throw FormatException('Line ${i + 1} in JSONL is not an object.');
        }
        out.add(_parseRecipeObject(decoded, filePath, i));
      }
      return out;
    }

    final decoded = jsonDecode(text);
    final out = <_ImportRecipeData>[];

    if (decoded is Map<String, dynamic>) {
      if (decoded.containsKey('recipe')) {
        out.add(_parseRecipeObject(decoded, filePath, 0));
      } else if (decoded['recipes'] is List) {
        final recipes = decoded['recipes'] as List<dynamic>;
        for (var i = 0; i < recipes.length; i++) {
          final item = recipes[i];
          if (item is! Map<String, dynamic>) continue;
          final wrapper = item.containsKey('recipe') ? item : {'recipe': item};
          out.add(_parseRecipeObject(wrapper, filePath, i));
        }
      } else {
        out.add(_parseRecipeObject({'recipe': decoded}, filePath, 0));
      }
    } else if (decoded is List) {
      for (var i = 0; i < decoded.length; i++) {
        final item = decoded[i];
        if (item is! Map<String, dynamic>) continue;
        final wrapper = item.containsKey('recipe') ? item : {'recipe': item};
        out.add(_parseRecipeObject(wrapper, filePath, i));
      }
    } else {
      throw const FormatException(
          'Import JSON root must be an object or array.');
    }

    return out;
  }

  _ImportRecipeData _parseRecipeObject(
    Map<String, dynamic> wrapper,
    String filePath,
    int sourceIndex,
  ) {
    final recipeObj = wrapper['recipe'];
    if (recipeObj is! Map<String, dynamic>) {
      throw const FormatException(
          'Import JSON must contain a "recipe" object.');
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

    final name = _asTrimmedString(recipeObj['name']) ?? '';

    final sources = <_ImportSourceData>[];
    final sourceList = recipeObj['sources'];
    if (sourceList is List) {
      for (final sourceAny in sourceList) {
        if (sourceAny is! Map<String, dynamic>) continue;
        final type = _asTrimmedString(sourceAny['type']) ?? 'unknown';
        final file = _asTrimmedString(sourceAny['file']);
        final url = _asTrimmedString(sourceAny['url']);
        final title = _asTrimmedString(sourceAny['title']);
        if ((file == null || file.isEmpty) && (url == null || url.isEmpty)) {
          continue;
        }
        sources.add(
            _ImportSourceData(type: type, file: file, url: url, title: title));
      }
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
            final unitAbbreviation =
                _asTrimmedString(ingAny['unit_abbreviation']);
            final notes = _asTrimmedString(ingAny['notes']);
            final isSubRecipe = ingAny['is_sub_recipe'] == true;
            final subRecipeRef = _asTrimmedString(ingAny['sub_recipe_ref']);
            final subRecipeName = _asTrimmedString(ingAny['sub_recipe_name']);
            final subRecipeServings = _toInt(ingAny['sub_recipe_servings']);

            final masterName =
                _asTrimmedString(masterMap['name']) ?? ingredientName;
            final masterTax = _toStringList(masterMap['taxonomy']);
            final masterLegacy = _asTrimmedString(masterMap['legacy_category']);

            setIngredients.add(_ImportIngredientData(
              name: ingredientName,
              quantity: quantity,
              unit: unitAbbreviation ?? unit,
              notes: notes,
              isSubRecipe: isSubRecipe,
              subRecipeRef: subRecipeRef,
              subRecipeName: subRecipeName,
              subRecipeServings: subRecipeServings,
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

    final referenceKeys = <String>{_nameKey(name)};
    final recipeRefCandidates = [
      recipeObj['id'],
      recipeObj['external_id'],
      recipeObj['source_id'],
      recipeObj['slug'],
      recipeObj['ref'],
      recipeObj['import_ref'],
    ];
    for (final candidate in recipeRefCandidates) {
      final value = _asTrimmedString(candidate);
      if (value != null && value.isNotEmpty) {
        referenceKeys.add(_nameKey(value));
      }
    }

    final conflictId = 'recipe:$sourceIndex:${_nameKey(name)}';

    return _ImportRecipeData(
      filePath: filePath,
      sourceIndex: sourceIndex,
      conflictId: conflictId,
      name: name,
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
      sources: sources,
      media: media,
      ingredientSets: ingredientSets,
      instructions: instructions,
      referenceKeys: referenceKeys,
    );
  }

  Future<_UnitMappingData> _loadUnitMapping(String importFilePath) async {
    final defaultAliases = <String, _UnitAliasRule>{
      'count': const _UnitAliasRule(targetAbbreviation: 'pc'),
      'piece': const _UnitAliasRule(targetAbbreviation: 'pc'),
      'pieces': const _UnitAliasRule(targetAbbreviation: 'pc'),
      'pcs': const _UnitAliasRule(targetAbbreviation: 'pc'),
      'item': const _UnitAliasRule(targetAbbreviation: 'pc'),
      'items': const _UnitAliasRule(targetAbbreviation: 'pc'),
      'stick': const _UnitAliasRule(targetAbbreviation: 'pc'),
      'sticks': const _UnitAliasRule(targetAbbreviation: 'pc'),
      'gram': const _UnitAliasRule(targetAbbreviation: 'g'),
      'grams': const _UnitAliasRule(targetAbbreviation: 'g'),
      'kilogram': const _UnitAliasRule(targetAbbreviation: 'kg'),
      'kilograms': const _UnitAliasRule(targetAbbreviation: 'kg'),
      'milligram': const _UnitAliasRule(targetAbbreviation: 'mg'),
      'milligrams': const _UnitAliasRule(targetAbbreviation: 'mg'),
      'ounce': const _UnitAliasRule(targetAbbreviation: 'oz'),
      'ounces': const _UnitAliasRule(targetAbbreviation: 'oz'),
      'pound': const _UnitAliasRule(targetAbbreviation: 'lb'),
      'pounds': const _UnitAliasRule(targetAbbreviation: 'lb'),
      'liter': const _UnitAliasRule(targetAbbreviation: 'l'),
      'litre': const _UnitAliasRule(targetAbbreviation: 'l'),
      'liters': const _UnitAliasRule(targetAbbreviation: 'l'),
      'litres': const _UnitAliasRule(targetAbbreviation: 'l'),
      'tablespoon': const _UnitAliasRule(targetAbbreviation: 'tbsp'),
      'tablespoons': const _UnitAliasRule(targetAbbreviation: 'tbsp'),
      'tbl': const _UnitAliasRule(targetAbbreviation: 'tbsp'),
      'teaspoon': const _UnitAliasRule(targetAbbreviation: 'tsp'),
      'teaspoons': const _UnitAliasRule(targetAbbreviation: 'tsp'),
      'deciliter': const _UnitAliasRule(targetAbbreviation: 'dl'),
      'decilitre': const _UnitAliasRule(targetAbbreviation: 'dl'),
      'floz': const _UnitAliasRule(targetAbbreviation: 'fl oz'),
      'fluidounce': const _UnitAliasRule(targetAbbreviation: 'fl oz'),
      'fluidounces': const _UnitAliasRule(targetAbbreviation: 'fl oz'),
      'cups': const _UnitAliasRule(targetAbbreviation: 'cup'),
    };

    final merged = Map<String, _UnitAliasRule>.from(defaultAliases);

    final importFile = File(importFilePath);
    final baseDir = importFile.parent;
    final candidates = <File>[
      File(_joinPath(baseDir.path, 'unit-mapping.json')),
      File(_joinPath(baseDir.parent.path, 'unit-mapping.json')),
      File(_joinPath(baseDir.parent.parent.path, 'unit-mapping.json')),
      File('claude/imports/unit-mapping.json'),
    ];

    File? mappingFile;
    for (final candidate in candidates) {
      if (candidate.existsSync()) {
        mappingFile = candidate;
        break;
      }
    }

    if (mappingFile == null) {
      return _UnitMappingData(aliases: merged, sourcePath: null);
    }

    try {
      final text = await mappingFile.readAsString();
      final decoded = jsonDecode(text);
      if (decoded is Map<String, dynamic>) {
        final aliasRoot = decoded['aliases'] is Map<String, dynamic>
            ? decoded['aliases'] as Map<String, dynamic>
            : decoded;

        for (final entry in aliasRoot.entries) {
          final aliasKey = _unitKey(entry.key);
          if (aliasKey.isEmpty) continue;

          final value = entry.value;
          if (value is String) {
            merged[aliasKey] = _UnitAliasRule(targetAbbreviation: value.trim());
            continue;
          }

          if (value is Map<String, dynamic>) {
            final target = _asTrimmedString(value['to']) ??
                _asTrimmedString(value['unit']) ??
                _asTrimmedString(value['abbreviation']);
            if (target == null || target.isEmpty) continue;

            final multiplier = _toDouble(value['multiplier']) ?? 1.0;
            merged[aliasKey] = _UnitAliasRule(
              targetAbbreviation: target,
              quantityMultiplier: multiplier,
            );
          }
        }
      }

      return _UnitMappingData(
        aliases: merged,
        sourcePath: mappingFile.path,
      );
    } catch (_) {
      return _UnitMappingData(aliases: merged, sourcePath: null);
    }
  }

  _UnitNormalization _normalizeUnit(String unit, _UnitMappingData mapping) {
    final key = _unitKey(unit);
    if (key.isEmpty) {
      return const _UnitNormalization(
        normalizedKey: '',
        normalizedAbbreviation: '',
        quantityMultiplier: 1,
      );
    }

    final aliasRule = mapping.aliases[key];
    if (aliasRule == null) {
      return _UnitNormalization(
        normalizedKey: key,
        normalizedAbbreviation: unit.trim(),
        quantityMultiplier: 1,
      );
    }

    final normalizedAbbreviation = aliasRule.targetAbbreviation.trim();
    return _UnitNormalization(
      normalizedKey: _unitKey(normalizedAbbreviation),
      normalizedAbbreviation: normalizedAbbreviation,
      quantityMultiplier: aliasRule.quantityMultiplier,
    );
  }

  Future<void> _replaceRecipeMedia({
    required _ImportedRecipeExecution exec,
    required List<String> mediaWarnings,
  }) async {
    try {
      final existingPhotos =
          await _recipeService.listRecipePhotos(recipeId: exec.recipeId);
      for (final photo in existingPhotos) {
        final photoId = photo.id.toInt();
        try {
          await _recipeService.deletePhoto(photoId: photoId);
        } catch (e) {
          mediaWarnings.add(
            'Failed to delete existing photo $photoId for "${exec.finalName}": $e',
          );
        }
      }
    } catch (e) {
      mediaWarnings.add(
        'Failed to load existing photos for "${exec.finalName}" before replace: $e',
      );
    }
  }

  Future<int> _uploadRecipeMedia({
    required _ImportedRecipeExecution exec,
    required List<String> mediaWarnings,
    required bool setPrimaryToFirstUploaded,
  }) async {
    var uploadedPhotoCount = 0;
    int? firstPhotoId;

    for (final media in exec.parsed.media) {
      if (_nameKey(media.type) != 'image') {
        mediaWarnings.add(
          'Skipped non-image media type "${media.type}" for "${exec.finalName}".',
        );
        continue;
      }

      final mediaFile = _resolveMediaFile(
        importFilePath: exec.parsed.filePath,
        relativeMediaPath: media.filePath,
      );
      if (mediaFile == null || !mediaFile.existsSync()) {
        mediaWarnings.add(
          'Media file not found: ${media.filePath} (recipe "${exec.finalName}").',
        );
        continue;
      }

      final originalFilename = _extractFileName(media.filePath);
      try {
        final bytes = await mediaFile.readAsBytes();
        final uploaded = await _recipeService.uploadPhoto(
          recipeId: exec.recipeId,
          originalFilename: originalFilename,
          bytes: bytes,
          description: media.description,
        );
        uploadedPhotoCount += 1;
        if (firstPhotoId == null && uploaded.id > 0) {
          firstPhotoId = uploaded.id.toInt();
        }
      } catch (e) {
        mediaWarnings.add(
          'Failed to upload media "${media.filePath}" for "${exec.finalName}": $e',
        );
      }
    }

    if (setPrimaryToFirstUploaded && firstPhotoId != null) {
      try {
        await _recipeService.setPrimaryPhoto(
          recipeId: exec.recipeId,
          photoId: firstPhotoId,
        );
      } catch (e) {
        mediaWarnings.add(
          'Uploaded media for "${exec.finalName}" but failed to set primary photo: $e',
        );
      }
    }

    return uploadedPhotoCount;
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
      baseDir.parent.parent.parent,
    ];

    for (final dir in candidates) {
      final candidate = File(_joinPath(dir.path, path));
      if (candidate.existsSync()) return candidate;
    }

    return null;
  }

  pbmsg.RecipeImportData? _buildImportData(_ImportRecipeData parsed) {
    final sourceMaps = parsed.sources.map((source) => source.toJson()).toList()
      ..sort((a, b) {
        final ak = '${a['type'] ?? ''}|${a['file'] ?? ''}|${a['url'] ?? ''}';
        final bk = '${b['type'] ?? ''}|${b['file'] ?? ''}|${b['url'] ?? ''}';
        return ak.compareTo(bk);
      });

    final mediaMaps = parsed.media.map((media) => media.toJson()).toList()
      ..sort((a, b) {
        final ak = '${a['type'] ?? ''}|${a['file'] ?? ''}';
        final bk = '${b['type'] ?? ''}|${b['file'] ?? ''}';
        return ak.compareTo(bk);
      });

    final metadata = <String, dynamic>{
      'schema': 'unified-json-import-v1',
      'import_file': parsed.filePath,
      'sources': sourceMaps,
      'media': mediaMaps,
      'reference_keys': parsed.referenceKeys.toList()..sort(),
    };

    final importData = pbmsg.RecipeImportData()
      ..metadataJson = jsonEncode(metadata);

    for (final media in parsed.media) {
      final mediaType = media.type.trim();
      if (mediaType.isEmpty) {
        continue;
      }
      final originalMedia = pbmsg.OriginalMediaReference()
        ..mediaType = mediaType
        ..sourcePath = media.filePath;
      if (media.description != null && media.description!.trim().isNotEmpty) {
        originalMedia.description = media.description!.trim();
      }
      importData.originalMedia.add(originalMedia);
    }

    if (!importData.hasMetadataJson() && importData.originalMedia.isEmpty) {
      return null;
    }
    return importData;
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

  String _suggestRename(String baseName, Set<String> reservedNameKeys) {
    var index = 1;
    var candidate = '$baseName (import)';
    while (reservedNameKeys.contains(_nameKey(candidate))) {
      candidate = '$baseName (import $index)';
      index += 1;
    }
    return candidate;
  }

  String _resolveRename({
    required String requestedName,
    required Map<String, _ExistingRecipeRef> existingByName,
    required Set<String> importedNameKeys,
  }) {
    var candidate = requestedName.trim();
    if (candidate.isEmpty) {
      candidate = 'Imported recipe';
    }

    if (!existingByName.containsKey(_nameKey(candidate)) &&
        !importedNameKeys.contains(_nameKey(candidate))) {
      return candidate;
    }

    var index = 1;
    var withSuffix = '$candidate ($index)';
    while (existingByName.containsKey(_nameKey(withSuffix)) ||
        importedNameKeys.contains(_nameKey(withSuffix))) {
      index += 1;
      withSuffix = '$candidate ($index)';
    }
    return withSuffix;
  }

  String _extractFileName(String filePath) {
    final normalized = filePath.replaceAll('\\', '/');
    final parts = normalized.split('/');
    return parts.isEmpty ? filePath : parts.last;
  }

  String _extractFileExtension(String filePath) {
    final fileName = _extractFileName(filePath);
    final dot = fileName.lastIndexOf('.');
    if (dot < 0 || dot == fileName.length - 1) return '';
    return fileName.substring(dot + 1).toLowerCase();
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

  String _nameKey(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  String _unitKey(String value) {
    final normalized = _nameKey(value);
    return normalized.replaceAll(RegExp(r'[^a-z0-9]+'), '');
  }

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
  final Map<String, _ExistingRecipeRef> recipesByNameKey;

  const _ReferenceData({
    required this.categoriesByKey,
    required this.tagsByKey,
    required this.ingredientTaxonomiesByKey,
    required this.masterByNameKey,
    required this.unitsByKey,
    required this.recipesByNameKey,
  });
}

class _ExistingRecipeRef {
  final int id;
  final String name;

  const _ExistingRecipeRef({
    required this.id,
    required this.name,
  });
}

class _ImportRecipeData {
  final String filePath;
  final int sourceIndex;
  final String conflictId;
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
  final List<_ImportSourceData> sources;
  final List<_ImportMediaData> media;
  final List<_ImportIngredientSetData> ingredientSets;
  final List<_ImportInstructionData> instructions;
  final Set<String> referenceKeys;

  const _ImportRecipeData({
    required this.filePath,
    required this.sourceIndex,
    required this.conflictId,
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
    this.sources = const [],
    this.media = const [],
    this.ingredientSets = const [],
    this.instructions = const [],
    this.referenceKeys = const {},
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

class _ImportSourceData {
  final String type;
  final String? file;
  final String? url;
  final String? title;

  const _ImportSourceData({
    required this.type,
    this.file,
    this.url,
    this.title,
  });

  Map<String, String> toJson() {
    final out = <String, String>{'type': type};
    if (file != null && file!.isNotEmpty) out['file'] = file!;
    if (url != null && url!.isNotEmpty) out['url'] = url!;
    if (title != null && title!.isNotEmpty) out['title'] = title!;
    return out;
  }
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

  Map<String, String> toJson() {
    final out = <String, String>{
      'type': type,
      'file': filePath,
    };
    if (description != null && description!.isNotEmpty) {
      out['description'] = description!;
    }
    return out;
  }
}

class _ImportIngredientData {
  final String name;
  final double quantity;
  final String unit;
  final String? notes;
  final bool isSubRecipe;
  final String? subRecipeRef;
  final String? subRecipeName;
  final int? subRecipeServings;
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
    this.subRecipeName,
    this.subRecipeServings,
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

class _UnitAliasRule {
  final String targetAbbreviation;
  final double quantityMultiplier;

  const _UnitAliasRule({
    required this.targetAbbreviation,
    this.quantityMultiplier = 1,
  });
}

class _UnitMappingData {
  final Map<String, _UnitAliasRule> aliases;
  final String? sourcePath;

  const _UnitMappingData({
    required this.aliases,
    required this.sourcePath,
  });
}

class _UnitNormalization {
  final String normalizedKey;
  final String normalizedAbbreviation;
  final double quantityMultiplier;

  const _UnitNormalization({
    required this.normalizedKey,
    required this.normalizedAbbreviation,
    required this.quantityMultiplier,
  });
}

enum _ImportRecipeAction {
  create,
  update,
}

class _ImportedRecipeExecution {
  final _ImportRecipeData parsed;
  final int recipeId;
  final String finalName;
  final _ImportRecipeAction action;

  const _ImportedRecipeExecution({
    required this.parsed,
    required this.recipeId,
    required this.finalName,
    required this.action,
  });
}

class _ResolvedSubRecipeRef {
  final int id;
  final String name;

  const _ResolvedSubRecipeRef({
    required this.id,
    required this.name,
  });
}
