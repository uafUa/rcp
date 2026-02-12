//! gRPC client implementation for the Recipe Service
//!
//! Provides a high-level client with connection management, retry logic,
//! error handling, and integration with the client-side cache.

use std::sync::Arc;
use std::time::Duration;
use thiserror::Error;
use tokio::time::sleep;
use tonic::transport::{Channel, Endpoint};
use tonic::{Request, Status};

use shared::{
    BakingForm, DeletePhotoRequest, DeleteRecipeRequest, GetBakingFormRequest,
    GetMasterIngredientRequest, GetPhotoRequest, GetRecipeRequest, ListBakingFormsRequest,
    ListMasterIngredientsRequest, ListRecipesRequest, MasterIngredient, PhotoUploadChunk, Recipe,
    RecipeServiceClient, RecipeSummary, RecipeWithDetails, ScaleRecipeRequest, ScaledRecipe,
    SearchRequest, SearchResults, SetPrimaryPhotoRequest, ShoppingList, ShoppingListRequest,
};

use crate::cache::{CacheError, CacheManager};
use crate::config::ClientConfig;

/// Client errors
#[derive(Error, Debug)]
pub enum ClientError {
    #[error("Connection error: {0}")]
    ConnectionError(String),

    #[error("gRPC error: {0}")]
    GrpcError(#[from] Status),

    #[error("Server returned error: {0}")]
    ServerError(String),

    #[error("Request timeout")]
    Timeout,

    #[error("Retry limit exceeded")]
    RetryLimitExceeded,

    #[error("Invalid response from server")]
    InvalidResponse,

    #[error("Cache error: {0}")]
    CacheError(#[from] CacheError),

    #[error("Transport error: {0}")]
    TransportError(#[from] tonic::transport::Error),

    #[error("Invalid configuration: {0}")]
    ConfigError(String),

    #[error("Not found")]
    NotFound,

    #[error("Photo upload error: {0}")]
    PhotoUploadError(String),

    #[error("Photo download error: {0}")]
    PhotoDownloadError(String),
}

/// Result type for client operations
pub type ClientResult<T> = Result<T, ClientError>;

/// Recipe service client with caching and retry logic
#[derive(Clone)]
pub struct RecipeClient {
    /// Underlying gRPC client
    client: RecipeServiceClient<Channel>,
    /// Cache manager
    cache: Arc<CacheManager>,
    /// Configuration
    config: ClientConfig,
}

impl RecipeClient {
    /// Create a new Recipe client
    ///
    /// # Arguments
    /// * `config` - Client configuration
    ///
    /// # Returns
    /// A new client instance or an error
    pub async fn new(config: ClientConfig) -> ClientResult<Self> {
        let channel = Self::create_channel(&config).await?;
        let client = RecipeServiceClient::new(channel)
            .max_decoding_message_size(config.server.max_message_size)
            .max_encoding_message_size(config.server.max_message_size);

        let cache = Arc::new(CacheManager::new(
            config.cache.enabled,
            config.recipe_cache_ttl(),
            config.search_cache_ttl(),
            config.ingredient_cache_ttl(),
            config.form_cache_ttl(),
            config.cache.max_cached_recipes,
            config.cache.max_cached_searches,
            config.cache.max_cached_ingredients,
            config.cache.max_cached_forms,
        ));

        Ok(Self {
            client,
            cache,
            config,
        })
    }

    /// Create a channel with retry logic
    async fn create_channel(config: &ClientConfig) -> ClientResult<Channel> {
        let endpoint = Endpoint::from_shared(config.server.address.clone())
            .map_err(|e| ClientError::ConfigError(format!("Invalid server address: {}", e)))?
            .timeout(config.request_timeout())
            .connect_timeout(Duration::from_secs(10));

        // Connect with retry logic
        if config.retry.enabled {
            Self::connect_with_retry(endpoint, config).await
        } else {
            endpoint
                .connect()
                .await
                .map_err(|e| ClientError::ConnectionError(e.to_string()))
        }
    }

    /// Connect with exponential backoff retry
    async fn connect_with_retry(
        endpoint: Endpoint,
        config: &ClientConfig,
    ) -> ClientResult<Channel> {
        let mut attempts = 0;
        let mut delay = config.initial_retry_delay();

        loop {
            match endpoint.connect().await {
                Ok(channel) => return Ok(channel),
                Err(e) if attempts < config.retry.max_attempts => {
                    attempts += 1;
                    tracing::warn!(
                        "Connection attempt {} failed: {}. Retrying in {:?}...",
                        attempts,
                        e,
                        delay
                    );
                    sleep(delay).await;
                    delay = std::cmp::min(
                        Duration::from_millis(
                            (delay.as_millis() as f64 * config.retry.backoff_multiplier) as u64,
                        ),
                        config.max_retry_delay(),
                    );
                }
                Err(e) => {
                    return Err(ClientError::ConnectionError(format!(
                        "Failed after {} attempts: {}",
                        attempts, e
                    )))
                }
            }
        }
    }

    /// Get cache manager reference
    pub fn cache(&self) -> &CacheManager {
        &self.cache
    }

    // ==================== Recipe CRUD Operations ====================

    /// Create a new recipe
    pub async fn create_recipe(&mut self, recipe: Recipe) -> ClientResult<i64> {
        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client.create_recipe(Request::new(recipe)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::create_recipe_response::Result::Id(id)) => {
                // Invalidate recipe list cache
                let _ = self.cache.invalidate_recipe_list();
                Ok(id)
            }
            Some(shared::create_recipe_response::Result::Error(err)) => {
                Err(ClientError::ServerError(err))
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    /// Get a recipe by ID
    pub async fn get_recipe(&mut self, id: i64) -> ClientResult<RecipeWithDetails> {
        // Try cache first
        if let Ok(cached) = self.cache.get_recipe(id) {
            tracing::debug!("Recipe {} found in cache", id);
            return Ok(cached);
        }

        // Fetch from server
        let request = GetRecipeRequest { id };
        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client.get_recipe(Request::new(request)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::get_recipe_response::Result::Recipe(recipe)) => {
                // Cache the result
                let _ = self.cache.put_recipe(id, recipe.clone());
                Ok(recipe)
            }
            Some(shared::get_recipe_response::Result::Error(err)) => {
                if err.contains("not found") || err.contains("Not found") {
                    Err(ClientError::NotFound)
                } else {
                    Err(ClientError::ServerError(err))
                }
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    /// List all recipes
    pub async fn list_recipes(
        &mut self,
        limit: Option<i32>,
        offset: Option<i32>,
    ) -> ClientResult<(Vec<RecipeSummary>, i32)> {
        // Try cache first (only for default query)
        if limit.is_none() && offset.is_none() {
            if let Ok(cached) = self.cache.get_recipe_list() {
                let total = cached.len() as i32;
                tracing::debug!("Recipe list found in cache ({} items)", total);
                return Ok((cached, total));
            }
        }

        let request = ListRecipesRequest { limit, offset };
        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client.list_recipes(Request::new(request)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::list_recipes_response::Result::Recipes(recipe_list)) => {
                let recipes = recipe_list.recipes;
                let total = recipe_list.total_count;

                // Cache if it's the full list
                if limit.is_none() && offset.is_none() {
                    let _ = self.cache.put_recipe_list(recipes.clone());
                }

                Ok((recipes, total))
            }
            Some(shared::list_recipes_response::Result::Error(err)) => {
                Err(ClientError::ServerError(err))
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    /// Update an existing recipe
    pub async fn update_recipe(&mut self, recipe: Recipe) -> ClientResult<()> {
        let recipe_id = recipe.id.ok_or_else(|| {
            ClientError::ServerError("Recipe ID is required for update".to_string())
        })?;

        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client.update_recipe(Request::new(recipe)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::update_recipe_response::Result::Success(true)) => {
                // Invalidate caches
                let _ = self.cache.invalidate_recipe(recipe_id);
                let _ = self.cache.invalidate_recipe_list();
                let _ = self.cache.invalidate_all_searches();
                Ok(())
            }
            Some(shared::update_recipe_response::Result::Success(false)) => {
                Err(ClientError::ServerError("Update failed".to_string()))
            }
            Some(shared::update_recipe_response::Result::Error(err)) => {
                Err(ClientError::ServerError(err))
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    /// Delete a recipe
    pub async fn delete_recipe(&mut self, id: i64) -> ClientResult<()> {
        let request = DeleteRecipeRequest { id };
        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client.delete_recipe(Request::new(request)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::delete_recipe_response::Result::Success(true)) => {
                // Invalidate caches
                let _ = self.cache.invalidate_recipe(id);
                let _ = self.cache.invalidate_recipe_list();
                let _ = self.cache.invalidate_all_searches();
                Ok(())
            }
            Some(shared::delete_recipe_response::Result::Success(false)) => {
                Err(ClientError::ServerError("Delete failed".to_string()))
            }
            Some(shared::delete_recipe_response::Result::Error(err)) => {
                Err(ClientError::ServerError(err))
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    // ==================== Search Operations ====================

    /// Search recipes
    pub async fn search_recipes(&mut self, request: SearchRequest) -> ClientResult<SearchResults> {
        // Generate cache key
        let cache_key = CacheManager::search_cache_key(
            &request.text_query.as_deref().unwrap_or(""),
            &format!(
                "{:?}_{:?}_{:?}_{:?}",
                request.categories, request.tags, request.difficulty_levels, request.ingredients
            ),
        );

        // Try cache first
        if let Ok(cached) = self.cache.get_search_results(&cache_key) {
            tracing::debug!("Search results found in cache");
            return Ok(cached);
        }

        // Search on server
        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client.search_recipes(Request::new(request)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::search_response::Result::Results(results)) => {
                // Cache the results
                let _ = self.cache.put_search_results(cache_key, results.clone());
                Ok(results)
            }
            Some(shared::search_response::Result::Error(err)) => Err(ClientError::ServerError(err)),
            None => Err(ClientError::InvalidResponse),
        }
    }

    // ==================== Recipe Scaling ====================

    /// Scale a recipe to a different form
    pub async fn scale_recipe(
        &mut self,
        recipe_id: i64,
        target_form_id: i64,
        custom_scaling_factor: Option<f64>,
    ) -> ClientResult<ScaledRecipe> {
        let request = ScaleRecipeRequest {
            recipe_id,
            target_form_id,
            custom_scaling_factor,
        };

        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client.scale_recipe(Request::new(request)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::scale_recipe_response::Result::ScaledRecipe(scaled)) => Ok(scaled),
            Some(shared::scale_recipe_response::Result::Error(err)) => {
                Err(ClientError::ServerError(err))
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    // ==================== Shopping List ====================

    /// Generate a shopping list
    pub async fn generate_shopping_list(
        &mut self,
        request: ShoppingListRequest,
    ) -> ClientResult<ShoppingList> {
        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client.generate_shopping_list(Request::new(request)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::shopping_list_response::Result::ShoppingList(list)) => Ok(list),
            Some(shared::shopping_list_response::Result::Error(err)) => {
                Err(ClientError::ServerError(err))
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    // ==================== Master Ingredient Operations ====================

    /// Get a master ingredient by ID
    pub async fn get_master_ingredient(&mut self, id: i64) -> ClientResult<MasterIngredient> {
        // Try cache first
        if let Ok(cached) = self.cache.get_ingredient(id) {
            tracing::debug!("Master ingredient {} found in cache", id);
            return Ok(cached);
        }

        let request = GetMasterIngredientRequest { id };
        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client.get_master_ingredient(Request::new(request)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::get_master_ingredient_response::Result::Ingredient(ingredient)) => {
                // Cache the result
                let _ = self.cache.put_ingredient(id, ingredient.clone());
                Ok(ingredient)
            }
            Some(shared::get_master_ingredient_response::Result::Error(err)) => {
                if err.contains("not found") || err.contains("Not found") {
                    Err(ClientError::NotFound)
                } else {
                    Err(ClientError::ServerError(err))
                }
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    /// List master ingredients
    pub async fn list_master_ingredients(
        &mut self,
        category: Option<String>,
        search_query: Option<String>,
    ) -> ClientResult<Vec<MasterIngredient>> {
        // Try cache first (only for full list)
        if category.is_none() && search_query.is_none() {
            if let Ok(cached) = self.cache.get_ingredient_list() {
                tracing::debug!("Master ingredient list found in cache");
                return Ok(cached);
            }
        }

        let request = ListMasterIngredientsRequest {
            category: category.clone(),
            search_query: search_query.clone(),
            taxonomy_ids: Vec::new(),
        };

        let is_full_list = category.is_none() && search_query.is_none();

        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client.list_master_ingredients(Request::new(request)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::list_master_ingredients_response::Result::Ingredients(list)) => {
                let ingredients = list.ingredients;

                // Cache if it's the full list
                if is_full_list {
                    let _ = self.cache.put_ingredient_list(ingredients.clone());
                }

                Ok(ingredients)
            }
            Some(shared::list_master_ingredients_response::Result::Error(err)) => {
                Err(ClientError::ServerError(err))
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    /// Create a master ingredient
    pub async fn create_master_ingredient(
        &mut self,
        ingredient: MasterIngredient,
    ) -> ClientResult<i64> {
        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client
                .create_master_ingredient(Request::new(ingredient)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::create_master_ingredient_response::Result::Id(id)) => {
                // Invalidate ingredient list cache
                let _ = self.cache.invalidate_ingredient_list();
                Ok(id)
            }
            Some(shared::create_master_ingredient_response::Result::Error(err)) => {
                Err(ClientError::ServerError(err))
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    /// Update a master ingredient
    pub async fn update_master_ingredient(
        &mut self,
        ingredient: MasterIngredient,
    ) -> ClientResult<()> {
        let ingredient_id = ingredient.id.ok_or_else(|| {
            ClientError::ServerError("Ingredient ID is required for update".to_string())
        })?;

        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client
                .update_master_ingredient(Request::new(ingredient)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::update_master_ingredient_response::Result::Success(true)) => {
                // Invalidate caches
                let _ = self.cache.invalidate_ingredient(ingredient_id);
                let _ = self.cache.invalidate_ingredient_list();
                Ok(())
            }
            Some(shared::update_master_ingredient_response::Result::Success(false)) => {
                Err(ClientError::ServerError("Update failed".to_string()))
            }
            Some(shared::update_master_ingredient_response::Result::Error(err)) => {
                Err(ClientError::ServerError(err))
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    // ==================== Baking Form Operations ====================

    /// Get a baking form by ID
    pub async fn get_baking_form(&mut self, id: i64) -> ClientResult<BakingForm> {
        // Try cache first
        if let Ok(cached) = self.cache.get_form(id) {
            tracing::debug!("Baking form {} found in cache", id);
            return Ok(cached);
        }

        let request = GetBakingFormRequest { id };
        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client.get_baking_form(Request::new(request)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::get_baking_form_response::Result::Form(form)) => {
                // Cache the result
                let _ = self.cache.put_form(id, form.clone());
                Ok(form)
            }
            Some(shared::get_baking_form_response::Result::Error(err)) => {
                if err.contains("not found") || err.contains("Not found") {
                    Err(ClientError::NotFound)
                } else {
                    Err(ClientError::ServerError(err))
                }
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    /// List baking forms
    pub async fn list_baking_forms(
        &mut self,
        standard_only: Option<bool>,
    ) -> ClientResult<Vec<BakingForm>> {
        // Try cache first (only for full list)
        if standard_only.is_none() {
            if let Ok(cached) = self.cache.get_form_list() {
                tracing::debug!("Baking form list found in cache");
                return Ok(cached);
            }
        }

        let request = ListBakingFormsRequest { standard_only };
        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client.list_baking_forms(Request::new(request)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::list_baking_forms_response::Result::Forms(list)) => {
                let forms = list.forms;

                // Cache if it's the full list
                if standard_only.is_none() {
                    let _ = self.cache.put_form_list(forms.clone());
                }

                Ok(forms)
            }
            Some(shared::list_baking_forms_response::Result::Error(err)) => {
                Err(ClientError::ServerError(err))
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    /// Create a baking form
    pub async fn create_baking_form(&mut self, form: BakingForm) -> ClientResult<i64> {
        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client.create_baking_form(Request::new(form)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::create_baking_form_response::Result::Id(id)) => {
                // Invalidate form list cache
                let _ = self.cache.invalidate_form_list();
                Ok(id)
            }
            Some(shared::create_baking_form_response::Result::Error(err)) => {
                Err(ClientError::ServerError(err))
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    // ==================== Photo Operations ====================

    /// Upload a photo for a recipe
    pub async fn upload_photo(
        &mut self,
        recipe_id: i64,
        original_filename: String,
        photo_data: Vec<u8>,
        description: Option<String>,
    ) -> ClientResult<i64> {
        const CHUNK_SIZE: usize = 64 * 1024; // 64KB chunks

        let chunks: Vec<PhotoUploadChunk> = photo_data
            .chunks(CHUNK_SIZE)
            .enumerate()
            .map(|(i, chunk)| PhotoUploadChunk {
                recipe_id,
                original_filename: original_filename.clone(),
                chunk_data: chunk.to_vec(),
                chunk_index: i as i32,
                is_final_chunk: (i + 1) * CHUNK_SIZE >= photo_data.len(),
                description: description.clone(),
            })
            .collect();

        let stream = tokio_stream::iter(chunks);
        let request = Request::new(stream);

        let response = match tokio::time::timeout(
            self.config.upload_timeout(),
            self.client.upload_photo(request),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::photo_upload_response::Result::Photo(photo)) => {
                // Invalidate recipe cache to refresh photo list
                let _ = self.cache.invalidate_recipe(recipe_id);
                Ok(photo.id)
            }
            Some(shared::photo_upload_response::Result::Error(err)) => {
                Err(ClientError::PhotoUploadError(err))
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    /// Download a photo
    pub async fn download_photo(
        &mut self,
        photo_id: i64,
        thumbnail: bool,
    ) -> ClientResult<Vec<u8>> {
        let request = GetPhotoRequest {
            photo_id,
            thumbnail,
        };

        let mut stream = match tokio::time::timeout(
            self.config.download_timeout(),
            self.client.get_photo(Request::new(request)),
        )
        .await
        {
            Ok(Ok(response)) => response.into_inner(),
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        let mut photo_data = Vec::new();
        while let Some(chunk) = stream.message().await? {
            photo_data.extend_from_slice(&chunk.chunk_data);
            if chunk.is_final_chunk {
                break;
            }
        }

        if photo_data.is_empty() {
            return Err(ClientError::PhotoDownloadError(
                "No data received".to_string(),
            ));
        }

        Ok(photo_data)
    }

    /// Delete a photo
    pub async fn delete_photo(&mut self, photo_id: i64) -> ClientResult<()> {
        let request = DeletePhotoRequest { photo_id };
        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client.delete_photo(Request::new(request)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::delete_photo_response::Result::Success(true)) => Ok(()),
            Some(shared::delete_photo_response::Result::Success(false)) => {
                Err(ClientError::ServerError("Delete failed".to_string()))
            }
            Some(shared::delete_photo_response::Result::Error(err)) => {
                Err(ClientError::ServerError(err))
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    /// Set primary photo for a recipe
    pub async fn set_primary_photo(&mut self, recipe_id: i64, photo_id: i64) -> ClientResult<()> {
        let request = SetPrimaryPhotoRequest {
            recipe_id,
            photo_id,
        };
        let timeout_duration = self.config.request_timeout();
        let response = match tokio::time::timeout(
            timeout_duration,
            self.client.set_primary_photo(Request::new(request)),
        )
        .await
        {
            Ok(Ok(response)) => response,
            Ok(Err(status)) => return Err(ClientError::GrpcError(status)),
            Err(_) => return Err(ClientError::Timeout),
        };

        match response.into_inner().result {
            Some(shared::set_primary_photo_response::Result::Success(true)) => {
                // Invalidate recipe cache
                let _ = self.cache.invalidate_recipe(recipe_id);
                Ok(())
            }
            Some(shared::set_primary_photo_response::Result::Success(false)) => {
                Err(ClientError::ServerError("Operation failed".to_string()))
            }
            Some(shared::set_primary_photo_response::Result::Error(err)) => {
                Err(ClientError::ServerError(err))
            }
            None => Err(ClientError::InvalidResponse),
        }
    }

    // ==================== Utility Methods ====================

    /// Check connection to server
    pub async fn check_connection(&mut self) -> ClientResult<bool> {
        // Try to list recipes with limit 0 as a health check
        match self.list_recipes(Some(0), None).await {
            Ok(_) => Ok(true),
            Err(ClientError::Timeout) => Ok(false),
            Err(ClientError::ConnectionError(_)) => Ok(false),
            Err(_) => Ok(true), // Server responded, even if with error
        }
    }

    /// Get cache statistics
    pub fn cache_stats(&self) -> crate::cache::CacheStats {
        self.cache.stats()
    }

    /// Clear all caches
    pub fn clear_cache(&self) -> Result<(), CacheError> {
        self.cache.clear_all()
    }

    /// Clean up expired cache entries
    pub fn cleanup_cache(&self) -> Result<(), CacheError> {
        self.cache.cleanup_expired()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_client_error_display() {
        let err = ClientError::NotFound;
        assert_eq!(err.to_string(), "Not found");

        let err = ClientError::ServerError("test error".to_string());
        assert_eq!(err.to_string(), "Server returned error: test error");
    }

    #[test]
    fn test_config_validation() {
        let config = ClientConfig::default();
        assert!(config.server.address.starts_with("http"));
        assert!(config.cache.enabled);
    }
}
