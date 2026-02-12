// This is a generated file - do not edit.
//
// Generated from recipe.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'recipe.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'recipe.pbenum.dart';

class Recipe extends $pb.GeneratedMessage {
  factory Recipe({
    $fixnum.Int64? id,
    $core.String? name,
    $core.String? description,
    $core.int? prepTimeMinutes,
    $core.int? bakeTimeMinutes,
    $core.int? bakeTemperature,
    $core.int? servings,
    $core.String? category,
    $core.String? difficulty,
    $core.Iterable<$core.String>? tags,
    $fixnum.Int64? originalFormId,
    $core.String? yieldDescription,
    $core.Iterable<IngredientSet>? ingredientSets,
    $core.Iterable<Instruction>? instructions,
    $core.Iterable<$fixnum.Int64>? photoIds,
    $fixnum.Int64? primaryPhotoId,
    $core.String? createdAt,
    $core.String? updatedAt,
    $core.Iterable<TaxonomyNode>? categories,
    $core.Iterable<TaxonomyNode>? taxonomyTags,
    RecipeImportData? importData,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (description != null) result.description = description;
    if (prepTimeMinutes != null) result.prepTimeMinutes = prepTimeMinutes;
    if (bakeTimeMinutes != null) result.bakeTimeMinutes = bakeTimeMinutes;
    if (bakeTemperature != null) result.bakeTemperature = bakeTemperature;
    if (servings != null) result.servings = servings;
    if (category != null) result.category = category;
    if (difficulty != null) result.difficulty = difficulty;
    if (tags != null) result.tags.addAll(tags);
    if (originalFormId != null) result.originalFormId = originalFormId;
    if (yieldDescription != null) result.yieldDescription = yieldDescription;
    if (ingredientSets != null) result.ingredientSets.addAll(ingredientSets);
    if (instructions != null) result.instructions.addAll(instructions);
    if (photoIds != null) result.photoIds.addAll(photoIds);
    if (primaryPhotoId != null) result.primaryPhotoId = primaryPhotoId;
    if (createdAt != null) result.createdAt = createdAt;
    if (updatedAt != null) result.updatedAt = updatedAt;
    if (categories != null) result.categories.addAll(categories);
    if (taxonomyTags != null) result.taxonomyTags.addAll(taxonomyTags);
    if (importData != null) result.importData = importData;
    return result;
  }

  Recipe._();

  factory Recipe.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Recipe.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Recipe',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aI(4, _omitFieldNames ? '' : 'prepTimeMinutes')
    ..aI(5, _omitFieldNames ? '' : 'bakeTimeMinutes')
    ..aI(6, _omitFieldNames ? '' : 'bakeTemperature')
    ..aI(7, _omitFieldNames ? '' : 'servings')
    ..aOS(8, _omitFieldNames ? '' : 'category')
    ..aOS(9, _omitFieldNames ? '' : 'difficulty')
    ..pPS(10, _omitFieldNames ? '' : 'tags')
    ..aInt64(11, _omitFieldNames ? '' : 'originalFormId')
    ..aOS(12, _omitFieldNames ? '' : 'yieldDescription')
    ..pPM<IngredientSet>(13, _omitFieldNames ? '' : 'ingredientSets',
        subBuilder: IngredientSet.create)
    ..pPM<Instruction>(14, _omitFieldNames ? '' : 'instructions',
        subBuilder: Instruction.create)
    ..p<$fixnum.Int64>(
        15, _omitFieldNames ? '' : 'photoIds', $pb.PbFieldType.K6)
    ..aInt64(16, _omitFieldNames ? '' : 'primaryPhotoId')
    ..aOS(17, _omitFieldNames ? '' : 'createdAt')
    ..aOS(18, _omitFieldNames ? '' : 'updatedAt')
    ..pPM<TaxonomyNode>(19, _omitFieldNames ? '' : 'categories',
        subBuilder: TaxonomyNode.create)
    ..pPM<TaxonomyNode>(20, _omitFieldNames ? '' : 'taxonomyTags',
        subBuilder: TaxonomyNode.create)
    ..aOM<RecipeImportData>(21, _omitFieldNames ? '' : 'importData',
        subBuilder: RecipeImportData.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Recipe clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Recipe copyWith(void Function(Recipe) updates) =>
      super.copyWith((message) => updates(message as Recipe)) as Recipe;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Recipe create() => Recipe._();
  @$core.override
  Recipe createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Recipe getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Recipe>(create);
  static Recipe? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get description => $_getSZ(2);
  @$pb.TagNumber(3)
  set description($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDescription() => $_has(2);
  @$pb.TagNumber(3)
  void clearDescription() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get prepTimeMinutes => $_getIZ(3);
  @$pb.TagNumber(4)
  set prepTimeMinutes($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPrepTimeMinutes() => $_has(3);
  @$pb.TagNumber(4)
  void clearPrepTimeMinutes() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get bakeTimeMinutes => $_getIZ(4);
  @$pb.TagNumber(5)
  set bakeTimeMinutes($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBakeTimeMinutes() => $_has(4);
  @$pb.TagNumber(5)
  void clearBakeTimeMinutes() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get bakeTemperature => $_getIZ(5);
  @$pb.TagNumber(6)
  set bakeTemperature($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasBakeTemperature() => $_has(5);
  @$pb.TagNumber(6)
  void clearBakeTemperature() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get servings => $_getIZ(6);
  @$pb.TagNumber(7)
  set servings($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasServings() => $_has(6);
  @$pb.TagNumber(7)
  void clearServings() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get category => $_getSZ(7);
  @$pb.TagNumber(8)
  set category($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCategory() => $_has(7);
  @$pb.TagNumber(8)
  void clearCategory() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get difficulty => $_getSZ(8);
  @$pb.TagNumber(9)
  set difficulty($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasDifficulty() => $_has(8);
  @$pb.TagNumber(9)
  void clearDifficulty() => $_clearField(9);

  @$pb.TagNumber(10)
  $pb.PbList<$core.String> get tags => $_getList(9);

  @$pb.TagNumber(11)
  $fixnum.Int64 get originalFormId => $_getI64(10);
  @$pb.TagNumber(11)
  set originalFormId($fixnum.Int64 value) => $_setInt64(10, value);
  @$pb.TagNumber(11)
  $core.bool hasOriginalFormId() => $_has(10);
  @$pb.TagNumber(11)
  void clearOriginalFormId() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get yieldDescription => $_getSZ(11);
  @$pb.TagNumber(12)
  set yieldDescription($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasYieldDescription() => $_has(11);
  @$pb.TagNumber(12)
  void clearYieldDescription() => $_clearField(12);

  @$pb.TagNumber(13)
  $pb.PbList<IngredientSet> get ingredientSets => $_getList(12);

  @$pb.TagNumber(14)
  $pb.PbList<Instruction> get instructions => $_getList(13);

  @$pb.TagNumber(15)
  $pb.PbList<$fixnum.Int64> get photoIds => $_getList(14);

  @$pb.TagNumber(16)
  $fixnum.Int64 get primaryPhotoId => $_getI64(15);
  @$pb.TagNumber(16)
  set primaryPhotoId($fixnum.Int64 value) => $_setInt64(15, value);
  @$pb.TagNumber(16)
  $core.bool hasPrimaryPhotoId() => $_has(15);
  @$pb.TagNumber(16)
  void clearPrimaryPhotoId() => $_clearField(16);

  @$pb.TagNumber(17)
  $core.String get createdAt => $_getSZ(16);
  @$pb.TagNumber(17)
  set createdAt($core.String value) => $_setString(16, value);
  @$pb.TagNumber(17)
  $core.bool hasCreatedAt() => $_has(16);
  @$pb.TagNumber(17)
  void clearCreatedAt() => $_clearField(17);

  @$pb.TagNumber(18)
  $core.String get updatedAt => $_getSZ(17);
  @$pb.TagNumber(18)
  set updatedAt($core.String value) => $_setString(17, value);
  @$pb.TagNumber(18)
  $core.bool hasUpdatedAt() => $_has(17);
  @$pb.TagNumber(18)
  void clearUpdatedAt() => $_clearField(18);

  @$pb.TagNumber(19)
  $pb.PbList<TaxonomyNode> get categories => $_getList(18);

  @$pb.TagNumber(20)
  $pb.PbList<TaxonomyNode> get taxonomyTags => $_getList(19);

  @$pb.TagNumber(21)
  RecipeImportData get importData => $_getN(20);
  @$pb.TagNumber(21)
  set importData(RecipeImportData value) => $_setField(21, value);
  @$pb.TagNumber(21)
  $core.bool hasImportData() => $_has(20);
  @$pb.TagNumber(21)
  void clearImportData() => $_clearField(21);
  @$pb.TagNumber(21)
  RecipeImportData ensureImportData() => $_ensure(20);
}

class RecipeImportData extends $pb.GeneratedMessage {
  factory RecipeImportData({
    $core.String? metadataJson,
    $core.Iterable<OriginalMediaReference>? originalMedia,
  }) {
    final result = create();
    if (metadataJson != null) result.metadataJson = metadataJson;
    if (originalMedia != null) result.originalMedia.addAll(originalMedia);
    return result;
  }

  RecipeImportData._();

  factory RecipeImportData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecipeImportData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecipeImportData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'metadataJson')
    ..pPM<OriginalMediaReference>(2, _omitFieldNames ? '' : 'originalMedia',
        subBuilder: OriginalMediaReference.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecipeImportData clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecipeImportData copyWith(void Function(RecipeImportData) updates) =>
      super.copyWith((message) => updates(message as RecipeImportData))
          as RecipeImportData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecipeImportData create() => RecipeImportData._();
  @$core.override
  RecipeImportData createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecipeImportData getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecipeImportData>(create);
  static RecipeImportData? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get metadataJson => $_getSZ(0);
  @$pb.TagNumber(1)
  set metadataJson($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMetadataJson() => $_has(0);
  @$pb.TagNumber(1)
  void clearMetadataJson() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<OriginalMediaReference> get originalMedia => $_getList(1);
}

class OriginalMediaReference extends $pb.GeneratedMessage {
  factory OriginalMediaReference({
    $fixnum.Int64? id,
    $core.String? mediaType,
    $core.String? sourcePath,
    $core.String? sourceUrl,
    $core.String? sourceTitle,
    $core.String? description,
    $fixnum.Int64? importedPhotoId,
    $core.String? createdAt,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (mediaType != null) result.mediaType = mediaType;
    if (sourcePath != null) result.sourcePath = sourcePath;
    if (sourceUrl != null) result.sourceUrl = sourceUrl;
    if (sourceTitle != null) result.sourceTitle = sourceTitle;
    if (description != null) result.description = description;
    if (importedPhotoId != null) result.importedPhotoId = importedPhotoId;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  OriginalMediaReference._();

  factory OriginalMediaReference.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory OriginalMediaReference.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OriginalMediaReference',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'mediaType')
    ..aOS(3, _omitFieldNames ? '' : 'sourcePath')
    ..aOS(4, _omitFieldNames ? '' : 'sourceUrl')
    ..aOS(5, _omitFieldNames ? '' : 'sourceTitle')
    ..aOS(6, _omitFieldNames ? '' : 'description')
    ..aInt64(7, _omitFieldNames ? '' : 'importedPhotoId')
    ..aOS(8, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OriginalMediaReference clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OriginalMediaReference copyWith(
          void Function(OriginalMediaReference) updates) =>
      super.copyWith((message) => updates(message as OriginalMediaReference))
          as OriginalMediaReference;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static OriginalMediaReference create() => OriginalMediaReference._();
  @$core.override
  OriginalMediaReference createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static OriginalMediaReference getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OriginalMediaReference>(create);
  static OriginalMediaReference? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get mediaType => $_getSZ(1);
  @$pb.TagNumber(2)
  set mediaType($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMediaType() => $_has(1);
  @$pb.TagNumber(2)
  void clearMediaType() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get sourcePath => $_getSZ(2);
  @$pb.TagNumber(3)
  set sourcePath($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSourcePath() => $_has(2);
  @$pb.TagNumber(3)
  void clearSourcePath() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get sourceUrl => $_getSZ(3);
  @$pb.TagNumber(4)
  set sourceUrl($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSourceUrl() => $_has(3);
  @$pb.TagNumber(4)
  void clearSourceUrl() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get sourceTitle => $_getSZ(4);
  @$pb.TagNumber(5)
  set sourceTitle($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSourceTitle() => $_has(4);
  @$pb.TagNumber(5)
  void clearSourceTitle() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get description => $_getSZ(5);
  @$pb.TagNumber(6)
  set description($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDescription() => $_has(5);
  @$pb.TagNumber(6)
  void clearDescription() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get importedPhotoId => $_getI64(6);
  @$pb.TagNumber(7)
  set importedPhotoId($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasImportedPhotoId() => $_has(6);
  @$pb.TagNumber(7)
  void clearImportedPhotoId() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get createdAt => $_getSZ(7);
  @$pb.TagNumber(8)
  set createdAt($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCreatedAt() => $_has(7);
  @$pb.TagNumber(8)
  void clearCreatedAt() => $_clearField(8);
}

class IngredientSet extends $pb.GeneratedMessage {
  factory IngredientSet({
    $fixnum.Int64? id,
    $core.String? name,
    $core.Iterable<Ingredient>? ingredients,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (ingredients != null) result.ingredients.addAll(ingredients);
    return result;
  }

  IngredientSet._();

  factory IngredientSet.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory IngredientSet.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'IngredientSet',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..pPM<Ingredient>(3, _omitFieldNames ? '' : 'ingredients',
        subBuilder: Ingredient.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IngredientSet clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IngredientSet copyWith(void Function(IngredientSet) updates) =>
      super.copyWith((message) => updates(message as IngredientSet))
          as IngredientSet;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static IngredientSet create() => IngredientSet._();
  @$core.override
  IngredientSet createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static IngredientSet getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<IngredientSet>(create);
  static IngredientSet? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<Ingredient> get ingredients => $_getList(2);
}

class Ingredient extends $pb.GeneratedMessage {
  factory Ingredient({
    $fixnum.Int64? id,
    $fixnum.Int64? masterIngredientId,
    $core.String? name,
    $core.double? quantity,
    $core.String? unit,
    $core.String? notes,
    $core.bool? isSubRecipe,
    $fixnum.Int64? subRecipeId,
    $fixnum.Int64? unitId,
    MeasurementUnit? measurementUnit,
    $core.String? subRecipeName,
    $core.int? subRecipeServings,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (masterIngredientId != null)
      result.masterIngredientId = masterIngredientId;
    if (name != null) result.name = name;
    if (quantity != null) result.quantity = quantity;
    if (unit != null) result.unit = unit;
    if (notes != null) result.notes = notes;
    if (isSubRecipe != null) result.isSubRecipe = isSubRecipe;
    if (subRecipeId != null) result.subRecipeId = subRecipeId;
    if (unitId != null) result.unitId = unitId;
    if (measurementUnit != null) result.measurementUnit = measurementUnit;
    if (subRecipeName != null) result.subRecipeName = subRecipeName;
    if (subRecipeServings != null) result.subRecipeServings = subRecipeServings;
    return result;
  }

  Ingredient._();

  factory Ingredient.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Ingredient.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Ingredient',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aInt64(2, _omitFieldNames ? '' : 'masterIngredientId')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..aD(4, _omitFieldNames ? '' : 'quantity')
    ..aOS(5, _omitFieldNames ? '' : 'unit')
    ..aOS(6, _omitFieldNames ? '' : 'notes')
    ..aOB(7, _omitFieldNames ? '' : 'isSubRecipe')
    ..aInt64(8, _omitFieldNames ? '' : 'subRecipeId')
    ..aInt64(9, _omitFieldNames ? '' : 'unitId')
    ..aOM<MeasurementUnit>(10, _omitFieldNames ? '' : 'measurementUnit',
        subBuilder: MeasurementUnit.create)
    ..aOS(11, _omitFieldNames ? '' : 'subRecipeName')
    ..aI(12, _omitFieldNames ? '' : 'subRecipeServings')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Ingredient clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Ingredient copyWith(void Function(Ingredient) updates) =>
      super.copyWith((message) => updates(message as Ingredient)) as Ingredient;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Ingredient create() => Ingredient._();
  @$core.override
  Ingredient createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Ingredient getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Ingredient>(create);
  static Ingredient? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get masterIngredientId => $_getI64(1);
  @$pb.TagNumber(2)
  set masterIngredientId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMasterIngredientId() => $_has(1);
  @$pb.TagNumber(2)
  void clearMasterIngredientId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get quantity => $_getN(3);
  @$pb.TagNumber(4)
  set quantity($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasQuantity() => $_has(3);
  @$pb.TagNumber(4)
  void clearQuantity() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get unit => $_getSZ(4);
  @$pb.TagNumber(5)
  set unit($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasUnit() => $_has(4);
  @$pb.TagNumber(5)
  void clearUnit() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get notes => $_getSZ(5);
  @$pb.TagNumber(6)
  set notes($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasNotes() => $_has(5);
  @$pb.TagNumber(6)
  void clearNotes() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get isSubRecipe => $_getBF(6);
  @$pb.TagNumber(7)
  set isSubRecipe($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasIsSubRecipe() => $_has(6);
  @$pb.TagNumber(7)
  void clearIsSubRecipe() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get subRecipeId => $_getI64(7);
  @$pb.TagNumber(8)
  set subRecipeId($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasSubRecipeId() => $_has(7);
  @$pb.TagNumber(8)
  void clearSubRecipeId() => $_clearField(8);

  @$pb.TagNumber(9)
  $fixnum.Int64 get unitId => $_getI64(8);
  @$pb.TagNumber(9)
  set unitId($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasUnitId() => $_has(8);
  @$pb.TagNumber(9)
  void clearUnitId() => $_clearField(9);

  @$pb.TagNumber(10)
  MeasurementUnit get measurementUnit => $_getN(9);
  @$pb.TagNumber(10)
  set measurementUnit(MeasurementUnit value) => $_setField(10, value);
  @$pb.TagNumber(10)
  $core.bool hasMeasurementUnit() => $_has(9);
  @$pb.TagNumber(10)
  void clearMeasurementUnit() => $_clearField(10);
  @$pb.TagNumber(10)
  MeasurementUnit ensureMeasurementUnit() => $_ensure(9);

  @$pb.TagNumber(11)
  $core.String get subRecipeName => $_getSZ(10);
  @$pb.TagNumber(11)
  set subRecipeName($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasSubRecipeName() => $_has(10);
  @$pb.TagNumber(11)
  void clearSubRecipeName() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get subRecipeServings => $_getIZ(11);
  @$pb.TagNumber(12)
  set subRecipeServings($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasSubRecipeServings() => $_has(11);
  @$pb.TagNumber(12)
  void clearSubRecipeServings() => $_clearField(12);
}

class Instruction extends $pb.GeneratedMessage {
  factory Instruction({
    $fixnum.Int64? id,
    $core.int? stepNumber,
    $core.String? description,
    $core.int? durationMinutes,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (stepNumber != null) result.stepNumber = stepNumber;
    if (description != null) result.description = description;
    if (durationMinutes != null) result.durationMinutes = durationMinutes;
    return result;
  }

  Instruction._();

  factory Instruction.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Instruction.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Instruction',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aI(2, _omitFieldNames ? '' : 'stepNumber')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aI(4, _omitFieldNames ? '' : 'durationMinutes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Instruction clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Instruction copyWith(void Function(Instruction) updates) =>
      super.copyWith((message) => updates(message as Instruction))
          as Instruction;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Instruction create() => Instruction._();
  @$core.override
  Instruction createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Instruction getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Instruction>(create);
  static Instruction? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get stepNumber => $_getIZ(1);
  @$pb.TagNumber(2)
  set stepNumber($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStepNumber() => $_has(1);
  @$pb.TagNumber(2)
  void clearStepNumber() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get description => $_getSZ(2);
  @$pb.TagNumber(3)
  set description($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDescription() => $_has(2);
  @$pb.TagNumber(3)
  void clearDescription() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get durationMinutes => $_getIZ(3);
  @$pb.TagNumber(4)
  set durationMinutes($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDurationMinutes() => $_has(3);
  @$pb.TagNumber(4)
  void clearDurationMinutes() => $_clearField(4);
}

class MasterIngredient extends $pb.GeneratedMessage {
  factory MasterIngredient({
    $fixnum.Int64? id,
    $core.String? name,
    $core.String? category,
    $core.double? densityGMl,
    $core.double? proteinContent,
    $core.double? fatContent,
    $core.double? moistureContent,
    $core.String? glutenLevel,
    $core.Iterable<$core.String>? commonUnits,
    $core.Iterable<Substitution>? substitutions,
    $core.Iterable<TaxonomyNode>? ingredientTaxonomies,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (category != null) result.category = category;
    if (densityGMl != null) result.densityGMl = densityGMl;
    if (proteinContent != null) result.proteinContent = proteinContent;
    if (fatContent != null) result.fatContent = fatContent;
    if (moistureContent != null) result.moistureContent = moistureContent;
    if (glutenLevel != null) result.glutenLevel = glutenLevel;
    if (commonUnits != null) result.commonUnits.addAll(commonUnits);
    if (substitutions != null) result.substitutions.addAll(substitutions);
    if (ingredientTaxonomies != null)
      result.ingredientTaxonomies.addAll(ingredientTaxonomies);
    return result;
  }

  MasterIngredient._();

  factory MasterIngredient.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory MasterIngredient.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MasterIngredient',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'category')
    ..aD(4, _omitFieldNames ? '' : 'densityGMl')
    ..aD(5, _omitFieldNames ? '' : 'proteinContent')
    ..aD(6, _omitFieldNames ? '' : 'fatContent')
    ..aD(7, _omitFieldNames ? '' : 'moistureContent')
    ..aOS(8, _omitFieldNames ? '' : 'glutenLevel')
    ..pPS(9, _omitFieldNames ? '' : 'commonUnits')
    ..pPM<Substitution>(10, _omitFieldNames ? '' : 'substitutions',
        subBuilder: Substitution.create)
    ..pPM<TaxonomyNode>(11, _omitFieldNames ? '' : 'ingredientTaxonomies',
        subBuilder: TaxonomyNode.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MasterIngredient clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MasterIngredient copyWith(void Function(MasterIngredient) updates) =>
      super.copyWith((message) => updates(message as MasterIngredient))
          as MasterIngredient;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static MasterIngredient create() => MasterIngredient._();
  @$core.override
  MasterIngredient createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static MasterIngredient getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MasterIngredient>(create);
  static MasterIngredient? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get category => $_getSZ(2);
  @$pb.TagNumber(3)
  set category($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCategory() => $_has(2);
  @$pb.TagNumber(3)
  void clearCategory() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get densityGMl => $_getN(3);
  @$pb.TagNumber(4)
  set densityGMl($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDensityGMl() => $_has(3);
  @$pb.TagNumber(4)
  void clearDensityGMl() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get proteinContent => $_getN(4);
  @$pb.TagNumber(5)
  set proteinContent($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasProteinContent() => $_has(4);
  @$pb.TagNumber(5)
  void clearProteinContent() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.double get fatContent => $_getN(5);
  @$pb.TagNumber(6)
  set fatContent($core.double value) => $_setDouble(5, value);
  @$pb.TagNumber(6)
  $core.bool hasFatContent() => $_has(5);
  @$pb.TagNumber(6)
  void clearFatContent() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.double get moistureContent => $_getN(6);
  @$pb.TagNumber(7)
  set moistureContent($core.double value) => $_setDouble(6, value);
  @$pb.TagNumber(7)
  $core.bool hasMoistureContent() => $_has(6);
  @$pb.TagNumber(7)
  void clearMoistureContent() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get glutenLevel => $_getSZ(7);
  @$pb.TagNumber(8)
  set glutenLevel($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasGlutenLevel() => $_has(7);
  @$pb.TagNumber(8)
  void clearGlutenLevel() => $_clearField(8);

  @$pb.TagNumber(9)
  $pb.PbList<$core.String> get commonUnits => $_getList(8);

  @$pb.TagNumber(10)
  $pb.PbList<Substitution> get substitutions => $_getList(9);

  @$pb.TagNumber(11)
  $pb.PbList<TaxonomyNode> get ingredientTaxonomies => $_getList(10);
}

class Substitution extends $pb.GeneratedMessage {
  factory Substitution({
    $core.String? ingredientName,
    $core.double? ratio,
    $core.String? notes,
  }) {
    final result = create();
    if (ingredientName != null) result.ingredientName = ingredientName;
    if (ratio != null) result.ratio = ratio;
    if (notes != null) result.notes = notes;
    return result;
  }

  Substitution._();

  factory Substitution.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Substitution.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Substitution',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'ingredientName')
    ..aD(2, _omitFieldNames ? '' : 'ratio')
    ..aOS(3, _omitFieldNames ? '' : 'notes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Substitution clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Substitution copyWith(void Function(Substitution) updates) =>
      super.copyWith((message) => updates(message as Substitution))
          as Substitution;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Substitution create() => Substitution._();
  @$core.override
  Substitution createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static Substitution getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Substitution>(create);
  static Substitution? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get ingredientName => $_getSZ(0);
  @$pb.TagNumber(1)
  set ingredientName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIngredientName() => $_has(0);
  @$pb.TagNumber(1)
  void clearIngredientName() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get ratio => $_getN(1);
  @$pb.TagNumber(2)
  set ratio($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRatio() => $_has(1);
  @$pb.TagNumber(2)
  void clearRatio() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get notes => $_getSZ(2);
  @$pb.TagNumber(3)
  set notes($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNotes() => $_has(2);
  @$pb.TagNumber(3)
  void clearNotes() => $_clearField(3);
}

class BakingForm extends $pb.GeneratedMessage {
  factory BakingForm({
    $fixnum.Int64? id,
    $core.String? name,
    $core.String? shape,
    $core.double? volumeMl,
    $core.double? surfaceAreaCm2,
    $core.double? diameterCm,
    $core.double? lengthCm,
    $core.double? widthCm,
    $core.double? heightCm,
    $core.bool? isStandard,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (shape != null) result.shape = shape;
    if (volumeMl != null) result.volumeMl = volumeMl;
    if (surfaceAreaCm2 != null) result.surfaceAreaCm2 = surfaceAreaCm2;
    if (diameterCm != null) result.diameterCm = diameterCm;
    if (lengthCm != null) result.lengthCm = lengthCm;
    if (widthCm != null) result.widthCm = widthCm;
    if (heightCm != null) result.heightCm = heightCm;
    if (isStandard != null) result.isStandard = isStandard;
    return result;
  }

  BakingForm._();

  factory BakingForm.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory BakingForm.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BakingForm',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'shape')
    ..aD(4, _omitFieldNames ? '' : 'volumeMl')
    ..aD(5, _omitFieldNames ? '' : 'surfaceAreaCm2')
    ..aD(6, _omitFieldNames ? '' : 'diameterCm')
    ..aD(7, _omitFieldNames ? '' : 'lengthCm')
    ..aD(8, _omitFieldNames ? '' : 'widthCm')
    ..aD(9, _omitFieldNames ? '' : 'heightCm')
    ..aOB(10, _omitFieldNames ? '' : 'isStandard')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BakingForm clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BakingForm copyWith(void Function(BakingForm) updates) =>
      super.copyWith((message) => updates(message as BakingForm)) as BakingForm;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static BakingForm create() => BakingForm._();
  @$core.override
  BakingForm createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static BakingForm getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BakingForm>(create);
  static BakingForm? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get shape => $_getSZ(2);
  @$pb.TagNumber(3)
  set shape($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasShape() => $_has(2);
  @$pb.TagNumber(3)
  void clearShape() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get volumeMl => $_getN(3);
  @$pb.TagNumber(4)
  set volumeMl($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVolumeMl() => $_has(3);
  @$pb.TagNumber(4)
  void clearVolumeMl() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get surfaceAreaCm2 => $_getN(4);
  @$pb.TagNumber(5)
  set surfaceAreaCm2($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSurfaceAreaCm2() => $_has(4);
  @$pb.TagNumber(5)
  void clearSurfaceAreaCm2() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.double get diameterCm => $_getN(5);
  @$pb.TagNumber(6)
  set diameterCm($core.double value) => $_setDouble(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDiameterCm() => $_has(5);
  @$pb.TagNumber(6)
  void clearDiameterCm() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.double get lengthCm => $_getN(6);
  @$pb.TagNumber(7)
  set lengthCm($core.double value) => $_setDouble(6, value);
  @$pb.TagNumber(7)
  $core.bool hasLengthCm() => $_has(6);
  @$pb.TagNumber(7)
  void clearLengthCm() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.double get widthCm => $_getN(7);
  @$pb.TagNumber(8)
  set widthCm($core.double value) => $_setDouble(7, value);
  @$pb.TagNumber(8)
  $core.bool hasWidthCm() => $_has(7);
  @$pb.TagNumber(8)
  void clearWidthCm() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.double get heightCm => $_getN(8);
  @$pb.TagNumber(9)
  set heightCm($core.double value) => $_setDouble(8, value);
  @$pb.TagNumber(9)
  $core.bool hasHeightCm() => $_has(8);
  @$pb.TagNumber(9)
  void clearHeightCm() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get isStandard => $_getBF(9);
  @$pb.TagNumber(10)
  set isStandard($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasIsStandard() => $_has(9);
  @$pb.TagNumber(10)
  void clearIsStandard() => $_clearField(10);
}

class TaxonomyNode extends $pb.GeneratedMessage {
  factory TaxonomyNode({
    $fixnum.Int64? id,
    TaxonomyType? taxonomyType,
    $core.String? name,
    $fixnum.Int64? parentId,
    $core.String? description,
    $core.String? icon,
    $core.String? color,
    $core.int? sortOrder,
    $core.Iterable<TaxonomyNode>? children,
    $core.String? fullPath,
    $core.int? directRecipeCount,
    $core.int? totalRecipeCount,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (taxonomyType != null) result.taxonomyType = taxonomyType;
    if (name != null) result.name = name;
    if (parentId != null) result.parentId = parentId;
    if (description != null) result.description = description;
    if (icon != null) result.icon = icon;
    if (color != null) result.color = color;
    if (sortOrder != null) result.sortOrder = sortOrder;
    if (children != null) result.children.addAll(children);
    if (fullPath != null) result.fullPath = fullPath;
    if (directRecipeCount != null) result.directRecipeCount = directRecipeCount;
    if (totalRecipeCount != null) result.totalRecipeCount = totalRecipeCount;
    return result;
  }

  TaxonomyNode._();

  factory TaxonomyNode.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory TaxonomyNode.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TaxonomyNode',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aE<TaxonomyType>(2, _omitFieldNames ? '' : 'taxonomyType',
        enumValues: TaxonomyType.values)
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..aInt64(4, _omitFieldNames ? '' : 'parentId')
    ..aOS(5, _omitFieldNames ? '' : 'description')
    ..aOS(6, _omitFieldNames ? '' : 'icon')
    ..aOS(7, _omitFieldNames ? '' : 'color')
    ..aI(8, _omitFieldNames ? '' : 'sortOrder')
    ..pPM<TaxonomyNode>(9, _omitFieldNames ? '' : 'children',
        subBuilder: TaxonomyNode.create)
    ..aOS(10, _omitFieldNames ? '' : 'fullPath')
    ..aI(11, _omitFieldNames ? '' : 'directRecipeCount')
    ..aI(12, _omitFieldNames ? '' : 'totalRecipeCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TaxonomyNode clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TaxonomyNode copyWith(void Function(TaxonomyNode) updates) =>
      super.copyWith((message) => updates(message as TaxonomyNode))
          as TaxonomyNode;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static TaxonomyNode create() => TaxonomyNode._();
  @$core.override
  TaxonomyNode createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static TaxonomyNode getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TaxonomyNode>(create);
  static TaxonomyNode? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  TaxonomyType get taxonomyType => $_getN(1);
  @$pb.TagNumber(2)
  set taxonomyType(TaxonomyType value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasTaxonomyType() => $_has(1);
  @$pb.TagNumber(2)
  void clearTaxonomyType() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get parentId => $_getI64(3);
  @$pb.TagNumber(4)
  set parentId($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasParentId() => $_has(3);
  @$pb.TagNumber(4)
  void clearParentId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get description => $_getSZ(4);
  @$pb.TagNumber(5)
  set description($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDescription() => $_has(4);
  @$pb.TagNumber(5)
  void clearDescription() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get icon => $_getSZ(5);
  @$pb.TagNumber(6)
  set icon($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasIcon() => $_has(5);
  @$pb.TagNumber(6)
  void clearIcon() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get color => $_getSZ(6);
  @$pb.TagNumber(7)
  set color($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasColor() => $_has(6);
  @$pb.TagNumber(7)
  void clearColor() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get sortOrder => $_getIZ(7);
  @$pb.TagNumber(8)
  set sortOrder($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasSortOrder() => $_has(7);
  @$pb.TagNumber(8)
  void clearSortOrder() => $_clearField(8);

  @$pb.TagNumber(9)
  $pb.PbList<TaxonomyNode> get children => $_getList(8);

  @$pb.TagNumber(10)
  $core.String get fullPath => $_getSZ(9);
  @$pb.TagNumber(10)
  set fullPath($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasFullPath() => $_has(9);
  @$pb.TagNumber(10)
  void clearFullPath() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get directRecipeCount => $_getIZ(10);
  @$pb.TagNumber(11)
  set directRecipeCount($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasDirectRecipeCount() => $_has(10);
  @$pb.TagNumber(11)
  void clearDirectRecipeCount() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get totalRecipeCount => $_getIZ(11);
  @$pb.TagNumber(12)
  set totalRecipeCount($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasTotalRecipeCount() => $_has(11);
  @$pb.TagNumber(12)
  void clearTotalRecipeCount() => $_clearField(12);
}

class MeasurementUnit extends $pb.GeneratedMessage {
  factory MeasurementUnit({
    $fixnum.Int64? id,
    $core.String? name,
    $core.String? abbreviation,
    PhysicalEntity? physicalEntity,
    $core.double? toBaseFactor,
    $core.String? description,
    $core.bool? isBaseUnit,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (abbreviation != null) result.abbreviation = abbreviation;
    if (physicalEntity != null) result.physicalEntity = physicalEntity;
    if (toBaseFactor != null) result.toBaseFactor = toBaseFactor;
    if (description != null) result.description = description;
    if (isBaseUnit != null) result.isBaseUnit = isBaseUnit;
    return result;
  }

  MeasurementUnit._();

  factory MeasurementUnit.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory MeasurementUnit.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MeasurementUnit',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'abbreviation')
    ..aE<PhysicalEntity>(4, _omitFieldNames ? '' : 'physicalEntity',
        enumValues: PhysicalEntity.values)
    ..aD(5, _omitFieldNames ? '' : 'toBaseFactor')
    ..aOS(6, _omitFieldNames ? '' : 'description')
    ..aOB(7, _omitFieldNames ? '' : 'isBaseUnit')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MeasurementUnit clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MeasurementUnit copyWith(void Function(MeasurementUnit) updates) =>
      super.copyWith((message) => updates(message as MeasurementUnit))
          as MeasurementUnit;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static MeasurementUnit create() => MeasurementUnit._();
  @$core.override
  MeasurementUnit createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static MeasurementUnit getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MeasurementUnit>(create);
  static MeasurementUnit? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get abbreviation => $_getSZ(2);
  @$pb.TagNumber(3)
  set abbreviation($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAbbreviation() => $_has(2);
  @$pb.TagNumber(3)
  void clearAbbreviation() => $_clearField(3);

  @$pb.TagNumber(4)
  PhysicalEntity get physicalEntity => $_getN(3);
  @$pb.TagNumber(4)
  set physicalEntity(PhysicalEntity value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasPhysicalEntity() => $_has(3);
  @$pb.TagNumber(4)
  void clearPhysicalEntity() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get toBaseFactor => $_getN(4);
  @$pb.TagNumber(5)
  set toBaseFactor($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasToBaseFactor() => $_has(4);
  @$pb.TagNumber(5)
  void clearToBaseFactor() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get description => $_getSZ(5);
  @$pb.TagNumber(6)
  set description($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDescription() => $_has(5);
  @$pb.TagNumber(6)
  void clearDescription() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get isBaseUnit => $_getBF(6);
  @$pb.TagNumber(7)
  set isBaseUnit($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasIsBaseUnit() => $_has(6);
  @$pb.TagNumber(7)
  void clearIsBaseUnit() => $_clearField(7);
}

class RecipePhoto extends $pb.GeneratedMessage {
  factory RecipePhoto({
    $fixnum.Int64? id,
    $fixnum.Int64? recipeId,
    $core.String? filename,
    $core.String? originalFilename,
    $fixnum.Int64? fileSizeBytes,
    $core.int? width,
    $core.int? height,
    $core.String? mimeType,
    $core.String? description,
    $core.int? orderIndex,
    $core.bool? isPrimary,
    $core.String? createdAt,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (recipeId != null) result.recipeId = recipeId;
    if (filename != null) result.filename = filename;
    if (originalFilename != null) result.originalFilename = originalFilename;
    if (fileSizeBytes != null) result.fileSizeBytes = fileSizeBytes;
    if (width != null) result.width = width;
    if (height != null) result.height = height;
    if (mimeType != null) result.mimeType = mimeType;
    if (description != null) result.description = description;
    if (orderIndex != null) result.orderIndex = orderIndex;
    if (isPrimary != null) result.isPrimary = isPrimary;
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  RecipePhoto._();

  factory RecipePhoto.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecipePhoto.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecipePhoto',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aInt64(2, _omitFieldNames ? '' : 'recipeId')
    ..aOS(3, _omitFieldNames ? '' : 'filename')
    ..aOS(4, _omitFieldNames ? '' : 'originalFilename')
    ..aInt64(5, _omitFieldNames ? '' : 'fileSizeBytes')
    ..aI(6, _omitFieldNames ? '' : 'width')
    ..aI(7, _omitFieldNames ? '' : 'height')
    ..aOS(8, _omitFieldNames ? '' : 'mimeType')
    ..aOS(9, _omitFieldNames ? '' : 'description')
    ..aI(10, _omitFieldNames ? '' : 'orderIndex')
    ..aOB(11, _omitFieldNames ? '' : 'isPrimary')
    ..aOS(12, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecipePhoto clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecipePhoto copyWith(void Function(RecipePhoto) updates) =>
      super.copyWith((message) => updates(message as RecipePhoto))
          as RecipePhoto;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecipePhoto create() => RecipePhoto._();
  @$core.override
  RecipePhoto createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecipePhoto getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecipePhoto>(create);
  static RecipePhoto? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get recipeId => $_getI64(1);
  @$pb.TagNumber(2)
  set recipeId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRecipeId() => $_has(1);
  @$pb.TagNumber(2)
  void clearRecipeId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get filename => $_getSZ(2);
  @$pb.TagNumber(3)
  set filename($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFilename() => $_has(2);
  @$pb.TagNumber(3)
  void clearFilename() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get originalFilename => $_getSZ(3);
  @$pb.TagNumber(4)
  set originalFilename($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOriginalFilename() => $_has(3);
  @$pb.TagNumber(4)
  void clearOriginalFilename() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get fileSizeBytes => $_getI64(4);
  @$pb.TagNumber(5)
  set fileSizeBytes($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasFileSizeBytes() => $_has(4);
  @$pb.TagNumber(5)
  void clearFileSizeBytes() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get width => $_getIZ(5);
  @$pb.TagNumber(6)
  set width($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasWidth() => $_has(5);
  @$pb.TagNumber(6)
  void clearWidth() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get height => $_getIZ(6);
  @$pb.TagNumber(7)
  set height($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasHeight() => $_has(6);
  @$pb.TagNumber(7)
  void clearHeight() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get mimeType => $_getSZ(7);
  @$pb.TagNumber(8)
  set mimeType($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasMimeType() => $_has(7);
  @$pb.TagNumber(8)
  void clearMimeType() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get description => $_getSZ(8);
  @$pb.TagNumber(9)
  set description($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasDescription() => $_has(8);
  @$pb.TagNumber(9)
  void clearDescription() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get orderIndex => $_getIZ(9);
  @$pb.TagNumber(10)
  set orderIndex($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasOrderIndex() => $_has(9);
  @$pb.TagNumber(10)
  void clearOrderIndex() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.bool get isPrimary => $_getBF(10);
  @$pb.TagNumber(11)
  set isPrimary($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasIsPrimary() => $_has(10);
  @$pb.TagNumber(11)
  void clearIsPrimary() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get createdAt => $_getSZ(11);
  @$pb.TagNumber(12)
  set createdAt($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasCreatedAt() => $_has(11);
  @$pb.TagNumber(12)
  void clearCreatedAt() => $_clearField(12);
}

/// Recipe CRUD
class GetRecipeRequest extends $pb.GeneratedMessage {
  factory GetRecipeRequest({
    $fixnum.Int64? id,
  }) {
    final result = create();
    if (id != null) result.id = id;
    return result;
  }

  GetRecipeRequest._();

  factory GetRecipeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetRecipeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetRecipeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetRecipeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetRecipeRequest copyWith(void Function(GetRecipeRequest) updates) =>
      super.copyWith((message) => updates(message as GetRecipeRequest))
          as GetRecipeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetRecipeRequest create() => GetRecipeRequest._();
  @$core.override
  GetRecipeRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetRecipeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetRecipeRequest>(create);
  static GetRecipeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

enum GetRecipeResponse_Result { recipe, error, notSet }

class GetRecipeResponse extends $pb.GeneratedMessage {
  factory GetRecipeResponse({
    RecipeWithDetails? recipe,
    $core.String? error,
  }) {
    final result = create();
    if (recipe != null) result.recipe = recipe;
    if (error != null) result.error = error;
    return result;
  }

  GetRecipeResponse._();

  factory GetRecipeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetRecipeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, GetRecipeResponse_Result>
      _GetRecipeResponse_ResultByTag = {
    1: GetRecipeResponse_Result.recipe,
    2: GetRecipeResponse_Result.error,
    0: GetRecipeResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetRecipeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<RecipeWithDetails>(1, _omitFieldNames ? '' : 'recipe',
        subBuilder: RecipeWithDetails.create)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetRecipeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetRecipeResponse copyWith(void Function(GetRecipeResponse) updates) =>
      super.copyWith((message) => updates(message as GetRecipeResponse))
          as GetRecipeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetRecipeResponse create() => GetRecipeResponse._();
  @$core.override
  GetRecipeResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetRecipeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetRecipeResponse>(create);
  static GetRecipeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  GetRecipeResponse_Result whichResult() =>
      _GetRecipeResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  RecipeWithDetails get recipe => $_getN(0);
  @$pb.TagNumber(1)
  set recipe(RecipeWithDetails value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasRecipe() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecipe() => $_clearField(1);
  @$pb.TagNumber(1)
  RecipeWithDetails ensureRecipe() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class RecipeWithDetails extends $pb.GeneratedMessage {
  factory RecipeWithDetails({
    Recipe? recipe,
    BakingForm? originalForm,
    $core.Iterable<RecipePhoto>? photos,
  }) {
    final result = create();
    if (recipe != null) result.recipe = recipe;
    if (originalForm != null) result.originalForm = originalForm;
    if (photos != null) result.photos.addAll(photos);
    return result;
  }

  RecipeWithDetails._();

  factory RecipeWithDetails.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecipeWithDetails.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecipeWithDetails',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aOM<Recipe>(1, _omitFieldNames ? '' : 'recipe', subBuilder: Recipe.create)
    ..aOM<BakingForm>(2, _omitFieldNames ? '' : 'originalForm',
        subBuilder: BakingForm.create)
    ..pPM<RecipePhoto>(3, _omitFieldNames ? '' : 'photos',
        subBuilder: RecipePhoto.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecipeWithDetails clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecipeWithDetails copyWith(void Function(RecipeWithDetails) updates) =>
      super.copyWith((message) => updates(message as RecipeWithDetails))
          as RecipeWithDetails;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecipeWithDetails create() => RecipeWithDetails._();
  @$core.override
  RecipeWithDetails createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecipeWithDetails getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecipeWithDetails>(create);
  static RecipeWithDetails? _defaultInstance;

  @$pb.TagNumber(1)
  Recipe get recipe => $_getN(0);
  @$pb.TagNumber(1)
  set recipe(Recipe value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasRecipe() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecipe() => $_clearField(1);
  @$pb.TagNumber(1)
  Recipe ensureRecipe() => $_ensure(0);

  @$pb.TagNumber(2)
  BakingForm get originalForm => $_getN(1);
  @$pb.TagNumber(2)
  set originalForm(BakingForm value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasOriginalForm() => $_has(1);
  @$pb.TagNumber(2)
  void clearOriginalForm() => $_clearField(2);
  @$pb.TagNumber(2)
  BakingForm ensureOriginalForm() => $_ensure(1);

  @$pb.TagNumber(3)
  $pb.PbList<RecipePhoto> get photos => $_getList(2);
}

class ListRecipesRequest extends $pb.GeneratedMessage {
  factory ListRecipesRequest({
    $core.int? limit,
    $core.int? offset,
  }) {
    final result = create();
    if (limit != null) result.limit = limit;
    if (offset != null) result.offset = offset;
    return result;
  }

  ListRecipesRequest._();

  factory ListRecipesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListRecipesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListRecipesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'limit')
    ..aI(2, _omitFieldNames ? '' : 'offset')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListRecipesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListRecipesRequest copyWith(void Function(ListRecipesRequest) updates) =>
      super.copyWith((message) => updates(message as ListRecipesRequest))
          as ListRecipesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListRecipesRequest create() => ListRecipesRequest._();
  @$core.override
  ListRecipesRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ListRecipesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListRecipesRequest>(create);
  static ListRecipesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get limit => $_getIZ(0);
  @$pb.TagNumber(1)
  set limit($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLimit() => $_has(0);
  @$pb.TagNumber(1)
  void clearLimit() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get offset => $_getIZ(1);
  @$pb.TagNumber(2)
  set offset($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOffset() => $_has(1);
  @$pb.TagNumber(2)
  void clearOffset() => $_clearField(2);
}

enum ListRecipesResponse_Result { recipes, error, notSet }

class ListRecipesResponse extends $pb.GeneratedMessage {
  factory ListRecipesResponse({
    RecipeList? recipes,
    $core.String? error,
  }) {
    final result = create();
    if (recipes != null) result.recipes = recipes;
    if (error != null) result.error = error;
    return result;
  }

  ListRecipesResponse._();

  factory ListRecipesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListRecipesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, ListRecipesResponse_Result>
      _ListRecipesResponse_ResultByTag = {
    1: ListRecipesResponse_Result.recipes,
    2: ListRecipesResponse_Result.error,
    0: ListRecipesResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListRecipesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<RecipeList>(1, _omitFieldNames ? '' : 'recipes',
        subBuilder: RecipeList.create)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListRecipesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListRecipesResponse copyWith(void Function(ListRecipesResponse) updates) =>
      super.copyWith((message) => updates(message as ListRecipesResponse))
          as ListRecipesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListRecipesResponse create() => ListRecipesResponse._();
  @$core.override
  ListRecipesResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ListRecipesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListRecipesResponse>(create);
  static ListRecipesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  ListRecipesResponse_Result whichResult() =>
      _ListRecipesResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  RecipeList get recipes => $_getN(0);
  @$pb.TagNumber(1)
  set recipes(RecipeList value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasRecipes() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecipes() => $_clearField(1);
  @$pb.TagNumber(1)
  RecipeList ensureRecipes() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class RecipeList extends $pb.GeneratedMessage {
  factory RecipeList({
    $core.Iterable<RecipeSummary>? recipes,
    $core.int? totalCount,
  }) {
    final result = create();
    if (recipes != null) result.recipes.addAll(recipes);
    if (totalCount != null) result.totalCount = totalCount;
    return result;
  }

  RecipeList._();

  factory RecipeList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecipeList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecipeList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..pPM<RecipeSummary>(1, _omitFieldNames ? '' : 'recipes',
        subBuilder: RecipeSummary.create)
    ..aI(2, _omitFieldNames ? '' : 'totalCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecipeList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecipeList copyWith(void Function(RecipeList) updates) =>
      super.copyWith((message) => updates(message as RecipeList)) as RecipeList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecipeList create() => RecipeList._();
  @$core.override
  RecipeList createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecipeList getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecipeList>(create);
  static RecipeList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<RecipeSummary> get recipes => $_getList(0);

  @$pb.TagNumber(2)
  $core.int get totalCount => $_getIZ(1);
  @$pb.TagNumber(2)
  set totalCount($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotalCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotalCount() => $_clearField(2);
}

class RecipeSummary extends $pb.GeneratedMessage {
  factory RecipeSummary({
    $fixnum.Int64? id,
    $core.String? name,
    $core.String? category,
    $core.String? difficulty,
    $core.Iterable<$core.String>? tags,
    $core.int? totalTimeMinutes,
    $core.int? servings,
    $fixnum.Int64? primaryPhotoId,
    $core.Iterable<TaxonomyNode>? categories,
    $core.Iterable<TaxonomyNode>? taxonomyTags,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (category != null) result.category = category;
    if (difficulty != null) result.difficulty = difficulty;
    if (tags != null) result.tags.addAll(tags);
    if (totalTimeMinutes != null) result.totalTimeMinutes = totalTimeMinutes;
    if (servings != null) result.servings = servings;
    if (primaryPhotoId != null) result.primaryPhotoId = primaryPhotoId;
    if (categories != null) result.categories.addAll(categories);
    if (taxonomyTags != null) result.taxonomyTags.addAll(taxonomyTags);
    return result;
  }

  RecipeSummary._();

  factory RecipeSummary.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecipeSummary.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecipeSummary',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'category')
    ..aOS(4, _omitFieldNames ? '' : 'difficulty')
    ..pPS(5, _omitFieldNames ? '' : 'tags')
    ..aI(6, _omitFieldNames ? '' : 'totalTimeMinutes')
    ..aI(7, _omitFieldNames ? '' : 'servings')
    ..aInt64(8, _omitFieldNames ? '' : 'primaryPhotoId')
    ..pPM<TaxonomyNode>(9, _omitFieldNames ? '' : 'categories',
        subBuilder: TaxonomyNode.create)
    ..pPM<TaxonomyNode>(10, _omitFieldNames ? '' : 'taxonomyTags',
        subBuilder: TaxonomyNode.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecipeSummary clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecipeSummary copyWith(void Function(RecipeSummary) updates) =>
      super.copyWith((message) => updates(message as RecipeSummary))
          as RecipeSummary;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecipeSummary create() => RecipeSummary._();
  @$core.override
  RecipeSummary createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RecipeSummary getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecipeSummary>(create);
  static RecipeSummary? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get category => $_getSZ(2);
  @$pb.TagNumber(3)
  set category($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCategory() => $_has(2);
  @$pb.TagNumber(3)
  void clearCategory() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get difficulty => $_getSZ(3);
  @$pb.TagNumber(4)
  set difficulty($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDifficulty() => $_has(3);
  @$pb.TagNumber(4)
  void clearDifficulty() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get tags => $_getList(4);

  @$pb.TagNumber(6)
  $core.int get totalTimeMinutes => $_getIZ(5);
  @$pb.TagNumber(6)
  set totalTimeMinutes($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTotalTimeMinutes() => $_has(5);
  @$pb.TagNumber(6)
  void clearTotalTimeMinutes() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get servings => $_getIZ(6);
  @$pb.TagNumber(7)
  set servings($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasServings() => $_has(6);
  @$pb.TagNumber(7)
  void clearServings() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get primaryPhotoId => $_getI64(7);
  @$pb.TagNumber(8)
  set primaryPhotoId($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasPrimaryPhotoId() => $_has(7);
  @$pb.TagNumber(8)
  void clearPrimaryPhotoId() => $_clearField(8);

  @$pb.TagNumber(9)
  $pb.PbList<TaxonomyNode> get categories => $_getList(8);

  @$pb.TagNumber(10)
  $pb.PbList<TaxonomyNode> get taxonomyTags => $_getList(9);
}

enum CreateRecipeResponse_Result { id, error, notSet }

class CreateRecipeResponse extends $pb.GeneratedMessage {
  factory CreateRecipeResponse({
    $fixnum.Int64? id,
    $core.String? error,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (error != null) result.error = error;
    return result;
  }

  CreateRecipeResponse._();

  factory CreateRecipeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateRecipeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, CreateRecipeResponse_Result>
      _CreateRecipeResponse_ResultByTag = {
    1: CreateRecipeResponse_Result.id,
    2: CreateRecipeResponse_Result.error,
    0: CreateRecipeResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateRecipeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateRecipeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateRecipeResponse copyWith(void Function(CreateRecipeResponse) updates) =>
      super.copyWith((message) => updates(message as CreateRecipeResponse))
          as CreateRecipeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateRecipeResponse create() => CreateRecipeResponse._();
  @$core.override
  CreateRecipeResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static CreateRecipeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateRecipeResponse>(create);
  static CreateRecipeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  CreateRecipeResponse_Result whichResult() =>
      _CreateRecipeResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

enum UpdateRecipeResponse_Result { success, error, notSet }

class UpdateRecipeResponse extends $pb.GeneratedMessage {
  factory UpdateRecipeResponse({
    $core.bool? success,
    $core.String? error,
  }) {
    final result = create();
    if (success != null) result.success = success;
    if (error != null) result.error = error;
    return result;
  }

  UpdateRecipeResponse._();

  factory UpdateRecipeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory UpdateRecipeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, UpdateRecipeResponse_Result>
      _UpdateRecipeResponse_ResultByTag = {
    1: UpdateRecipeResponse_Result.success,
    2: UpdateRecipeResponse_Result.error,
    0: UpdateRecipeResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateRecipeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOB(1, _omitFieldNames ? '' : 'success')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateRecipeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateRecipeResponse copyWith(void Function(UpdateRecipeResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateRecipeResponse))
          as UpdateRecipeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UpdateRecipeResponse create() => UpdateRecipeResponse._();
  @$core.override
  UpdateRecipeResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static UpdateRecipeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateRecipeResponse>(create);
  static UpdateRecipeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  UpdateRecipeResponse_Result whichResult() =>
      _UpdateRecipeResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.bool get success => $_getBF(0);
  @$pb.TagNumber(1)
  set success($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSuccess() => $_has(0);
  @$pb.TagNumber(1)
  void clearSuccess() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class DeleteRecipeRequest extends $pb.GeneratedMessage {
  factory DeleteRecipeRequest({
    $fixnum.Int64? id,
  }) {
    final result = create();
    if (id != null) result.id = id;
    return result;
  }

  DeleteRecipeRequest._();

  factory DeleteRecipeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DeleteRecipeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteRecipeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteRecipeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteRecipeRequest copyWith(void Function(DeleteRecipeRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteRecipeRequest))
          as DeleteRecipeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeleteRecipeRequest create() => DeleteRecipeRequest._();
  @$core.override
  DeleteRecipeRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DeleteRecipeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteRecipeRequest>(create);
  static DeleteRecipeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

enum DeleteRecipeResponse_Result { success, error, notSet }

class DeleteRecipeResponse extends $pb.GeneratedMessage {
  factory DeleteRecipeResponse({
    $core.bool? success,
    $core.String? error,
  }) {
    final result = create();
    if (success != null) result.success = success;
    if (error != null) result.error = error;
    return result;
  }

  DeleteRecipeResponse._();

  factory DeleteRecipeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DeleteRecipeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, DeleteRecipeResponse_Result>
      _DeleteRecipeResponse_ResultByTag = {
    1: DeleteRecipeResponse_Result.success,
    2: DeleteRecipeResponse_Result.error,
    0: DeleteRecipeResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteRecipeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOB(1, _omitFieldNames ? '' : 'success')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteRecipeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteRecipeResponse copyWith(void Function(DeleteRecipeResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteRecipeResponse))
          as DeleteRecipeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeleteRecipeResponse create() => DeleteRecipeResponse._();
  @$core.override
  DeleteRecipeResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DeleteRecipeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteRecipeResponse>(create);
  static DeleteRecipeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  DeleteRecipeResponse_Result whichResult() =>
      _DeleteRecipeResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.bool get success => $_getBF(0);
  @$pb.TagNumber(1)
  set success($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSuccess() => $_has(0);
  @$pb.TagNumber(1)
  void clearSuccess() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

/// Search
class SearchRequest extends $pb.GeneratedMessage {
  factory SearchRequest({
    $core.String? textQuery,
    $core.Iterable<$core.String>? categories,
    $core.Iterable<$core.String>? difficultyLevels,
    $core.Iterable<$core.String>? tags,
    $core.Iterable<$core.String>? ingredients,
    $core.int? maxPrepTime,
    $core.int? maxBakeTime,
    $core.int? minServings,
    $core.int? maxServings,
    $core.Iterable<$fixnum.Int64>? categoryIds,
    $core.Iterable<$fixnum.Int64>? tagIds,
  }) {
    final result = create();
    if (textQuery != null) result.textQuery = textQuery;
    if (categories != null) result.categories.addAll(categories);
    if (difficultyLevels != null)
      result.difficultyLevels.addAll(difficultyLevels);
    if (tags != null) result.tags.addAll(tags);
    if (ingredients != null) result.ingredients.addAll(ingredients);
    if (maxPrepTime != null) result.maxPrepTime = maxPrepTime;
    if (maxBakeTime != null) result.maxBakeTime = maxBakeTime;
    if (minServings != null) result.minServings = minServings;
    if (maxServings != null) result.maxServings = maxServings;
    if (categoryIds != null) result.categoryIds.addAll(categoryIds);
    if (tagIds != null) result.tagIds.addAll(tagIds);
    return result;
  }

  SearchRequest._();

  factory SearchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SearchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SearchRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'textQuery')
    ..pPS(2, _omitFieldNames ? '' : 'categories')
    ..pPS(3, _omitFieldNames ? '' : 'difficultyLevels')
    ..pPS(4, _omitFieldNames ? '' : 'tags')
    ..pPS(5, _omitFieldNames ? '' : 'ingredients')
    ..aI(6, _omitFieldNames ? '' : 'maxPrepTime')
    ..aI(7, _omitFieldNames ? '' : 'maxBakeTime')
    ..aI(8, _omitFieldNames ? '' : 'minServings')
    ..aI(9, _omitFieldNames ? '' : 'maxServings')
    ..p<$fixnum.Int64>(
        10, _omitFieldNames ? '' : 'categoryIds', $pb.PbFieldType.K6)
    ..p<$fixnum.Int64>(11, _omitFieldNames ? '' : 'tagIds', $pb.PbFieldType.K6)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchRequest copyWith(void Function(SearchRequest) updates) =>
      super.copyWith((message) => updates(message as SearchRequest))
          as SearchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SearchRequest create() => SearchRequest._();
  @$core.override
  SearchRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SearchRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SearchRequest>(create);
  static SearchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get textQuery => $_getSZ(0);
  @$pb.TagNumber(1)
  set textQuery($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTextQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearTextQuery() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get categories => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get difficultyLevels => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get tags => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<$core.String> get ingredients => $_getList(4);

  @$pb.TagNumber(6)
  $core.int get maxPrepTime => $_getIZ(5);
  @$pb.TagNumber(6)
  set maxPrepTime($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasMaxPrepTime() => $_has(5);
  @$pb.TagNumber(6)
  void clearMaxPrepTime() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get maxBakeTime => $_getIZ(6);
  @$pb.TagNumber(7)
  set maxBakeTime($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasMaxBakeTime() => $_has(6);
  @$pb.TagNumber(7)
  void clearMaxBakeTime() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get minServings => $_getIZ(7);
  @$pb.TagNumber(8)
  set minServings($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasMinServings() => $_has(7);
  @$pb.TagNumber(8)
  void clearMinServings() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get maxServings => $_getIZ(8);
  @$pb.TagNumber(9)
  set maxServings($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasMaxServings() => $_has(8);
  @$pb.TagNumber(9)
  void clearMaxServings() => $_clearField(9);

  @$pb.TagNumber(10)
  $pb.PbList<$fixnum.Int64> get categoryIds => $_getList(9);

  @$pb.TagNumber(11)
  $pb.PbList<$fixnum.Int64> get tagIds => $_getList(10);
}

enum SearchResponse_Result { results, error, notSet }

class SearchResponse extends $pb.GeneratedMessage {
  factory SearchResponse({
    SearchResults? results,
    $core.String? error,
  }) {
    final result = create();
    if (results != null) result.results = results;
    if (error != null) result.error = error;
    return result;
  }

  SearchResponse._();

  factory SearchResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SearchResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, SearchResponse_Result>
      _SearchResponse_ResultByTag = {
    1: SearchResponse_Result.results,
    2: SearchResponse_Result.error,
    0: SearchResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SearchResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<SearchResults>(1, _omitFieldNames ? '' : 'results',
        subBuilder: SearchResults.create)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchResponse copyWith(void Function(SearchResponse) updates) =>
      super.copyWith((message) => updates(message as SearchResponse))
          as SearchResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SearchResponse create() => SearchResponse._();
  @$core.override
  SearchResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SearchResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SearchResponse>(create);
  static SearchResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  SearchResponse_Result whichResult() =>
      _SearchResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  SearchResults get results => $_getN(0);
  @$pb.TagNumber(1)
  set results(SearchResults value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasResults() => $_has(0);
  @$pb.TagNumber(1)
  void clearResults() => $_clearField(1);
  @$pb.TagNumber(1)
  SearchResults ensureResults() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class SearchResults extends $pb.GeneratedMessage {
  factory SearchResults({
    $core.Iterable<SearchResult>? recipes,
    $core.int? totalCount,
  }) {
    final result = create();
    if (recipes != null) result.recipes.addAll(recipes);
    if (totalCount != null) result.totalCount = totalCount;
    return result;
  }

  SearchResults._();

  factory SearchResults.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SearchResults.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SearchResults',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..pPM<SearchResult>(1, _omitFieldNames ? '' : 'recipes',
        subBuilder: SearchResult.create)
    ..aI(2, _omitFieldNames ? '' : 'totalCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchResults clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchResults copyWith(void Function(SearchResults) updates) =>
      super.copyWith((message) => updates(message as SearchResults))
          as SearchResults;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SearchResults create() => SearchResults._();
  @$core.override
  SearchResults createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SearchResults getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SearchResults>(create);
  static SearchResults? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SearchResult> get recipes => $_getList(0);

  @$pb.TagNumber(2)
  $core.int get totalCount => $_getIZ(1);
  @$pb.TagNumber(2)
  set totalCount($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotalCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotalCount() => $_clearField(2);
}

class SearchResult extends $pb.GeneratedMessage {
  factory SearchResult({
    RecipeSummary? recipe,
    $core.double? matchScore,
    $core.Iterable<$core.String>? matchReasons,
  }) {
    final result = create();
    if (recipe != null) result.recipe = recipe;
    if (matchScore != null) result.matchScore = matchScore;
    if (matchReasons != null) result.matchReasons.addAll(matchReasons);
    return result;
  }

  SearchResult._();

  factory SearchResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SearchResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SearchResult',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aOM<RecipeSummary>(1, _omitFieldNames ? '' : 'recipe',
        subBuilder: RecipeSummary.create)
    ..aD(2, _omitFieldNames ? '' : 'matchScore')
    ..pPS(3, _omitFieldNames ? '' : 'matchReasons')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchResult copyWith(void Function(SearchResult) updates) =>
      super.copyWith((message) => updates(message as SearchResult))
          as SearchResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SearchResult create() => SearchResult._();
  @$core.override
  SearchResult createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SearchResult getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SearchResult>(create);
  static SearchResult? _defaultInstance;

  @$pb.TagNumber(1)
  RecipeSummary get recipe => $_getN(0);
  @$pb.TagNumber(1)
  set recipe(RecipeSummary value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasRecipe() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecipe() => $_clearField(1);
  @$pb.TagNumber(1)
  RecipeSummary ensureRecipe() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.double get matchScore => $_getN(1);
  @$pb.TagNumber(2)
  set matchScore($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMatchScore() => $_has(1);
  @$pb.TagNumber(2)
  void clearMatchScore() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get matchReasons => $_getList(2);
}

/// Recipe Scaling
class ScaleRecipeRequest extends $pb.GeneratedMessage {
  factory ScaleRecipeRequest({
    $fixnum.Int64? recipeId,
    $fixnum.Int64? targetFormId,
    $core.double? customScalingFactor,
  }) {
    final result = create();
    if (recipeId != null) result.recipeId = recipeId;
    if (targetFormId != null) result.targetFormId = targetFormId;
    if (customScalingFactor != null)
      result.customScalingFactor = customScalingFactor;
    return result;
  }

  ScaleRecipeRequest._();

  factory ScaleRecipeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ScaleRecipeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ScaleRecipeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'recipeId')
    ..aInt64(2, _omitFieldNames ? '' : 'targetFormId')
    ..aD(3, _omitFieldNames ? '' : 'customScalingFactor')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScaleRecipeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScaleRecipeRequest copyWith(void Function(ScaleRecipeRequest) updates) =>
      super.copyWith((message) => updates(message as ScaleRecipeRequest))
          as ScaleRecipeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ScaleRecipeRequest create() => ScaleRecipeRequest._();
  @$core.override
  ScaleRecipeRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ScaleRecipeRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ScaleRecipeRequest>(create);
  static ScaleRecipeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get recipeId => $_getI64(0);
  @$pb.TagNumber(1)
  set recipeId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRecipeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecipeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get targetFormId => $_getI64(1);
  @$pb.TagNumber(2)
  set targetFormId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTargetFormId() => $_has(1);
  @$pb.TagNumber(2)
  void clearTargetFormId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get customScalingFactor => $_getN(2);
  @$pb.TagNumber(3)
  set customScalingFactor($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCustomScalingFactor() => $_has(2);
  @$pb.TagNumber(3)
  void clearCustomScalingFactor() => $_clearField(3);
}

enum ScaleRecipeResponse_Result { scaledRecipe, error, notSet }

class ScaleRecipeResponse extends $pb.GeneratedMessage {
  factory ScaleRecipeResponse({
    ScaledRecipe? scaledRecipe,
    $core.String? error,
  }) {
    final result = create();
    if (scaledRecipe != null) result.scaledRecipe = scaledRecipe;
    if (error != null) result.error = error;
    return result;
  }

  ScaleRecipeResponse._();

  factory ScaleRecipeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ScaleRecipeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, ScaleRecipeResponse_Result>
      _ScaleRecipeResponse_ResultByTag = {
    1: ScaleRecipeResponse_Result.scaledRecipe,
    2: ScaleRecipeResponse_Result.error,
    0: ScaleRecipeResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ScaleRecipeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<ScaledRecipe>(1, _omitFieldNames ? '' : 'scaledRecipe',
        subBuilder: ScaledRecipe.create)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScaleRecipeResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScaleRecipeResponse copyWith(void Function(ScaleRecipeResponse) updates) =>
      super.copyWith((message) => updates(message as ScaleRecipeResponse))
          as ScaleRecipeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ScaleRecipeResponse create() => ScaleRecipeResponse._();
  @$core.override
  ScaleRecipeResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ScaleRecipeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ScaleRecipeResponse>(create);
  static ScaleRecipeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  ScaleRecipeResponse_Result whichResult() =>
      _ScaleRecipeResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  ScaledRecipe get scaledRecipe => $_getN(0);
  @$pb.TagNumber(1)
  set scaledRecipe(ScaledRecipe value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasScaledRecipe() => $_has(0);
  @$pb.TagNumber(1)
  void clearScaledRecipe() => $_clearField(1);
  @$pb.TagNumber(1)
  ScaledRecipe ensureScaledRecipe() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class ScaledRecipe extends $pb.GeneratedMessage {
  factory ScaledRecipe({
    Recipe? originalRecipe,
    BakingForm? originalForm,
    BakingForm? targetForm,
    $core.double? scalingFactor,
    $core.Iterable<IngredientSet>? scaledIngredientSets,
    BakingAdjustments? bakingAdjustments,
    $core.Iterable<$core.String>? warnings,
  }) {
    final result = create();
    if (originalRecipe != null) result.originalRecipe = originalRecipe;
    if (originalForm != null) result.originalForm = originalForm;
    if (targetForm != null) result.targetForm = targetForm;
    if (scalingFactor != null) result.scalingFactor = scalingFactor;
    if (scaledIngredientSets != null)
      result.scaledIngredientSets.addAll(scaledIngredientSets);
    if (bakingAdjustments != null) result.bakingAdjustments = bakingAdjustments;
    if (warnings != null) result.warnings.addAll(warnings);
    return result;
  }

  ScaledRecipe._();

  factory ScaledRecipe.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ScaledRecipe.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ScaledRecipe',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aOM<Recipe>(1, _omitFieldNames ? '' : 'originalRecipe',
        subBuilder: Recipe.create)
    ..aOM<BakingForm>(2, _omitFieldNames ? '' : 'originalForm',
        subBuilder: BakingForm.create)
    ..aOM<BakingForm>(3, _omitFieldNames ? '' : 'targetForm',
        subBuilder: BakingForm.create)
    ..aD(4, _omitFieldNames ? '' : 'scalingFactor')
    ..pPM<IngredientSet>(5, _omitFieldNames ? '' : 'scaledIngredientSets',
        subBuilder: IngredientSet.create)
    ..aOM<BakingAdjustments>(6, _omitFieldNames ? '' : 'bakingAdjustments',
        subBuilder: BakingAdjustments.create)
    ..pPS(7, _omitFieldNames ? '' : 'warnings')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScaledRecipe clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ScaledRecipe copyWith(void Function(ScaledRecipe) updates) =>
      super.copyWith((message) => updates(message as ScaledRecipe))
          as ScaledRecipe;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ScaledRecipe create() => ScaledRecipe._();
  @$core.override
  ScaledRecipe createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ScaledRecipe getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ScaledRecipe>(create);
  static ScaledRecipe? _defaultInstance;

  @$pb.TagNumber(1)
  Recipe get originalRecipe => $_getN(0);
  @$pb.TagNumber(1)
  set originalRecipe(Recipe value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasOriginalRecipe() => $_has(0);
  @$pb.TagNumber(1)
  void clearOriginalRecipe() => $_clearField(1);
  @$pb.TagNumber(1)
  Recipe ensureOriginalRecipe() => $_ensure(0);

  @$pb.TagNumber(2)
  BakingForm get originalForm => $_getN(1);
  @$pb.TagNumber(2)
  set originalForm(BakingForm value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasOriginalForm() => $_has(1);
  @$pb.TagNumber(2)
  void clearOriginalForm() => $_clearField(2);
  @$pb.TagNumber(2)
  BakingForm ensureOriginalForm() => $_ensure(1);

  @$pb.TagNumber(3)
  BakingForm get targetForm => $_getN(2);
  @$pb.TagNumber(3)
  set targetForm(BakingForm value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasTargetForm() => $_has(2);
  @$pb.TagNumber(3)
  void clearTargetForm() => $_clearField(3);
  @$pb.TagNumber(3)
  BakingForm ensureTargetForm() => $_ensure(2);

  @$pb.TagNumber(4)
  $core.double get scalingFactor => $_getN(3);
  @$pb.TagNumber(4)
  set scalingFactor($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasScalingFactor() => $_has(3);
  @$pb.TagNumber(4)
  void clearScalingFactor() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<IngredientSet> get scaledIngredientSets => $_getList(4);

  @$pb.TagNumber(6)
  BakingAdjustments get bakingAdjustments => $_getN(5);
  @$pb.TagNumber(6)
  set bakingAdjustments(BakingAdjustments value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasBakingAdjustments() => $_has(5);
  @$pb.TagNumber(6)
  void clearBakingAdjustments() => $_clearField(6);
  @$pb.TagNumber(6)
  BakingAdjustments ensureBakingAdjustments() => $_ensure(5);

  @$pb.TagNumber(7)
  $pb.PbList<$core.String> get warnings => $_getList(6);
}

class BakingAdjustments extends $pb.GeneratedMessage {
  factory BakingAdjustments({
    $core.int? adjustedBakeTimeMinutes,
    $core.int? adjustedTemperature,
    $core.Iterable<$core.String>? notes,
  }) {
    final result = create();
    if (adjustedBakeTimeMinutes != null)
      result.adjustedBakeTimeMinutes = adjustedBakeTimeMinutes;
    if (adjustedTemperature != null)
      result.adjustedTemperature = adjustedTemperature;
    if (notes != null) result.notes.addAll(notes);
    return result;
  }

  BakingAdjustments._();

  factory BakingAdjustments.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory BakingAdjustments.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BakingAdjustments',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'adjustedBakeTimeMinutes')
    ..aI(2, _omitFieldNames ? '' : 'adjustedTemperature')
    ..pPS(3, _omitFieldNames ? '' : 'notes')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BakingAdjustments clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BakingAdjustments copyWith(void Function(BakingAdjustments) updates) =>
      super.copyWith((message) => updates(message as BakingAdjustments))
          as BakingAdjustments;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static BakingAdjustments create() => BakingAdjustments._();
  @$core.override
  BakingAdjustments createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static BakingAdjustments getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BakingAdjustments>(create);
  static BakingAdjustments? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get adjustedBakeTimeMinutes => $_getIZ(0);
  @$pb.TagNumber(1)
  set adjustedBakeTimeMinutes($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAdjustedBakeTimeMinutes() => $_has(0);
  @$pb.TagNumber(1)
  void clearAdjustedBakeTimeMinutes() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get adjustedTemperature => $_getIZ(1);
  @$pb.TagNumber(2)
  set adjustedTemperature($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAdjustedTemperature() => $_has(1);
  @$pb.TagNumber(2)
  void clearAdjustedTemperature() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get notes => $_getList(2);
}

/// Shopping List
class ShoppingListRequest extends $pb.GeneratedMessage {
  factory ShoppingListRequest({
    $core.Iterable<ShoppingListRecipeItem>? recipes,
    $core.String? listName,
  }) {
    final result = create();
    if (recipes != null) result.recipes.addAll(recipes);
    if (listName != null) result.listName = listName;
    return result;
  }

  ShoppingListRequest._();

  factory ShoppingListRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ShoppingListRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShoppingListRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..pPM<ShoppingListRecipeItem>(1, _omitFieldNames ? '' : 'recipes',
        subBuilder: ShoppingListRecipeItem.create)
    ..aOS(2, _omitFieldNames ? '' : 'listName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShoppingListRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShoppingListRequest copyWith(void Function(ShoppingListRequest) updates) =>
      super.copyWith((message) => updates(message as ShoppingListRequest))
          as ShoppingListRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ShoppingListRequest create() => ShoppingListRequest._();
  @$core.override
  ShoppingListRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ShoppingListRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ShoppingListRequest>(create);
  static ShoppingListRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ShoppingListRecipeItem> get recipes => $_getList(0);

  @$pb.TagNumber(2)
  $core.String get listName => $_getSZ(1);
  @$pb.TagNumber(2)
  set listName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasListName() => $_has(1);
  @$pb.TagNumber(2)
  void clearListName() => $_clearField(2);
}

class ShoppingListRecipeItem extends $pb.GeneratedMessage {
  factory ShoppingListRecipeItem({
    $fixnum.Int64? recipeId,
    $fixnum.Int64? targetFormId,
    $core.int? quantity,
  }) {
    final result = create();
    if (recipeId != null) result.recipeId = recipeId;
    if (targetFormId != null) result.targetFormId = targetFormId;
    if (quantity != null) result.quantity = quantity;
    return result;
  }

  ShoppingListRecipeItem._();

  factory ShoppingListRecipeItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ShoppingListRecipeItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShoppingListRecipeItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'recipeId')
    ..aInt64(2, _omitFieldNames ? '' : 'targetFormId')
    ..aI(3, _omitFieldNames ? '' : 'quantity')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShoppingListRecipeItem clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShoppingListRecipeItem copyWith(
          void Function(ShoppingListRecipeItem) updates) =>
      super.copyWith((message) => updates(message as ShoppingListRecipeItem))
          as ShoppingListRecipeItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ShoppingListRecipeItem create() => ShoppingListRecipeItem._();
  @$core.override
  ShoppingListRecipeItem createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ShoppingListRecipeItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ShoppingListRecipeItem>(create);
  static ShoppingListRecipeItem? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get recipeId => $_getI64(0);
  @$pb.TagNumber(1)
  set recipeId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRecipeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecipeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get targetFormId => $_getI64(1);
  @$pb.TagNumber(2)
  set targetFormId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTargetFormId() => $_has(1);
  @$pb.TagNumber(2)
  void clearTargetFormId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get quantity => $_getIZ(2);
  @$pb.TagNumber(3)
  set quantity($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasQuantity() => $_has(2);
  @$pb.TagNumber(3)
  void clearQuantity() => $_clearField(3);
}

enum ShoppingListResponse_Result { shoppingList, error, notSet }

class ShoppingListResponse extends $pb.GeneratedMessage {
  factory ShoppingListResponse({
    ShoppingList? shoppingList,
    $core.String? error,
  }) {
    final result = create();
    if (shoppingList != null) result.shoppingList = shoppingList;
    if (error != null) result.error = error;
    return result;
  }

  ShoppingListResponse._();

  factory ShoppingListResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ShoppingListResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, ShoppingListResponse_Result>
      _ShoppingListResponse_ResultByTag = {
    1: ShoppingListResponse_Result.shoppingList,
    2: ShoppingListResponse_Result.error,
    0: ShoppingListResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShoppingListResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<ShoppingList>(1, _omitFieldNames ? '' : 'shoppingList',
        subBuilder: ShoppingList.create)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShoppingListResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShoppingListResponse copyWith(void Function(ShoppingListResponse) updates) =>
      super.copyWith((message) => updates(message as ShoppingListResponse))
          as ShoppingListResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ShoppingListResponse create() => ShoppingListResponse._();
  @$core.override
  ShoppingListResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ShoppingListResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ShoppingListResponse>(create);
  static ShoppingListResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  ShoppingListResponse_Result whichResult() =>
      _ShoppingListResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  ShoppingList get shoppingList => $_getN(0);
  @$pb.TagNumber(1)
  set shoppingList(ShoppingList value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasShoppingList() => $_has(0);
  @$pb.TagNumber(1)
  void clearShoppingList() => $_clearField(1);
  @$pb.TagNumber(1)
  ShoppingList ensureShoppingList() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class ShoppingList extends $pb.GeneratedMessage {
  factory ShoppingList({
    $fixnum.Int64? id,
    $core.String? name,
    $core.Iterable<ShoppingListRecipe>? recipes,
    $core.Iterable<ConsolidatedIngredient>? consolidatedIngredients,
    $core.String? createdAt,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (recipes != null) result.recipes.addAll(recipes);
    if (consolidatedIngredients != null)
      result.consolidatedIngredients.addAll(consolidatedIngredients);
    if (createdAt != null) result.createdAt = createdAt;
    return result;
  }

  ShoppingList._();

  factory ShoppingList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ShoppingList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShoppingList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..pPM<ShoppingListRecipe>(3, _omitFieldNames ? '' : 'recipes',
        subBuilder: ShoppingListRecipe.create)
    ..pPM<ConsolidatedIngredient>(
        4, _omitFieldNames ? '' : 'consolidatedIngredients',
        subBuilder: ConsolidatedIngredient.create)
    ..aOS(5, _omitFieldNames ? '' : 'createdAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShoppingList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShoppingList copyWith(void Function(ShoppingList) updates) =>
      super.copyWith((message) => updates(message as ShoppingList))
          as ShoppingList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ShoppingList create() => ShoppingList._();
  @$core.override
  ShoppingList createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ShoppingList getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ShoppingList>(create);
  static ShoppingList? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<ShoppingListRecipe> get recipes => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<ConsolidatedIngredient> get consolidatedIngredients =>
      $_getList(3);

  @$pb.TagNumber(5)
  $core.String get createdAt => $_getSZ(4);
  @$pb.TagNumber(5)
  set createdAt($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCreatedAt() => $_has(4);
  @$pb.TagNumber(5)
  void clearCreatedAt() => $_clearField(5);
}

class ShoppingListRecipe extends $pb.GeneratedMessage {
  factory ShoppingListRecipe({
    $fixnum.Int64? recipeId,
    $core.String? recipeName,
    BakingForm? targetForm,
    $core.double? scalingFactor,
    $core.int? quantity,
  }) {
    final result = create();
    if (recipeId != null) result.recipeId = recipeId;
    if (recipeName != null) result.recipeName = recipeName;
    if (targetForm != null) result.targetForm = targetForm;
    if (scalingFactor != null) result.scalingFactor = scalingFactor;
    if (quantity != null) result.quantity = quantity;
    return result;
  }

  ShoppingListRecipe._();

  factory ShoppingListRecipe.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ShoppingListRecipe.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShoppingListRecipe',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'recipeId')
    ..aOS(2, _omitFieldNames ? '' : 'recipeName')
    ..aOM<BakingForm>(3, _omitFieldNames ? '' : 'targetForm',
        subBuilder: BakingForm.create)
    ..aD(4, _omitFieldNames ? '' : 'scalingFactor')
    ..aI(5, _omitFieldNames ? '' : 'quantity')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShoppingListRecipe clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShoppingListRecipe copyWith(void Function(ShoppingListRecipe) updates) =>
      super.copyWith((message) => updates(message as ShoppingListRecipe))
          as ShoppingListRecipe;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ShoppingListRecipe create() => ShoppingListRecipe._();
  @$core.override
  ShoppingListRecipe createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ShoppingListRecipe getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ShoppingListRecipe>(create);
  static ShoppingListRecipe? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get recipeId => $_getI64(0);
  @$pb.TagNumber(1)
  set recipeId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRecipeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecipeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get recipeName => $_getSZ(1);
  @$pb.TagNumber(2)
  set recipeName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRecipeName() => $_has(1);
  @$pb.TagNumber(2)
  void clearRecipeName() => $_clearField(2);

  @$pb.TagNumber(3)
  BakingForm get targetForm => $_getN(2);
  @$pb.TagNumber(3)
  set targetForm(BakingForm value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasTargetForm() => $_has(2);
  @$pb.TagNumber(3)
  void clearTargetForm() => $_clearField(3);
  @$pb.TagNumber(3)
  BakingForm ensureTargetForm() => $_ensure(2);

  @$pb.TagNumber(4)
  $core.double get scalingFactor => $_getN(3);
  @$pb.TagNumber(4)
  set scalingFactor($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasScalingFactor() => $_has(3);
  @$pb.TagNumber(4)
  void clearScalingFactor() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get quantity => $_getIZ(4);
  @$pb.TagNumber(5)
  set quantity($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasQuantity() => $_has(4);
  @$pb.TagNumber(5)
  void clearQuantity() => $_clearField(5);
}

class ConsolidatedIngredient extends $pb.GeneratedMessage {
  factory ConsolidatedIngredient({
    $fixnum.Int64? masterIngredientId,
    $core.String? name,
    $core.double? totalQuantity,
    $core.String? unit,
    $core.String? category,
    $core.Iterable<$core.String>? sourceRecipes,
    $core.bool? isChecked,
    $fixnum.Int64? unitId,
    MeasurementUnit? measurementUnit,
  }) {
    final result = create();
    if (masterIngredientId != null)
      result.masterIngredientId = masterIngredientId;
    if (name != null) result.name = name;
    if (totalQuantity != null) result.totalQuantity = totalQuantity;
    if (unit != null) result.unit = unit;
    if (category != null) result.category = category;
    if (sourceRecipes != null) result.sourceRecipes.addAll(sourceRecipes);
    if (isChecked != null) result.isChecked = isChecked;
    if (unitId != null) result.unitId = unitId;
    if (measurementUnit != null) result.measurementUnit = measurementUnit;
    return result;
  }

  ConsolidatedIngredient._();

  factory ConsolidatedIngredient.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ConsolidatedIngredient.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConsolidatedIngredient',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'masterIngredientId')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aD(3, _omitFieldNames ? '' : 'totalQuantity')
    ..aOS(4, _omitFieldNames ? '' : 'unit')
    ..aOS(5, _omitFieldNames ? '' : 'category')
    ..pPS(6, _omitFieldNames ? '' : 'sourceRecipes')
    ..aOB(7, _omitFieldNames ? '' : 'isChecked')
    ..aInt64(8, _omitFieldNames ? '' : 'unitId')
    ..aOM<MeasurementUnit>(9, _omitFieldNames ? '' : 'measurementUnit',
        subBuilder: MeasurementUnit.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConsolidatedIngredient clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConsolidatedIngredient copyWith(
          void Function(ConsolidatedIngredient) updates) =>
      super.copyWith((message) => updates(message as ConsolidatedIngredient))
          as ConsolidatedIngredient;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ConsolidatedIngredient create() => ConsolidatedIngredient._();
  @$core.override
  ConsolidatedIngredient createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ConsolidatedIngredient getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConsolidatedIngredient>(create);
  static ConsolidatedIngredient? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get masterIngredientId => $_getI64(0);
  @$pb.TagNumber(1)
  set masterIngredientId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMasterIngredientId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMasterIngredientId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get totalQuantity => $_getN(2);
  @$pb.TagNumber(3)
  set totalQuantity($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotalQuantity() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotalQuantity() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get unit => $_getSZ(3);
  @$pb.TagNumber(4)
  set unit($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUnit() => $_has(3);
  @$pb.TagNumber(4)
  void clearUnit() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get category => $_getSZ(4);
  @$pb.TagNumber(5)
  set category($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCategory() => $_has(4);
  @$pb.TagNumber(5)
  void clearCategory() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get sourceRecipes => $_getList(5);

  @$pb.TagNumber(7)
  $core.bool get isChecked => $_getBF(6);
  @$pb.TagNumber(7)
  set isChecked($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasIsChecked() => $_has(6);
  @$pb.TagNumber(7)
  void clearIsChecked() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get unitId => $_getI64(7);
  @$pb.TagNumber(8)
  set unitId($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasUnitId() => $_has(7);
  @$pb.TagNumber(8)
  void clearUnitId() => $_clearField(8);

  @$pb.TagNumber(9)
  MeasurementUnit get measurementUnit => $_getN(8);
  @$pb.TagNumber(9)
  set measurementUnit(MeasurementUnit value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasMeasurementUnit() => $_has(8);
  @$pb.TagNumber(9)
  void clearMeasurementUnit() => $_clearField(9);
  @$pb.TagNumber(9)
  MeasurementUnit ensureMeasurementUnit() => $_ensure(8);
}

/// Master Ingredients
class GetMasterIngredientRequest extends $pb.GeneratedMessage {
  factory GetMasterIngredientRequest({
    $fixnum.Int64? id,
  }) {
    final result = create();
    if (id != null) result.id = id;
    return result;
  }

  GetMasterIngredientRequest._();

  factory GetMasterIngredientRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetMasterIngredientRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMasterIngredientRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMasterIngredientRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMasterIngredientRequest copyWith(
          void Function(GetMasterIngredientRequest) updates) =>
      super.copyWith(
              (message) => updates(message as GetMasterIngredientRequest))
          as GetMasterIngredientRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetMasterIngredientRequest create() => GetMasterIngredientRequest._();
  @$core.override
  GetMasterIngredientRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetMasterIngredientRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMasterIngredientRequest>(create);
  static GetMasterIngredientRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

enum GetMasterIngredientResponse_Result { ingredient, error, notSet }

class GetMasterIngredientResponse extends $pb.GeneratedMessage {
  factory GetMasterIngredientResponse({
    MasterIngredient? ingredient,
    $core.String? error,
  }) {
    final result = create();
    if (ingredient != null) result.ingredient = ingredient;
    if (error != null) result.error = error;
    return result;
  }

  GetMasterIngredientResponse._();

  factory GetMasterIngredientResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetMasterIngredientResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, GetMasterIngredientResponse_Result>
      _GetMasterIngredientResponse_ResultByTag = {
    1: GetMasterIngredientResponse_Result.ingredient,
    2: GetMasterIngredientResponse_Result.error,
    0: GetMasterIngredientResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMasterIngredientResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<MasterIngredient>(1, _omitFieldNames ? '' : 'ingredient',
        subBuilder: MasterIngredient.create)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMasterIngredientResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMasterIngredientResponse copyWith(
          void Function(GetMasterIngredientResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetMasterIngredientResponse))
          as GetMasterIngredientResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetMasterIngredientResponse create() =>
      GetMasterIngredientResponse._();
  @$core.override
  GetMasterIngredientResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetMasterIngredientResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMasterIngredientResponse>(create);
  static GetMasterIngredientResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  GetMasterIngredientResponse_Result whichResult() =>
      _GetMasterIngredientResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  MasterIngredient get ingredient => $_getN(0);
  @$pb.TagNumber(1)
  set ingredient(MasterIngredient value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasIngredient() => $_has(0);
  @$pb.TagNumber(1)
  void clearIngredient() => $_clearField(1);
  @$pb.TagNumber(1)
  MasterIngredient ensureIngredient() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class ListMasterIngredientsRequest extends $pb.GeneratedMessage {
  factory ListMasterIngredientsRequest({
    $core.String? category,
    $core.String? searchQuery,
    $core.Iterable<$fixnum.Int64>? taxonomyIds,
  }) {
    final result = create();
    if (category != null) result.category = category;
    if (searchQuery != null) result.searchQuery = searchQuery;
    if (taxonomyIds != null) result.taxonomyIds.addAll(taxonomyIds);
    return result;
  }

  ListMasterIngredientsRequest._();

  factory ListMasterIngredientsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListMasterIngredientsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListMasterIngredientsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'category')
    ..aOS(2, _omitFieldNames ? '' : 'searchQuery')
    ..p<$fixnum.Int64>(
        3, _omitFieldNames ? '' : 'taxonomyIds', $pb.PbFieldType.K6)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMasterIngredientsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMasterIngredientsRequest copyWith(
          void Function(ListMasterIngredientsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ListMasterIngredientsRequest))
          as ListMasterIngredientsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListMasterIngredientsRequest create() =>
      ListMasterIngredientsRequest._();
  @$core.override
  ListMasterIngredientsRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ListMasterIngredientsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListMasterIngredientsRequest>(create);
  static ListMasterIngredientsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get category => $_getSZ(0);
  @$pb.TagNumber(1)
  set category($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCategory() => $_has(0);
  @$pb.TagNumber(1)
  void clearCategory() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get searchQuery => $_getSZ(1);
  @$pb.TagNumber(2)
  set searchQuery($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSearchQuery() => $_has(1);
  @$pb.TagNumber(2)
  void clearSearchQuery() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<$fixnum.Int64> get taxonomyIds => $_getList(2);
}

enum ListMasterIngredientsResponse_Result { ingredients, error, notSet }

class ListMasterIngredientsResponse extends $pb.GeneratedMessage {
  factory ListMasterIngredientsResponse({
    MasterIngredientList? ingredients,
    $core.String? error,
  }) {
    final result = create();
    if (ingredients != null) result.ingredients = ingredients;
    if (error != null) result.error = error;
    return result;
  }

  ListMasterIngredientsResponse._();

  factory ListMasterIngredientsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListMasterIngredientsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, ListMasterIngredientsResponse_Result>
      _ListMasterIngredientsResponse_ResultByTag = {
    1: ListMasterIngredientsResponse_Result.ingredients,
    2: ListMasterIngredientsResponse_Result.error,
    0: ListMasterIngredientsResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListMasterIngredientsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<MasterIngredientList>(1, _omitFieldNames ? '' : 'ingredients',
        subBuilder: MasterIngredientList.create)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMasterIngredientsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMasterIngredientsResponse copyWith(
          void Function(ListMasterIngredientsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListMasterIngredientsResponse))
          as ListMasterIngredientsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListMasterIngredientsResponse create() =>
      ListMasterIngredientsResponse._();
  @$core.override
  ListMasterIngredientsResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ListMasterIngredientsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListMasterIngredientsResponse>(create);
  static ListMasterIngredientsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  ListMasterIngredientsResponse_Result whichResult() =>
      _ListMasterIngredientsResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  MasterIngredientList get ingredients => $_getN(0);
  @$pb.TagNumber(1)
  set ingredients(MasterIngredientList value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasIngredients() => $_has(0);
  @$pb.TagNumber(1)
  void clearIngredients() => $_clearField(1);
  @$pb.TagNumber(1)
  MasterIngredientList ensureIngredients() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class MasterIngredientList extends $pb.GeneratedMessage {
  factory MasterIngredientList({
    $core.Iterable<MasterIngredient>? ingredients,
    $core.int? totalCount,
  }) {
    final result = create();
    if (ingredients != null) result.ingredients.addAll(ingredients);
    if (totalCount != null) result.totalCount = totalCount;
    return result;
  }

  MasterIngredientList._();

  factory MasterIngredientList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory MasterIngredientList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MasterIngredientList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..pPM<MasterIngredient>(1, _omitFieldNames ? '' : 'ingredients',
        subBuilder: MasterIngredient.create)
    ..aI(2, _omitFieldNames ? '' : 'totalCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MasterIngredientList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MasterIngredientList copyWith(void Function(MasterIngredientList) updates) =>
      super.copyWith((message) => updates(message as MasterIngredientList))
          as MasterIngredientList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static MasterIngredientList create() => MasterIngredientList._();
  @$core.override
  MasterIngredientList createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static MasterIngredientList getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MasterIngredientList>(create);
  static MasterIngredientList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<MasterIngredient> get ingredients => $_getList(0);

  @$pb.TagNumber(2)
  $core.int get totalCount => $_getIZ(1);
  @$pb.TagNumber(2)
  set totalCount($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotalCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotalCount() => $_clearField(2);
}

enum CreateMasterIngredientResponse_Result { id, error, notSet }

class CreateMasterIngredientResponse extends $pb.GeneratedMessage {
  factory CreateMasterIngredientResponse({
    $fixnum.Int64? id,
    $core.String? error,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (error != null) result.error = error;
    return result;
  }

  CreateMasterIngredientResponse._();

  factory CreateMasterIngredientResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateMasterIngredientResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, CreateMasterIngredientResponse_Result>
      _CreateMasterIngredientResponse_ResultByTag = {
    1: CreateMasterIngredientResponse_Result.id,
    2: CreateMasterIngredientResponse_Result.error,
    0: CreateMasterIngredientResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateMasterIngredientResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateMasterIngredientResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateMasterIngredientResponse copyWith(
          void Function(CreateMasterIngredientResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CreateMasterIngredientResponse))
          as CreateMasterIngredientResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateMasterIngredientResponse create() =>
      CreateMasterIngredientResponse._();
  @$core.override
  CreateMasterIngredientResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static CreateMasterIngredientResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateMasterIngredientResponse>(create);
  static CreateMasterIngredientResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  CreateMasterIngredientResponse_Result whichResult() =>
      _CreateMasterIngredientResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

enum UpdateMasterIngredientResponse_Result { success, error, notSet }

class UpdateMasterIngredientResponse extends $pb.GeneratedMessage {
  factory UpdateMasterIngredientResponse({
    $core.bool? success,
    $core.String? error,
  }) {
    final result = create();
    if (success != null) result.success = success;
    if (error != null) result.error = error;
    return result;
  }

  UpdateMasterIngredientResponse._();

  factory UpdateMasterIngredientResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory UpdateMasterIngredientResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, UpdateMasterIngredientResponse_Result>
      _UpdateMasterIngredientResponse_ResultByTag = {
    1: UpdateMasterIngredientResponse_Result.success,
    2: UpdateMasterIngredientResponse_Result.error,
    0: UpdateMasterIngredientResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateMasterIngredientResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOB(1, _omitFieldNames ? '' : 'success')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMasterIngredientResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMasterIngredientResponse copyWith(
          void Function(UpdateMasterIngredientResponse) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateMasterIngredientResponse))
          as UpdateMasterIngredientResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UpdateMasterIngredientResponse create() =>
      UpdateMasterIngredientResponse._();
  @$core.override
  UpdateMasterIngredientResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static UpdateMasterIngredientResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateMasterIngredientResponse>(create);
  static UpdateMasterIngredientResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  UpdateMasterIngredientResponse_Result whichResult() =>
      _UpdateMasterIngredientResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.bool get success => $_getBF(0);
  @$pb.TagNumber(1)
  set success($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSuccess() => $_has(0);
  @$pb.TagNumber(1)
  void clearSuccess() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

/// Baking Forms
class GetBakingFormRequest extends $pb.GeneratedMessage {
  factory GetBakingFormRequest({
    $fixnum.Int64? id,
  }) {
    final result = create();
    if (id != null) result.id = id;
    return result;
  }

  GetBakingFormRequest._();

  factory GetBakingFormRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetBakingFormRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetBakingFormRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBakingFormRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBakingFormRequest copyWith(void Function(GetBakingFormRequest) updates) =>
      super.copyWith((message) => updates(message as GetBakingFormRequest))
          as GetBakingFormRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetBakingFormRequest create() => GetBakingFormRequest._();
  @$core.override
  GetBakingFormRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetBakingFormRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetBakingFormRequest>(create);
  static GetBakingFormRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

enum GetBakingFormResponse_Result { form, error, notSet }

class GetBakingFormResponse extends $pb.GeneratedMessage {
  factory GetBakingFormResponse({
    BakingForm? form,
    $core.String? error,
  }) {
    final result = create();
    if (form != null) result.form = form;
    if (error != null) result.error = error;
    return result;
  }

  GetBakingFormResponse._();

  factory GetBakingFormResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetBakingFormResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, GetBakingFormResponse_Result>
      _GetBakingFormResponse_ResultByTag = {
    1: GetBakingFormResponse_Result.form,
    2: GetBakingFormResponse_Result.error,
    0: GetBakingFormResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetBakingFormResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<BakingForm>(1, _omitFieldNames ? '' : 'form',
        subBuilder: BakingForm.create)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBakingFormResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBakingFormResponse copyWith(
          void Function(GetBakingFormResponse) updates) =>
      super.copyWith((message) => updates(message as GetBakingFormResponse))
          as GetBakingFormResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetBakingFormResponse create() => GetBakingFormResponse._();
  @$core.override
  GetBakingFormResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetBakingFormResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetBakingFormResponse>(create);
  static GetBakingFormResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  GetBakingFormResponse_Result whichResult() =>
      _GetBakingFormResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  BakingForm get form => $_getN(0);
  @$pb.TagNumber(1)
  set form(BakingForm value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasForm() => $_has(0);
  @$pb.TagNumber(1)
  void clearForm() => $_clearField(1);
  @$pb.TagNumber(1)
  BakingForm ensureForm() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class ListBakingFormsRequest extends $pb.GeneratedMessage {
  factory ListBakingFormsRequest({
    $core.bool? standardOnly,
  }) {
    final result = create();
    if (standardOnly != null) result.standardOnly = standardOnly;
    return result;
  }

  ListBakingFormsRequest._();

  factory ListBakingFormsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListBakingFormsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListBakingFormsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aOB(1, _omitFieldNames ? '' : 'standardOnly')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBakingFormsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBakingFormsRequest copyWith(
          void Function(ListBakingFormsRequest) updates) =>
      super.copyWith((message) => updates(message as ListBakingFormsRequest))
          as ListBakingFormsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListBakingFormsRequest create() => ListBakingFormsRequest._();
  @$core.override
  ListBakingFormsRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ListBakingFormsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListBakingFormsRequest>(create);
  static ListBakingFormsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get standardOnly => $_getBF(0);
  @$pb.TagNumber(1)
  set standardOnly($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStandardOnly() => $_has(0);
  @$pb.TagNumber(1)
  void clearStandardOnly() => $_clearField(1);
}

enum ListBakingFormsResponse_Result { forms, error, notSet }

class ListBakingFormsResponse extends $pb.GeneratedMessage {
  factory ListBakingFormsResponse({
    BakingFormList? forms,
    $core.String? error,
  }) {
    final result = create();
    if (forms != null) result.forms = forms;
    if (error != null) result.error = error;
    return result;
  }

  ListBakingFormsResponse._();

  factory ListBakingFormsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListBakingFormsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, ListBakingFormsResponse_Result>
      _ListBakingFormsResponse_ResultByTag = {
    1: ListBakingFormsResponse_Result.forms,
    2: ListBakingFormsResponse_Result.error,
    0: ListBakingFormsResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListBakingFormsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<BakingFormList>(1, _omitFieldNames ? '' : 'forms',
        subBuilder: BakingFormList.create)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBakingFormsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListBakingFormsResponse copyWith(
          void Function(ListBakingFormsResponse) updates) =>
      super.copyWith((message) => updates(message as ListBakingFormsResponse))
          as ListBakingFormsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListBakingFormsResponse create() => ListBakingFormsResponse._();
  @$core.override
  ListBakingFormsResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ListBakingFormsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListBakingFormsResponse>(create);
  static ListBakingFormsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  ListBakingFormsResponse_Result whichResult() =>
      _ListBakingFormsResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  BakingFormList get forms => $_getN(0);
  @$pb.TagNumber(1)
  set forms(BakingFormList value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasForms() => $_has(0);
  @$pb.TagNumber(1)
  void clearForms() => $_clearField(1);
  @$pb.TagNumber(1)
  BakingFormList ensureForms() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class BakingFormList extends $pb.GeneratedMessage {
  factory BakingFormList({
    $core.Iterable<BakingForm>? forms,
    $core.int? totalCount,
  }) {
    final result = create();
    if (forms != null) result.forms.addAll(forms);
    if (totalCount != null) result.totalCount = totalCount;
    return result;
  }

  BakingFormList._();

  factory BakingFormList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory BakingFormList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BakingFormList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..pPM<BakingForm>(1, _omitFieldNames ? '' : 'forms',
        subBuilder: BakingForm.create)
    ..aI(2, _omitFieldNames ? '' : 'totalCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BakingFormList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BakingFormList copyWith(void Function(BakingFormList) updates) =>
      super.copyWith((message) => updates(message as BakingFormList))
          as BakingFormList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static BakingFormList create() => BakingFormList._();
  @$core.override
  BakingFormList createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static BakingFormList getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BakingFormList>(create);
  static BakingFormList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<BakingForm> get forms => $_getList(0);

  @$pb.TagNumber(2)
  $core.int get totalCount => $_getIZ(1);
  @$pb.TagNumber(2)
  set totalCount($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotalCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotalCount() => $_clearField(2);
}

enum CreateBakingFormResponse_Result { id, error, notSet }

class CreateBakingFormResponse extends $pb.GeneratedMessage {
  factory CreateBakingFormResponse({
    $fixnum.Int64? id,
    $core.String? error,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (error != null) result.error = error;
    return result;
  }

  CreateBakingFormResponse._();

  factory CreateBakingFormResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateBakingFormResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, CreateBakingFormResponse_Result>
      _CreateBakingFormResponse_ResultByTag = {
    1: CreateBakingFormResponse_Result.id,
    2: CreateBakingFormResponse_Result.error,
    0: CreateBakingFormResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateBakingFormResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateBakingFormResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateBakingFormResponse copyWith(
          void Function(CreateBakingFormResponse) updates) =>
      super.copyWith((message) => updates(message as CreateBakingFormResponse))
          as CreateBakingFormResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateBakingFormResponse create() => CreateBakingFormResponse._();
  @$core.override
  CreateBakingFormResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static CreateBakingFormResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateBakingFormResponse>(create);
  static CreateBakingFormResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  CreateBakingFormResponse_Result whichResult() =>
      _CreateBakingFormResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

/// Measurement Units
class GetMeasurementUnitRequest extends $pb.GeneratedMessage {
  factory GetMeasurementUnitRequest({
    $fixnum.Int64? id,
  }) {
    final result = create();
    if (id != null) result.id = id;
    return result;
  }

  GetMeasurementUnitRequest._();

  factory GetMeasurementUnitRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetMeasurementUnitRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMeasurementUnitRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMeasurementUnitRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMeasurementUnitRequest copyWith(
          void Function(GetMeasurementUnitRequest) updates) =>
      super.copyWith((message) => updates(message as GetMeasurementUnitRequest))
          as GetMeasurementUnitRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetMeasurementUnitRequest create() => GetMeasurementUnitRequest._();
  @$core.override
  GetMeasurementUnitRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetMeasurementUnitRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMeasurementUnitRequest>(create);
  static GetMeasurementUnitRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

enum GetMeasurementUnitResponse_Result { unit, error, notSet }

class GetMeasurementUnitResponse extends $pb.GeneratedMessage {
  factory GetMeasurementUnitResponse({
    MeasurementUnit? unit,
    $core.String? error,
  }) {
    final result = create();
    if (unit != null) result.unit = unit;
    if (error != null) result.error = error;
    return result;
  }

  GetMeasurementUnitResponse._();

  factory GetMeasurementUnitResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetMeasurementUnitResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, GetMeasurementUnitResponse_Result>
      _GetMeasurementUnitResponse_ResultByTag = {
    1: GetMeasurementUnitResponse_Result.unit,
    2: GetMeasurementUnitResponse_Result.error,
    0: GetMeasurementUnitResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMeasurementUnitResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<MeasurementUnit>(1, _omitFieldNames ? '' : 'unit',
        subBuilder: MeasurementUnit.create)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMeasurementUnitResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMeasurementUnitResponse copyWith(
          void Function(GetMeasurementUnitResponse) updates) =>
      super.copyWith(
              (message) => updates(message as GetMeasurementUnitResponse))
          as GetMeasurementUnitResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetMeasurementUnitResponse create() => GetMeasurementUnitResponse._();
  @$core.override
  GetMeasurementUnitResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetMeasurementUnitResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMeasurementUnitResponse>(create);
  static GetMeasurementUnitResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  GetMeasurementUnitResponse_Result whichResult() =>
      _GetMeasurementUnitResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  MeasurementUnit get unit => $_getN(0);
  @$pb.TagNumber(1)
  set unit(MeasurementUnit value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasUnit() => $_has(0);
  @$pb.TagNumber(1)
  void clearUnit() => $_clearField(1);
  @$pb.TagNumber(1)
  MeasurementUnit ensureUnit() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class ListMeasurementUnitsRequest extends $pb.GeneratedMessage {
  factory ListMeasurementUnitsRequest({
    PhysicalEntity? physicalEntity,
  }) {
    final result = create();
    if (physicalEntity != null) result.physicalEntity = physicalEntity;
    return result;
  }

  ListMeasurementUnitsRequest._();

  factory ListMeasurementUnitsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListMeasurementUnitsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListMeasurementUnitsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aE<PhysicalEntity>(1, _omitFieldNames ? '' : 'physicalEntity',
        enumValues: PhysicalEntity.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMeasurementUnitsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMeasurementUnitsRequest copyWith(
          void Function(ListMeasurementUnitsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ListMeasurementUnitsRequest))
          as ListMeasurementUnitsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListMeasurementUnitsRequest create() =>
      ListMeasurementUnitsRequest._();
  @$core.override
  ListMeasurementUnitsRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ListMeasurementUnitsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListMeasurementUnitsRequest>(create);
  static ListMeasurementUnitsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  PhysicalEntity get physicalEntity => $_getN(0);
  @$pb.TagNumber(1)
  set physicalEntity(PhysicalEntity value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPhysicalEntity() => $_has(0);
  @$pb.TagNumber(1)
  void clearPhysicalEntity() => $_clearField(1);
}

enum ListMeasurementUnitsResponse_Result { units, error, notSet }

class ListMeasurementUnitsResponse extends $pb.GeneratedMessage {
  factory ListMeasurementUnitsResponse({
    MeasurementUnitList? units,
    $core.String? error,
  }) {
    final result = create();
    if (units != null) result.units = units;
    if (error != null) result.error = error;
    return result;
  }

  ListMeasurementUnitsResponse._();

  factory ListMeasurementUnitsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListMeasurementUnitsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, ListMeasurementUnitsResponse_Result>
      _ListMeasurementUnitsResponse_ResultByTag = {
    1: ListMeasurementUnitsResponse_Result.units,
    2: ListMeasurementUnitsResponse_Result.error,
    0: ListMeasurementUnitsResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListMeasurementUnitsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<MeasurementUnitList>(1, _omitFieldNames ? '' : 'units',
        subBuilder: MeasurementUnitList.create)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMeasurementUnitsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListMeasurementUnitsResponse copyWith(
          void Function(ListMeasurementUnitsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListMeasurementUnitsResponse))
          as ListMeasurementUnitsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListMeasurementUnitsResponse create() =>
      ListMeasurementUnitsResponse._();
  @$core.override
  ListMeasurementUnitsResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ListMeasurementUnitsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListMeasurementUnitsResponse>(create);
  static ListMeasurementUnitsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  ListMeasurementUnitsResponse_Result whichResult() =>
      _ListMeasurementUnitsResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  MeasurementUnitList get units => $_getN(0);
  @$pb.TagNumber(1)
  set units(MeasurementUnitList value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasUnits() => $_has(0);
  @$pb.TagNumber(1)
  void clearUnits() => $_clearField(1);
  @$pb.TagNumber(1)
  MeasurementUnitList ensureUnits() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class MeasurementUnitList extends $pb.GeneratedMessage {
  factory MeasurementUnitList({
    $core.Iterable<MeasurementUnit>? units,
    $core.int? totalCount,
  }) {
    final result = create();
    if (units != null) result.units.addAll(units);
    if (totalCount != null) result.totalCount = totalCount;
    return result;
  }

  MeasurementUnitList._();

  factory MeasurementUnitList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory MeasurementUnitList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MeasurementUnitList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..pPM<MeasurementUnit>(1, _omitFieldNames ? '' : 'units',
        subBuilder: MeasurementUnit.create)
    ..aI(2, _omitFieldNames ? '' : 'totalCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MeasurementUnitList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MeasurementUnitList copyWith(void Function(MeasurementUnitList) updates) =>
      super.copyWith((message) => updates(message as MeasurementUnitList))
          as MeasurementUnitList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static MeasurementUnitList create() => MeasurementUnitList._();
  @$core.override
  MeasurementUnitList createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static MeasurementUnitList getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MeasurementUnitList>(create);
  static MeasurementUnitList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<MeasurementUnit> get units => $_getList(0);

  @$pb.TagNumber(2)
  $core.int get totalCount => $_getIZ(1);
  @$pb.TagNumber(2)
  set totalCount($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotalCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotalCount() => $_clearField(2);
}

enum CreateMeasurementUnitResponse_Result { id, error, notSet }

class CreateMeasurementUnitResponse extends $pb.GeneratedMessage {
  factory CreateMeasurementUnitResponse({
    $fixnum.Int64? id,
    $core.String? error,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (error != null) result.error = error;
    return result;
  }

  CreateMeasurementUnitResponse._();

  factory CreateMeasurementUnitResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateMeasurementUnitResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, CreateMeasurementUnitResponse_Result>
      _CreateMeasurementUnitResponse_ResultByTag = {
    1: CreateMeasurementUnitResponse_Result.id,
    2: CreateMeasurementUnitResponse_Result.error,
    0: CreateMeasurementUnitResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateMeasurementUnitResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateMeasurementUnitResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateMeasurementUnitResponse copyWith(
          void Function(CreateMeasurementUnitResponse) updates) =>
      super.copyWith(
              (message) => updates(message as CreateMeasurementUnitResponse))
          as CreateMeasurementUnitResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateMeasurementUnitResponse create() =>
      CreateMeasurementUnitResponse._();
  @$core.override
  CreateMeasurementUnitResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static CreateMeasurementUnitResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateMeasurementUnitResponse>(create);
  static CreateMeasurementUnitResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  CreateMeasurementUnitResponse_Result whichResult() =>
      _CreateMeasurementUnitResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

enum UpdateMeasurementUnitResponse_Result { success, error, notSet }

class UpdateMeasurementUnitResponse extends $pb.GeneratedMessage {
  factory UpdateMeasurementUnitResponse({
    $core.bool? success,
    $core.String? error,
  }) {
    final result = create();
    if (success != null) result.success = success;
    if (error != null) result.error = error;
    return result;
  }

  UpdateMeasurementUnitResponse._();

  factory UpdateMeasurementUnitResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory UpdateMeasurementUnitResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, UpdateMeasurementUnitResponse_Result>
      _UpdateMeasurementUnitResponse_ResultByTag = {
    1: UpdateMeasurementUnitResponse_Result.success,
    2: UpdateMeasurementUnitResponse_Result.error,
    0: UpdateMeasurementUnitResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateMeasurementUnitResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOB(1, _omitFieldNames ? '' : 'success')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMeasurementUnitResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateMeasurementUnitResponse copyWith(
          void Function(UpdateMeasurementUnitResponse) updates) =>
      super.copyWith(
              (message) => updates(message as UpdateMeasurementUnitResponse))
          as UpdateMeasurementUnitResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UpdateMeasurementUnitResponse create() =>
      UpdateMeasurementUnitResponse._();
  @$core.override
  UpdateMeasurementUnitResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static UpdateMeasurementUnitResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateMeasurementUnitResponse>(create);
  static UpdateMeasurementUnitResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  UpdateMeasurementUnitResponse_Result whichResult() =>
      _UpdateMeasurementUnitResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.bool get success => $_getBF(0);
  @$pb.TagNumber(1)
  set success($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSuccess() => $_has(0);
  @$pb.TagNumber(1)
  void clearSuccess() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class DeleteMeasurementUnitRequest extends $pb.GeneratedMessage {
  factory DeleteMeasurementUnitRequest({
    $fixnum.Int64? id,
  }) {
    final result = create();
    if (id != null) result.id = id;
    return result;
  }

  DeleteMeasurementUnitRequest._();

  factory DeleteMeasurementUnitRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DeleteMeasurementUnitRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteMeasurementUnitRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteMeasurementUnitRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteMeasurementUnitRequest copyWith(
          void Function(DeleteMeasurementUnitRequest) updates) =>
      super.copyWith(
              (message) => updates(message as DeleteMeasurementUnitRequest))
          as DeleteMeasurementUnitRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeleteMeasurementUnitRequest create() =>
      DeleteMeasurementUnitRequest._();
  @$core.override
  DeleteMeasurementUnitRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DeleteMeasurementUnitRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteMeasurementUnitRequest>(create);
  static DeleteMeasurementUnitRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

enum DeleteMeasurementUnitResponse_Result { success, error, notSet }

class DeleteMeasurementUnitResponse extends $pb.GeneratedMessage {
  factory DeleteMeasurementUnitResponse({
    $core.bool? success,
    $core.String? error,
  }) {
    final result = create();
    if (success != null) result.success = success;
    if (error != null) result.error = error;
    return result;
  }

  DeleteMeasurementUnitResponse._();

  factory DeleteMeasurementUnitResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DeleteMeasurementUnitResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, DeleteMeasurementUnitResponse_Result>
      _DeleteMeasurementUnitResponse_ResultByTag = {
    1: DeleteMeasurementUnitResponse_Result.success,
    2: DeleteMeasurementUnitResponse_Result.error,
    0: DeleteMeasurementUnitResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteMeasurementUnitResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOB(1, _omitFieldNames ? '' : 'success')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteMeasurementUnitResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteMeasurementUnitResponse copyWith(
          void Function(DeleteMeasurementUnitResponse) updates) =>
      super.copyWith(
              (message) => updates(message as DeleteMeasurementUnitResponse))
          as DeleteMeasurementUnitResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeleteMeasurementUnitResponse create() =>
      DeleteMeasurementUnitResponse._();
  @$core.override
  DeleteMeasurementUnitResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DeleteMeasurementUnitResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteMeasurementUnitResponse>(create);
  static DeleteMeasurementUnitResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  DeleteMeasurementUnitResponse_Result whichResult() =>
      _DeleteMeasurementUnitResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.bool get success => $_getBF(0);
  @$pb.TagNumber(1)
  set success($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSuccess() => $_has(0);
  @$pb.TagNumber(1)
  void clearSuccess() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class ConvertUnitRequest extends $pb.GeneratedMessage {
  factory ConvertUnitRequest({
    $core.double? amount,
    $fixnum.Int64? fromUnitId,
    $fixnum.Int64? toUnitId,
  }) {
    final result = create();
    if (amount != null) result.amount = amount;
    if (fromUnitId != null) result.fromUnitId = fromUnitId;
    if (toUnitId != null) result.toUnitId = toUnitId;
    return result;
  }

  ConvertUnitRequest._();

  factory ConvertUnitRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ConvertUnitRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConvertUnitRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aD(1, _omitFieldNames ? '' : 'amount')
    ..aInt64(2, _omitFieldNames ? '' : 'fromUnitId')
    ..aInt64(3, _omitFieldNames ? '' : 'toUnitId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConvertUnitRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConvertUnitRequest copyWith(void Function(ConvertUnitRequest) updates) =>
      super.copyWith((message) => updates(message as ConvertUnitRequest))
          as ConvertUnitRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ConvertUnitRequest create() => ConvertUnitRequest._();
  @$core.override
  ConvertUnitRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ConvertUnitRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConvertUnitRequest>(create);
  static ConvertUnitRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get amount => $_getN(0);
  @$pb.TagNumber(1)
  set amount($core.double value) => $_setDouble(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAmount() => $_has(0);
  @$pb.TagNumber(1)
  void clearAmount() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get fromUnitId => $_getI64(1);
  @$pb.TagNumber(2)
  set fromUnitId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasFromUnitId() => $_has(1);
  @$pb.TagNumber(2)
  void clearFromUnitId() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get toUnitId => $_getI64(2);
  @$pb.TagNumber(3)
  set toUnitId($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasToUnitId() => $_has(2);
  @$pb.TagNumber(3)
  void clearToUnitId() => $_clearField(3);
}

enum ConvertUnitResponse_Result { conversion, error, notSet }

class ConvertUnitResponse extends $pb.GeneratedMessage {
  factory ConvertUnitResponse({
    ConvertUnitResult? conversion,
    $core.String? error,
  }) {
    final result = create();
    if (conversion != null) result.conversion = conversion;
    if (error != null) result.error = error;
    return result;
  }

  ConvertUnitResponse._();

  factory ConvertUnitResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ConvertUnitResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, ConvertUnitResponse_Result>
      _ConvertUnitResponse_ResultByTag = {
    1: ConvertUnitResponse_Result.conversion,
    2: ConvertUnitResponse_Result.error,
    0: ConvertUnitResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConvertUnitResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<ConvertUnitResult>(1, _omitFieldNames ? '' : 'conversion',
        subBuilder: ConvertUnitResult.create)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConvertUnitResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConvertUnitResponse copyWith(void Function(ConvertUnitResponse) updates) =>
      super.copyWith((message) => updates(message as ConvertUnitResponse))
          as ConvertUnitResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ConvertUnitResponse create() => ConvertUnitResponse._();
  @$core.override
  ConvertUnitResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ConvertUnitResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConvertUnitResponse>(create);
  static ConvertUnitResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  ConvertUnitResponse_Result whichResult() =>
      _ConvertUnitResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  ConvertUnitResult get conversion => $_getN(0);
  @$pb.TagNumber(1)
  set conversion(ConvertUnitResult value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasConversion() => $_has(0);
  @$pb.TagNumber(1)
  void clearConversion() => $_clearField(1);
  @$pb.TagNumber(1)
  ConvertUnitResult ensureConversion() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class ConvertUnitResult extends $pb.GeneratedMessage {
  factory ConvertUnitResult({
    $core.double? convertedAmount,
    MeasurementUnit? fromUnit,
    MeasurementUnit? toUnit,
  }) {
    final result = create();
    if (convertedAmount != null) result.convertedAmount = convertedAmount;
    if (fromUnit != null) result.fromUnit = fromUnit;
    if (toUnit != null) result.toUnit = toUnit;
    return result;
  }

  ConvertUnitResult._();

  factory ConvertUnitResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ConvertUnitResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConvertUnitResult',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aD(1, _omitFieldNames ? '' : 'convertedAmount')
    ..aOM<MeasurementUnit>(2, _omitFieldNames ? '' : 'fromUnit',
        subBuilder: MeasurementUnit.create)
    ..aOM<MeasurementUnit>(3, _omitFieldNames ? '' : 'toUnit',
        subBuilder: MeasurementUnit.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConvertUnitResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConvertUnitResult copyWith(void Function(ConvertUnitResult) updates) =>
      super.copyWith((message) => updates(message as ConvertUnitResult))
          as ConvertUnitResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ConvertUnitResult create() => ConvertUnitResult._();
  @$core.override
  ConvertUnitResult createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ConvertUnitResult getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConvertUnitResult>(create);
  static ConvertUnitResult? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get convertedAmount => $_getN(0);
  @$pb.TagNumber(1)
  set convertedAmount($core.double value) => $_setDouble(0, value);
  @$pb.TagNumber(1)
  $core.bool hasConvertedAmount() => $_has(0);
  @$pb.TagNumber(1)
  void clearConvertedAmount() => $_clearField(1);

  @$pb.TagNumber(2)
  MeasurementUnit get fromUnit => $_getN(1);
  @$pb.TagNumber(2)
  set fromUnit(MeasurementUnit value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasFromUnit() => $_has(1);
  @$pb.TagNumber(2)
  void clearFromUnit() => $_clearField(2);
  @$pb.TagNumber(2)
  MeasurementUnit ensureFromUnit() => $_ensure(1);

  @$pb.TagNumber(3)
  MeasurementUnit get toUnit => $_getN(2);
  @$pb.TagNumber(3)
  set toUnit(MeasurementUnit value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasToUnit() => $_has(2);
  @$pb.TagNumber(3)
  void clearToUnit() => $_clearField(3);
  @$pb.TagNumber(3)
  MeasurementUnit ensureToUnit() => $_ensure(2);
}

/// Photos
class PhotoUploadChunk extends $pb.GeneratedMessage {
  factory PhotoUploadChunk({
    $fixnum.Int64? recipeId,
    $core.String? originalFilename,
    $core.List<$core.int>? chunkData,
    $core.int? chunkIndex,
    $core.bool? isFinalChunk,
    $core.String? description,
  }) {
    final result = create();
    if (recipeId != null) result.recipeId = recipeId;
    if (originalFilename != null) result.originalFilename = originalFilename;
    if (chunkData != null) result.chunkData = chunkData;
    if (chunkIndex != null) result.chunkIndex = chunkIndex;
    if (isFinalChunk != null) result.isFinalChunk = isFinalChunk;
    if (description != null) result.description = description;
    return result;
  }

  PhotoUploadChunk._();

  factory PhotoUploadChunk.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PhotoUploadChunk.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PhotoUploadChunk',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'recipeId')
    ..aOS(2, _omitFieldNames ? '' : 'originalFilename')
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'chunkData', $pb.PbFieldType.OY)
    ..aI(4, _omitFieldNames ? '' : 'chunkIndex')
    ..aOB(5, _omitFieldNames ? '' : 'isFinalChunk')
    ..aOS(6, _omitFieldNames ? '' : 'description')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PhotoUploadChunk clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PhotoUploadChunk copyWith(void Function(PhotoUploadChunk) updates) =>
      super.copyWith((message) => updates(message as PhotoUploadChunk))
          as PhotoUploadChunk;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PhotoUploadChunk create() => PhotoUploadChunk._();
  @$core.override
  PhotoUploadChunk createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PhotoUploadChunk getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PhotoUploadChunk>(create);
  static PhotoUploadChunk? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get recipeId => $_getI64(0);
  @$pb.TagNumber(1)
  set recipeId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRecipeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecipeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get originalFilename => $_getSZ(1);
  @$pb.TagNumber(2)
  set originalFilename($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOriginalFilename() => $_has(1);
  @$pb.TagNumber(2)
  void clearOriginalFilename() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get chunkData => $_getN(2);
  @$pb.TagNumber(3)
  set chunkData($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasChunkData() => $_has(2);
  @$pb.TagNumber(3)
  void clearChunkData() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get chunkIndex => $_getIZ(3);
  @$pb.TagNumber(4)
  set chunkIndex($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasChunkIndex() => $_has(3);
  @$pb.TagNumber(4)
  void clearChunkIndex() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get isFinalChunk => $_getBF(4);
  @$pb.TagNumber(5)
  set isFinalChunk($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIsFinalChunk() => $_has(4);
  @$pb.TagNumber(5)
  void clearIsFinalChunk() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get description => $_getSZ(5);
  @$pb.TagNumber(6)
  set description($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDescription() => $_has(5);
  @$pb.TagNumber(6)
  void clearDescription() => $_clearField(6);
}

class PhotoChunk extends $pb.GeneratedMessage {
  factory PhotoChunk({
    $core.List<$core.int>? chunkData,
    $core.int? chunkIndex,
    $core.bool? isFinalChunk,
  }) {
    final result = create();
    if (chunkData != null) result.chunkData = chunkData;
    if (chunkIndex != null) result.chunkIndex = chunkIndex;
    if (isFinalChunk != null) result.isFinalChunk = isFinalChunk;
    return result;
  }

  PhotoChunk._();

  factory PhotoChunk.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PhotoChunk.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PhotoChunk',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'chunkData', $pb.PbFieldType.OY)
    ..aI(2, _omitFieldNames ? '' : 'chunkIndex')
    ..aOB(3, _omitFieldNames ? '' : 'isFinalChunk')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PhotoChunk clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PhotoChunk copyWith(void Function(PhotoChunk) updates) =>
      super.copyWith((message) => updates(message as PhotoChunk)) as PhotoChunk;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PhotoChunk create() => PhotoChunk._();
  @$core.override
  PhotoChunk createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PhotoChunk getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PhotoChunk>(create);
  static PhotoChunk? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get chunkData => $_getN(0);
  @$pb.TagNumber(1)
  set chunkData($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasChunkData() => $_has(0);
  @$pb.TagNumber(1)
  void clearChunkData() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get chunkIndex => $_getIZ(1);
  @$pb.TagNumber(2)
  set chunkIndex($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasChunkIndex() => $_has(1);
  @$pb.TagNumber(2)
  void clearChunkIndex() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get isFinalChunk => $_getBF(2);
  @$pb.TagNumber(3)
  set isFinalChunk($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIsFinalChunk() => $_has(2);
  @$pb.TagNumber(3)
  void clearIsFinalChunk() => $_clearField(3);
}

enum PhotoUploadResponse_Result { photo, error, notSet }

class PhotoUploadResponse extends $pb.GeneratedMessage {
  factory PhotoUploadResponse({
    RecipePhoto? photo,
    $core.String? error,
  }) {
    final result = create();
    if (photo != null) result.photo = photo;
    if (error != null) result.error = error;
    return result;
  }

  PhotoUploadResponse._();

  factory PhotoUploadResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PhotoUploadResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, PhotoUploadResponse_Result>
      _PhotoUploadResponse_ResultByTag = {
    1: PhotoUploadResponse_Result.photo,
    2: PhotoUploadResponse_Result.error,
    0: PhotoUploadResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PhotoUploadResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<RecipePhoto>(1, _omitFieldNames ? '' : 'photo',
        subBuilder: RecipePhoto.create)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PhotoUploadResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PhotoUploadResponse copyWith(void Function(PhotoUploadResponse) updates) =>
      super.copyWith((message) => updates(message as PhotoUploadResponse))
          as PhotoUploadResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PhotoUploadResponse create() => PhotoUploadResponse._();
  @$core.override
  PhotoUploadResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PhotoUploadResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PhotoUploadResponse>(create);
  static PhotoUploadResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  PhotoUploadResponse_Result whichResult() =>
      _PhotoUploadResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  RecipePhoto get photo => $_getN(0);
  @$pb.TagNumber(1)
  set photo(RecipePhoto value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPhoto() => $_has(0);
  @$pb.TagNumber(1)
  void clearPhoto() => $_clearField(1);
  @$pb.TagNumber(1)
  RecipePhoto ensurePhoto() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class GetPhotoRequest extends $pb.GeneratedMessage {
  factory GetPhotoRequest({
    $fixnum.Int64? photoId,
    $core.bool? thumbnail,
  }) {
    final result = create();
    if (photoId != null) result.photoId = photoId;
    if (thumbnail != null) result.thumbnail = thumbnail;
    return result;
  }

  GetPhotoRequest._();

  factory GetPhotoRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetPhotoRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetPhotoRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'photoId')
    ..aOB(2, _omitFieldNames ? '' : 'thumbnail')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPhotoRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPhotoRequest copyWith(void Function(GetPhotoRequest) updates) =>
      super.copyWith((message) => updates(message as GetPhotoRequest))
          as GetPhotoRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetPhotoRequest create() => GetPhotoRequest._();
  @$core.override
  GetPhotoRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetPhotoRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetPhotoRequest>(create);
  static GetPhotoRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get photoId => $_getI64(0);
  @$pb.TagNumber(1)
  set photoId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPhotoId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPhotoId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get thumbnail => $_getBF(1);
  @$pb.TagNumber(2)
  set thumbnail($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasThumbnail() => $_has(1);
  @$pb.TagNumber(2)
  void clearThumbnail() => $_clearField(2);
}

class DeletePhotoRequest extends $pb.GeneratedMessage {
  factory DeletePhotoRequest({
    $fixnum.Int64? photoId,
  }) {
    final result = create();
    if (photoId != null) result.photoId = photoId;
    return result;
  }

  DeletePhotoRequest._();

  factory DeletePhotoRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DeletePhotoRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeletePhotoRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'photoId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeletePhotoRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeletePhotoRequest copyWith(void Function(DeletePhotoRequest) updates) =>
      super.copyWith((message) => updates(message as DeletePhotoRequest))
          as DeletePhotoRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeletePhotoRequest create() => DeletePhotoRequest._();
  @$core.override
  DeletePhotoRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DeletePhotoRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeletePhotoRequest>(create);
  static DeletePhotoRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get photoId => $_getI64(0);
  @$pb.TagNumber(1)
  set photoId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPhotoId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPhotoId() => $_clearField(1);
}

enum DeletePhotoResponse_Result { success, error, notSet }

class DeletePhotoResponse extends $pb.GeneratedMessage {
  factory DeletePhotoResponse({
    $core.bool? success,
    $core.String? error,
  }) {
    final result = create();
    if (success != null) result.success = success;
    if (error != null) result.error = error;
    return result;
  }

  DeletePhotoResponse._();

  factory DeletePhotoResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DeletePhotoResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, DeletePhotoResponse_Result>
      _DeletePhotoResponse_ResultByTag = {
    1: DeletePhotoResponse_Result.success,
    2: DeletePhotoResponse_Result.error,
    0: DeletePhotoResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeletePhotoResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOB(1, _omitFieldNames ? '' : 'success')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeletePhotoResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeletePhotoResponse copyWith(void Function(DeletePhotoResponse) updates) =>
      super.copyWith((message) => updates(message as DeletePhotoResponse))
          as DeletePhotoResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeletePhotoResponse create() => DeletePhotoResponse._();
  @$core.override
  DeletePhotoResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DeletePhotoResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeletePhotoResponse>(create);
  static DeletePhotoResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  DeletePhotoResponse_Result whichResult() =>
      _DeletePhotoResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.bool get success => $_getBF(0);
  @$pb.TagNumber(1)
  set success($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSuccess() => $_has(0);
  @$pb.TagNumber(1)
  void clearSuccess() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class SetPrimaryPhotoRequest extends $pb.GeneratedMessage {
  factory SetPrimaryPhotoRequest({
    $fixnum.Int64? recipeId,
    $fixnum.Int64? photoId,
  }) {
    final result = create();
    if (recipeId != null) result.recipeId = recipeId;
    if (photoId != null) result.photoId = photoId;
    return result;
  }

  SetPrimaryPhotoRequest._();

  factory SetPrimaryPhotoRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SetPrimaryPhotoRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetPrimaryPhotoRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'recipeId')
    ..aInt64(2, _omitFieldNames ? '' : 'photoId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetPrimaryPhotoRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetPrimaryPhotoRequest copyWith(
          void Function(SetPrimaryPhotoRequest) updates) =>
      super.copyWith((message) => updates(message as SetPrimaryPhotoRequest))
          as SetPrimaryPhotoRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SetPrimaryPhotoRequest create() => SetPrimaryPhotoRequest._();
  @$core.override
  SetPrimaryPhotoRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SetPrimaryPhotoRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetPrimaryPhotoRequest>(create);
  static SetPrimaryPhotoRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get recipeId => $_getI64(0);
  @$pb.TagNumber(1)
  set recipeId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRecipeId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRecipeId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get photoId => $_getI64(1);
  @$pb.TagNumber(2)
  set photoId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPhotoId() => $_has(1);
  @$pb.TagNumber(2)
  void clearPhotoId() => $_clearField(2);
}

enum SetPrimaryPhotoResponse_Result { success, error, notSet }

class SetPrimaryPhotoResponse extends $pb.GeneratedMessage {
  factory SetPrimaryPhotoResponse({
    $core.bool? success,
    $core.String? error,
  }) {
    final result = create();
    if (success != null) result.success = success;
    if (error != null) result.error = error;
    return result;
  }

  SetPrimaryPhotoResponse._();

  factory SetPrimaryPhotoResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SetPrimaryPhotoResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, SetPrimaryPhotoResponse_Result>
      _SetPrimaryPhotoResponse_ResultByTag = {
    1: SetPrimaryPhotoResponse_Result.success,
    2: SetPrimaryPhotoResponse_Result.error,
    0: SetPrimaryPhotoResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetPrimaryPhotoResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOB(1, _omitFieldNames ? '' : 'success')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetPrimaryPhotoResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetPrimaryPhotoResponse copyWith(
          void Function(SetPrimaryPhotoResponse) updates) =>
      super.copyWith((message) => updates(message as SetPrimaryPhotoResponse))
          as SetPrimaryPhotoResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SetPrimaryPhotoResponse create() => SetPrimaryPhotoResponse._();
  @$core.override
  SetPrimaryPhotoResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SetPrimaryPhotoResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetPrimaryPhotoResponse>(create);
  static SetPrimaryPhotoResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  SetPrimaryPhotoResponse_Result whichResult() =>
      _SetPrimaryPhotoResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.bool get success => $_getBF(0);
  @$pb.TagNumber(1)
  set success($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSuccess() => $_has(0);
  @$pb.TagNumber(1)
  void clearSuccess() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

/// Taxonomy CRUD
class ListTaxonomiesRequest extends $pb.GeneratedMessage {
  factory ListTaxonomiesRequest({
    TaxonomyType? taxonomyType,
    $fixnum.Int64? parentId,
    $core.bool? includeTree,
    $core.bool? includeCounts,
  }) {
    final result = create();
    if (taxonomyType != null) result.taxonomyType = taxonomyType;
    if (parentId != null) result.parentId = parentId;
    if (includeTree != null) result.includeTree = includeTree;
    if (includeCounts != null) result.includeCounts = includeCounts;
    return result;
  }

  ListTaxonomiesRequest._();

  factory ListTaxonomiesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListTaxonomiesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListTaxonomiesRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aE<TaxonomyType>(1, _omitFieldNames ? '' : 'taxonomyType',
        enumValues: TaxonomyType.values)
    ..aInt64(2, _omitFieldNames ? '' : 'parentId')
    ..aOB(3, _omitFieldNames ? '' : 'includeTree')
    ..aOB(4, _omitFieldNames ? '' : 'includeCounts')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTaxonomiesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTaxonomiesRequest copyWith(
          void Function(ListTaxonomiesRequest) updates) =>
      super.copyWith((message) => updates(message as ListTaxonomiesRequest))
          as ListTaxonomiesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListTaxonomiesRequest create() => ListTaxonomiesRequest._();
  @$core.override
  ListTaxonomiesRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ListTaxonomiesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListTaxonomiesRequest>(create);
  static ListTaxonomiesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  TaxonomyType get taxonomyType => $_getN(0);
  @$pb.TagNumber(1)
  set taxonomyType(TaxonomyType value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasTaxonomyType() => $_has(0);
  @$pb.TagNumber(1)
  void clearTaxonomyType() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get parentId => $_getI64(1);
  @$pb.TagNumber(2)
  set parentId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasParentId() => $_has(1);
  @$pb.TagNumber(2)
  void clearParentId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get includeTree => $_getBF(2);
  @$pb.TagNumber(3)
  set includeTree($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIncludeTree() => $_has(2);
  @$pb.TagNumber(3)
  void clearIncludeTree() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get includeCounts => $_getBF(3);
  @$pb.TagNumber(4)
  set includeCounts($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIncludeCounts() => $_has(3);
  @$pb.TagNumber(4)
  void clearIncludeCounts() => $_clearField(4);
}

enum ListTaxonomiesResponse_Result { taxonomies, error, notSet }

class ListTaxonomiesResponse extends $pb.GeneratedMessage {
  factory ListTaxonomiesResponse({
    TaxonomyNodeList? taxonomies,
    $core.String? error,
  }) {
    final result = create();
    if (taxonomies != null) result.taxonomies = taxonomies;
    if (error != null) result.error = error;
    return result;
  }

  ListTaxonomiesResponse._();

  factory ListTaxonomiesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListTaxonomiesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, ListTaxonomiesResponse_Result>
      _ListTaxonomiesResponse_ResultByTag = {
    1: ListTaxonomiesResponse_Result.taxonomies,
    2: ListTaxonomiesResponse_Result.error,
    0: ListTaxonomiesResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListTaxonomiesResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<TaxonomyNodeList>(1, _omitFieldNames ? '' : 'taxonomies',
        subBuilder: TaxonomyNodeList.create)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTaxonomiesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListTaxonomiesResponse copyWith(
          void Function(ListTaxonomiesResponse) updates) =>
      super.copyWith((message) => updates(message as ListTaxonomiesResponse))
          as ListTaxonomiesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListTaxonomiesResponse create() => ListTaxonomiesResponse._();
  @$core.override
  ListTaxonomiesResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ListTaxonomiesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListTaxonomiesResponse>(create);
  static ListTaxonomiesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  ListTaxonomiesResponse_Result whichResult() =>
      _ListTaxonomiesResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  TaxonomyNodeList get taxonomies => $_getN(0);
  @$pb.TagNumber(1)
  set taxonomies(TaxonomyNodeList value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasTaxonomies() => $_has(0);
  @$pb.TagNumber(1)
  void clearTaxonomies() => $_clearField(1);
  @$pb.TagNumber(1)
  TaxonomyNodeList ensureTaxonomies() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class TaxonomyNodeList extends $pb.GeneratedMessage {
  factory TaxonomyNodeList({
    $core.Iterable<TaxonomyNode>? nodes,
    $core.int? totalCount,
  }) {
    final result = create();
    if (nodes != null) result.nodes.addAll(nodes);
    if (totalCount != null) result.totalCount = totalCount;
    return result;
  }

  TaxonomyNodeList._();

  factory TaxonomyNodeList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory TaxonomyNodeList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TaxonomyNodeList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..pPM<TaxonomyNode>(1, _omitFieldNames ? '' : 'nodes',
        subBuilder: TaxonomyNode.create)
    ..aI(2, _omitFieldNames ? '' : 'totalCount')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TaxonomyNodeList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TaxonomyNodeList copyWith(void Function(TaxonomyNodeList) updates) =>
      super.copyWith((message) => updates(message as TaxonomyNodeList))
          as TaxonomyNodeList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static TaxonomyNodeList create() => TaxonomyNodeList._();
  @$core.override
  TaxonomyNodeList createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static TaxonomyNodeList getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TaxonomyNodeList>(create);
  static TaxonomyNodeList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<TaxonomyNode> get nodes => $_getList(0);

  @$pb.TagNumber(2)
  $core.int get totalCount => $_getIZ(1);
  @$pb.TagNumber(2)
  set totalCount($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotalCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotalCount() => $_clearField(2);
}

class GetTaxonomyRequest extends $pb.GeneratedMessage {
  factory GetTaxonomyRequest({
    $fixnum.Int64? id,
    $core.bool? includeAncestors,
    $core.bool? includeChildren,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (includeAncestors != null) result.includeAncestors = includeAncestors;
    if (includeChildren != null) result.includeChildren = includeChildren;
    return result;
  }

  GetTaxonomyRequest._();

  factory GetTaxonomyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetTaxonomyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetTaxonomyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOB(2, _omitFieldNames ? '' : 'includeAncestors')
    ..aOB(3, _omitFieldNames ? '' : 'includeChildren')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetTaxonomyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetTaxonomyRequest copyWith(void Function(GetTaxonomyRequest) updates) =>
      super.copyWith((message) => updates(message as GetTaxonomyRequest))
          as GetTaxonomyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetTaxonomyRequest create() => GetTaxonomyRequest._();
  @$core.override
  GetTaxonomyRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetTaxonomyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetTaxonomyRequest>(create);
  static GetTaxonomyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get includeAncestors => $_getBF(1);
  @$pb.TagNumber(2)
  set includeAncestors($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIncludeAncestors() => $_has(1);
  @$pb.TagNumber(2)
  void clearIncludeAncestors() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get includeChildren => $_getBF(2);
  @$pb.TagNumber(3)
  set includeChildren($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIncludeChildren() => $_has(2);
  @$pb.TagNumber(3)
  void clearIncludeChildren() => $_clearField(3);
}

enum GetTaxonomyResponse_Result { taxonomy, error, notSet }

class GetTaxonomyResponse extends $pb.GeneratedMessage {
  factory GetTaxonomyResponse({
    TaxonomyNode? taxonomy,
    $core.String? error,
  }) {
    final result = create();
    if (taxonomy != null) result.taxonomy = taxonomy;
    if (error != null) result.error = error;
    return result;
  }

  GetTaxonomyResponse._();

  factory GetTaxonomyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetTaxonomyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, GetTaxonomyResponse_Result>
      _GetTaxonomyResponse_ResultByTag = {
    1: GetTaxonomyResponse_Result.taxonomy,
    2: GetTaxonomyResponse_Result.error,
    0: GetTaxonomyResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetTaxonomyResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<TaxonomyNode>(1, _omitFieldNames ? '' : 'taxonomy',
        subBuilder: TaxonomyNode.create)
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetTaxonomyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetTaxonomyResponse copyWith(void Function(GetTaxonomyResponse) updates) =>
      super.copyWith((message) => updates(message as GetTaxonomyResponse))
          as GetTaxonomyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetTaxonomyResponse create() => GetTaxonomyResponse._();
  @$core.override
  GetTaxonomyResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetTaxonomyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetTaxonomyResponse>(create);
  static GetTaxonomyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  GetTaxonomyResponse_Result whichResult() =>
      _GetTaxonomyResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  TaxonomyNode get taxonomy => $_getN(0);
  @$pb.TagNumber(1)
  set taxonomy(TaxonomyNode value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasTaxonomy() => $_has(0);
  @$pb.TagNumber(1)
  void clearTaxonomy() => $_clearField(1);
  @$pb.TagNumber(1)
  TaxonomyNode ensureTaxonomy() => $_ensure(0);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class CreateTaxonomyRequest extends $pb.GeneratedMessage {
  factory CreateTaxonomyRequest({
    TaxonomyNode? taxonomy,
  }) {
    final result = create();
    if (taxonomy != null) result.taxonomy = taxonomy;
    return result;
  }

  CreateTaxonomyRequest._();

  factory CreateTaxonomyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateTaxonomyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateTaxonomyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aOM<TaxonomyNode>(1, _omitFieldNames ? '' : 'taxonomy',
        subBuilder: TaxonomyNode.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateTaxonomyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateTaxonomyRequest copyWith(
          void Function(CreateTaxonomyRequest) updates) =>
      super.copyWith((message) => updates(message as CreateTaxonomyRequest))
          as CreateTaxonomyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateTaxonomyRequest create() => CreateTaxonomyRequest._();
  @$core.override
  CreateTaxonomyRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static CreateTaxonomyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateTaxonomyRequest>(create);
  static CreateTaxonomyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  TaxonomyNode get taxonomy => $_getN(0);
  @$pb.TagNumber(1)
  set taxonomy(TaxonomyNode value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasTaxonomy() => $_has(0);
  @$pb.TagNumber(1)
  void clearTaxonomy() => $_clearField(1);
  @$pb.TagNumber(1)
  TaxonomyNode ensureTaxonomy() => $_ensure(0);
}

enum CreateTaxonomyResponse_Result { id, error, notSet }

class CreateTaxonomyResponse extends $pb.GeneratedMessage {
  factory CreateTaxonomyResponse({
    $fixnum.Int64? id,
    $core.String? error,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (error != null) result.error = error;
    return result;
  }

  CreateTaxonomyResponse._();

  factory CreateTaxonomyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateTaxonomyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, CreateTaxonomyResponse_Result>
      _CreateTaxonomyResponse_ResultByTag = {
    1: CreateTaxonomyResponse_Result.id,
    2: CreateTaxonomyResponse_Result.error,
    0: CreateTaxonomyResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateTaxonomyResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateTaxonomyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateTaxonomyResponse copyWith(
          void Function(CreateTaxonomyResponse) updates) =>
      super.copyWith((message) => updates(message as CreateTaxonomyResponse))
          as CreateTaxonomyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateTaxonomyResponse create() => CreateTaxonomyResponse._();
  @$core.override
  CreateTaxonomyResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static CreateTaxonomyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateTaxonomyResponse>(create);
  static CreateTaxonomyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  CreateTaxonomyResponse_Result whichResult() =>
      _CreateTaxonomyResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class UpdateTaxonomyRequest extends $pb.GeneratedMessage {
  factory UpdateTaxonomyRequest({
    TaxonomyNode? taxonomy,
  }) {
    final result = create();
    if (taxonomy != null) result.taxonomy = taxonomy;
    return result;
  }

  UpdateTaxonomyRequest._();

  factory UpdateTaxonomyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory UpdateTaxonomyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateTaxonomyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aOM<TaxonomyNode>(1, _omitFieldNames ? '' : 'taxonomy',
        subBuilder: TaxonomyNode.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateTaxonomyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateTaxonomyRequest copyWith(
          void Function(UpdateTaxonomyRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateTaxonomyRequest))
          as UpdateTaxonomyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UpdateTaxonomyRequest create() => UpdateTaxonomyRequest._();
  @$core.override
  UpdateTaxonomyRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static UpdateTaxonomyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateTaxonomyRequest>(create);
  static UpdateTaxonomyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  TaxonomyNode get taxonomy => $_getN(0);
  @$pb.TagNumber(1)
  set taxonomy(TaxonomyNode value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasTaxonomy() => $_has(0);
  @$pb.TagNumber(1)
  void clearTaxonomy() => $_clearField(1);
  @$pb.TagNumber(1)
  TaxonomyNode ensureTaxonomy() => $_ensure(0);
}

enum UpdateTaxonomyResponse_Result { success, error, notSet }

class UpdateTaxonomyResponse extends $pb.GeneratedMessage {
  factory UpdateTaxonomyResponse({
    $core.bool? success,
    $core.String? error,
  }) {
    final result = create();
    if (success != null) result.success = success;
    if (error != null) result.error = error;
    return result;
  }

  UpdateTaxonomyResponse._();

  factory UpdateTaxonomyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory UpdateTaxonomyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, UpdateTaxonomyResponse_Result>
      _UpdateTaxonomyResponse_ResultByTag = {
    1: UpdateTaxonomyResponse_Result.success,
    2: UpdateTaxonomyResponse_Result.error,
    0: UpdateTaxonomyResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateTaxonomyResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOB(1, _omitFieldNames ? '' : 'success')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateTaxonomyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateTaxonomyResponse copyWith(
          void Function(UpdateTaxonomyResponse) updates) =>
      super.copyWith((message) => updates(message as UpdateTaxonomyResponse))
          as UpdateTaxonomyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UpdateTaxonomyResponse create() => UpdateTaxonomyResponse._();
  @$core.override
  UpdateTaxonomyResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static UpdateTaxonomyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateTaxonomyResponse>(create);
  static UpdateTaxonomyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  UpdateTaxonomyResponse_Result whichResult() =>
      _UpdateTaxonomyResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.bool get success => $_getBF(0);
  @$pb.TagNumber(1)
  set success($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSuccess() => $_has(0);
  @$pb.TagNumber(1)
  void clearSuccess() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class DeleteTaxonomyRequest extends $pb.GeneratedMessage {
  factory DeleteTaxonomyRequest({
    $fixnum.Int64? id,
    DeleteTaxonomyStrategy? strategy,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (strategy != null) result.strategy = strategy;
    return result;
  }

  DeleteTaxonomyRequest._();

  factory DeleteTaxonomyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DeleteTaxonomyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteTaxonomyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aE<DeleteTaxonomyStrategy>(2, _omitFieldNames ? '' : 'strategy',
        enumValues: DeleteTaxonomyStrategy.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteTaxonomyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteTaxonomyRequest copyWith(
          void Function(DeleteTaxonomyRequest) updates) =>
      super.copyWith((message) => updates(message as DeleteTaxonomyRequest))
          as DeleteTaxonomyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeleteTaxonomyRequest create() => DeleteTaxonomyRequest._();
  @$core.override
  DeleteTaxonomyRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DeleteTaxonomyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteTaxonomyRequest>(create);
  static DeleteTaxonomyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  DeleteTaxonomyStrategy get strategy => $_getN(1);
  @$pb.TagNumber(2)
  set strategy(DeleteTaxonomyStrategy value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasStrategy() => $_has(1);
  @$pb.TagNumber(2)
  void clearStrategy() => $_clearField(2);
}

enum DeleteTaxonomyResponse_Result { success, error, notSet }

class DeleteTaxonomyResponse extends $pb.GeneratedMessage {
  factory DeleteTaxonomyResponse({
    $core.bool? success,
    $core.String? error,
  }) {
    final result = create();
    if (success != null) result.success = success;
    if (error != null) result.error = error;
    return result;
  }

  DeleteTaxonomyResponse._();

  factory DeleteTaxonomyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DeleteTaxonomyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, DeleteTaxonomyResponse_Result>
      _DeleteTaxonomyResponse_ResultByTag = {
    1: DeleteTaxonomyResponse_Result.success,
    2: DeleteTaxonomyResponse_Result.error,
    0: DeleteTaxonomyResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DeleteTaxonomyResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOB(1, _omitFieldNames ? '' : 'success')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteTaxonomyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DeleteTaxonomyResponse copyWith(
          void Function(DeleteTaxonomyResponse) updates) =>
      super.copyWith((message) => updates(message as DeleteTaxonomyResponse))
          as DeleteTaxonomyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DeleteTaxonomyResponse create() => DeleteTaxonomyResponse._();
  @$core.override
  DeleteTaxonomyResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DeleteTaxonomyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DeleteTaxonomyResponse>(create);
  static DeleteTaxonomyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  DeleteTaxonomyResponse_Result whichResult() =>
      _DeleteTaxonomyResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.bool get success => $_getBF(0);
  @$pb.TagNumber(1)
  set success($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSuccess() => $_has(0);
  @$pb.TagNumber(1)
  void clearSuccess() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

class MoveTaxonomyRequest extends $pb.GeneratedMessage {
  factory MoveTaxonomyRequest({
    $fixnum.Int64? id,
    $fixnum.Int64? newParentId,
    $core.int? newSortOrder,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (newParentId != null) result.newParentId = newParentId;
    if (newSortOrder != null) result.newSortOrder = newSortOrder;
    return result;
  }

  MoveTaxonomyRequest._();

  factory MoveTaxonomyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory MoveTaxonomyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MoveTaxonomyRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aInt64(2, _omitFieldNames ? '' : 'newParentId')
    ..aI(3, _omitFieldNames ? '' : 'newSortOrder')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MoveTaxonomyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MoveTaxonomyRequest copyWith(void Function(MoveTaxonomyRequest) updates) =>
      super.copyWith((message) => updates(message as MoveTaxonomyRequest))
          as MoveTaxonomyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static MoveTaxonomyRequest create() => MoveTaxonomyRequest._();
  @$core.override
  MoveTaxonomyRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static MoveTaxonomyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MoveTaxonomyRequest>(create);
  static MoveTaxonomyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get newParentId => $_getI64(1);
  @$pb.TagNumber(2)
  set newParentId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNewParentId() => $_has(1);
  @$pb.TagNumber(2)
  void clearNewParentId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get newSortOrder => $_getIZ(2);
  @$pb.TagNumber(3)
  set newSortOrder($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNewSortOrder() => $_has(2);
  @$pb.TagNumber(3)
  void clearNewSortOrder() => $_clearField(3);
}

enum MoveTaxonomyResponse_Result { success, error, notSet }

class MoveTaxonomyResponse extends $pb.GeneratedMessage {
  factory MoveTaxonomyResponse({
    $core.bool? success,
    $core.String? error,
  }) {
    final result = create();
    if (success != null) result.success = success;
    if (error != null) result.error = error;
    return result;
  }

  MoveTaxonomyResponse._();

  factory MoveTaxonomyResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory MoveTaxonomyResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, MoveTaxonomyResponse_Result>
      _MoveTaxonomyResponse_ResultByTag = {
    1: MoveTaxonomyResponse_Result.success,
    2: MoveTaxonomyResponse_Result.error,
    0: MoveTaxonomyResponse_Result.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MoveTaxonomyResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'recipe'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOB(1, _omitFieldNames ? '' : 'success')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MoveTaxonomyResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MoveTaxonomyResponse copyWith(void Function(MoveTaxonomyResponse) updates) =>
      super.copyWith((message) => updates(message as MoveTaxonomyResponse))
          as MoveTaxonomyResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static MoveTaxonomyResponse create() => MoveTaxonomyResponse._();
  @$core.override
  MoveTaxonomyResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static MoveTaxonomyResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MoveTaxonomyResponse>(create);
  static MoveTaxonomyResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  MoveTaxonomyResponse_Result whichResult() =>
      _MoveTaxonomyResponse_ResultByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearResult() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.bool get success => $_getBF(0);
  @$pb.TagNumber(1)
  set success($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSuccess() => $_has(0);
  @$pb.TagNumber(1)
  void clearSuccess() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
