// This is a generated file - do not edit.
//
// Generated from recipe.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use taxonomyTypeDescriptor instead')
const TaxonomyType$json = {
  '1': 'TaxonomyType',
  '2': [
    {'1': 'TAXONOMY_TYPE_UNSPECIFIED', '2': 0},
    {'1': 'TAXONOMY_TYPE_CATEGORY', '2': 1},
    {'1': 'TAXONOMY_TYPE_TAG', '2': 2},
    {'1': 'TAXONOMY_TYPE_INGREDIENT', '2': 3},
  ],
};

/// Descriptor for `TaxonomyType`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List taxonomyTypeDescriptor = $convert.base64Decode(
    'CgxUYXhvbm9teVR5cGUSHQoZVEFYT05PTVlfVFlQRV9VTlNQRUNJRklFRBAAEhoKFlRBWE9OT0'
    '1ZX1RZUEVfQ0FURUdPUlkQARIVChFUQVhPTk9NWV9UWVBFX1RBRxACEhwKGFRBWE9OT01ZX1RZ'
    'UEVfSU5HUkVESUVOVBAD');

@$core.Deprecated('Use deleteTaxonomyStrategyDescriptor instead')
const DeleteTaxonomyStrategy$json = {
  '1': 'DeleteTaxonomyStrategy',
  '2': [
    {'1': 'DELETE_TAXONOMY_STRATEGY_UNSPECIFIED', '2': 0},
    {'1': 'DELETE_TAXONOMY_STRATEGY_REPARENT', '2': 1},
    {'1': 'DELETE_TAXONOMY_STRATEGY_CASCADE', '2': 2},
  ],
};

/// Descriptor for `DeleteTaxonomyStrategy`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List deleteTaxonomyStrategyDescriptor = $convert.base64Decode(
    'ChZEZWxldGVUYXhvbm9teVN0cmF0ZWd5EigKJERFTEVURV9UQVhPTk9NWV9TVFJBVEVHWV9VTl'
    'NQRUNJRklFRBAAEiUKIURFTEVURV9UQVhPTk9NWV9TVFJBVEVHWV9SRVBBUkVOVBABEiQKIERF'
    'TEVURV9UQVhPTk9NWV9TVFJBVEVHWV9DQVNDQURFEAI=');

@$core.Deprecated('Use physicalEntityDescriptor instead')
const PhysicalEntity$json = {
  '1': 'PhysicalEntity',
  '2': [
    {'1': 'PHYSICAL_ENTITY_UNSPECIFIED', '2': 0},
    {'1': 'PHYSICAL_ENTITY_WEIGHT', '2': 1},
    {'1': 'PHYSICAL_ENTITY_VOLUME', '2': 2},
    {'1': 'PHYSICAL_ENTITY_COUNT', '2': 3},
    {'1': 'PHYSICAL_ENTITY_LENGTH', '2': 4},
    {'1': 'PHYSICAL_ENTITY_TEMPERATURE', '2': 5},
  ],
};

/// Descriptor for `PhysicalEntity`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List physicalEntityDescriptor = $convert.base64Decode(
    'Cg5QaHlzaWNhbEVudGl0eRIfChtQSFlTSUNBTF9FTlRJVFlfVU5TUEVDSUZJRUQQABIaChZQSF'
    'lTSUNBTF9FTlRJVFlfV0VJR0hUEAESGgoWUEhZU0lDQUxfRU5USVRZX1ZPTFVNRRACEhkKFVBI'
    'WVNJQ0FMX0VOVElUWV9DT1VOVBADEhoKFlBIWVNJQ0FMX0VOVElUWV9MRU5HVEgQBBIfChtQSF'
    'lTSUNBTF9FTlRJVFlfVEVNUEVSQVRVUkUQBQ==');

@$core.Deprecated('Use recipeDescriptor instead')
const Recipe$json = {
  '1': 'Recipe',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '9': 0, '10': 'id', '17': true},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {
      '1': 'description',
      '3': 3,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'description',
      '17': true
    },
    {
      '1': 'prep_time_minutes',
      '3': 4,
      '4': 1,
      '5': 5,
      '9': 2,
      '10': 'prepTimeMinutes',
      '17': true
    },
    {
      '1': 'bake_time_minutes',
      '3': 5,
      '4': 1,
      '5': 5,
      '9': 3,
      '10': 'bakeTimeMinutes',
      '17': true
    },
    {
      '1': 'bake_temperature',
      '3': 6,
      '4': 1,
      '5': 5,
      '9': 4,
      '10': 'bakeTemperature',
      '17': true
    },
    {
      '1': 'servings',
      '3': 7,
      '4': 1,
      '5': 5,
      '9': 5,
      '10': 'servings',
      '17': true
    },
    {
      '1': 'category',
      '3': 8,
      '4': 1,
      '5': 9,
      '9': 6,
      '10': 'category',
      '17': true
    },
    {
      '1': 'difficulty',
      '3': 9,
      '4': 1,
      '5': 9,
      '9': 7,
      '10': 'difficulty',
      '17': true
    },
    {'1': 'tags', '3': 10, '4': 3, '5': 9, '10': 'tags'},
    {
      '1': 'original_form_id',
      '3': 11,
      '4': 1,
      '5': 3,
      '9': 8,
      '10': 'originalFormId',
      '17': true
    },
    {
      '1': 'yield_description',
      '3': 12,
      '4': 1,
      '5': 9,
      '9': 9,
      '10': 'yieldDescription',
      '17': true
    },
    {
      '1': 'ingredient_sets',
      '3': 13,
      '4': 3,
      '5': 11,
      '6': '.recipe.IngredientSet',
      '10': 'ingredientSets'
    },
    {
      '1': 'instructions',
      '3': 14,
      '4': 3,
      '5': 11,
      '6': '.recipe.Instruction',
      '10': 'instructions'
    },
    {'1': 'photo_ids', '3': 15, '4': 3, '5': 3, '10': 'photoIds'},
    {
      '1': 'primary_photo_id',
      '3': 16,
      '4': 1,
      '5': 3,
      '9': 10,
      '10': 'primaryPhotoId',
      '17': true
    },
    {
      '1': 'created_at',
      '3': 17,
      '4': 1,
      '5': 9,
      '9': 11,
      '10': 'createdAt',
      '17': true
    },
    {
      '1': 'updated_at',
      '3': 18,
      '4': 1,
      '5': 9,
      '9': 12,
      '10': 'updatedAt',
      '17': true
    },
    {
      '1': 'categories',
      '3': 19,
      '4': 3,
      '5': 11,
      '6': '.recipe.TaxonomyNode',
      '10': 'categories'
    },
    {
      '1': 'taxonomy_tags',
      '3': 20,
      '4': 3,
      '5': 11,
      '6': '.recipe.TaxonomyNode',
      '10': 'taxonomyTags'
    },
    {
      '1': 'import_data',
      '3': 21,
      '4': 1,
      '5': 11,
      '6': '.recipe.RecipeImportData',
      '9': 13,
      '10': 'importData',
      '17': true
    },
  ],
  '8': [
    {'1': '_id'},
    {'1': '_description'},
    {'1': '_prep_time_minutes'},
    {'1': '_bake_time_minutes'},
    {'1': '_bake_temperature'},
    {'1': '_servings'},
    {'1': '_category'},
    {'1': '_difficulty'},
    {'1': '_original_form_id'},
    {'1': '_yield_description'},
    {'1': '_primary_photo_id'},
    {'1': '_created_at'},
    {'1': '_updated_at'},
    {'1': '_import_data'},
  ],
};

/// Descriptor for `Recipe`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recipeDescriptor = $convert.base64Decode(
    'CgZSZWNpcGUSEwoCaWQYASABKANIAFICaWSIAQESEgoEbmFtZRgCIAEoCVIEbmFtZRIlCgtkZX'
    'NjcmlwdGlvbhgDIAEoCUgBUgtkZXNjcmlwdGlvbogBARIvChFwcmVwX3RpbWVfbWludXRlcxgE'
    'IAEoBUgCUg9wcmVwVGltZU1pbnV0ZXOIAQESLwoRYmFrZV90aW1lX21pbnV0ZXMYBSABKAVIA1'
    'IPYmFrZVRpbWVNaW51dGVziAEBEi4KEGJha2VfdGVtcGVyYXR1cmUYBiABKAVIBFIPYmFrZVRl'
    'bXBlcmF0dXJliAEBEh8KCHNlcnZpbmdzGAcgASgFSAVSCHNlcnZpbmdziAEBEh8KCGNhdGVnb3'
    'J5GAggASgJSAZSCGNhdGVnb3J5iAEBEiMKCmRpZmZpY3VsdHkYCSABKAlIB1IKZGlmZmljdWx0'
    'eYgBARISCgR0YWdzGAogAygJUgR0YWdzEi0KEG9yaWdpbmFsX2Zvcm1faWQYCyABKANICFIOb3'
    'JpZ2luYWxGb3JtSWSIAQESMAoReWllbGRfZGVzY3JpcHRpb24YDCABKAlICVIQeWllbGREZXNj'
    'cmlwdGlvbogBARI+Cg9pbmdyZWRpZW50X3NldHMYDSADKAsyFS5yZWNpcGUuSW5ncmVkaWVudF'
    'NldFIOaW5ncmVkaWVudFNldHMSNwoMaW5zdHJ1Y3Rpb25zGA4gAygLMhMucmVjaXBlLkluc3Ry'
    'dWN0aW9uUgxpbnN0cnVjdGlvbnMSGwoJcGhvdG9faWRzGA8gAygDUghwaG90b0lkcxItChBwcm'
    'ltYXJ5X3Bob3RvX2lkGBAgASgDSApSDnByaW1hcnlQaG90b0lkiAEBEiIKCmNyZWF0ZWRfYXQY'
    'ESABKAlIC1IJY3JlYXRlZEF0iAEBEiIKCnVwZGF0ZWRfYXQYEiABKAlIDFIJdXBkYXRlZEF0iA'
    'EBEjQKCmNhdGVnb3JpZXMYEyADKAsyFC5yZWNpcGUuVGF4b25vbXlOb2RlUgpjYXRlZ29yaWVz'
    'EjkKDXRheG9ub215X3RhZ3MYFCADKAsyFC5yZWNpcGUuVGF4b25vbXlOb2RlUgx0YXhvbm9teV'
    'RhZ3MSPgoLaW1wb3J0X2RhdGEYFSABKAsyGC5yZWNpcGUuUmVjaXBlSW1wb3J0RGF0YUgNUgpp'
    'bXBvcnREYXRhiAEBQgUKA19pZEIOCgxfZGVzY3JpcHRpb25CFAoSX3ByZXBfdGltZV9taW51dG'
    'VzQhQKEl9iYWtlX3RpbWVfbWludXRlc0ITChFfYmFrZV90ZW1wZXJhdHVyZUILCglfc2Vydmlu'
    'Z3NCCwoJX2NhdGVnb3J5Qg0KC19kaWZmaWN1bHR5QhMKEV9vcmlnaW5hbF9mb3JtX2lkQhQKEl'
    '95aWVsZF9kZXNjcmlwdGlvbkITChFfcHJpbWFyeV9waG90b19pZEINCgtfY3JlYXRlZF9hdEIN'
    'CgtfdXBkYXRlZF9hdEIOCgxfaW1wb3J0X2RhdGE=');

@$core.Deprecated('Use recipeImportDataDescriptor instead')
const RecipeImportData$json = {
  '1': 'RecipeImportData',
  '2': [
    {
      '1': 'metadata_json',
      '3': 1,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'metadataJson',
      '17': true
    },
    {
      '1': 'original_media',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.recipe.OriginalMediaReference',
      '10': 'originalMedia'
    },
  ],
  '8': [
    {'1': '_metadata_json'},
  ],
};

/// Descriptor for `RecipeImportData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recipeImportDataDescriptor = $convert.base64Decode(
    'ChBSZWNpcGVJbXBvcnREYXRhEigKDW1ldGFkYXRhX2pzb24YASABKAlIAFIMbWV0YWRhdGFKc2'
    '9uiAEBEkUKDm9yaWdpbmFsX21lZGlhGAIgAygLMh4ucmVjaXBlLk9yaWdpbmFsTWVkaWFSZWZl'
    'cmVuY2VSDW9yaWdpbmFsTWVkaWFCEAoOX21ldGFkYXRhX2pzb24=');

@$core.Deprecated('Use originalMediaReferenceDescriptor instead')
const OriginalMediaReference$json = {
  '1': 'OriginalMediaReference',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '9': 0, '10': 'id', '17': true},
    {'1': 'media_type', '3': 2, '4': 1, '5': 9, '10': 'mediaType'},
    {
      '1': 'source_path',
      '3': 3,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'sourcePath',
      '17': true
    },
    {
      '1': 'source_url',
      '3': 4,
      '4': 1,
      '5': 9,
      '9': 2,
      '10': 'sourceUrl',
      '17': true
    },
    {
      '1': 'source_title',
      '3': 5,
      '4': 1,
      '5': 9,
      '9': 3,
      '10': 'sourceTitle',
      '17': true
    },
    {
      '1': 'description',
      '3': 6,
      '4': 1,
      '5': 9,
      '9': 4,
      '10': 'description',
      '17': true
    },
    {
      '1': 'imported_photo_id',
      '3': 7,
      '4': 1,
      '5': 3,
      '9': 5,
      '10': 'importedPhotoId',
      '17': true
    },
    {
      '1': 'created_at',
      '3': 8,
      '4': 1,
      '5': 9,
      '9': 6,
      '10': 'createdAt',
      '17': true
    },
  ],
  '8': [
    {'1': '_id'},
    {'1': '_source_path'},
    {'1': '_source_url'},
    {'1': '_source_title'},
    {'1': '_description'},
    {'1': '_imported_photo_id'},
    {'1': '_created_at'},
  ],
};

/// Descriptor for `OriginalMediaReference`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List originalMediaReferenceDescriptor = $convert.base64Decode(
    'ChZPcmlnaW5hbE1lZGlhUmVmZXJlbmNlEhMKAmlkGAEgASgDSABSAmlkiAEBEh0KCm1lZGlhX3'
    'R5cGUYAiABKAlSCW1lZGlhVHlwZRIkCgtzb3VyY2VfcGF0aBgDIAEoCUgBUgpzb3VyY2VQYXRo'
    'iAEBEiIKCnNvdXJjZV91cmwYBCABKAlIAlIJc291cmNlVXJsiAEBEiYKDHNvdXJjZV90aXRsZR'
    'gFIAEoCUgDUgtzb3VyY2VUaXRsZYgBARIlCgtkZXNjcmlwdGlvbhgGIAEoCUgEUgtkZXNjcmlw'
    'dGlvbogBARIvChFpbXBvcnRlZF9waG90b19pZBgHIAEoA0gFUg9pbXBvcnRlZFBob3RvSWSIAQ'
    'ESIgoKY3JlYXRlZF9hdBgIIAEoCUgGUgljcmVhdGVkQXSIAQFCBQoDX2lkQg4KDF9zb3VyY2Vf'
    'cGF0aEINCgtfc291cmNlX3VybEIPCg1fc291cmNlX3RpdGxlQg4KDF9kZXNjcmlwdGlvbkIUCh'
    'JfaW1wb3J0ZWRfcGhvdG9faWRCDQoLX2NyZWF0ZWRfYXQ=');

@$core.Deprecated('Use ingredientSetDescriptor instead')
const IngredientSet$json = {
  '1': 'IngredientSet',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '9': 0, '10': 'id', '17': true},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '9': 1, '10': 'name', '17': true},
    {
      '1': 'ingredients',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.recipe.Ingredient',
      '10': 'ingredients'
    },
  ],
  '8': [
    {'1': '_id'},
    {'1': '_name'},
  ],
};

/// Descriptor for `IngredientSet`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ingredientSetDescriptor = $convert.base64Decode(
    'Cg1JbmdyZWRpZW50U2V0EhMKAmlkGAEgASgDSABSAmlkiAEBEhcKBG5hbWUYAiABKAlIAVIEbm'
    'FtZYgBARI0CgtpbmdyZWRpZW50cxgDIAMoCzISLnJlY2lwZS5JbmdyZWRpZW50UgtpbmdyZWRp'
    'ZW50c0IFCgNfaWRCBwoFX25hbWU=');

@$core.Deprecated('Use ingredientDescriptor instead')
const Ingredient$json = {
  '1': 'Ingredient',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '9': 0, '10': 'id', '17': true},
    {
      '1': 'master_ingredient_id',
      '3': 2,
      '4': 1,
      '5': 3,
      '9': 1,
      '10': 'masterIngredientId',
      '17': true
    },
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
    {'1': 'quantity', '3': 4, '4': 1, '5': 1, '10': 'quantity'},
    {'1': 'unit', '3': 5, '4': 1, '5': 9, '10': 'unit'},
    {'1': 'notes', '3': 6, '4': 1, '5': 9, '9': 2, '10': 'notes', '17': true},
    {
      '1': 'is_sub_recipe',
      '3': 7,
      '4': 1,
      '5': 8,
      '9': 3,
      '10': 'isSubRecipe',
      '17': true
    },
    {
      '1': 'sub_recipe_id',
      '3': 8,
      '4': 1,
      '5': 3,
      '9': 4,
      '10': 'subRecipeId',
      '17': true
    },
    {
      '1': 'unit_id',
      '3': 9,
      '4': 1,
      '5': 3,
      '9': 5,
      '10': 'unitId',
      '17': true
    },
    {
      '1': 'measurement_unit',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.recipe.MeasurementUnit',
      '9': 6,
      '10': 'measurementUnit',
      '17': true
    },
    {
      '1': 'sub_recipe_name',
      '3': 11,
      '4': 1,
      '5': 9,
      '9': 7,
      '10': 'subRecipeName',
      '17': true
    },
    {
      '1': 'sub_recipe_servings',
      '3': 12,
      '4': 1,
      '5': 5,
      '9': 8,
      '10': 'subRecipeServings',
      '17': true
    },
  ],
  '8': [
    {'1': '_id'},
    {'1': '_master_ingredient_id'},
    {'1': '_notes'},
    {'1': '_is_sub_recipe'},
    {'1': '_sub_recipe_id'},
    {'1': '_unit_id'},
    {'1': '_measurement_unit'},
    {'1': '_sub_recipe_name'},
    {'1': '_sub_recipe_servings'},
  ],
};

/// Descriptor for `Ingredient`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ingredientDescriptor = $convert.base64Decode(
    'CgpJbmdyZWRpZW50EhMKAmlkGAEgASgDSABSAmlkiAEBEjUKFG1hc3Rlcl9pbmdyZWRpZW50X2'
    'lkGAIgASgDSAFSEm1hc3RlckluZ3JlZGllbnRJZIgBARISCgRuYW1lGAMgASgJUgRuYW1lEhoK'
    'CHF1YW50aXR5GAQgASgBUghxdWFudGl0eRISCgR1bml0GAUgASgJUgR1bml0EhkKBW5vdGVzGA'
    'YgASgJSAJSBW5vdGVziAEBEicKDWlzX3N1Yl9yZWNpcGUYByABKAhIA1ILaXNTdWJSZWNpcGWI'
    'AQESJwoNc3ViX3JlY2lwZV9pZBgIIAEoA0gEUgtzdWJSZWNpcGVJZIgBARIcCgd1bml0X2lkGA'
    'kgASgDSAVSBnVuaXRJZIgBARJHChBtZWFzdXJlbWVudF91bml0GAogASgLMhcucmVjaXBlLk1l'
    'YXN1cmVtZW50VW5pdEgGUg9tZWFzdXJlbWVudFVuaXSIAQESKwoPc3ViX3JlY2lwZV9uYW1lGA'
    'sgASgJSAdSDXN1YlJlY2lwZU5hbWWIAQESMwoTc3ViX3JlY2lwZV9zZXJ2aW5ncxgMIAEoBUgI'
    'UhFzdWJSZWNpcGVTZXJ2aW5nc4gBAUIFCgNfaWRCFwoVX21hc3Rlcl9pbmdyZWRpZW50X2lkQg'
    'gKBl9ub3Rlc0IQCg5faXNfc3ViX3JlY2lwZUIQCg5fc3ViX3JlY2lwZV9pZEIKCghfdW5pdF9p'
    'ZEITChFfbWVhc3VyZW1lbnRfdW5pdEISChBfc3ViX3JlY2lwZV9uYW1lQhYKFF9zdWJfcmVjaX'
    'BlX3NlcnZpbmdz');

@$core.Deprecated('Use instructionDescriptor instead')
const Instruction$json = {
  '1': 'Instruction',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '9': 0, '10': 'id', '17': true},
    {'1': 'step_number', '3': 2, '4': 1, '5': 5, '10': 'stepNumber'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {
      '1': 'duration_minutes',
      '3': 4,
      '4': 1,
      '5': 5,
      '9': 1,
      '10': 'durationMinutes',
      '17': true
    },
  ],
  '8': [
    {'1': '_id'},
    {'1': '_duration_minutes'},
  ],
};

/// Descriptor for `Instruction`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List instructionDescriptor = $convert.base64Decode(
    'CgtJbnN0cnVjdGlvbhITCgJpZBgBIAEoA0gAUgJpZIgBARIfCgtzdGVwX251bWJlchgCIAEoBV'
    'IKc3RlcE51bWJlchIgCgtkZXNjcmlwdGlvbhgDIAEoCVILZGVzY3JpcHRpb24SLgoQZHVyYXRp'
    'b25fbWludXRlcxgEIAEoBUgBUg9kdXJhdGlvbk1pbnV0ZXOIAQFCBQoDX2lkQhMKEV9kdXJhdG'
    'lvbl9taW51dGVz');

@$core.Deprecated('Use masterIngredientDescriptor instead')
const MasterIngredient$json = {
  '1': 'MasterIngredient',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '9': 0, '10': 'id', '17': true},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {
      '1': 'category',
      '3': 3,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'category',
      '17': true
    },
    {
      '1': 'density_g_ml',
      '3': 4,
      '4': 1,
      '5': 1,
      '9': 2,
      '10': 'densityGMl',
      '17': true
    },
    {
      '1': 'protein_content',
      '3': 5,
      '4': 1,
      '5': 1,
      '9': 3,
      '10': 'proteinContent',
      '17': true
    },
    {
      '1': 'fat_content',
      '3': 6,
      '4': 1,
      '5': 1,
      '9': 4,
      '10': 'fatContent',
      '17': true
    },
    {
      '1': 'moisture_content',
      '3': 7,
      '4': 1,
      '5': 1,
      '9': 5,
      '10': 'moistureContent',
      '17': true
    },
    {
      '1': 'gluten_level',
      '3': 8,
      '4': 1,
      '5': 9,
      '9': 6,
      '10': 'glutenLevel',
      '17': true
    },
    {'1': 'common_units', '3': 9, '4': 3, '5': 9, '10': 'commonUnits'},
    {
      '1': 'substitutions',
      '3': 10,
      '4': 3,
      '5': 11,
      '6': '.recipe.Substitution',
      '10': 'substitutions'
    },
    {
      '1': 'ingredient_taxonomies',
      '3': 11,
      '4': 3,
      '5': 11,
      '6': '.recipe.TaxonomyNode',
      '10': 'ingredientTaxonomies'
    },
  ],
  '8': [
    {'1': '_id'},
    {'1': '_category'},
    {'1': '_density_g_ml'},
    {'1': '_protein_content'},
    {'1': '_fat_content'},
    {'1': '_moisture_content'},
    {'1': '_gluten_level'},
  ],
};

/// Descriptor for `MasterIngredient`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List masterIngredientDescriptor = $convert.base64Decode(
    'ChBNYXN0ZXJJbmdyZWRpZW50EhMKAmlkGAEgASgDSABSAmlkiAEBEhIKBG5hbWUYAiABKAlSBG'
    '5hbWUSHwoIY2F0ZWdvcnkYAyABKAlIAVIIY2F0ZWdvcnmIAQESJQoMZGVuc2l0eV9nX21sGAQg'
    'ASgBSAJSCmRlbnNpdHlHTWyIAQESLAoPcHJvdGVpbl9jb250ZW50GAUgASgBSANSDnByb3RlaW'
    '5Db250ZW50iAEBEiQKC2ZhdF9jb250ZW50GAYgASgBSARSCmZhdENvbnRlbnSIAQESLgoQbW9p'
    'c3R1cmVfY29udGVudBgHIAEoAUgFUg9tb2lzdHVyZUNvbnRlbnSIAQESJgoMZ2x1dGVuX2xldm'
    'VsGAggASgJSAZSC2dsdXRlbkxldmVsiAEBEiEKDGNvbW1vbl91bml0cxgJIAMoCVILY29tbW9u'
    'VW5pdHMSOgoNc3Vic3RpdHV0aW9ucxgKIAMoCzIULnJlY2lwZS5TdWJzdGl0dXRpb25SDXN1Yn'
    'N0aXR1dGlvbnMSSQoVaW5ncmVkaWVudF90YXhvbm9taWVzGAsgAygLMhQucmVjaXBlLlRheG9u'
    'b215Tm9kZVIUaW5ncmVkaWVudFRheG9ub21pZXNCBQoDX2lkQgsKCV9jYXRlZ29yeUIPCg1fZG'
    'Vuc2l0eV9nX21sQhIKEF9wcm90ZWluX2NvbnRlbnRCDgoMX2ZhdF9jb250ZW50QhMKEV9tb2lz'
    'dHVyZV9jb250ZW50Qg8KDV9nbHV0ZW5fbGV2ZWw=');

@$core.Deprecated('Use substitutionDescriptor instead')
const Substitution$json = {
  '1': 'Substitution',
  '2': [
    {'1': 'ingredient_name', '3': 1, '4': 1, '5': 9, '10': 'ingredientName'},
    {'1': 'ratio', '3': 2, '4': 1, '5': 1, '10': 'ratio'},
    {'1': 'notes', '3': 3, '4': 1, '5': 9, '9': 0, '10': 'notes', '17': true},
  ],
  '8': [
    {'1': '_notes'},
  ],
};

/// Descriptor for `Substitution`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List substitutionDescriptor = $convert.base64Decode(
    'CgxTdWJzdGl0dXRpb24SJwoPaW5ncmVkaWVudF9uYW1lGAEgASgJUg5pbmdyZWRpZW50TmFtZR'
    'IUCgVyYXRpbxgCIAEoAVIFcmF0aW8SGQoFbm90ZXMYAyABKAlIAFIFbm90ZXOIAQFCCAoGX25v'
    'dGVz');

@$core.Deprecated('Use bakingFormDescriptor instead')
const BakingForm$json = {
  '1': 'BakingForm',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '9': 0, '10': 'id', '17': true},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'shape', '3': 3, '4': 1, '5': 9, '10': 'shape'},
    {'1': 'volume_ml', '3': 4, '4': 1, '5': 1, '10': 'volumeMl'},
    {'1': 'surface_area_cm2', '3': 5, '4': 1, '5': 1, '10': 'surfaceAreaCm2'},
    {
      '1': 'diameter_cm',
      '3': 6,
      '4': 1,
      '5': 1,
      '9': 1,
      '10': 'diameterCm',
      '17': true
    },
    {
      '1': 'length_cm',
      '3': 7,
      '4': 1,
      '5': 1,
      '9': 2,
      '10': 'lengthCm',
      '17': true
    },
    {
      '1': 'width_cm',
      '3': 8,
      '4': 1,
      '5': 1,
      '9': 3,
      '10': 'widthCm',
      '17': true
    },
    {
      '1': 'height_cm',
      '3': 9,
      '4': 1,
      '5': 1,
      '9': 4,
      '10': 'heightCm',
      '17': true
    },
    {'1': 'is_standard', '3': 10, '4': 1, '5': 8, '10': 'isStandard'},
  ],
  '8': [
    {'1': '_id'},
    {'1': '_diameter_cm'},
    {'1': '_length_cm'},
    {'1': '_width_cm'},
    {'1': '_height_cm'},
  ],
};

/// Descriptor for `BakingForm`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List bakingFormDescriptor = $convert.base64Decode(
    'CgpCYWtpbmdGb3JtEhMKAmlkGAEgASgDSABSAmlkiAEBEhIKBG5hbWUYAiABKAlSBG5hbWUSFA'
    'oFc2hhcGUYAyABKAlSBXNoYXBlEhsKCXZvbHVtZV9tbBgEIAEoAVIIdm9sdW1lTWwSKAoQc3Vy'
    'ZmFjZV9hcmVhX2NtMhgFIAEoAVIOc3VyZmFjZUFyZWFDbTISJAoLZGlhbWV0ZXJfY20YBiABKA'
    'FIAVIKZGlhbWV0ZXJDbYgBARIgCglsZW5ndGhfY20YByABKAFIAlIIbGVuZ3RoQ22IAQESHgoI'
    'd2lkdGhfY20YCCABKAFIA1IHd2lkdGhDbYgBARIgCgloZWlnaHRfY20YCSABKAFIBFIIaGVpZ2'
    'h0Q22IAQESHwoLaXNfc3RhbmRhcmQYCiABKAhSCmlzU3RhbmRhcmRCBQoDX2lkQg4KDF9kaWFt'
    'ZXRlcl9jbUIMCgpfbGVuZ3RoX2NtQgsKCV93aWR0aF9jbUIMCgpfaGVpZ2h0X2Nt');

@$core.Deprecated('Use taxonomyNodeDescriptor instead')
const TaxonomyNode$json = {
  '1': 'TaxonomyNode',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '9': 0, '10': 'id', '17': true},
    {
      '1': 'taxonomy_type',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.recipe.TaxonomyType',
      '10': 'taxonomyType'
    },
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
    {
      '1': 'parent_id',
      '3': 4,
      '4': 1,
      '5': 3,
      '9': 1,
      '10': 'parentId',
      '17': true
    },
    {
      '1': 'description',
      '3': 5,
      '4': 1,
      '5': 9,
      '9': 2,
      '10': 'description',
      '17': true
    },
    {'1': 'icon', '3': 6, '4': 1, '5': 9, '9': 3, '10': 'icon', '17': true},
    {'1': 'color', '3': 7, '4': 1, '5': 9, '9': 4, '10': 'color', '17': true},
    {'1': 'sort_order', '3': 8, '4': 1, '5': 5, '10': 'sortOrder'},
    {
      '1': 'children',
      '3': 9,
      '4': 3,
      '5': 11,
      '6': '.recipe.TaxonomyNode',
      '10': 'children'
    },
    {
      '1': 'full_path',
      '3': 10,
      '4': 1,
      '5': 9,
      '9': 5,
      '10': 'fullPath',
      '17': true
    },
    {
      '1': 'direct_recipe_count',
      '3': 11,
      '4': 1,
      '5': 5,
      '9': 6,
      '10': 'directRecipeCount',
      '17': true
    },
    {
      '1': 'total_recipe_count',
      '3': 12,
      '4': 1,
      '5': 5,
      '9': 7,
      '10': 'totalRecipeCount',
      '17': true
    },
  ],
  '8': [
    {'1': '_id'},
    {'1': '_parent_id'},
    {'1': '_description'},
    {'1': '_icon'},
    {'1': '_color'},
    {'1': '_full_path'},
    {'1': '_direct_recipe_count'},
    {'1': '_total_recipe_count'},
  ],
};

/// Descriptor for `TaxonomyNode`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List taxonomyNodeDescriptor = $convert.base64Decode(
    'CgxUYXhvbm9teU5vZGUSEwoCaWQYASABKANIAFICaWSIAQESOQoNdGF4b25vbXlfdHlwZRgCIA'
    'EoDjIULnJlY2lwZS5UYXhvbm9teVR5cGVSDHRheG9ub215VHlwZRISCgRuYW1lGAMgASgJUgRu'
    'YW1lEiAKCXBhcmVudF9pZBgEIAEoA0gBUghwYXJlbnRJZIgBARIlCgtkZXNjcmlwdGlvbhgFIA'
    'EoCUgCUgtkZXNjcmlwdGlvbogBARIXCgRpY29uGAYgASgJSANSBGljb26IAQESGQoFY29sb3IY'
    'ByABKAlIBFIFY29sb3KIAQESHQoKc29ydF9vcmRlchgIIAEoBVIJc29ydE9yZGVyEjAKCGNoaW'
    'xkcmVuGAkgAygLMhQucmVjaXBlLlRheG9ub215Tm9kZVIIY2hpbGRyZW4SIAoJZnVsbF9wYXRo'
    'GAogASgJSAVSCGZ1bGxQYXRoiAEBEjMKE2RpcmVjdF9yZWNpcGVfY291bnQYCyABKAVIBlIRZG'
    'lyZWN0UmVjaXBlQ291bnSIAQESMQoSdG90YWxfcmVjaXBlX2NvdW50GAwgASgFSAdSEHRvdGFs'
    'UmVjaXBlQ291bnSIAQFCBQoDX2lkQgwKCl9wYXJlbnRfaWRCDgoMX2Rlc2NyaXB0aW9uQgcKBV'
    '9pY29uQggKBl9jb2xvckIMCgpfZnVsbF9wYXRoQhYKFF9kaXJlY3RfcmVjaXBlX2NvdW50QhUK'
    'E190b3RhbF9yZWNpcGVfY291bnQ=');

@$core.Deprecated('Use measurementUnitDescriptor instead')
const MeasurementUnit$json = {
  '1': 'MeasurementUnit',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '9': 0, '10': 'id', '17': true},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'abbreviation', '3': 3, '4': 1, '5': 9, '10': 'abbreviation'},
    {
      '1': 'physical_entity',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.recipe.PhysicalEntity',
      '10': 'physicalEntity'
    },
    {'1': 'to_base_factor', '3': 5, '4': 1, '5': 1, '10': 'toBaseFactor'},
    {
      '1': 'description',
      '3': 6,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'description',
      '17': true
    },
    {'1': 'is_base_unit', '3': 7, '4': 1, '5': 8, '10': 'isBaseUnit'},
  ],
  '8': [
    {'1': '_id'},
    {'1': '_description'},
  ],
};

/// Descriptor for `MeasurementUnit`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List measurementUnitDescriptor = $convert.base64Decode(
    'Cg9NZWFzdXJlbWVudFVuaXQSEwoCaWQYASABKANIAFICaWSIAQESEgoEbmFtZRgCIAEoCVIEbm'
    'FtZRIiCgxhYmJyZXZpYXRpb24YAyABKAlSDGFiYnJldmlhdGlvbhI/Cg9waHlzaWNhbF9lbnRp'
    'dHkYBCABKA4yFi5yZWNpcGUuUGh5c2ljYWxFbnRpdHlSDnBoeXNpY2FsRW50aXR5EiQKDnRvX2'
    'Jhc2VfZmFjdG9yGAUgASgBUgx0b0Jhc2VGYWN0b3ISJQoLZGVzY3JpcHRpb24YBiABKAlIAVIL'
    'ZGVzY3JpcHRpb26IAQESIAoMaXNfYmFzZV91bml0GAcgASgIUgppc0Jhc2VVbml0QgUKA19pZE'
    'IOCgxfZGVzY3JpcHRpb24=');

@$core.Deprecated('Use recipePhotoDescriptor instead')
const RecipePhoto$json = {
  '1': 'RecipePhoto',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {'1': 'recipe_id', '3': 2, '4': 1, '5': 3, '10': 'recipeId'},
    {'1': 'filename', '3': 3, '4': 1, '5': 9, '10': 'filename'},
    {
      '1': 'original_filename',
      '3': 4,
      '4': 1,
      '5': 9,
      '10': 'originalFilename'
    },
    {'1': 'file_size_bytes', '3': 5, '4': 1, '5': 3, '10': 'fileSizeBytes'},
    {'1': 'width', '3': 6, '4': 1, '5': 5, '10': 'width'},
    {'1': 'height', '3': 7, '4': 1, '5': 5, '10': 'height'},
    {'1': 'mime_type', '3': 8, '4': 1, '5': 9, '10': 'mimeType'},
    {
      '1': 'description',
      '3': 9,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'description',
      '17': true
    },
    {'1': 'order_index', '3': 10, '4': 1, '5': 5, '10': 'orderIndex'},
    {'1': 'is_primary', '3': 11, '4': 1, '5': 8, '10': 'isPrimary'},
    {'1': 'created_at', '3': 12, '4': 1, '5': 9, '10': 'createdAt'},
  ],
  '8': [
    {'1': '_description'},
  ],
};

/// Descriptor for `RecipePhoto`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recipePhotoDescriptor = $convert.base64Decode(
    'CgtSZWNpcGVQaG90bxIOCgJpZBgBIAEoA1ICaWQSGwoJcmVjaXBlX2lkGAIgASgDUghyZWNpcG'
    'VJZBIaCghmaWxlbmFtZRgDIAEoCVIIZmlsZW5hbWUSKwoRb3JpZ2luYWxfZmlsZW5hbWUYBCAB'
    'KAlSEG9yaWdpbmFsRmlsZW5hbWUSJgoPZmlsZV9zaXplX2J5dGVzGAUgASgDUg1maWxlU2l6ZU'
    'J5dGVzEhQKBXdpZHRoGAYgASgFUgV3aWR0aBIWCgZoZWlnaHQYByABKAVSBmhlaWdodBIbCglt'
    'aW1lX3R5cGUYCCABKAlSCG1pbWVUeXBlEiUKC2Rlc2NyaXB0aW9uGAkgASgJSABSC2Rlc2NyaX'
    'B0aW9uiAEBEh8KC29yZGVyX2luZGV4GAogASgFUgpvcmRlckluZGV4Eh0KCmlzX3ByaW1hcnkY'
    'CyABKAhSCWlzUHJpbWFyeRIdCgpjcmVhdGVkX2F0GAwgASgJUgljcmVhdGVkQXRCDgoMX2Rlc2'
    'NyaXB0aW9u');

@$core.Deprecated('Use getRecipeRequestDescriptor instead')
const GetRecipeRequest$json = {
  '1': 'GetRecipeRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
  ],
};

/// Descriptor for `GetRecipeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getRecipeRequestDescriptor =
    $convert.base64Decode('ChBHZXRSZWNpcGVSZXF1ZXN0Eg4KAmlkGAEgASgDUgJpZA==');

@$core.Deprecated('Use getRecipeResponseDescriptor instead')
const GetRecipeResponse$json = {
  '1': 'GetRecipeResponse',
  '2': [
    {
      '1': 'recipe',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.RecipeWithDetails',
      '9': 0,
      '10': 'recipe'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `GetRecipeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getRecipeResponseDescriptor = $convert.base64Decode(
    'ChFHZXRSZWNpcGVSZXNwb25zZRIzCgZyZWNpcGUYASABKAsyGS5yZWNpcGUuUmVjaXBlV2l0aE'
    'RldGFpbHNIAFIGcmVjaXBlEhYKBWVycm9yGAIgASgJSABSBWVycm9yQggKBnJlc3VsdA==');

@$core.Deprecated('Use recipeWithDetailsDescriptor instead')
const RecipeWithDetails$json = {
  '1': 'RecipeWithDetails',
  '2': [
    {
      '1': 'recipe',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.Recipe',
      '10': 'recipe'
    },
    {
      '1': 'original_form',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.recipe.BakingForm',
      '9': 0,
      '10': 'originalForm',
      '17': true
    },
    {
      '1': 'photos',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.recipe.RecipePhoto',
      '10': 'photos'
    },
  ],
  '8': [
    {'1': '_original_form'},
  ],
};

/// Descriptor for `RecipeWithDetails`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recipeWithDetailsDescriptor = $convert.base64Decode(
    'ChFSZWNpcGVXaXRoRGV0YWlscxImCgZyZWNpcGUYASABKAsyDi5yZWNpcGUuUmVjaXBlUgZyZW'
    'NpcGUSPAoNb3JpZ2luYWxfZm9ybRgCIAEoCzISLnJlY2lwZS5CYWtpbmdGb3JtSABSDG9yaWdp'
    'bmFsRm9ybYgBARIrCgZwaG90b3MYAyADKAsyEy5yZWNpcGUuUmVjaXBlUGhvdG9SBnBob3Rvc0'
    'IQCg5fb3JpZ2luYWxfZm9ybQ==');

@$core.Deprecated('Use listRecipesRequestDescriptor instead')
const ListRecipesRequest$json = {
  '1': 'ListRecipesRequest',
  '2': [
    {'1': 'limit', '3': 1, '4': 1, '5': 5, '9': 0, '10': 'limit', '17': true},
    {'1': 'offset', '3': 2, '4': 1, '5': 5, '9': 1, '10': 'offset', '17': true},
  ],
  '8': [
    {'1': '_limit'},
    {'1': '_offset'},
  ],
};

/// Descriptor for `ListRecipesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listRecipesRequestDescriptor = $convert.base64Decode(
    'ChJMaXN0UmVjaXBlc1JlcXVlc3QSGQoFbGltaXQYASABKAVIAFIFbGltaXSIAQESGwoGb2Zmc2'
    'V0GAIgASgFSAFSBm9mZnNldIgBAUIICgZfbGltaXRCCQoHX29mZnNldA==');

@$core.Deprecated('Use listRecipesResponseDescriptor instead')
const ListRecipesResponse$json = {
  '1': 'ListRecipesResponse',
  '2': [
    {
      '1': 'recipes',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.RecipeList',
      '9': 0,
      '10': 'recipes'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `ListRecipesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listRecipesResponseDescriptor = $convert.base64Decode(
    'ChNMaXN0UmVjaXBlc1Jlc3BvbnNlEi4KB3JlY2lwZXMYASABKAsyEi5yZWNpcGUuUmVjaXBlTG'
    'lzdEgAUgdyZWNpcGVzEhYKBWVycm9yGAIgASgJSABSBWVycm9yQggKBnJlc3VsdA==');

@$core.Deprecated('Use recipeListDescriptor instead')
const RecipeList$json = {
  '1': 'RecipeList',
  '2': [
    {
      '1': 'recipes',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.recipe.RecipeSummary',
      '10': 'recipes'
    },
    {'1': 'total_count', '3': 2, '4': 1, '5': 5, '10': 'totalCount'},
  ],
};

/// Descriptor for `RecipeList`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recipeListDescriptor = $convert.base64Decode(
    'CgpSZWNpcGVMaXN0Ei8KB3JlY2lwZXMYASADKAsyFS5yZWNpcGUuUmVjaXBlU3VtbWFyeVIHcm'
    'VjaXBlcxIfCgt0b3RhbF9jb3VudBgCIAEoBVIKdG90YWxDb3VudA==');

@$core.Deprecated('Use recipeSummaryDescriptor instead')
const RecipeSummary$json = {
  '1': 'RecipeSummary',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {
      '1': 'category',
      '3': 3,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'category',
      '17': true
    },
    {
      '1': 'difficulty',
      '3': 4,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'difficulty',
      '17': true
    },
    {'1': 'tags', '3': 5, '4': 3, '5': 9, '10': 'tags'},
    {
      '1': 'total_time_minutes',
      '3': 6,
      '4': 1,
      '5': 5,
      '9': 2,
      '10': 'totalTimeMinutes',
      '17': true
    },
    {
      '1': 'servings',
      '3': 7,
      '4': 1,
      '5': 5,
      '9': 3,
      '10': 'servings',
      '17': true
    },
    {
      '1': 'primary_photo_id',
      '3': 8,
      '4': 1,
      '5': 3,
      '9': 4,
      '10': 'primaryPhotoId',
      '17': true
    },
    {
      '1': 'categories',
      '3': 9,
      '4': 3,
      '5': 11,
      '6': '.recipe.TaxonomyNode',
      '10': 'categories'
    },
    {
      '1': 'taxonomy_tags',
      '3': 10,
      '4': 3,
      '5': 11,
      '6': '.recipe.TaxonomyNode',
      '10': 'taxonomyTags'
    },
  ],
  '8': [
    {'1': '_category'},
    {'1': '_difficulty'},
    {'1': '_total_time_minutes'},
    {'1': '_servings'},
    {'1': '_primary_photo_id'},
  ],
};

/// Descriptor for `RecipeSummary`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recipeSummaryDescriptor = $convert.base64Decode(
    'Cg1SZWNpcGVTdW1tYXJ5Eg4KAmlkGAEgASgDUgJpZBISCgRuYW1lGAIgASgJUgRuYW1lEh8KCG'
    'NhdGVnb3J5GAMgASgJSABSCGNhdGVnb3J5iAEBEiMKCmRpZmZpY3VsdHkYBCABKAlIAVIKZGlm'
    'ZmljdWx0eYgBARISCgR0YWdzGAUgAygJUgR0YWdzEjEKEnRvdGFsX3RpbWVfbWludXRlcxgGIA'
    'EoBUgCUhB0b3RhbFRpbWVNaW51dGVziAEBEh8KCHNlcnZpbmdzGAcgASgFSANSCHNlcnZpbmdz'
    'iAEBEi0KEHByaW1hcnlfcGhvdG9faWQYCCABKANIBFIOcHJpbWFyeVBob3RvSWSIAQESNAoKY2'
    'F0ZWdvcmllcxgJIAMoCzIULnJlY2lwZS5UYXhvbm9teU5vZGVSCmNhdGVnb3JpZXMSOQoNdGF4'
    'b25vbXlfdGFncxgKIAMoCzIULnJlY2lwZS5UYXhvbm9teU5vZGVSDHRheG9ub215VGFnc0ILCg'
    'lfY2F0ZWdvcnlCDQoLX2RpZmZpY3VsdHlCFQoTX3RvdGFsX3RpbWVfbWludXRlc0ILCglfc2Vy'
    'dmluZ3NCEwoRX3ByaW1hcnlfcGhvdG9faWQ=');

@$core.Deprecated('Use createRecipeResponseDescriptor instead')
const CreateRecipeResponse$json = {
  '1': 'CreateRecipeResponse',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '9': 0, '10': 'id'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `CreateRecipeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createRecipeResponseDescriptor = $convert.base64Decode(
    'ChRDcmVhdGVSZWNpcGVSZXNwb25zZRIQCgJpZBgBIAEoA0gAUgJpZBIWCgVlcnJvchgCIAEoCU'
    'gAUgVlcnJvckIICgZyZXN1bHQ=');

@$core.Deprecated('Use updateRecipeResponseDescriptor instead')
const UpdateRecipeResponse$json = {
  '1': 'UpdateRecipeResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '9': 0, '10': 'success'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `UpdateRecipeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateRecipeResponseDescriptor = $convert.base64Decode(
    'ChRVcGRhdGVSZWNpcGVSZXNwb25zZRIaCgdzdWNjZXNzGAEgASgISABSB3N1Y2Nlc3MSFgoFZX'
    'Jyb3IYAiABKAlIAFIFZXJyb3JCCAoGcmVzdWx0');

@$core.Deprecated('Use deleteRecipeRequestDescriptor instead')
const DeleteRecipeRequest$json = {
  '1': 'DeleteRecipeRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
  ],
};

/// Descriptor for `DeleteRecipeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteRecipeRequestDescriptor = $convert
    .base64Decode('ChNEZWxldGVSZWNpcGVSZXF1ZXN0Eg4KAmlkGAEgASgDUgJpZA==');

@$core.Deprecated('Use deleteRecipeResponseDescriptor instead')
const DeleteRecipeResponse$json = {
  '1': 'DeleteRecipeResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '9': 0, '10': 'success'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `DeleteRecipeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteRecipeResponseDescriptor = $convert.base64Decode(
    'ChREZWxldGVSZWNpcGVSZXNwb25zZRIaCgdzdWNjZXNzGAEgASgISABSB3N1Y2Nlc3MSFgoFZX'
    'Jyb3IYAiABKAlIAFIFZXJyb3JCCAoGcmVzdWx0');

@$core.Deprecated('Use searchRequestDescriptor instead')
const SearchRequest$json = {
  '1': 'SearchRequest',
  '2': [
    {
      '1': 'text_query',
      '3': 1,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'textQuery',
      '17': true
    },
    {'1': 'categories', '3': 2, '4': 3, '5': 9, '10': 'categories'},
    {
      '1': 'difficulty_levels',
      '3': 3,
      '4': 3,
      '5': 9,
      '10': 'difficultyLevels'
    },
    {'1': 'tags', '3': 4, '4': 3, '5': 9, '10': 'tags'},
    {'1': 'ingredients', '3': 5, '4': 3, '5': 9, '10': 'ingredients'},
    {
      '1': 'max_prep_time',
      '3': 6,
      '4': 1,
      '5': 5,
      '9': 1,
      '10': 'maxPrepTime',
      '17': true
    },
    {
      '1': 'max_bake_time',
      '3': 7,
      '4': 1,
      '5': 5,
      '9': 2,
      '10': 'maxBakeTime',
      '17': true
    },
    {
      '1': 'min_servings',
      '3': 8,
      '4': 1,
      '5': 5,
      '9': 3,
      '10': 'minServings',
      '17': true
    },
    {
      '1': 'max_servings',
      '3': 9,
      '4': 1,
      '5': 5,
      '9': 4,
      '10': 'maxServings',
      '17': true
    },
    {'1': 'category_ids', '3': 10, '4': 3, '5': 3, '10': 'categoryIds'},
    {'1': 'tag_ids', '3': 11, '4': 3, '5': 3, '10': 'tagIds'},
  ],
  '8': [
    {'1': '_text_query'},
    {'1': '_max_prep_time'},
    {'1': '_max_bake_time'},
    {'1': '_min_servings'},
    {'1': '_max_servings'},
  ],
};

/// Descriptor for `SearchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchRequestDescriptor = $convert.base64Decode(
    'Cg1TZWFyY2hSZXF1ZXN0EiIKCnRleHRfcXVlcnkYASABKAlIAFIJdGV4dFF1ZXJ5iAEBEh4KCm'
    'NhdGVnb3JpZXMYAiADKAlSCmNhdGVnb3JpZXMSKwoRZGlmZmljdWx0eV9sZXZlbHMYAyADKAlS'
    'EGRpZmZpY3VsdHlMZXZlbHMSEgoEdGFncxgEIAMoCVIEdGFncxIgCgtpbmdyZWRpZW50cxgFIA'
    'MoCVILaW5ncmVkaWVudHMSJwoNbWF4X3ByZXBfdGltZRgGIAEoBUgBUgttYXhQcmVwVGltZYgB'
    'ARInCg1tYXhfYmFrZV90aW1lGAcgASgFSAJSC21heEJha2VUaW1liAEBEiYKDG1pbl9zZXJ2aW'
    '5ncxgIIAEoBUgDUgttaW5TZXJ2aW5nc4gBARImCgxtYXhfc2VydmluZ3MYCSABKAVIBFILbWF4'
    'U2VydmluZ3OIAQESIQoMY2F0ZWdvcnlfaWRzGAogAygDUgtjYXRlZ29yeUlkcxIXCgd0YWdfaW'
    'RzGAsgAygDUgZ0YWdJZHNCDQoLX3RleHRfcXVlcnlCEAoOX21heF9wcmVwX3RpbWVCEAoOX21h'
    'eF9iYWtlX3RpbWVCDwoNX21pbl9zZXJ2aW5nc0IPCg1fbWF4X3NlcnZpbmdz');

@$core.Deprecated('Use searchResponseDescriptor instead')
const SearchResponse$json = {
  '1': 'SearchResponse',
  '2': [
    {
      '1': 'results',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.SearchResults',
      '9': 0,
      '10': 'results'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `SearchResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchResponseDescriptor = $convert.base64Decode(
    'Cg5TZWFyY2hSZXNwb25zZRIxCgdyZXN1bHRzGAEgASgLMhUucmVjaXBlLlNlYXJjaFJlc3VsdH'
    'NIAFIHcmVzdWx0cxIWCgVlcnJvchgCIAEoCUgAUgVlcnJvckIICgZyZXN1bHQ=');

@$core.Deprecated('Use searchResultsDescriptor instead')
const SearchResults$json = {
  '1': 'SearchResults',
  '2': [
    {
      '1': 'recipes',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.recipe.SearchResult',
      '10': 'recipes'
    },
    {'1': 'total_count', '3': 2, '4': 1, '5': 5, '10': 'totalCount'},
  ],
};

/// Descriptor for `SearchResults`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchResultsDescriptor = $convert.base64Decode(
    'Cg1TZWFyY2hSZXN1bHRzEi4KB3JlY2lwZXMYASADKAsyFC5yZWNpcGUuU2VhcmNoUmVzdWx0Ug'
    'dyZWNpcGVzEh8KC3RvdGFsX2NvdW50GAIgASgFUgp0b3RhbENvdW50');

@$core.Deprecated('Use searchResultDescriptor instead')
const SearchResult$json = {
  '1': 'SearchResult',
  '2': [
    {
      '1': 'recipe',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.RecipeSummary',
      '10': 'recipe'
    },
    {'1': 'match_score', '3': 2, '4': 1, '5': 1, '10': 'matchScore'},
    {'1': 'match_reasons', '3': 3, '4': 3, '5': 9, '10': 'matchReasons'},
  ],
};

/// Descriptor for `SearchResult`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchResultDescriptor = $convert.base64Decode(
    'CgxTZWFyY2hSZXN1bHQSLQoGcmVjaXBlGAEgASgLMhUucmVjaXBlLlJlY2lwZVN1bW1hcnlSBn'
    'JlY2lwZRIfCgttYXRjaF9zY29yZRgCIAEoAVIKbWF0Y2hTY29yZRIjCg1tYXRjaF9yZWFzb25z'
    'GAMgAygJUgxtYXRjaFJlYXNvbnM=');

@$core.Deprecated('Use scaleRecipeRequestDescriptor instead')
const ScaleRecipeRequest$json = {
  '1': 'ScaleRecipeRequest',
  '2': [
    {'1': 'recipe_id', '3': 1, '4': 1, '5': 3, '10': 'recipeId'},
    {'1': 'target_form_id', '3': 2, '4': 1, '5': 3, '10': 'targetFormId'},
    {
      '1': 'custom_scaling_factor',
      '3': 3,
      '4': 1,
      '5': 1,
      '9': 0,
      '10': 'customScalingFactor',
      '17': true
    },
  ],
  '8': [
    {'1': '_custom_scaling_factor'},
  ],
};

/// Descriptor for `ScaleRecipeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List scaleRecipeRequestDescriptor = $convert.base64Decode(
    'ChJTY2FsZVJlY2lwZVJlcXVlc3QSGwoJcmVjaXBlX2lkGAEgASgDUghyZWNpcGVJZBIkCg50YX'
    'JnZXRfZm9ybV9pZBgCIAEoA1IMdGFyZ2V0Rm9ybUlkEjcKFWN1c3RvbV9zY2FsaW5nX2ZhY3Rv'
    'chgDIAEoAUgAUhNjdXN0b21TY2FsaW5nRmFjdG9yiAEBQhgKFl9jdXN0b21fc2NhbGluZ19mYW'
    'N0b3I=');

@$core.Deprecated('Use scaleRecipeResponseDescriptor instead')
const ScaleRecipeResponse$json = {
  '1': 'ScaleRecipeResponse',
  '2': [
    {
      '1': 'scaled_recipe',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.ScaledRecipe',
      '9': 0,
      '10': 'scaledRecipe'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `ScaleRecipeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List scaleRecipeResponseDescriptor = $convert.base64Decode(
    'ChNTY2FsZVJlY2lwZVJlc3BvbnNlEjsKDXNjYWxlZF9yZWNpcGUYASABKAsyFC5yZWNpcGUuU2'
    'NhbGVkUmVjaXBlSABSDHNjYWxlZFJlY2lwZRIWCgVlcnJvchgCIAEoCUgAUgVlcnJvckIICgZy'
    'ZXN1bHQ=');

@$core.Deprecated('Use scaledRecipeDescriptor instead')
const ScaledRecipe$json = {
  '1': 'ScaledRecipe',
  '2': [
    {
      '1': 'original_recipe',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.Recipe',
      '10': 'originalRecipe'
    },
    {
      '1': 'original_form',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.recipe.BakingForm',
      '10': 'originalForm'
    },
    {
      '1': 'target_form',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.recipe.BakingForm',
      '10': 'targetForm'
    },
    {'1': 'scaling_factor', '3': 4, '4': 1, '5': 1, '10': 'scalingFactor'},
    {
      '1': 'scaled_ingredient_sets',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.recipe.IngredientSet',
      '10': 'scaledIngredientSets'
    },
    {
      '1': 'baking_adjustments',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.recipe.BakingAdjustments',
      '10': 'bakingAdjustments'
    },
    {'1': 'warnings', '3': 7, '4': 3, '5': 9, '10': 'warnings'},
  ],
};

/// Descriptor for `ScaledRecipe`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List scaledRecipeDescriptor = $convert.base64Decode(
    'CgxTY2FsZWRSZWNpcGUSNwoPb3JpZ2luYWxfcmVjaXBlGAEgASgLMg4ucmVjaXBlLlJlY2lwZV'
    'IOb3JpZ2luYWxSZWNpcGUSNwoNb3JpZ2luYWxfZm9ybRgCIAEoCzISLnJlY2lwZS5CYWtpbmdG'
    'b3JtUgxvcmlnaW5hbEZvcm0SMwoLdGFyZ2V0X2Zvcm0YAyABKAsyEi5yZWNpcGUuQmFraW5nRm'
    '9ybVIKdGFyZ2V0Rm9ybRIlCg5zY2FsaW5nX2ZhY3RvchgEIAEoAVINc2NhbGluZ0ZhY3RvchJL'
    'ChZzY2FsZWRfaW5ncmVkaWVudF9zZXRzGAUgAygLMhUucmVjaXBlLkluZ3JlZGllbnRTZXRSFH'
    'NjYWxlZEluZ3JlZGllbnRTZXRzEkgKEmJha2luZ19hZGp1c3RtZW50cxgGIAEoCzIZLnJlY2lw'
    'ZS5CYWtpbmdBZGp1c3RtZW50c1IRYmFraW5nQWRqdXN0bWVudHMSGgoId2FybmluZ3MYByADKA'
    'lSCHdhcm5pbmdz');

@$core.Deprecated('Use bakingAdjustmentsDescriptor instead')
const BakingAdjustments$json = {
  '1': 'BakingAdjustments',
  '2': [
    {
      '1': 'adjusted_bake_time_minutes',
      '3': 1,
      '4': 1,
      '5': 5,
      '9': 0,
      '10': 'adjustedBakeTimeMinutes',
      '17': true
    },
    {
      '1': 'adjusted_temperature',
      '3': 2,
      '4': 1,
      '5': 5,
      '9': 1,
      '10': 'adjustedTemperature',
      '17': true
    },
    {'1': 'notes', '3': 3, '4': 3, '5': 9, '10': 'notes'},
  ],
  '8': [
    {'1': '_adjusted_bake_time_minutes'},
    {'1': '_adjusted_temperature'},
  ],
};

/// Descriptor for `BakingAdjustments`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List bakingAdjustmentsDescriptor = $convert.base64Decode(
    'ChFCYWtpbmdBZGp1c3RtZW50cxJAChphZGp1c3RlZF9iYWtlX3RpbWVfbWludXRlcxgBIAEoBU'
    'gAUhdhZGp1c3RlZEJha2VUaW1lTWludXRlc4gBARI2ChRhZGp1c3RlZF90ZW1wZXJhdHVyZRgC'
    'IAEoBUgBUhNhZGp1c3RlZFRlbXBlcmF0dXJliAEBEhQKBW5vdGVzGAMgAygJUgVub3Rlc0IdCh'
    'tfYWRqdXN0ZWRfYmFrZV90aW1lX21pbnV0ZXNCFwoVX2FkanVzdGVkX3RlbXBlcmF0dXJl');

@$core.Deprecated('Use shoppingListRequestDescriptor instead')
const ShoppingListRequest$json = {
  '1': 'ShoppingListRequest',
  '2': [
    {
      '1': 'recipes',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.recipe.ShoppingListRecipeItem',
      '10': 'recipes'
    },
    {
      '1': 'list_name',
      '3': 2,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'listName',
      '17': true
    },
  ],
  '8': [
    {'1': '_list_name'},
  ],
};

/// Descriptor for `ShoppingListRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List shoppingListRequestDescriptor = $convert.base64Decode(
    'ChNTaG9wcGluZ0xpc3RSZXF1ZXN0EjgKB3JlY2lwZXMYASADKAsyHi5yZWNpcGUuU2hvcHBpbm'
    'dMaXN0UmVjaXBlSXRlbVIHcmVjaXBlcxIgCglsaXN0X25hbWUYAiABKAlIAFIIbGlzdE5hbWWI'
    'AQFCDAoKX2xpc3RfbmFtZQ==');

@$core.Deprecated('Use shoppingListRecipeItemDescriptor instead')
const ShoppingListRecipeItem$json = {
  '1': 'ShoppingListRecipeItem',
  '2': [
    {'1': 'recipe_id', '3': 1, '4': 1, '5': 3, '10': 'recipeId'},
    {
      '1': 'target_form_id',
      '3': 2,
      '4': 1,
      '5': 3,
      '9': 0,
      '10': 'targetFormId',
      '17': true
    },
    {'1': 'quantity', '3': 3, '4': 1, '5': 5, '10': 'quantity'},
  ],
  '8': [
    {'1': '_target_form_id'},
  ],
};

/// Descriptor for `ShoppingListRecipeItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List shoppingListRecipeItemDescriptor = $convert.base64Decode(
    'ChZTaG9wcGluZ0xpc3RSZWNpcGVJdGVtEhsKCXJlY2lwZV9pZBgBIAEoA1IIcmVjaXBlSWQSKQ'
    'oOdGFyZ2V0X2Zvcm1faWQYAiABKANIAFIMdGFyZ2V0Rm9ybUlkiAEBEhoKCHF1YW50aXR5GAMg'
    'ASgFUghxdWFudGl0eUIRCg9fdGFyZ2V0X2Zvcm1faWQ=');

@$core.Deprecated('Use shoppingListResponseDescriptor instead')
const ShoppingListResponse$json = {
  '1': 'ShoppingListResponse',
  '2': [
    {
      '1': 'shopping_list',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.ShoppingList',
      '9': 0,
      '10': 'shoppingList'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `ShoppingListResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List shoppingListResponseDescriptor = $convert.base64Decode(
    'ChRTaG9wcGluZ0xpc3RSZXNwb25zZRI7Cg1zaG9wcGluZ19saXN0GAEgASgLMhQucmVjaXBlLl'
    'Nob3BwaW5nTGlzdEgAUgxzaG9wcGluZ0xpc3QSFgoFZXJyb3IYAiABKAlIAFIFZXJyb3JCCAoG'
    'cmVzdWx0');

@$core.Deprecated('Use shoppingListDescriptor instead')
const ShoppingList$json = {
  '1': 'ShoppingList',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '9': 0, '10': 'id', '17': true},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {
      '1': 'recipes',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.recipe.ShoppingListRecipe',
      '10': 'recipes'
    },
    {
      '1': 'consolidated_ingredients',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.recipe.ConsolidatedIngredient',
      '10': 'consolidatedIngredients'
    },
    {'1': 'created_at', '3': 5, '4': 1, '5': 9, '10': 'createdAt'},
  ],
  '8': [
    {'1': '_id'},
  ],
};

/// Descriptor for `ShoppingList`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List shoppingListDescriptor = $convert.base64Decode(
    'CgxTaG9wcGluZ0xpc3QSEwoCaWQYASABKANIAFICaWSIAQESEgoEbmFtZRgCIAEoCVIEbmFtZR'
    'I0CgdyZWNpcGVzGAMgAygLMhoucmVjaXBlLlNob3BwaW5nTGlzdFJlY2lwZVIHcmVjaXBlcxJZ'
    'Chhjb25zb2xpZGF0ZWRfaW5ncmVkaWVudHMYBCADKAsyHi5yZWNpcGUuQ29uc29saWRhdGVkSW'
    '5ncmVkaWVudFIXY29uc29saWRhdGVkSW5ncmVkaWVudHMSHQoKY3JlYXRlZF9hdBgFIAEoCVIJ'
    'Y3JlYXRlZEF0QgUKA19pZA==');

@$core.Deprecated('Use shoppingListRecipeDescriptor instead')
const ShoppingListRecipe$json = {
  '1': 'ShoppingListRecipe',
  '2': [
    {'1': 'recipe_id', '3': 1, '4': 1, '5': 3, '10': 'recipeId'},
    {'1': 'recipe_name', '3': 2, '4': 1, '5': 9, '10': 'recipeName'},
    {
      '1': 'target_form',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.recipe.BakingForm',
      '9': 0,
      '10': 'targetForm',
      '17': true
    },
    {'1': 'scaling_factor', '3': 4, '4': 1, '5': 1, '10': 'scalingFactor'},
    {'1': 'quantity', '3': 5, '4': 1, '5': 5, '10': 'quantity'},
  ],
  '8': [
    {'1': '_target_form'},
  ],
};

/// Descriptor for `ShoppingListRecipe`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List shoppingListRecipeDescriptor = $convert.base64Decode(
    'ChJTaG9wcGluZ0xpc3RSZWNpcGUSGwoJcmVjaXBlX2lkGAEgASgDUghyZWNpcGVJZBIfCgtyZW'
    'NpcGVfbmFtZRgCIAEoCVIKcmVjaXBlTmFtZRI4Cgt0YXJnZXRfZm9ybRgDIAEoCzISLnJlY2lw'
    'ZS5CYWtpbmdGb3JtSABSCnRhcmdldEZvcm2IAQESJQoOc2NhbGluZ19mYWN0b3IYBCABKAFSDX'
    'NjYWxpbmdGYWN0b3ISGgoIcXVhbnRpdHkYBSABKAVSCHF1YW50aXR5Qg4KDF90YXJnZXRfZm9y'
    'bQ==');

@$core.Deprecated('Use consolidatedIngredientDescriptor instead')
const ConsolidatedIngredient$json = {
  '1': 'ConsolidatedIngredient',
  '2': [
    {
      '1': 'master_ingredient_id',
      '3': 1,
      '4': 1,
      '5': 3,
      '9': 0,
      '10': 'masterIngredientId',
      '17': true
    },
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'total_quantity', '3': 3, '4': 1, '5': 1, '10': 'totalQuantity'},
    {'1': 'unit', '3': 4, '4': 1, '5': 9, '10': 'unit'},
    {'1': 'category', '3': 5, '4': 1, '5': 9, '10': 'category'},
    {'1': 'source_recipes', '3': 6, '4': 3, '5': 9, '10': 'sourceRecipes'},
    {'1': 'is_checked', '3': 7, '4': 1, '5': 8, '10': 'isChecked'},
    {
      '1': 'unit_id',
      '3': 8,
      '4': 1,
      '5': 3,
      '9': 1,
      '10': 'unitId',
      '17': true
    },
    {
      '1': 'measurement_unit',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.recipe.MeasurementUnit',
      '9': 2,
      '10': 'measurementUnit',
      '17': true
    },
  ],
  '8': [
    {'1': '_master_ingredient_id'},
    {'1': '_unit_id'},
    {'1': '_measurement_unit'},
  ],
};

/// Descriptor for `ConsolidatedIngredient`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List consolidatedIngredientDescriptor = $convert.base64Decode(
    'ChZDb25zb2xpZGF0ZWRJbmdyZWRpZW50EjUKFG1hc3Rlcl9pbmdyZWRpZW50X2lkGAEgASgDSA'
    'BSEm1hc3RlckluZ3JlZGllbnRJZIgBARISCgRuYW1lGAIgASgJUgRuYW1lEiUKDnRvdGFsX3F1'
    'YW50aXR5GAMgASgBUg10b3RhbFF1YW50aXR5EhIKBHVuaXQYBCABKAlSBHVuaXQSGgoIY2F0ZW'
    'dvcnkYBSABKAlSCGNhdGVnb3J5EiUKDnNvdXJjZV9yZWNpcGVzGAYgAygJUg1zb3VyY2VSZWNp'
    'cGVzEh0KCmlzX2NoZWNrZWQYByABKAhSCWlzQ2hlY2tlZBIcCgd1bml0X2lkGAggASgDSAFSBn'
    'VuaXRJZIgBARJHChBtZWFzdXJlbWVudF91bml0GAkgASgLMhcucmVjaXBlLk1lYXN1cmVtZW50'
    'VW5pdEgCUg9tZWFzdXJlbWVudFVuaXSIAQFCFwoVX21hc3Rlcl9pbmdyZWRpZW50X2lkQgoKCF'
    '91bml0X2lkQhMKEV9tZWFzdXJlbWVudF91bml0');

@$core.Deprecated('Use getMasterIngredientRequestDescriptor instead')
const GetMasterIngredientRequest$json = {
  '1': 'GetMasterIngredientRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
  ],
};

/// Descriptor for `GetMasterIngredientRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMasterIngredientRequestDescriptor =
    $convert.base64Decode(
        'ChpHZXRNYXN0ZXJJbmdyZWRpZW50UmVxdWVzdBIOCgJpZBgBIAEoA1ICaWQ=');

@$core.Deprecated('Use getMasterIngredientResponseDescriptor instead')
const GetMasterIngredientResponse$json = {
  '1': 'GetMasterIngredientResponse',
  '2': [
    {
      '1': 'ingredient',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.MasterIngredient',
      '9': 0,
      '10': 'ingredient'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `GetMasterIngredientResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMasterIngredientResponseDescriptor =
    $convert.base64Decode(
        'ChtHZXRNYXN0ZXJJbmdyZWRpZW50UmVzcG9uc2USOgoKaW5ncmVkaWVudBgBIAEoCzIYLnJlY2'
        'lwZS5NYXN0ZXJJbmdyZWRpZW50SABSCmluZ3JlZGllbnQSFgoFZXJyb3IYAiABKAlIAFIFZXJy'
        'b3JCCAoGcmVzdWx0');

@$core.Deprecated('Use listMasterIngredientsRequestDescriptor instead')
const ListMasterIngredientsRequest$json = {
  '1': 'ListMasterIngredientsRequest',
  '2': [
    {
      '1': 'category',
      '3': 1,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'category',
      '17': true
    },
    {
      '1': 'search_query',
      '3': 2,
      '4': 1,
      '5': 9,
      '9': 1,
      '10': 'searchQuery',
      '17': true
    },
    {'1': 'taxonomy_ids', '3': 3, '4': 3, '5': 3, '10': 'taxonomyIds'},
  ],
  '8': [
    {'1': '_category'},
    {'1': '_search_query'},
  ],
};

/// Descriptor for `ListMasterIngredientsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listMasterIngredientsRequestDescriptor = $convert.base64Decode(
    'ChxMaXN0TWFzdGVySW5ncmVkaWVudHNSZXF1ZXN0Eh8KCGNhdGVnb3J5GAEgASgJSABSCGNhdG'
    'Vnb3J5iAEBEiYKDHNlYXJjaF9xdWVyeRgCIAEoCUgBUgtzZWFyY2hRdWVyeYgBARIhCgx0YXhv'
    'bm9teV9pZHMYAyADKANSC3RheG9ub215SWRzQgsKCV9jYXRlZ29yeUIPCg1fc2VhcmNoX3F1ZX'
    'J5');

@$core.Deprecated('Use listMasterIngredientsResponseDescriptor instead')
const ListMasterIngredientsResponse$json = {
  '1': 'ListMasterIngredientsResponse',
  '2': [
    {
      '1': 'ingredients',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.MasterIngredientList',
      '9': 0,
      '10': 'ingredients'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `ListMasterIngredientsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listMasterIngredientsResponseDescriptor =
    $convert.base64Decode(
        'Ch1MaXN0TWFzdGVySW5ncmVkaWVudHNSZXNwb25zZRJACgtpbmdyZWRpZW50cxgBIAEoCzIcLn'
        'JlY2lwZS5NYXN0ZXJJbmdyZWRpZW50TGlzdEgAUgtpbmdyZWRpZW50cxIWCgVlcnJvchgCIAEo'
        'CUgAUgVlcnJvckIICgZyZXN1bHQ=');

@$core.Deprecated('Use masterIngredientListDescriptor instead')
const MasterIngredientList$json = {
  '1': 'MasterIngredientList',
  '2': [
    {
      '1': 'ingredients',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.recipe.MasterIngredient',
      '10': 'ingredients'
    },
    {'1': 'total_count', '3': 2, '4': 1, '5': 5, '10': 'totalCount'},
  ],
};

/// Descriptor for `MasterIngredientList`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List masterIngredientListDescriptor = $convert.base64Decode(
    'ChRNYXN0ZXJJbmdyZWRpZW50TGlzdBI6CgtpbmdyZWRpZW50cxgBIAMoCzIYLnJlY2lwZS5NYX'
    'N0ZXJJbmdyZWRpZW50UgtpbmdyZWRpZW50cxIfCgt0b3RhbF9jb3VudBgCIAEoBVIKdG90YWxD'
    'b3VudA==');

@$core.Deprecated('Use createMasterIngredientResponseDescriptor instead')
const CreateMasterIngredientResponse$json = {
  '1': 'CreateMasterIngredientResponse',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '9': 0, '10': 'id'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `CreateMasterIngredientResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createMasterIngredientResponseDescriptor =
    $convert.base64Decode(
        'Ch5DcmVhdGVNYXN0ZXJJbmdyZWRpZW50UmVzcG9uc2USEAoCaWQYASABKANIAFICaWQSFgoFZX'
        'Jyb3IYAiABKAlIAFIFZXJyb3JCCAoGcmVzdWx0');

@$core.Deprecated('Use updateMasterIngredientResponseDescriptor instead')
const UpdateMasterIngredientResponse$json = {
  '1': 'UpdateMasterIngredientResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '9': 0, '10': 'success'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `UpdateMasterIngredientResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateMasterIngredientResponseDescriptor =
    $convert.base64Decode(
        'Ch5VcGRhdGVNYXN0ZXJJbmdyZWRpZW50UmVzcG9uc2USGgoHc3VjY2VzcxgBIAEoCEgAUgdzdW'
        'NjZXNzEhYKBWVycm9yGAIgASgJSABSBWVycm9yQggKBnJlc3VsdA==');

@$core.Deprecated('Use getBakingFormRequestDescriptor instead')
const GetBakingFormRequest$json = {
  '1': 'GetBakingFormRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
  ],
};

/// Descriptor for `GetBakingFormRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getBakingFormRequestDescriptor = $convert
    .base64Decode('ChRHZXRCYWtpbmdGb3JtUmVxdWVzdBIOCgJpZBgBIAEoA1ICaWQ=');

@$core.Deprecated('Use getBakingFormResponseDescriptor instead')
const GetBakingFormResponse$json = {
  '1': 'GetBakingFormResponse',
  '2': [
    {
      '1': 'form',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.BakingForm',
      '9': 0,
      '10': 'form'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `GetBakingFormResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getBakingFormResponseDescriptor = $convert.base64Decode(
    'ChVHZXRCYWtpbmdGb3JtUmVzcG9uc2USKAoEZm9ybRgBIAEoCzISLnJlY2lwZS5CYWtpbmdGb3'
    'JtSABSBGZvcm0SFgoFZXJyb3IYAiABKAlIAFIFZXJyb3JCCAoGcmVzdWx0');

@$core.Deprecated('Use listBakingFormsRequestDescriptor instead')
const ListBakingFormsRequest$json = {
  '1': 'ListBakingFormsRequest',
  '2': [
    {
      '1': 'standard_only',
      '3': 1,
      '4': 1,
      '5': 8,
      '9': 0,
      '10': 'standardOnly',
      '17': true
    },
  ],
  '8': [
    {'1': '_standard_only'},
  ],
};

/// Descriptor for `ListBakingFormsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listBakingFormsRequestDescriptor =
    $convert.base64Decode(
        'ChZMaXN0QmFraW5nRm9ybXNSZXF1ZXN0EigKDXN0YW5kYXJkX29ubHkYASABKAhIAFIMc3Rhbm'
        'RhcmRPbmx5iAEBQhAKDl9zdGFuZGFyZF9vbmx5');

@$core.Deprecated('Use listBakingFormsResponseDescriptor instead')
const ListBakingFormsResponse$json = {
  '1': 'ListBakingFormsResponse',
  '2': [
    {
      '1': 'forms',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.BakingFormList',
      '9': 0,
      '10': 'forms'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `ListBakingFormsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listBakingFormsResponseDescriptor = $convert.base64Decode(
    'ChdMaXN0QmFraW5nRm9ybXNSZXNwb25zZRIuCgVmb3JtcxgBIAEoCzIWLnJlY2lwZS5CYWtpbm'
    'dGb3JtTGlzdEgAUgVmb3JtcxIWCgVlcnJvchgCIAEoCUgAUgVlcnJvckIICgZyZXN1bHQ=');

@$core.Deprecated('Use bakingFormListDescriptor instead')
const BakingFormList$json = {
  '1': 'BakingFormList',
  '2': [
    {
      '1': 'forms',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.recipe.BakingForm',
      '10': 'forms'
    },
    {'1': 'total_count', '3': 2, '4': 1, '5': 5, '10': 'totalCount'},
  ],
};

/// Descriptor for `BakingFormList`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List bakingFormListDescriptor = $convert.base64Decode(
    'Cg5CYWtpbmdGb3JtTGlzdBIoCgVmb3JtcxgBIAMoCzISLnJlY2lwZS5CYWtpbmdGb3JtUgVmb3'
    'JtcxIfCgt0b3RhbF9jb3VudBgCIAEoBVIKdG90YWxDb3VudA==');

@$core.Deprecated('Use createBakingFormResponseDescriptor instead')
const CreateBakingFormResponse$json = {
  '1': 'CreateBakingFormResponse',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '9': 0, '10': 'id'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `CreateBakingFormResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createBakingFormResponseDescriptor =
    $convert.base64Decode(
        'ChhDcmVhdGVCYWtpbmdGb3JtUmVzcG9uc2USEAoCaWQYASABKANIAFICaWQSFgoFZXJyb3IYAi'
        'ABKAlIAFIFZXJyb3JCCAoGcmVzdWx0');

@$core.Deprecated('Use getMeasurementUnitRequestDescriptor instead')
const GetMeasurementUnitRequest$json = {
  '1': 'GetMeasurementUnitRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
  ],
};

/// Descriptor for `GetMeasurementUnitRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMeasurementUnitRequestDescriptor =
    $convert.base64Decode(
        'ChlHZXRNZWFzdXJlbWVudFVuaXRSZXF1ZXN0Eg4KAmlkGAEgASgDUgJpZA==');

@$core.Deprecated('Use getMeasurementUnitResponseDescriptor instead')
const GetMeasurementUnitResponse$json = {
  '1': 'GetMeasurementUnitResponse',
  '2': [
    {
      '1': 'unit',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.MeasurementUnit',
      '9': 0,
      '10': 'unit'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `GetMeasurementUnitResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMeasurementUnitResponseDescriptor =
    $convert.base64Decode(
        'ChpHZXRNZWFzdXJlbWVudFVuaXRSZXNwb25zZRItCgR1bml0GAEgASgLMhcucmVjaXBlLk1lYX'
        'N1cmVtZW50VW5pdEgAUgR1bml0EhYKBWVycm9yGAIgASgJSABSBWVycm9yQggKBnJlc3VsdA==');

@$core.Deprecated('Use listMeasurementUnitsRequestDescriptor instead')
const ListMeasurementUnitsRequest$json = {
  '1': 'ListMeasurementUnitsRequest',
  '2': [
    {
      '1': 'physical_entity',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.recipe.PhysicalEntity',
      '9': 0,
      '10': 'physicalEntity',
      '17': true
    },
  ],
  '8': [
    {'1': '_physical_entity'},
  ],
};

/// Descriptor for `ListMeasurementUnitsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listMeasurementUnitsRequestDescriptor =
    $convert.base64Decode(
        'ChtMaXN0TWVhc3VyZW1lbnRVbml0c1JlcXVlc3QSRAoPcGh5c2ljYWxfZW50aXR5GAEgASgOMh'
        'YucmVjaXBlLlBoeXNpY2FsRW50aXR5SABSDnBoeXNpY2FsRW50aXR5iAEBQhIKEF9waHlzaWNh'
        'bF9lbnRpdHk=');

@$core.Deprecated('Use listMeasurementUnitsResponseDescriptor instead')
const ListMeasurementUnitsResponse$json = {
  '1': 'ListMeasurementUnitsResponse',
  '2': [
    {
      '1': 'units',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.MeasurementUnitList',
      '9': 0,
      '10': 'units'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `ListMeasurementUnitsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listMeasurementUnitsResponseDescriptor =
    $convert.base64Decode(
        'ChxMaXN0TWVhc3VyZW1lbnRVbml0c1Jlc3BvbnNlEjMKBXVuaXRzGAEgASgLMhsucmVjaXBlLk'
        '1lYXN1cmVtZW50VW5pdExpc3RIAFIFdW5pdHMSFgoFZXJyb3IYAiABKAlIAFIFZXJyb3JCCAoG'
        'cmVzdWx0');

@$core.Deprecated('Use measurementUnitListDescriptor instead')
const MeasurementUnitList$json = {
  '1': 'MeasurementUnitList',
  '2': [
    {
      '1': 'units',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.recipe.MeasurementUnit',
      '10': 'units'
    },
    {'1': 'total_count', '3': 2, '4': 1, '5': 5, '10': 'totalCount'},
  ],
};

/// Descriptor for `MeasurementUnitList`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List measurementUnitListDescriptor = $convert.base64Decode(
    'ChNNZWFzdXJlbWVudFVuaXRMaXN0Ei0KBXVuaXRzGAEgAygLMhcucmVjaXBlLk1lYXN1cmVtZW'
    '50VW5pdFIFdW5pdHMSHwoLdG90YWxfY291bnQYAiABKAVSCnRvdGFsQ291bnQ=');

@$core.Deprecated('Use createMeasurementUnitResponseDescriptor instead')
const CreateMeasurementUnitResponse$json = {
  '1': 'CreateMeasurementUnitResponse',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '9': 0, '10': 'id'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `CreateMeasurementUnitResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createMeasurementUnitResponseDescriptor =
    $convert.base64Decode(
        'Ch1DcmVhdGVNZWFzdXJlbWVudFVuaXRSZXNwb25zZRIQCgJpZBgBIAEoA0gAUgJpZBIWCgVlcn'
        'JvchgCIAEoCUgAUgVlcnJvckIICgZyZXN1bHQ=');

@$core.Deprecated('Use updateMeasurementUnitResponseDescriptor instead')
const UpdateMeasurementUnitResponse$json = {
  '1': 'UpdateMeasurementUnitResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '9': 0, '10': 'success'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `UpdateMeasurementUnitResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateMeasurementUnitResponseDescriptor =
    $convert.base64Decode(
        'Ch1VcGRhdGVNZWFzdXJlbWVudFVuaXRSZXNwb25zZRIaCgdzdWNjZXNzGAEgASgISABSB3N1Y2'
        'Nlc3MSFgoFZXJyb3IYAiABKAlIAFIFZXJyb3JCCAoGcmVzdWx0');

@$core.Deprecated('Use deleteMeasurementUnitRequestDescriptor instead')
const DeleteMeasurementUnitRequest$json = {
  '1': 'DeleteMeasurementUnitRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
  ],
};

/// Descriptor for `DeleteMeasurementUnitRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteMeasurementUnitRequestDescriptor =
    $convert.base64Decode(
        'ChxEZWxldGVNZWFzdXJlbWVudFVuaXRSZXF1ZXN0Eg4KAmlkGAEgASgDUgJpZA==');

@$core.Deprecated('Use deleteMeasurementUnitResponseDescriptor instead')
const DeleteMeasurementUnitResponse$json = {
  '1': 'DeleteMeasurementUnitResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '9': 0, '10': 'success'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `DeleteMeasurementUnitResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteMeasurementUnitResponseDescriptor =
    $convert.base64Decode(
        'Ch1EZWxldGVNZWFzdXJlbWVudFVuaXRSZXNwb25zZRIaCgdzdWNjZXNzGAEgASgISABSB3N1Y2'
        'Nlc3MSFgoFZXJyb3IYAiABKAlIAFIFZXJyb3JCCAoGcmVzdWx0');

@$core.Deprecated('Use convertUnitRequestDescriptor instead')
const ConvertUnitRequest$json = {
  '1': 'ConvertUnitRequest',
  '2': [
    {'1': 'amount', '3': 1, '4': 1, '5': 1, '10': 'amount'},
    {'1': 'from_unit_id', '3': 2, '4': 1, '5': 3, '10': 'fromUnitId'},
    {'1': 'to_unit_id', '3': 3, '4': 1, '5': 3, '10': 'toUnitId'},
  ],
};

/// Descriptor for `ConvertUnitRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List convertUnitRequestDescriptor = $convert.base64Decode(
    'ChJDb252ZXJ0VW5pdFJlcXVlc3QSFgoGYW1vdW50GAEgASgBUgZhbW91bnQSIAoMZnJvbV91bm'
    'l0X2lkGAIgASgDUgpmcm9tVW5pdElkEhwKCnRvX3VuaXRfaWQYAyABKANSCHRvVW5pdElk');

@$core.Deprecated('Use convertUnitResponseDescriptor instead')
const ConvertUnitResponse$json = {
  '1': 'ConvertUnitResponse',
  '2': [
    {
      '1': 'conversion',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.ConvertUnitResult',
      '9': 0,
      '10': 'conversion'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `ConvertUnitResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List convertUnitResponseDescriptor = $convert.base64Decode(
    'ChNDb252ZXJ0VW5pdFJlc3BvbnNlEjsKCmNvbnZlcnNpb24YASABKAsyGS5yZWNpcGUuQ29udm'
    'VydFVuaXRSZXN1bHRIAFIKY29udmVyc2lvbhIWCgVlcnJvchgCIAEoCUgAUgVlcnJvckIICgZy'
    'ZXN1bHQ=');

@$core.Deprecated('Use convertUnitResultDescriptor instead')
const ConvertUnitResult$json = {
  '1': 'ConvertUnitResult',
  '2': [
    {'1': 'converted_amount', '3': 1, '4': 1, '5': 1, '10': 'convertedAmount'},
    {
      '1': 'from_unit',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.recipe.MeasurementUnit',
      '10': 'fromUnit'
    },
    {
      '1': 'to_unit',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.recipe.MeasurementUnit',
      '10': 'toUnit'
    },
  ],
};

/// Descriptor for `ConvertUnitResult`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List convertUnitResultDescriptor = $convert.base64Decode(
    'ChFDb252ZXJ0VW5pdFJlc3VsdBIpChBjb252ZXJ0ZWRfYW1vdW50GAEgASgBUg9jb252ZXJ0ZW'
    'RBbW91bnQSNAoJZnJvbV91bml0GAIgASgLMhcucmVjaXBlLk1lYXN1cmVtZW50VW5pdFIIZnJv'
    'bVVuaXQSMAoHdG9fdW5pdBgDIAEoCzIXLnJlY2lwZS5NZWFzdXJlbWVudFVuaXRSBnRvVW5pdA'
    '==');

@$core.Deprecated('Use photoUploadChunkDescriptor instead')
const PhotoUploadChunk$json = {
  '1': 'PhotoUploadChunk',
  '2': [
    {'1': 'recipe_id', '3': 1, '4': 1, '5': 3, '10': 'recipeId'},
    {
      '1': 'original_filename',
      '3': 2,
      '4': 1,
      '5': 9,
      '10': 'originalFilename'
    },
    {'1': 'chunk_data', '3': 3, '4': 1, '5': 12, '10': 'chunkData'},
    {'1': 'chunk_index', '3': 4, '4': 1, '5': 5, '10': 'chunkIndex'},
    {'1': 'is_final_chunk', '3': 5, '4': 1, '5': 8, '10': 'isFinalChunk'},
    {
      '1': 'description',
      '3': 6,
      '4': 1,
      '5': 9,
      '9': 0,
      '10': 'description',
      '17': true
    },
  ],
  '8': [
    {'1': '_description'},
  ],
};

/// Descriptor for `PhotoUploadChunk`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List photoUploadChunkDescriptor = $convert.base64Decode(
    'ChBQaG90b1VwbG9hZENodW5rEhsKCXJlY2lwZV9pZBgBIAEoA1IIcmVjaXBlSWQSKwoRb3JpZ2'
    'luYWxfZmlsZW5hbWUYAiABKAlSEG9yaWdpbmFsRmlsZW5hbWUSHQoKY2h1bmtfZGF0YRgDIAEo'
    'DFIJY2h1bmtEYXRhEh8KC2NodW5rX2luZGV4GAQgASgFUgpjaHVua0luZGV4EiQKDmlzX2Zpbm'
    'FsX2NodW5rGAUgASgIUgxpc0ZpbmFsQ2h1bmsSJQoLZGVzY3JpcHRpb24YBiABKAlIAFILZGVz'
    'Y3JpcHRpb26IAQFCDgoMX2Rlc2NyaXB0aW9u');

@$core.Deprecated('Use photoChunkDescriptor instead')
const PhotoChunk$json = {
  '1': 'PhotoChunk',
  '2': [
    {'1': 'chunk_data', '3': 1, '4': 1, '5': 12, '10': 'chunkData'},
    {'1': 'chunk_index', '3': 2, '4': 1, '5': 5, '10': 'chunkIndex'},
    {'1': 'is_final_chunk', '3': 3, '4': 1, '5': 8, '10': 'isFinalChunk'},
  ],
};

/// Descriptor for `PhotoChunk`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List photoChunkDescriptor = $convert.base64Decode(
    'CgpQaG90b0NodW5rEh0KCmNodW5rX2RhdGEYASABKAxSCWNodW5rRGF0YRIfCgtjaHVua19pbm'
    'RleBgCIAEoBVIKY2h1bmtJbmRleBIkCg5pc19maW5hbF9jaHVuaxgDIAEoCFIMaXNGaW5hbENo'
    'dW5r');

@$core.Deprecated('Use photoUploadResponseDescriptor instead')
const PhotoUploadResponse$json = {
  '1': 'PhotoUploadResponse',
  '2': [
    {
      '1': 'photo',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.RecipePhoto',
      '9': 0,
      '10': 'photo'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `PhotoUploadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List photoUploadResponseDescriptor = $convert.base64Decode(
    'ChNQaG90b1VwbG9hZFJlc3BvbnNlEisKBXBob3RvGAEgASgLMhMucmVjaXBlLlJlY2lwZVBob3'
    'RvSABSBXBob3RvEhYKBWVycm9yGAIgASgJSABSBWVycm9yQggKBnJlc3VsdA==');

@$core.Deprecated('Use getPhotoRequestDescriptor instead')
const GetPhotoRequest$json = {
  '1': 'GetPhotoRequest',
  '2': [
    {'1': 'photo_id', '3': 1, '4': 1, '5': 3, '10': 'photoId'},
    {'1': 'thumbnail', '3': 2, '4': 1, '5': 8, '10': 'thumbnail'},
  ],
};

/// Descriptor for `GetPhotoRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPhotoRequestDescriptor = $convert.base64Decode(
    'Cg9HZXRQaG90b1JlcXVlc3QSGQoIcGhvdG9faWQYASABKANSB3Bob3RvSWQSHAoJdGh1bWJuYW'
    'lsGAIgASgIUgl0aHVtYm5haWw=');

@$core.Deprecated('Use deletePhotoRequestDescriptor instead')
const DeletePhotoRequest$json = {
  '1': 'DeletePhotoRequest',
  '2': [
    {'1': 'photo_id', '3': 1, '4': 1, '5': 3, '10': 'photoId'},
  ],
};

/// Descriptor for `DeletePhotoRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deletePhotoRequestDescriptor =
    $convert.base64Decode(
        'ChJEZWxldGVQaG90b1JlcXVlc3QSGQoIcGhvdG9faWQYASABKANSB3Bob3RvSWQ=');

@$core.Deprecated('Use deletePhotoResponseDescriptor instead')
const DeletePhotoResponse$json = {
  '1': 'DeletePhotoResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '9': 0, '10': 'success'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `DeletePhotoResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deletePhotoResponseDescriptor = $convert.base64Decode(
    'ChNEZWxldGVQaG90b1Jlc3BvbnNlEhoKB3N1Y2Nlc3MYASABKAhIAFIHc3VjY2VzcxIWCgVlcn'
    'JvchgCIAEoCUgAUgVlcnJvckIICgZyZXN1bHQ=');

@$core.Deprecated('Use setPrimaryPhotoRequestDescriptor instead')
const SetPrimaryPhotoRequest$json = {
  '1': 'SetPrimaryPhotoRequest',
  '2': [
    {'1': 'recipe_id', '3': 1, '4': 1, '5': 3, '10': 'recipeId'},
    {'1': 'photo_id', '3': 2, '4': 1, '5': 3, '10': 'photoId'},
  ],
};

/// Descriptor for `SetPrimaryPhotoRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setPrimaryPhotoRequestDescriptor =
    $convert.base64Decode(
        'ChZTZXRQcmltYXJ5UGhvdG9SZXF1ZXN0EhsKCXJlY2lwZV9pZBgBIAEoA1IIcmVjaXBlSWQSGQ'
        'oIcGhvdG9faWQYAiABKANSB3Bob3RvSWQ=');

@$core.Deprecated('Use setPrimaryPhotoResponseDescriptor instead')
const SetPrimaryPhotoResponse$json = {
  '1': 'SetPrimaryPhotoResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '9': 0, '10': 'success'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `SetPrimaryPhotoResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setPrimaryPhotoResponseDescriptor =
    $convert.base64Decode(
        'ChdTZXRQcmltYXJ5UGhvdG9SZXNwb25zZRIaCgdzdWNjZXNzGAEgASgISABSB3N1Y2Nlc3MSFg'
        'oFZXJyb3IYAiABKAlIAFIFZXJyb3JCCAoGcmVzdWx0');

@$core.Deprecated('Use listTaxonomiesRequestDescriptor instead')
const ListTaxonomiesRequest$json = {
  '1': 'ListTaxonomiesRequest',
  '2': [
    {
      '1': 'taxonomy_type',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.recipe.TaxonomyType',
      '10': 'taxonomyType'
    },
    {
      '1': 'parent_id',
      '3': 2,
      '4': 1,
      '5': 3,
      '9': 0,
      '10': 'parentId',
      '17': true
    },
    {'1': 'include_tree', '3': 3, '4': 1, '5': 8, '10': 'includeTree'},
    {'1': 'include_counts', '3': 4, '4': 1, '5': 8, '10': 'includeCounts'},
  ],
  '8': [
    {'1': '_parent_id'},
  ],
};

/// Descriptor for `ListTaxonomiesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listTaxonomiesRequestDescriptor = $convert.base64Decode(
    'ChVMaXN0VGF4b25vbWllc1JlcXVlc3QSOQoNdGF4b25vbXlfdHlwZRgBIAEoDjIULnJlY2lwZS'
    '5UYXhvbm9teVR5cGVSDHRheG9ub215VHlwZRIgCglwYXJlbnRfaWQYAiABKANIAFIIcGFyZW50'
    'SWSIAQESIQoMaW5jbHVkZV90cmVlGAMgASgIUgtpbmNsdWRlVHJlZRIlCg5pbmNsdWRlX2NvdW'
    '50cxgEIAEoCFINaW5jbHVkZUNvdW50c0IMCgpfcGFyZW50X2lk');

@$core.Deprecated('Use listTaxonomiesResponseDescriptor instead')
const ListTaxonomiesResponse$json = {
  '1': 'ListTaxonomiesResponse',
  '2': [
    {
      '1': 'taxonomies',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.TaxonomyNodeList',
      '9': 0,
      '10': 'taxonomies'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `ListTaxonomiesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listTaxonomiesResponseDescriptor = $convert.base64Decode(
    'ChZMaXN0VGF4b25vbWllc1Jlc3BvbnNlEjoKCnRheG9ub21pZXMYASABKAsyGC5yZWNpcGUuVG'
    'F4b25vbXlOb2RlTGlzdEgAUgp0YXhvbm9taWVzEhYKBWVycm9yGAIgASgJSABSBWVycm9yQggK'
    'BnJlc3VsdA==');

@$core.Deprecated('Use taxonomyNodeListDescriptor instead')
const TaxonomyNodeList$json = {
  '1': 'TaxonomyNodeList',
  '2': [
    {
      '1': 'nodes',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.recipe.TaxonomyNode',
      '10': 'nodes'
    },
    {'1': 'total_count', '3': 2, '4': 1, '5': 5, '10': 'totalCount'},
  ],
};

/// Descriptor for `TaxonomyNodeList`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List taxonomyNodeListDescriptor = $convert.base64Decode(
    'ChBUYXhvbm9teU5vZGVMaXN0EioKBW5vZGVzGAEgAygLMhQucmVjaXBlLlRheG9ub215Tm9kZV'
    'IFbm9kZXMSHwoLdG90YWxfY291bnQYAiABKAVSCnRvdGFsQ291bnQ=');

@$core.Deprecated('Use getTaxonomyRequestDescriptor instead')
const GetTaxonomyRequest$json = {
  '1': 'GetTaxonomyRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {
      '1': 'include_ancestors',
      '3': 2,
      '4': 1,
      '5': 8,
      '10': 'includeAncestors'
    },
    {'1': 'include_children', '3': 3, '4': 1, '5': 8, '10': 'includeChildren'},
  ],
};

/// Descriptor for `GetTaxonomyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getTaxonomyRequestDescriptor = $convert.base64Decode(
    'ChJHZXRUYXhvbm9teVJlcXVlc3QSDgoCaWQYASABKANSAmlkEisKEWluY2x1ZGVfYW5jZXN0b3'
    'JzGAIgASgIUhBpbmNsdWRlQW5jZXN0b3JzEikKEGluY2x1ZGVfY2hpbGRyZW4YAyABKAhSD2lu'
    'Y2x1ZGVDaGlsZHJlbg==');

@$core.Deprecated('Use getTaxonomyResponseDescriptor instead')
const GetTaxonomyResponse$json = {
  '1': 'GetTaxonomyResponse',
  '2': [
    {
      '1': 'taxonomy',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.TaxonomyNode',
      '9': 0,
      '10': 'taxonomy'
    },
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `GetTaxonomyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getTaxonomyResponseDescriptor = $convert.base64Decode(
    'ChNHZXRUYXhvbm9teVJlc3BvbnNlEjIKCHRheG9ub215GAEgASgLMhQucmVjaXBlLlRheG9ub2'
    '15Tm9kZUgAUgh0YXhvbm9teRIWCgVlcnJvchgCIAEoCUgAUgVlcnJvckIICgZyZXN1bHQ=');

@$core.Deprecated('Use createTaxonomyRequestDescriptor instead')
const CreateTaxonomyRequest$json = {
  '1': 'CreateTaxonomyRequest',
  '2': [
    {
      '1': 'taxonomy',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.TaxonomyNode',
      '10': 'taxonomy'
    },
  ],
};

/// Descriptor for `CreateTaxonomyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createTaxonomyRequestDescriptor = $convert.base64Decode(
    'ChVDcmVhdGVUYXhvbm9teVJlcXVlc3QSMAoIdGF4b25vbXkYASABKAsyFC5yZWNpcGUuVGF4b2'
    '5vbXlOb2RlUgh0YXhvbm9teQ==');

@$core.Deprecated('Use createTaxonomyResponseDescriptor instead')
const CreateTaxonomyResponse$json = {
  '1': 'CreateTaxonomyResponse',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '9': 0, '10': 'id'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `CreateTaxonomyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createTaxonomyResponseDescriptor =
    $convert.base64Decode(
        'ChZDcmVhdGVUYXhvbm9teVJlc3BvbnNlEhAKAmlkGAEgASgDSABSAmlkEhYKBWVycm9yGAIgAS'
        'gJSABSBWVycm9yQggKBnJlc3VsdA==');

@$core.Deprecated('Use updateTaxonomyRequestDescriptor instead')
const UpdateTaxonomyRequest$json = {
  '1': 'UpdateTaxonomyRequest',
  '2': [
    {
      '1': 'taxonomy',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.recipe.TaxonomyNode',
      '10': 'taxonomy'
    },
  ],
};

/// Descriptor for `UpdateTaxonomyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateTaxonomyRequestDescriptor = $convert.base64Decode(
    'ChVVcGRhdGVUYXhvbm9teVJlcXVlc3QSMAoIdGF4b25vbXkYASABKAsyFC5yZWNpcGUuVGF4b2'
    '5vbXlOb2RlUgh0YXhvbm9teQ==');

@$core.Deprecated('Use updateTaxonomyResponseDescriptor instead')
const UpdateTaxonomyResponse$json = {
  '1': 'UpdateTaxonomyResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '9': 0, '10': 'success'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `UpdateTaxonomyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateTaxonomyResponseDescriptor =
    $convert.base64Decode(
        'ChZVcGRhdGVUYXhvbm9teVJlc3BvbnNlEhoKB3N1Y2Nlc3MYASABKAhIAFIHc3VjY2VzcxIWCg'
        'VlcnJvchgCIAEoCUgAUgVlcnJvckIICgZyZXN1bHQ=');

@$core.Deprecated('Use deleteTaxonomyRequestDescriptor instead')
const DeleteTaxonomyRequest$json = {
  '1': 'DeleteTaxonomyRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {
      '1': 'strategy',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.recipe.DeleteTaxonomyStrategy',
      '10': 'strategy'
    },
  ],
};

/// Descriptor for `DeleteTaxonomyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteTaxonomyRequestDescriptor = $convert.base64Decode(
    'ChVEZWxldGVUYXhvbm9teVJlcXVlc3QSDgoCaWQYASABKANSAmlkEjoKCHN0cmF0ZWd5GAIgAS'
    'gOMh4ucmVjaXBlLkRlbGV0ZVRheG9ub215U3RyYXRlZ3lSCHN0cmF0ZWd5');

@$core.Deprecated('Use deleteTaxonomyResponseDescriptor instead')
const DeleteTaxonomyResponse$json = {
  '1': 'DeleteTaxonomyResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '9': 0, '10': 'success'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `DeleteTaxonomyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteTaxonomyResponseDescriptor =
    $convert.base64Decode(
        'ChZEZWxldGVUYXhvbm9teVJlc3BvbnNlEhoKB3N1Y2Nlc3MYASABKAhIAFIHc3VjY2VzcxIWCg'
        'VlcnJvchgCIAEoCUgAUgVlcnJvckIICgZyZXN1bHQ=');

@$core.Deprecated('Use moveTaxonomyRequestDescriptor instead')
const MoveTaxonomyRequest$json = {
  '1': 'MoveTaxonomyRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {
      '1': 'new_parent_id',
      '3': 2,
      '4': 1,
      '5': 3,
      '9': 0,
      '10': 'newParentId',
      '17': true
    },
    {
      '1': 'new_sort_order',
      '3': 3,
      '4': 1,
      '5': 5,
      '9': 1,
      '10': 'newSortOrder',
      '17': true
    },
  ],
  '8': [
    {'1': '_new_parent_id'},
    {'1': '_new_sort_order'},
  ],
};

/// Descriptor for `MoveTaxonomyRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List moveTaxonomyRequestDescriptor = $convert.base64Decode(
    'ChNNb3ZlVGF4b25vbXlSZXF1ZXN0Eg4KAmlkGAEgASgDUgJpZBInCg1uZXdfcGFyZW50X2lkGA'
    'IgASgDSABSC25ld1BhcmVudElkiAEBEikKDm5ld19zb3J0X29yZGVyGAMgASgFSAFSDG5ld1Nv'
    'cnRPcmRlcogBAUIQCg5fbmV3X3BhcmVudF9pZEIRCg9fbmV3X3NvcnRfb3JkZXI=');

@$core.Deprecated('Use moveTaxonomyResponseDescriptor instead')
const MoveTaxonomyResponse$json = {
  '1': 'MoveTaxonomyResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '9': 0, '10': 'success'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '9': 0, '10': 'error'},
  ],
  '8': [
    {'1': 'result'},
  ],
};

/// Descriptor for `MoveTaxonomyResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List moveTaxonomyResponseDescriptor = $convert.base64Decode(
    'ChRNb3ZlVGF4b25vbXlSZXNwb25zZRIaCgdzdWNjZXNzGAEgASgISABSB3N1Y2Nlc3MSFgoFZX'
    'Jyb3IYAiABKAlIAFIFZXJyb3JCCAoGcmVzdWx0');
