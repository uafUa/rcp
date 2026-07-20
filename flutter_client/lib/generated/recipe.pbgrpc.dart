// This is a generated file - do not edit.
//
// Generated from recipe.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:grpc/service_api.dart' as $grpc;
import 'package:protobuf/protobuf.dart' as $pb;

import 'recipe.pb.dart' as $0;

export 'recipe.pb.dart';

@$pb.GrpcServiceName('recipe.RecipeService')
class RecipeServiceClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  RecipeServiceClient(super.channel, {super.options, super.interceptors});

  /// Basic CRUD operations
  $grpc.ResponseFuture<$0.CreateRecipeResponse> createRecipe(
    $0.Recipe request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$createRecipe, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetRecipeResponse> getRecipe(
    $0.GetRecipeRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getRecipe, request, options: options);
  }

  $grpc.ResponseFuture<$0.ListRecipesResponse> listRecipes(
    $0.ListRecipesRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listRecipes, request, options: options);
  }

  $grpc.ResponseFuture<$0.UpdateRecipeResponse> updateRecipe(
    $0.Recipe request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$updateRecipe, request, options: options);
  }

  $grpc.ResponseFuture<$0.DeleteRecipeResponse> deleteRecipe(
    $0.DeleteRecipeRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$deleteRecipe, request, options: options);
  }

  /// Enhanced features
  $grpc.ResponseFuture<$0.SearchResponse> searchRecipes(
    $0.SearchRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$searchRecipes, request, options: options);
  }

  $grpc.ResponseFuture<$0.ScaleRecipeResponse> scaleRecipe(
    $0.ScaleRecipeRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$scaleRecipe, request, options: options);
  }

  $grpc.ResponseFuture<$0.ShoppingListResponse> generateShoppingList(
    $0.ShoppingListRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$generateShoppingList, request, options: options);
  }

  /// Ingredient management
  $grpc.ResponseFuture<$0.GetMasterIngredientResponse> getMasterIngredient(
    $0.GetMasterIngredientRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getMasterIngredient, request, options: options);
  }

  $grpc.ResponseFuture<$0.ListMasterIngredientsResponse> listMasterIngredients(
    $0.ListMasterIngredientsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listMasterIngredients, request, options: options);
  }

  $grpc.ResponseFuture<$0.CreateMasterIngredientResponse>
      createMasterIngredient(
    $0.MasterIngredient request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$createMasterIngredient, request,
        options: options);
  }

  $grpc.ResponseFuture<$0.UpdateMasterIngredientResponse>
      updateMasterIngredient(
    $0.MasterIngredient request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$updateMasterIngredient, request,
        options: options);
  }

  /// Form management
  $grpc.ResponseFuture<$0.GetBakingFormResponse> getBakingForm(
    $0.GetBakingFormRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getBakingForm, request, options: options);
  }

  $grpc.ResponseFuture<$0.ListBakingFormsResponse> listBakingForms(
    $0.ListBakingFormsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listBakingForms, request, options: options);
  }

  $grpc.ResponseFuture<$0.CreateBakingFormResponse> createBakingForm(
    $0.BakingForm request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$createBakingForm, request, options: options);
  }

  /// Measurement unit management
  $grpc.ResponseFuture<$0.ListMeasurementUnitsResponse> listMeasurementUnits(
    $0.ListMeasurementUnitsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listMeasurementUnits, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetMeasurementUnitResponse> getMeasurementUnit(
    $0.GetMeasurementUnitRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getMeasurementUnit, request, options: options);
  }

  $grpc.ResponseFuture<$0.CreateMeasurementUnitResponse> createMeasurementUnit(
    $0.MeasurementUnit request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$createMeasurementUnit, request, options: options);
  }

  $grpc.ResponseFuture<$0.UpdateMeasurementUnitResponse> updateMeasurementUnit(
    $0.MeasurementUnit request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$updateMeasurementUnit, request, options: options);
  }

  $grpc.ResponseFuture<$0.DeleteMeasurementUnitResponse> deleteMeasurementUnit(
    $0.DeleteMeasurementUnitRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$deleteMeasurementUnit, request, options: options);
  }

  $grpc.ResponseFuture<$0.ConvertUnitResponse> convertUnit(
    $0.ConvertUnitRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$convertUnit, request, options: options);
  }

  /// Photo management
  $grpc.ResponseFuture<$0.PhotoUploadResponse> uploadPhoto(
    $async.Stream<$0.PhotoUploadChunk> request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(_$uploadPhoto, request, options: options)
        .single;
  }

  $grpc.ResponseStream<$0.PhotoChunk> getPhoto(
    $0.GetPhotoRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(
        _$getPhoto, $async.Stream.fromIterable([request]),
        options: options);
  }

  $grpc.ResponseFuture<$0.DeletePhotoResponse> deletePhoto(
    $0.DeletePhotoRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$deletePhoto, request, options: options);
  }

  $grpc.ResponseFuture<$0.SetPrimaryPhotoResponse> setPrimaryPhoto(
    $0.SetPrimaryPhotoRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$setPrimaryPhoto, request, options: options);
  }

  /// Taxonomy management (categories & tags)
  $grpc.ResponseFuture<$0.ListTaxonomiesResponse> listTaxonomies(
    $0.ListTaxonomiesRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listTaxonomies, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetTaxonomyResponse> getTaxonomy(
    $0.GetTaxonomyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getTaxonomy, request, options: options);
  }

  $grpc.ResponseFuture<$0.CreateTaxonomyResponse> createTaxonomy(
    $0.CreateTaxonomyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$createTaxonomy, request, options: options);
  }

  $grpc.ResponseFuture<$0.UpdateTaxonomyResponse> updateTaxonomy(
    $0.UpdateTaxonomyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$updateTaxonomy, request, options: options);
  }

  $grpc.ResponseFuture<$0.DeleteTaxonomyResponse> deleteTaxonomy(
    $0.DeleteTaxonomyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$deleteTaxonomy, request, options: options);
  }

  $grpc.ResponseFuture<$0.MoveTaxonomyResponse> moveTaxonomy(
    $0.MoveTaxonomyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$moveTaxonomy, request, options: options);
  }

  // method descriptors

  static final _$createRecipe =
      $grpc.ClientMethod<$0.Recipe, $0.CreateRecipeResponse>(
          '/recipe.RecipeService/CreateRecipe',
          ($0.Recipe value) => value.writeToBuffer(),
          $0.CreateRecipeResponse.fromBuffer);
  static final _$getRecipe =
      $grpc.ClientMethod<$0.GetRecipeRequest, $0.GetRecipeResponse>(
          '/recipe.RecipeService/GetRecipe',
          ($0.GetRecipeRequest value) => value.writeToBuffer(),
          $0.GetRecipeResponse.fromBuffer);
  static final _$listRecipes =
      $grpc.ClientMethod<$0.ListRecipesRequest, $0.ListRecipesResponse>(
          '/recipe.RecipeService/ListRecipes',
          ($0.ListRecipesRequest value) => value.writeToBuffer(),
          $0.ListRecipesResponse.fromBuffer);
  static final _$updateRecipe =
      $grpc.ClientMethod<$0.Recipe, $0.UpdateRecipeResponse>(
          '/recipe.RecipeService/UpdateRecipe',
          ($0.Recipe value) => value.writeToBuffer(),
          $0.UpdateRecipeResponse.fromBuffer);
  static final _$deleteRecipe =
      $grpc.ClientMethod<$0.DeleteRecipeRequest, $0.DeleteRecipeResponse>(
          '/recipe.RecipeService/DeleteRecipe',
          ($0.DeleteRecipeRequest value) => value.writeToBuffer(),
          $0.DeleteRecipeResponse.fromBuffer);
  static final _$searchRecipes =
      $grpc.ClientMethod<$0.SearchRequest, $0.SearchResponse>(
          '/recipe.RecipeService/SearchRecipes',
          ($0.SearchRequest value) => value.writeToBuffer(),
          $0.SearchResponse.fromBuffer);
  static final _$scaleRecipe =
      $grpc.ClientMethod<$0.ScaleRecipeRequest, $0.ScaleRecipeResponse>(
          '/recipe.RecipeService/ScaleRecipe',
          ($0.ScaleRecipeRequest value) => value.writeToBuffer(),
          $0.ScaleRecipeResponse.fromBuffer);
  static final _$generateShoppingList =
      $grpc.ClientMethod<$0.ShoppingListRequest, $0.ShoppingListResponse>(
          '/recipe.RecipeService/GenerateShoppingList',
          ($0.ShoppingListRequest value) => value.writeToBuffer(),
          $0.ShoppingListResponse.fromBuffer);
  static final _$getMasterIngredient = $grpc.ClientMethod<
          $0.GetMasterIngredientRequest, $0.GetMasterIngredientResponse>(
      '/recipe.RecipeService/GetMasterIngredient',
      ($0.GetMasterIngredientRequest value) => value.writeToBuffer(),
      $0.GetMasterIngredientResponse.fromBuffer);
  static final _$listMasterIngredients = $grpc.ClientMethod<
          $0.ListMasterIngredientsRequest, $0.ListMasterIngredientsResponse>(
      '/recipe.RecipeService/ListMasterIngredients',
      ($0.ListMasterIngredientsRequest value) => value.writeToBuffer(),
      $0.ListMasterIngredientsResponse.fromBuffer);
  static final _$createMasterIngredient = $grpc.ClientMethod<
          $0.MasterIngredient, $0.CreateMasterIngredientResponse>(
      '/recipe.RecipeService/CreateMasterIngredient',
      ($0.MasterIngredient value) => value.writeToBuffer(),
      $0.CreateMasterIngredientResponse.fromBuffer);
  static final _$updateMasterIngredient = $grpc.ClientMethod<
          $0.MasterIngredient, $0.UpdateMasterIngredientResponse>(
      '/recipe.RecipeService/UpdateMasterIngredient',
      ($0.MasterIngredient value) => value.writeToBuffer(),
      $0.UpdateMasterIngredientResponse.fromBuffer);
  static final _$getBakingForm =
      $grpc.ClientMethod<$0.GetBakingFormRequest, $0.GetBakingFormResponse>(
          '/recipe.RecipeService/GetBakingForm',
          ($0.GetBakingFormRequest value) => value.writeToBuffer(),
          $0.GetBakingFormResponse.fromBuffer);
  static final _$listBakingForms =
      $grpc.ClientMethod<$0.ListBakingFormsRequest, $0.ListBakingFormsResponse>(
          '/recipe.RecipeService/ListBakingForms',
          ($0.ListBakingFormsRequest value) => value.writeToBuffer(),
          $0.ListBakingFormsResponse.fromBuffer);
  static final _$createBakingForm =
      $grpc.ClientMethod<$0.BakingForm, $0.CreateBakingFormResponse>(
          '/recipe.RecipeService/CreateBakingForm',
          ($0.BakingForm value) => value.writeToBuffer(),
          $0.CreateBakingFormResponse.fromBuffer);
  static final _$listMeasurementUnits = $grpc.ClientMethod<
          $0.ListMeasurementUnitsRequest, $0.ListMeasurementUnitsResponse>(
      '/recipe.RecipeService/ListMeasurementUnits',
      ($0.ListMeasurementUnitsRequest value) => value.writeToBuffer(),
      $0.ListMeasurementUnitsResponse.fromBuffer);
  static final _$getMeasurementUnit = $grpc.ClientMethod<
          $0.GetMeasurementUnitRequest, $0.GetMeasurementUnitResponse>(
      '/recipe.RecipeService/GetMeasurementUnit',
      ($0.GetMeasurementUnitRequest value) => value.writeToBuffer(),
      $0.GetMeasurementUnitResponse.fromBuffer);
  static final _$createMeasurementUnit =
      $grpc.ClientMethod<$0.MeasurementUnit, $0.CreateMeasurementUnitResponse>(
          '/recipe.RecipeService/CreateMeasurementUnit',
          ($0.MeasurementUnit value) => value.writeToBuffer(),
          $0.CreateMeasurementUnitResponse.fromBuffer);
  static final _$updateMeasurementUnit =
      $grpc.ClientMethod<$0.MeasurementUnit, $0.UpdateMeasurementUnitResponse>(
          '/recipe.RecipeService/UpdateMeasurementUnit',
          ($0.MeasurementUnit value) => value.writeToBuffer(),
          $0.UpdateMeasurementUnitResponse.fromBuffer);
  static final _$deleteMeasurementUnit = $grpc.ClientMethod<
          $0.DeleteMeasurementUnitRequest, $0.DeleteMeasurementUnitResponse>(
      '/recipe.RecipeService/DeleteMeasurementUnit',
      ($0.DeleteMeasurementUnitRequest value) => value.writeToBuffer(),
      $0.DeleteMeasurementUnitResponse.fromBuffer);
  static final _$convertUnit =
      $grpc.ClientMethod<$0.ConvertUnitRequest, $0.ConvertUnitResponse>(
          '/recipe.RecipeService/ConvertUnit',
          ($0.ConvertUnitRequest value) => value.writeToBuffer(),
          $0.ConvertUnitResponse.fromBuffer);
  static final _$uploadPhoto =
      $grpc.ClientMethod<$0.PhotoUploadChunk, $0.PhotoUploadResponse>(
          '/recipe.RecipeService/UploadPhoto',
          ($0.PhotoUploadChunk value) => value.writeToBuffer(),
          $0.PhotoUploadResponse.fromBuffer);
  static final _$getPhoto =
      $grpc.ClientMethod<$0.GetPhotoRequest, $0.PhotoChunk>(
          '/recipe.RecipeService/GetPhoto',
          ($0.GetPhotoRequest value) => value.writeToBuffer(),
          $0.PhotoChunk.fromBuffer);
  static final _$deletePhoto =
      $grpc.ClientMethod<$0.DeletePhotoRequest, $0.DeletePhotoResponse>(
          '/recipe.RecipeService/DeletePhoto',
          ($0.DeletePhotoRequest value) => value.writeToBuffer(),
          $0.DeletePhotoResponse.fromBuffer);
  static final _$setPrimaryPhoto =
      $grpc.ClientMethod<$0.SetPrimaryPhotoRequest, $0.SetPrimaryPhotoResponse>(
          '/recipe.RecipeService/SetPrimaryPhoto',
          ($0.SetPrimaryPhotoRequest value) => value.writeToBuffer(),
          $0.SetPrimaryPhotoResponse.fromBuffer);
  static final _$listTaxonomies =
      $grpc.ClientMethod<$0.ListTaxonomiesRequest, $0.ListTaxonomiesResponse>(
          '/recipe.RecipeService/ListTaxonomies',
          ($0.ListTaxonomiesRequest value) => value.writeToBuffer(),
          $0.ListTaxonomiesResponse.fromBuffer);
  static final _$getTaxonomy =
      $grpc.ClientMethod<$0.GetTaxonomyRequest, $0.GetTaxonomyResponse>(
          '/recipe.RecipeService/GetTaxonomy',
          ($0.GetTaxonomyRequest value) => value.writeToBuffer(),
          $0.GetTaxonomyResponse.fromBuffer);
  static final _$createTaxonomy =
      $grpc.ClientMethod<$0.CreateTaxonomyRequest, $0.CreateTaxonomyResponse>(
          '/recipe.RecipeService/CreateTaxonomy',
          ($0.CreateTaxonomyRequest value) => value.writeToBuffer(),
          $0.CreateTaxonomyResponse.fromBuffer);
  static final _$updateTaxonomy =
      $grpc.ClientMethod<$0.UpdateTaxonomyRequest, $0.UpdateTaxonomyResponse>(
          '/recipe.RecipeService/UpdateTaxonomy',
          ($0.UpdateTaxonomyRequest value) => value.writeToBuffer(),
          $0.UpdateTaxonomyResponse.fromBuffer);
  static final _$deleteTaxonomy =
      $grpc.ClientMethod<$0.DeleteTaxonomyRequest, $0.DeleteTaxonomyResponse>(
          '/recipe.RecipeService/DeleteTaxonomy',
          ($0.DeleteTaxonomyRequest value) => value.writeToBuffer(),
          $0.DeleteTaxonomyResponse.fromBuffer);
  static final _$moveTaxonomy =
      $grpc.ClientMethod<$0.MoveTaxonomyRequest, $0.MoveTaxonomyResponse>(
          '/recipe.RecipeService/MoveTaxonomy',
          ($0.MoveTaxonomyRequest value) => value.writeToBuffer(),
          $0.MoveTaxonomyResponse.fromBuffer);
}

@$pb.GrpcServiceName('recipe.RecipeService')
abstract class RecipeServiceBase extends $grpc.Service {
  $core.String get $name => 'recipe.RecipeService';

  RecipeServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.Recipe, $0.CreateRecipeResponse>(
        'CreateRecipe',
        createRecipe_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Recipe.fromBuffer(value),
        ($0.CreateRecipeResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetRecipeRequest, $0.GetRecipeResponse>(
        'GetRecipe',
        getRecipe_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetRecipeRequest.fromBuffer(value),
        ($0.GetRecipeResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.ListRecipesRequest, $0.ListRecipesResponse>(
            'ListRecipes',
            listRecipes_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.ListRecipesRequest.fromBuffer(value),
            ($0.ListRecipesResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.Recipe, $0.UpdateRecipeResponse>(
        'UpdateRecipe',
        updateRecipe_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Recipe.fromBuffer(value),
        ($0.UpdateRecipeResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.DeleteRecipeRequest, $0.DeleteRecipeResponse>(
            'DeleteRecipe',
            deleteRecipe_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.DeleteRecipeRequest.fromBuffer(value),
            ($0.DeleteRecipeResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SearchRequest, $0.SearchResponse>(
        'SearchRecipes',
        searchRecipes_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.SearchRequest.fromBuffer(value),
        ($0.SearchResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.ScaleRecipeRequest, $0.ScaleRecipeResponse>(
            'ScaleRecipe',
            scaleRecipe_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.ScaleRecipeRequest.fromBuffer(value),
            ($0.ScaleRecipeResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.ShoppingListRequest, $0.ShoppingListResponse>(
            'GenerateShoppingList',
            generateShoppingList_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.ShoppingListRequest.fromBuffer(value),
            ($0.ShoppingListResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetMasterIngredientRequest,
            $0.GetMasterIngredientResponse>(
        'GetMasterIngredient',
        getMasterIngredient_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetMasterIngredientRequest.fromBuffer(value),
        ($0.GetMasterIngredientResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ListMasterIngredientsRequest,
            $0.ListMasterIngredientsResponse>(
        'ListMasterIngredients',
        listMasterIngredients_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ListMasterIngredientsRequest.fromBuffer(value),
        ($0.ListMasterIngredientsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.MasterIngredient,
            $0.CreateMasterIngredientResponse>(
        'CreateMasterIngredient',
        createMasterIngredient_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.MasterIngredient.fromBuffer(value),
        ($0.CreateMasterIngredientResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.MasterIngredient,
            $0.UpdateMasterIngredientResponse>(
        'UpdateMasterIngredient',
        updateMasterIngredient_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.MasterIngredient.fromBuffer(value),
        ($0.UpdateMasterIngredientResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.GetBakingFormRequest, $0.GetBakingFormResponse>(
            'GetBakingForm',
            getBakingForm_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.GetBakingFormRequest.fromBuffer(value),
            ($0.GetBakingFormResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ListBakingFormsRequest,
            $0.ListBakingFormsResponse>(
        'ListBakingForms',
        listBakingForms_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ListBakingFormsRequest.fromBuffer(value),
        ($0.ListBakingFormsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.BakingForm, $0.CreateBakingFormResponse>(
        'CreateBakingForm',
        createBakingForm_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.BakingForm.fromBuffer(value),
        ($0.CreateBakingFormResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ListMeasurementUnitsRequest,
            $0.ListMeasurementUnitsResponse>(
        'ListMeasurementUnits',
        listMeasurementUnits_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ListMeasurementUnitsRequest.fromBuffer(value),
        ($0.ListMeasurementUnitsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetMeasurementUnitRequest,
            $0.GetMeasurementUnitResponse>(
        'GetMeasurementUnit',
        getMeasurementUnit_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetMeasurementUnitRequest.fromBuffer(value),
        ($0.GetMeasurementUnitResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.MeasurementUnit,
            $0.CreateMeasurementUnitResponse>(
        'CreateMeasurementUnit',
        createMeasurementUnit_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.MeasurementUnit.fromBuffer(value),
        ($0.CreateMeasurementUnitResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.MeasurementUnit,
            $0.UpdateMeasurementUnitResponse>(
        'UpdateMeasurementUnit',
        updateMeasurementUnit_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.MeasurementUnit.fromBuffer(value),
        ($0.UpdateMeasurementUnitResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.DeleteMeasurementUnitRequest,
            $0.DeleteMeasurementUnitResponse>(
        'DeleteMeasurementUnit',
        deleteMeasurementUnit_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.DeleteMeasurementUnitRequest.fromBuffer(value),
        ($0.DeleteMeasurementUnitResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.ConvertUnitRequest, $0.ConvertUnitResponse>(
            'ConvertUnit',
            convertUnit_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.ConvertUnitRequest.fromBuffer(value),
            ($0.ConvertUnitResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.PhotoUploadChunk, $0.PhotoUploadResponse>(
        'UploadPhoto',
        uploadPhoto,
        true,
        false,
        ($core.List<$core.int> value) => $0.PhotoUploadChunk.fromBuffer(value),
        ($0.PhotoUploadResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetPhotoRequest, $0.PhotoChunk>(
        'GetPhoto',
        getPhoto_Pre,
        false,
        true,
        ($core.List<$core.int> value) => $0.GetPhotoRequest.fromBuffer(value),
        ($0.PhotoChunk value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.DeletePhotoRequest, $0.DeletePhotoResponse>(
            'DeletePhoto',
            deletePhoto_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.DeletePhotoRequest.fromBuffer(value),
            ($0.DeletePhotoResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SetPrimaryPhotoRequest,
            $0.SetPrimaryPhotoResponse>(
        'SetPrimaryPhoto',
        setPrimaryPhoto_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.SetPrimaryPhotoRequest.fromBuffer(value),
        ($0.SetPrimaryPhotoResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ListTaxonomiesRequest,
            $0.ListTaxonomiesResponse>(
        'ListTaxonomies',
        listTaxonomies_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ListTaxonomiesRequest.fromBuffer(value),
        ($0.ListTaxonomiesResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.GetTaxonomyRequest, $0.GetTaxonomyResponse>(
            'GetTaxonomy',
            getTaxonomy_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.GetTaxonomyRequest.fromBuffer(value),
            ($0.GetTaxonomyResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.CreateTaxonomyRequest,
            $0.CreateTaxonomyResponse>(
        'CreateTaxonomy',
        createTaxonomy_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.CreateTaxonomyRequest.fromBuffer(value),
        ($0.CreateTaxonomyResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.UpdateTaxonomyRequest,
            $0.UpdateTaxonomyResponse>(
        'UpdateTaxonomy',
        updateTaxonomy_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.UpdateTaxonomyRequest.fromBuffer(value),
        ($0.UpdateTaxonomyResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.DeleteTaxonomyRequest,
            $0.DeleteTaxonomyResponse>(
        'DeleteTaxonomy',
        deleteTaxonomy_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.DeleteTaxonomyRequest.fromBuffer(value),
        ($0.DeleteTaxonomyResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.MoveTaxonomyRequest, $0.MoveTaxonomyResponse>(
            'MoveTaxonomy',
            moveTaxonomy_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.MoveTaxonomyRequest.fromBuffer(value),
            ($0.MoveTaxonomyResponse value) => value.writeToBuffer()));
  }

  $async.Future<$0.CreateRecipeResponse> createRecipe_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.Recipe> $request) async {
    return createRecipe($call, await $request);
  }

  $async.Future<$0.CreateRecipeResponse> createRecipe(
      $grpc.ServiceCall call, $0.Recipe request);

  $async.Future<$0.GetRecipeResponse> getRecipe_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetRecipeRequest> $request) async {
    return getRecipe($call, await $request);
  }

  $async.Future<$0.GetRecipeResponse> getRecipe(
      $grpc.ServiceCall call, $0.GetRecipeRequest request);

  $async.Future<$0.ListRecipesResponse> listRecipes_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ListRecipesRequest> $request) async {
    return listRecipes($call, await $request);
  }

  $async.Future<$0.ListRecipesResponse> listRecipes(
      $grpc.ServiceCall call, $0.ListRecipesRequest request);

  $async.Future<$0.UpdateRecipeResponse> updateRecipe_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.Recipe> $request) async {
    return updateRecipe($call, await $request);
  }

  $async.Future<$0.UpdateRecipeResponse> updateRecipe(
      $grpc.ServiceCall call, $0.Recipe request);

  $async.Future<$0.DeleteRecipeResponse> deleteRecipe_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.DeleteRecipeRequest> $request) async {
    return deleteRecipe($call, await $request);
  }

  $async.Future<$0.DeleteRecipeResponse> deleteRecipe(
      $grpc.ServiceCall call, $0.DeleteRecipeRequest request);

  $async.Future<$0.SearchResponse> searchRecipes_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.SearchRequest> $request) async {
    return searchRecipes($call, await $request);
  }

  $async.Future<$0.SearchResponse> searchRecipes(
      $grpc.ServiceCall call, $0.SearchRequest request);

  $async.Future<$0.ScaleRecipeResponse> scaleRecipe_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ScaleRecipeRequest> $request) async {
    return scaleRecipe($call, await $request);
  }

  $async.Future<$0.ScaleRecipeResponse> scaleRecipe(
      $grpc.ServiceCall call, $0.ScaleRecipeRequest request);

  $async.Future<$0.ShoppingListResponse> generateShoppingList_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ShoppingListRequest> $request) async {
    return generateShoppingList($call, await $request);
  }

  $async.Future<$0.ShoppingListResponse> generateShoppingList(
      $grpc.ServiceCall call, $0.ShoppingListRequest request);

  $async.Future<$0.GetMasterIngredientResponse> getMasterIngredient_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetMasterIngredientRequest> $request) async {
    return getMasterIngredient($call, await $request);
  }

  $async.Future<$0.GetMasterIngredientResponse> getMasterIngredient(
      $grpc.ServiceCall call, $0.GetMasterIngredientRequest request);

  $async.Future<$0.ListMasterIngredientsResponse> listMasterIngredients_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ListMasterIngredientsRequest> $request) async {
    return listMasterIngredients($call, await $request);
  }

  $async.Future<$0.ListMasterIngredientsResponse> listMasterIngredients(
      $grpc.ServiceCall call, $0.ListMasterIngredientsRequest request);

  $async.Future<$0.CreateMasterIngredientResponse> createMasterIngredient_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.MasterIngredient> $request) async {
    return createMasterIngredient($call, await $request);
  }

  $async.Future<$0.CreateMasterIngredientResponse> createMasterIngredient(
      $grpc.ServiceCall call, $0.MasterIngredient request);

  $async.Future<$0.UpdateMasterIngredientResponse> updateMasterIngredient_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.MasterIngredient> $request) async {
    return updateMasterIngredient($call, await $request);
  }

  $async.Future<$0.UpdateMasterIngredientResponse> updateMasterIngredient(
      $grpc.ServiceCall call, $0.MasterIngredient request);

  $async.Future<$0.GetBakingFormResponse> getBakingForm_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetBakingFormRequest> $request) async {
    return getBakingForm($call, await $request);
  }

  $async.Future<$0.GetBakingFormResponse> getBakingForm(
      $grpc.ServiceCall call, $0.GetBakingFormRequest request);

  $async.Future<$0.ListBakingFormsResponse> listBakingForms_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ListBakingFormsRequest> $request) async {
    return listBakingForms($call, await $request);
  }

  $async.Future<$0.ListBakingFormsResponse> listBakingForms(
      $grpc.ServiceCall call, $0.ListBakingFormsRequest request);

  $async.Future<$0.CreateBakingFormResponse> createBakingForm_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.BakingForm> $request) async {
    return createBakingForm($call, await $request);
  }

  $async.Future<$0.CreateBakingFormResponse> createBakingForm(
      $grpc.ServiceCall call, $0.BakingForm request);

  $async.Future<$0.ListMeasurementUnitsResponse> listMeasurementUnits_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ListMeasurementUnitsRequest> $request) async {
    return listMeasurementUnits($call, await $request);
  }

  $async.Future<$0.ListMeasurementUnitsResponse> listMeasurementUnits(
      $grpc.ServiceCall call, $0.ListMeasurementUnitsRequest request);

  $async.Future<$0.GetMeasurementUnitResponse> getMeasurementUnit_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetMeasurementUnitRequest> $request) async {
    return getMeasurementUnit($call, await $request);
  }

  $async.Future<$0.GetMeasurementUnitResponse> getMeasurementUnit(
      $grpc.ServiceCall call, $0.GetMeasurementUnitRequest request);

  $async.Future<$0.CreateMeasurementUnitResponse> createMeasurementUnit_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.MeasurementUnit> $request) async {
    return createMeasurementUnit($call, await $request);
  }

  $async.Future<$0.CreateMeasurementUnitResponse> createMeasurementUnit(
      $grpc.ServiceCall call, $0.MeasurementUnit request);

  $async.Future<$0.UpdateMeasurementUnitResponse> updateMeasurementUnit_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.MeasurementUnit> $request) async {
    return updateMeasurementUnit($call, await $request);
  }

  $async.Future<$0.UpdateMeasurementUnitResponse> updateMeasurementUnit(
      $grpc.ServiceCall call, $0.MeasurementUnit request);

  $async.Future<$0.DeleteMeasurementUnitResponse> deleteMeasurementUnit_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.DeleteMeasurementUnitRequest> $request) async {
    return deleteMeasurementUnit($call, await $request);
  }

  $async.Future<$0.DeleteMeasurementUnitResponse> deleteMeasurementUnit(
      $grpc.ServiceCall call, $0.DeleteMeasurementUnitRequest request);

  $async.Future<$0.ConvertUnitResponse> convertUnit_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ConvertUnitRequest> $request) async {
    return convertUnit($call, await $request);
  }

  $async.Future<$0.ConvertUnitResponse> convertUnit(
      $grpc.ServiceCall call, $0.ConvertUnitRequest request);

  $async.Future<$0.PhotoUploadResponse> uploadPhoto(
      $grpc.ServiceCall call, $async.Stream<$0.PhotoUploadChunk> request);

  $async.Stream<$0.PhotoChunk> getPhoto_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetPhotoRequest> $request) async* {
    yield* getPhoto($call, await $request);
  }

  $async.Stream<$0.PhotoChunk> getPhoto(
      $grpc.ServiceCall call, $0.GetPhotoRequest request);

  $async.Future<$0.DeletePhotoResponse> deletePhoto_Pre($grpc.ServiceCall $call,
      $async.Future<$0.DeletePhotoRequest> $request) async {
    return deletePhoto($call, await $request);
  }

  $async.Future<$0.DeletePhotoResponse> deletePhoto(
      $grpc.ServiceCall call, $0.DeletePhotoRequest request);

  $async.Future<$0.SetPrimaryPhotoResponse> setPrimaryPhoto_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.SetPrimaryPhotoRequest> $request) async {
    return setPrimaryPhoto($call, await $request);
  }

  $async.Future<$0.SetPrimaryPhotoResponse> setPrimaryPhoto(
      $grpc.ServiceCall call, $0.SetPrimaryPhotoRequest request);

  $async.Future<$0.ListTaxonomiesResponse> listTaxonomies_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ListTaxonomiesRequest> $request) async {
    return listTaxonomies($call, await $request);
  }

  $async.Future<$0.ListTaxonomiesResponse> listTaxonomies(
      $grpc.ServiceCall call, $0.ListTaxonomiesRequest request);

  $async.Future<$0.GetTaxonomyResponse> getTaxonomy_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetTaxonomyRequest> $request) async {
    return getTaxonomy($call, await $request);
  }

  $async.Future<$0.GetTaxonomyResponse> getTaxonomy(
      $grpc.ServiceCall call, $0.GetTaxonomyRequest request);

  $async.Future<$0.CreateTaxonomyResponse> createTaxonomy_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.CreateTaxonomyRequest> $request) async {
    return createTaxonomy($call, await $request);
  }

  $async.Future<$0.CreateTaxonomyResponse> createTaxonomy(
      $grpc.ServiceCall call, $0.CreateTaxonomyRequest request);

  $async.Future<$0.UpdateTaxonomyResponse> updateTaxonomy_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.UpdateTaxonomyRequest> $request) async {
    return updateTaxonomy($call, await $request);
  }

  $async.Future<$0.UpdateTaxonomyResponse> updateTaxonomy(
      $grpc.ServiceCall call, $0.UpdateTaxonomyRequest request);

  $async.Future<$0.DeleteTaxonomyResponse> deleteTaxonomy_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.DeleteTaxonomyRequest> $request) async {
    return deleteTaxonomy($call, await $request);
  }

  $async.Future<$0.DeleteTaxonomyResponse> deleteTaxonomy(
      $grpc.ServiceCall call, $0.DeleteTaxonomyRequest request);

  $async.Future<$0.MoveTaxonomyResponse> moveTaxonomy_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.MoveTaxonomyRequest> $request) async {
    return moveTaxonomy($call, await $request);
  }

  $async.Future<$0.MoveTaxonomyResponse> moveTaxonomy(
      $grpc.ServiceCall call, $0.MoveTaxonomyRequest request);
}
