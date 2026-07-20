import 'package:fixnum/fixnum.dart';
import '../generated/recipe.pb.dart' as pb;
import '../generated/recipe.pbenum.dart' as pbenum;
import '../models/recipe.dart';
import '../models/ingredient.dart';
import '../models/baking_form.dart';
import '../models/measurement_unit.dart' as app;
import '../models/taxonomy_node.dart' as tax;

/// Maps proto [pb.Recipe] (full detail) to app [Recipe].
Recipe recipeFromProto(pb.Recipe proto) {
  // Flatten all ingredient sets into a single list
  final allIngredients = <RecipeIngredient>[];
  final ingredientSets = <RecipeIngredientSet>[];

  for (final set in proto.ingredientSets) {
    final setIngredients =
        set.ingredients.map(recipeIngredientFromProto).toList();
    allIngredients.addAll(setIngredients);
    ingredientSets.add(RecipeIngredientSet(
      name: set.hasName() ? set.name : 'Default',
      ingredients: setIngredients,
    ));
  }

  final instructions = proto.instructions.map((i) => i.description).toList();

  final prepMin = proto.hasPrepTimeMinutes() ? proto.prepTimeMinutes : null;
  final bakeMin = proto.hasBakeTimeMinutes() ? proto.bakeTimeMinutes : null;
  final totalMin = (prepMin ?? 0) + (bakeMin ?? 0);

  return Recipe(
    id: proto.id.toString(),
    title: proto.name,
    category: proto.hasCategory() ? proto.category : '',
    difficulty: proto.hasDifficulty() ? proto.difficulty : 'medium',
    totalTime: totalMin > 0 ? '$totalMin min' : '',
    yield: proto.hasServings() ? '${proto.servings} servings' : '',
    tags: proto.tags.toList(),
    description:
        proto.hasDescription() ? _stripImportMetadata(proto.description) : '',
    ingredients: allIngredients,
    ingredientSets: ingredientSets,
    instructions: instructions,
    imageUrl: '',
    prepTimeMinutes: prepMin,
    bakeTimeMinutes: bakeMin,
    bakeTemperature: proto.hasBakeTemperature() ? proto.bakeTemperature : null,
    servings: proto.hasServings() ? proto.servings : null,
    primaryPhotoId:
        proto.hasPrimaryPhotoId() ? proto.primaryPhotoId.toInt() : null,
    originalFormId:
        proto.hasOriginalFormId() ? proto.originalFormId.toString() : null,
    categories: proto.categories.map(taxonomyNodeFromProto).toList(),
    taxonomyTags: proto.taxonomyTags.map(taxonomyNodeFromProto).toList(),
    importMetadataJson:
        proto.hasImportData() && proto.importData.hasMetadataJson()
            ? proto.importData.metadataJson
            : null,
    originalMedia: proto.hasImportData()
        ? proto.importData.originalMedia
            .map(recipeOriginalMediaFromProto)
            .toList()
        : const [],
  );
}

String _stripImportMetadata(String text) {
  return text
      .replaceAll(
        RegExp(
          r'\[IMPORT_METADATA_BEGIN\][\s\S]*?\[IMPORT_METADATA_END\]',
          multiLine: true,
        ),
        '',
      )
      .trim();
}

/// Maps proto [pb.RecipeSummary] to app [Recipe] (partial — no ingredients).
Recipe recipeFromSummary(pb.RecipeSummary summary) {
  return Recipe(
    id: summary.id.toString(),
    title: summary.name,
    category: summary.hasCategory() ? summary.category : '',
    difficulty: summary.hasDifficulty() ? summary.difficulty : 'medium',
    totalTime:
        summary.hasTotalTimeMinutes() ? '${summary.totalTimeMinutes} min' : '',
    yield: summary.hasServings() ? '${summary.servings} servings' : '',
    tags: summary.tags.toList(),
    description: '',
    ingredients: const [],
    instructions: const [],
    imageUrl: '',
    servings: summary.hasServings() ? summary.servings : null,
    primaryPhotoId:
        summary.hasPrimaryPhotoId() ? summary.primaryPhotoId.toInt() : null,
    categories: summary.categories.map(taxonomyNodeFromProto).toList(),
    taxonomyTags: summary.taxonomyTags.map(taxonomyNodeFromProto).toList(),
  );
}

/// Maps proto [pb.Ingredient] to app [RecipeIngredient].
RecipeIngredient recipeIngredientFromProto(pb.Ingredient proto) {
  return RecipeIngredient(
    name: proto.name,
    amount: proto.quantity,
    unit: proto.unit,
    masterIngredientId:
        proto.hasMasterIngredientId() ? proto.masterIngredientId.toInt() : null,
    notes: proto.hasNotes() ? proto.notes : null,
    unitId: proto.hasUnitId() ? proto.unitId.toInt() : null,
    measurementUnit: proto.hasMeasurementUnit()
        ? measurementUnitFromProto(proto.measurementUnit)
        : null,
    isSubRecipe: proto.hasIsSubRecipe() && proto.isSubRecipe,
    subRecipeId: proto.hasSubRecipeId() ? proto.subRecipeId.toString() : null,
    subRecipeName: proto.hasSubRecipeName() ? proto.subRecipeName : null,
    subRecipeServings:
        proto.hasSubRecipeServings() ? proto.subRecipeServings : null,
  );
}

/// Maps proto [pb.MasterIngredient] to app [Ingredient].
Ingredient ingredientFromProto(pb.MasterIngredient proto) {
  return Ingredient(
    id: proto.id.toString(),
    name: proto.name,
    category: proto.hasCategory() ? proto.category : '',
    ingredientTaxonomies:
        proto.ingredientTaxonomies.map(taxonomyNodeFromProto).toList(),
    densityGMl: proto.hasDensityGMl() ? proto.densityGMl : null,
    proteinContent: proto.hasProteinContent() ? proto.proteinContent : null,
    fatContent: proto.hasFatContent() ? proto.fatContent : null,
    moistureContent: proto.hasMoistureContent() ? proto.moistureContent : null,
    glutenLevel: proto.hasGlutenLevel() ? proto.glutenLevel : null,
    commonUnits: proto.commonUnits.toList(),
    substitutes: proto.substitutions.map((s) => s.ingredientName).toList(),
  );
}

/// Maps proto [pb.BakingForm] to app [BakingForm].
BakingForm bakingFormFromProto(pb.BakingForm proto) {
  final dim = _buildDimensions(proto);
  return BakingForm(
    id: proto.id.toString(),
    name: proto.name,
    type: proto.shape,
    dimensions: dim,
    volumeML: proto.volumeMl.round(),
    imageUrl: '',
    surfaceAreaCm2: proto.surfaceAreaCm2 > 0 ? proto.surfaceAreaCm2 : null,
    diameterCm: proto.hasDiameterCm() ? proto.diameterCm : null,
    lengthCm: proto.hasLengthCm() ? proto.lengthCm : null,
    widthCm: proto.hasWidthCm() ? proto.widthCm : null,
    heightCm: proto.hasHeightCm() ? proto.heightCm : null,
    isStandard: proto.isStandard,
  );
}

String _buildDimensions(pb.BakingForm proto) {
  if (proto.hasDiameterCm()) {
    final h = proto.hasHeightCm() ? proto.heightCm : 0;
    return '${proto.diameterCm.round()}cm diameter x ${h.round()}cm';
  }
  if (proto.hasLengthCm() && proto.hasWidthCm()) {
    final h = proto.hasHeightCm() ? proto.heightCm : 0;
    return '${proto.lengthCm.round()}cm x ${proto.widthCm.round()}cm x ${h.round()}cm';
  }
  return '';
}

/// Maps proto [pb.MeasurementUnit] to app [app.MeasurementUnit].
app.MeasurementUnit measurementUnitFromProto(pb.MeasurementUnit proto) {
  return app.MeasurementUnit(
    id: proto.hasId() ? proto.id.toInt() : null,
    name: proto.name,
    abbreviation: proto.abbreviation,
    physicalEntity: _physicalEntityFromProto(proto.physicalEntity),
    toBaseFactor: proto.toBaseFactor,
    description: proto.hasDescription() ? proto.description : null,
    isBaseUnit: proto.isBaseUnit,
  );
}

app.PhysicalEntity _physicalEntityFromProto(pbenum.PhysicalEntity pe) {
  switch (pe) {
    case pbenum.PhysicalEntity.PHYSICAL_ENTITY_WEIGHT:
      return app.PhysicalEntity.weight;
    case pbenum.PhysicalEntity.PHYSICAL_ENTITY_VOLUME:
      return app.PhysicalEntity.volume;
    case pbenum.PhysicalEntity.PHYSICAL_ENTITY_COUNT:
      return app.PhysicalEntity.count;
    case pbenum.PhysicalEntity.PHYSICAL_ENTITY_LENGTH:
      return app.PhysicalEntity.length;
    case pbenum.PhysicalEntity.PHYSICAL_ENTITY_TEMPERATURE:
      return app.PhysicalEntity.temperature;
    default:
      return app.PhysicalEntity.count;
  }
}

pbenum.PhysicalEntity physicalEntityToProto(app.PhysicalEntity pe) {
  switch (pe) {
    case app.PhysicalEntity.weight:
      return pbenum.PhysicalEntity.PHYSICAL_ENTITY_WEIGHT;
    case app.PhysicalEntity.volume:
      return pbenum.PhysicalEntity.PHYSICAL_ENTITY_VOLUME;
    case app.PhysicalEntity.count:
      return pbenum.PhysicalEntity.PHYSICAL_ENTITY_COUNT;
    case app.PhysicalEntity.length:
      return pbenum.PhysicalEntity.PHYSICAL_ENTITY_LENGTH;
    case app.PhysicalEntity.temperature:
      return pbenum.PhysicalEntity.PHYSICAL_ENTITY_TEMPERATURE;
  }
}

/// Maps app [app.MeasurementUnit] to proto [pb.MeasurementUnit] for create/update.
pb.MeasurementUnit measurementUnitToProto(app.MeasurementUnit unit) {
  final proto = pb.MeasurementUnit()
    ..name = unit.name
    ..abbreviation = unit.abbreviation
    ..physicalEntity = physicalEntityToProto(unit.physicalEntity)
    ..toBaseFactor = unit.toBaseFactor
    ..isBaseUnit = unit.isBaseUnit;
  if (unit.id != null) proto.id = Int64(unit.id!);
  if (unit.description != null) proto.description = unit.description!;
  return proto;
}

// ---------------------------------------------------------------------------
// Taxonomy Mappers
// ---------------------------------------------------------------------------

/// Maps proto [pb.TaxonomyNode] to app [tax.TaxonomyNode].
tax.TaxonomyNode taxonomyNodeFromProto(pb.TaxonomyNode proto) {
  return tax.TaxonomyNode(
    id: proto.hasId() ? proto.id.toInt() : null,
    taxonomyType: _taxonomyTypeFromProto(proto.taxonomyType),
    name: proto.name,
    parentId: proto.hasParentId() ? proto.parentId.toInt() : null,
    description: proto.hasDescription() ? proto.description : null,
    icon: proto.hasIcon() ? proto.icon : null,
    color: proto.hasColor() ? proto.color : null,
    sortOrder: proto.sortOrder,
    children: proto.children.map(taxonomyNodeFromProto).toList(),
    fullPath: proto.hasFullPath() ? proto.fullPath : null,
    directRecipeCount:
        proto.hasDirectRecipeCount() ? proto.directRecipeCount : null,
    totalRecipeCount:
        proto.hasTotalRecipeCount() ? proto.totalRecipeCount : null,
  );
}

RecipeOriginalMedia recipeOriginalMediaFromProto(
    pb.OriginalMediaReference proto) {
  return RecipeOriginalMedia(
    id: proto.hasId() ? proto.id.toInt() : null,
    mediaType: proto.mediaType,
    sourcePath: proto.hasSourcePath() ? proto.sourcePath : null,
    sourceUrl: proto.hasSourceUrl() ? proto.sourceUrl : null,
    sourceTitle: proto.hasSourceTitle() ? proto.sourceTitle : null,
    description: proto.hasDescription() ? proto.description : null,
    importedPhotoId:
        proto.hasImportedPhotoId() ? proto.importedPhotoId.toInt() : null,
    createdAt: proto.hasCreatedAt() ? proto.createdAt : null,
  );
}

/// Maps app [tax.TaxonomyNode] to proto [pb.TaxonomyNode].
pb.TaxonomyNode taxonomyNodeToProto(tax.TaxonomyNode node) {
  final proto = pb.TaxonomyNode()
    ..taxonomyType = _taxonomyTypeToProto(node.taxonomyType)
    ..name = node.name
    ..sortOrder = node.sortOrder;
  if (node.id != null) proto.id = Int64(node.id!);
  if (node.parentId != null) proto.parentId = Int64(node.parentId!);
  if (node.description != null) proto.description = node.description!;
  if (node.icon != null) proto.icon = node.icon!;
  if (node.color != null) proto.color = node.color!;
  return proto;
}

tax.TaxonomyType _taxonomyTypeFromProto(pbenum.TaxonomyType pt) {
  switch (pt) {
    case pbenum.TaxonomyType.TAXONOMY_TYPE_CATEGORY:
      return tax.TaxonomyType.category;
    case pbenum.TaxonomyType.TAXONOMY_TYPE_INGREDIENT:
      return tax.TaxonomyType.ingredient;
    case pbenum.TaxonomyType.TAXONOMY_TYPE_TAG:
      return tax.TaxonomyType.tag;
    default:
      return tax.TaxonomyType.unspecified;
  }
}

pbenum.TaxonomyType _taxonomyTypeToProto(tax.TaxonomyType tt) {
  switch (tt) {
    case tax.TaxonomyType.category:
      return pbenum.TaxonomyType.TAXONOMY_TYPE_CATEGORY;
    case tax.TaxonomyType.ingredient:
      return pbenum.TaxonomyType.TAXONOMY_TYPE_INGREDIENT;
    case tax.TaxonomyType.tag:
      return pbenum.TaxonomyType.TAXONOMY_TYPE_TAG;
    case tax.TaxonomyType.unspecified:
      return pbenum.TaxonomyType.TAXONOMY_TYPE_UNSPECIFIED;
  }
}

pbenum.DeleteTaxonomyStrategy deleteTaxonomyStrategyToProto(
    tax.DeleteTaxonomyStrategy s) {
  switch (s) {
    case tax.DeleteTaxonomyStrategy.reparent:
      return pbenum.DeleteTaxonomyStrategy.DELETE_TAXONOMY_STRATEGY_REPARENT;
    case tax.DeleteTaxonomyStrategy.cascade:
      return pbenum.DeleteTaxonomyStrategy.DELETE_TAXONOMY_STRATEGY_CASCADE;
    case tax.DeleteTaxonomyStrategy.unspecified:
      return pbenum.DeleteTaxonomyStrategy.DELETE_TAXONOMY_STRATEGY_UNSPECIFIED;
  }
}

/// Maps proto [pb.ConsolidatedIngredient] to app ConsolidatedIngredient
/// (from recipe_service.dart).
