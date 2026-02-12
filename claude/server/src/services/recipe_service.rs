use rusqlite::params;
use std::sync::{Arc, Mutex};
use tokio_stream::StreamExt;
use tonic::{Request, Response, Status, Streaming};

use shared::recipe_service_server::RecipeService;
use shared::*;

use crate::calculator::FormCalculator;
use crate::database::{current_timestamp, Database};
use crate::photo::PhotoManager;
use crate::search::SearchEngine;
use crate::services::taxonomy_helpers;
use crate::shopping::ShoppingListGenerator;

/// Main gRPC service implementation for recipe management
#[derive(Clone)]
pub struct RecipeServiceImpl {
    database: Arc<Mutex<Database>>,
    form_calculator: Arc<FormCalculator>,
    search_engine: Arc<SearchEngine>,
    shopping_list_generator: Arc<ShoppingListGenerator>,
    photo_manager: Arc<PhotoManager>,
}

impl RecipeServiceImpl {
    pub fn new(
        database: Arc<Mutex<Database>>,
        photo_storage_path: String,
    ) -> Result<Self, Box<dyn std::error::Error>> {
        let photo_manager = PhotoManager::new(photo_storage_path)?;

        Ok(Self {
            database,
            form_calculator: Arc::new(FormCalculator::new()),
            search_engine: Arc::new(SearchEngine::new()),
            shopping_list_generator: Arc::new(ShoppingListGenerator::new()),
            photo_manager: Arc::new(photo_manager),
        })
    }
}

#[tonic::async_trait]
impl RecipeService for RecipeServiceImpl {
    // ==================== Recipe CRUD Operations ====================

    async fn create_recipe(
        &self,
        request: Request<Recipe>,
    ) -> Result<Response<CreateRecipeResponse>, Status> {
        let recipe = request.into_inner();

        // Validate recipe data
        if recipe.name.is_empty() {
            return Ok(Response::new(CreateRecipeResponse {
                result: Some(create_recipe_response::Result::Error(
                    "Recipe name is required".to_string(),
                )),
            }));
        }

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();
        let result = conn.execute(
            "INSERT INTO recipes (name, description, prep_time_minutes, bake_time_minutes,
                                  bake_temperature, servings, category, difficulty, original_form_id,
                                  yield_description, created_at, updated_at)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
            params![
                recipe.name,
                recipe.description,
                recipe.prep_time_minutes,
                recipe.bake_time_minutes,
                recipe.bake_temperature,
                recipe.servings,
                recipe.category,
                recipe.difficulty,
                recipe.original_form_id,
                recipe.yield_description,
                current_timestamp(),
                current_timestamp(),
            ],
        );

        match result {
            Ok(_) => {
                let recipe_id = conn.last_insert_rowid();

                // Insert tags (legacy table for backward compat)
                for tag in &recipe.tags {
                    if let Err(e) = conn.execute(
                        "INSERT INTO recipe_tags (recipe_id, tag) VALUES (?, ?)",
                        params![recipe_id, tag],
                    ) {
                        eprintln!("Warning: Failed to insert tag: {}", e);
                    }
                }

                // Insert taxonomy associations
                self.insert_recipe_taxonomies(conn, recipe_id, &recipe);

                // Insert ingredient sets
                for (set_order, ingredient_set) in recipe.ingredient_sets.iter().enumerate() {
                    if let Err(e) = self.insert_ingredient_set(
                        conn,
                        recipe_id,
                        ingredient_set,
                        set_order as i32,
                    ) {
                        return Ok(Response::new(CreateRecipeResponse {
                            result: Some(create_recipe_response::Result::Error(format!(
                                "Failed to insert ingredient set: {}",
                                e
                            ))),
                        }));
                    }
                }

                // Insert instructions
                for instruction in &recipe.instructions {
                    if let Err(e) = conn.execute(
                        "INSERT INTO instructions (recipe_id, step_number, description, duration_minutes)
                         VALUES (?, ?, ?, ?)",
                        params![
                            recipe_id,
                            instruction.step_number,
                            instruction.description,
                            instruction.duration_minutes,
                        ],
                    ) {
                        return Ok(Response::new(CreateRecipeResponse {
                            result: Some(create_recipe_response::Result::Error(
                                format!("Failed to insert instruction: {}", e),
                            )),
                        }));
                    }
                }

                if let Err(e) =
                    self.persist_recipe_import_data(conn, recipe_id, recipe.import_data.as_ref())
                {
                    return Ok(Response::new(CreateRecipeResponse {
                        result: Some(create_recipe_response::Result::Error(format!(
                            "Failed to persist recipe import data: {}",
                            e
                        ))),
                    }));
                }

                // Update FTS index
                if let Err(e) = self.search_engine.update_fts_index(
                    conn,
                    recipe_id,
                    &recipe.name,
                    recipe.description.as_deref(),
                    &recipe.tags,
                ) {
                    eprintln!("Warning: Failed to update FTS index: {}", e);
                }

                Ok(Response::new(CreateRecipeResponse {
                    result: Some(create_recipe_response::Result::Id(recipe_id)),
                }))
            }
            Err(e) => Ok(Response::new(CreateRecipeResponse {
                result: Some(create_recipe_response::Result::Error(format!(
                    "Database error: {}",
                    e
                ))),
            })),
        }
    }

    async fn get_recipe(
        &self,
        request: Request<GetRecipeRequest>,
    ) -> Result<Response<GetRecipeResponse>, Status> {
        let req = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        // Get recipe
        let recipe_result = self.fetch_recipe(conn, req.id);

        match recipe_result {
            Ok(recipe) => {
                // Get original form if specified
                let original_form = if let Some(form_id) = recipe.original_form_id {
                    self.fetch_baking_form(conn, form_id).ok()
                } else {
                    None
                };

                // Get photos
                let photos = self
                    .photo_manager
                    .get_recipe_photos(conn, req.id)
                    .unwrap_or_else(|_| Vec::new());

                Ok(Response::new(GetRecipeResponse {
                    result: Some(get_recipe_response::Result::Recipe(RecipeWithDetails {
                        recipe: Some(recipe),
                        original_form,
                        photos,
                    })),
                }))
            }
            Err(e) => Ok(Response::new(GetRecipeResponse {
                result: Some(get_recipe_response::Result::Error(e.to_string())),
            })),
        }
    }

    async fn list_recipes(
        &self,
        request: Request<ListRecipesRequest>,
    ) -> Result<Response<ListRecipesResponse>, Status> {
        let req = request.into_inner();
        let limit = req.limit.unwrap_or(100).min(1000) as i64;
        let offset = req.offset.unwrap_or(0) as i64;

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        // Get total count
        let total_count: i32 = conn
            .query_row("SELECT COUNT(*) FROM recipes", [], |row| row.get(0))
            .unwrap_or(0);

        // Get recipes
        let mut stmt = match conn.prepare(
            "SELECT id, name, category, difficulty, prep_time_minutes, bake_time_minutes,
                    servings, primary_photo_id
             FROM recipes
             ORDER BY name
             LIMIT ? OFFSET ?",
        ) {
            Ok(stmt) => stmt,
            Err(e) => {
                return Ok(Response::new(ListRecipesResponse {
                    result: Some(list_recipes_response::Result::Error(format!(
                        "Database error: {}",
                        e
                    ))),
                }));
            }
        };

        let recipes_result = stmt.query_map(params![limit, offset], |row| {
            let id: i64 = row.get(0)?;
            let name: String = row.get(1)?;
            let category: Option<String> = row.get(2)?;
            let difficulty: Option<String> = row.get(3)?;
            let prep_time: Option<i32> = row.get(4)?;
            let bake_time: Option<i32> = row.get(5)?;
            let servings: Option<i32> = row.get(6)?;
            let primary_photo_id: Option<i64> = row.get(7)?;

            // Calculate total time
            let total_time = match (prep_time, bake_time) {
                (Some(p), Some(b)) => Some(p + b),
                (Some(p), None) => Some(p),
                (None, Some(b)) => Some(b),
                (None, None) => None,
            };

            Ok(RecipeSummary {
                id,
                name,
                category,
                difficulty,
                tags: Vec::new(), // Will be populated separately
                total_time_minutes: total_time,
                servings,
                primary_photo_id,
                categories: Vec::new(),    // Will be populated separately
                taxonomy_tags: Vec::new(), // Will be populated separately
            })
        });

        match recipes_result {
            Ok(recipes) => {
                let mut recipe_list = Vec::new();
                for recipe_result in recipes {
                    match recipe_result {
                        Ok(mut recipe) => {
                            // Fetch tags (legacy)
                            recipe.tags = self.get_recipe_tags(conn, recipe.id).unwrap_or_default();

                            // Fetch taxonomy nodes
                            recipe.categories = taxonomy_helpers::get_recipe_taxonomy_nodes(
                                conn,
                                recipe.id,
                                Some("category"),
                            )
                            .unwrap_or_default();
                            recipe.taxonomy_tags = taxonomy_helpers::get_recipe_taxonomy_nodes(
                                conn,
                                recipe.id,
                                Some("tag"),
                            )
                            .unwrap_or_default();

                            // Backward compat: populate deprecated fields
                            if recipe.category.is_none() || recipe.category.as_deref() == Some("") {
                                if let Some(first_cat) = recipe.categories.first() {
                                    recipe.category = Some(first_cat.name.clone());
                                }
                            }
                            if recipe.tags.is_empty() && !recipe.taxonomy_tags.is_empty() {
                                recipe.tags = recipe
                                    .taxonomy_tags
                                    .iter()
                                    .map(|t| t.name.clone())
                                    .collect();
                            }

                            recipe_list.push(recipe);
                        }
                        Err(e) => {
                            eprintln!("Warning: Failed to fetch recipe: {}", e);
                        }
                    }
                }

                Ok(Response::new(ListRecipesResponse {
                    result: Some(list_recipes_response::Result::Recipes(RecipeList {
                        recipes: recipe_list,
                        total_count,
                    })),
                }))
            }
            Err(e) => Ok(Response::new(ListRecipesResponse {
                result: Some(list_recipes_response::Result::Error(format!(
                    "Database error: {}",
                    e
                ))),
            })),
        }
    }

    async fn update_recipe(
        &self,
        request: Request<Recipe>,
    ) -> Result<Response<UpdateRecipeResponse>, Status> {
        let recipe = request.into_inner();

        if recipe.id.is_none() {
            return Ok(Response::new(UpdateRecipeResponse {
                result: Some(update_recipe_response::Result::Error(
                    "Recipe ID is required for update".to_string(),
                )),
            }));
        }

        if recipe.name.is_empty() {
            return Ok(Response::new(UpdateRecipeResponse {
                result: Some(update_recipe_response::Result::Error(
                    "Recipe name is required".to_string(),
                )),
            }));
        }

        let recipe_id = recipe.id.unwrap();
        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        // Update recipe
        let result = conn.execute(
            "UPDATE recipes SET name = ?, description = ?, prep_time_minutes = ?,
                               bake_time_minutes = ?, bake_temperature = ?, servings = ?,
                               category = ?, difficulty = ?, original_form_id = ?,
                               yield_description = ?, updated_at = ?
             WHERE id = ?",
            params![
                recipe.name,
                recipe.description,
                recipe.prep_time_minutes,
                recipe.bake_time_minutes,
                recipe.bake_temperature,
                recipe.servings,
                recipe.category,
                recipe.difficulty,
                recipe.original_form_id,
                recipe.yield_description,
                current_timestamp(),
                recipe_id,
            ],
        );

        match result {
            Ok(rows_affected) => {
                if rows_affected == 0 {
                    return Ok(Response::new(UpdateRecipeResponse {
                        result: Some(update_recipe_response::Result::Error(
                            "Recipe not found".to_string(),
                        )),
                    }));
                }

                // Update tags (legacy table) - delete old and insert new
                if let Err(e) = conn.execute(
                    "DELETE FROM recipe_tags WHERE recipe_id = ?",
                    params![recipe_id],
                ) {
                    eprintln!("Warning: Failed to delete old tags: {}", e);
                }

                for tag in &recipe.tags {
                    if let Err(e) = conn.execute(
                        "INSERT INTO recipe_tags (recipe_id, tag) VALUES (?, ?)",
                        params![recipe_id, tag],
                    ) {
                        eprintln!("Warning: Failed to insert tag: {}", e);
                    }
                }

                // Update taxonomy associations - delete old and insert new
                if let Err(e) = conn.execute(
                    "DELETE FROM recipe_taxonomies WHERE recipe_id = ?",
                    params![recipe_id],
                ) {
                    eprintln!("Warning: Failed to delete old taxonomy associations: {}", e);
                }
                self.insert_recipe_taxonomies(conn, recipe_id, &recipe);

                // Update ingredient sets - delete old and insert new
                if let Err(e) = conn.execute(
                    "DELETE FROM ingredient_sets WHERE recipe_id = ?",
                    params![recipe_id],
                ) {
                    return Ok(Response::new(UpdateRecipeResponse {
                        result: Some(update_recipe_response::Result::Error(format!(
                            "Failed to delete old ingredient sets: {}",
                            e
                        ))),
                    }));
                }

                for (set_order, ingredient_set) in recipe.ingredient_sets.iter().enumerate() {
                    if let Err(e) = self.insert_ingredient_set(
                        conn,
                        recipe_id,
                        ingredient_set,
                        set_order as i32,
                    ) {
                        return Ok(Response::new(UpdateRecipeResponse {
                            result: Some(update_recipe_response::Result::Error(format!(
                                "Failed to insert ingredient set: {}",
                                e
                            ))),
                        }));
                    }
                }

                // Update instructions - delete old and insert new
                if let Err(e) = conn.execute(
                    "DELETE FROM instructions WHERE recipe_id = ?",
                    params![recipe_id],
                ) {
                    return Ok(Response::new(UpdateRecipeResponse {
                        result: Some(update_recipe_response::Result::Error(format!(
                            "Failed to delete old instructions: {}",
                            e
                        ))),
                    }));
                }

                for instruction in &recipe.instructions {
                    if let Err(e) = conn.execute(
                        "INSERT INTO instructions (recipe_id, step_number, description, duration_minutes)
                         VALUES (?, ?, ?, ?)",
                        params![
                            recipe_id,
                            instruction.step_number,
                            instruction.description,
                            instruction.duration_minutes,
                        ],
                    ) {
                        return Ok(Response::new(UpdateRecipeResponse {
                            result: Some(update_recipe_response::Result::Error(
                                format!("Failed to insert instruction: {}", e),
                            )),
                        }));
                    }
                }

                if recipe.import_data.is_some() {
                    if let Err(e) = self.persist_recipe_import_data(
                        conn,
                        recipe_id,
                        recipe.import_data.as_ref(),
                    ) {
                        return Ok(Response::new(UpdateRecipeResponse {
                            result: Some(update_recipe_response::Result::Error(format!(
                                "Failed to persist recipe import data: {}",
                                e
                            ))),
                        }));
                    }
                }

                // Update FTS index
                if let Err(e) = self.search_engine.update_fts_index(
                    conn,
                    recipe_id,
                    &recipe.name,
                    recipe.description.as_deref(),
                    &recipe.tags,
                ) {
                    eprintln!("Warning: Failed to update FTS index: {}", e);
                }

                Ok(Response::new(UpdateRecipeResponse {
                    result: Some(update_recipe_response::Result::Success(true)),
                }))
            }
            Err(e) => Ok(Response::new(UpdateRecipeResponse {
                result: Some(update_recipe_response::Result::Error(format!(
                    "Database error: {}",
                    e
                ))),
            })),
        }
    }

    async fn delete_recipe(
        &self,
        request: Request<DeleteRecipeRequest>,
    ) -> Result<Response<DeleteRecipeResponse>, Status> {
        let req = request.into_inner();

        let mut db = self.database.lock().unwrap();
        let conn = db.get_mut_connection();

        // Delete associated photos first
        let photo_ids: Vec<i64> = conn
            .prepare("SELECT id FROM recipe_photos WHERE recipe_id = ?")
            .and_then(|mut stmt| {
                stmt.query_map(params![req.id], |row| row.get(0))
                    .map(|rows| rows.filter_map(Result::ok).collect())
            })
            .unwrap_or_default();

        for photo_id in photo_ids {
            if let Err(e) = self.photo_manager.delete_photo(conn, photo_id) {
                eprintln!("Warning: Failed to delete photo {}: {}", photo_id, e);
            }
        }

        // Delete recipe (cascades to related tables)
        let result = conn.execute("DELETE FROM recipes WHERE id = ?", params![req.id]);

        match result {
            Ok(rows_affected) => {
                if rows_affected == 0 {
                    Ok(Response::new(DeleteRecipeResponse {
                        result: Some(delete_recipe_response::Result::Error(
                            "Recipe not found".to_string(),
                        )),
                    }))
                } else {
                    // Delete from FTS index
                    let _ = conn.execute(
                        "DELETE FROM recipes_fts WHERE recipe_id = ?",
                        params![req.id],
                    );

                    Ok(Response::new(DeleteRecipeResponse {
                        result: Some(delete_recipe_response::Result::Success(true)),
                    }))
                }
            }
            Err(e) => Ok(Response::new(DeleteRecipeResponse {
                result: Some(delete_recipe_response::Result::Error(format!(
                    "Database error: {}",
                    e
                ))),
            })),
        }
    }

    // ==================== Search ====================

    async fn search_recipes(
        &self,
        request: Request<SearchRequest>,
    ) -> Result<Response<SearchResponse>, Status> {
        let criteria = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        match self.search_engine.search(conn, &criteria) {
            Ok(results) => Ok(Response::new(SearchResponse {
                result: Some(search_response::Result::Results(SearchResults {
                    recipes: results.clone(),
                    total_count: results.len() as i32,
                })),
            })),
            Err(e) => Ok(Response::new(SearchResponse {
                result: Some(search_response::Result::Error(format!(
                    "Search failed: {}",
                    e
                ))),
            })),
        }
    }

    // ==================== Recipe Scaling ====================

    async fn scale_recipe(
        &self,
        request: Request<ScaleRecipeRequest>,
    ) -> Result<Response<ScaleRecipeResponse>, Status> {
        let req = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        // Fetch recipe
        let recipe = match self.fetch_recipe(conn, req.recipe_id) {
            Ok(r) => r,
            Err(e) => {
                return Ok(Response::new(ScaleRecipeResponse {
                    result: Some(scale_recipe_response::Result::Error(e.to_string())),
                }));
            }
        };

        // Get original form
        let original_form = if let Some(form_id) = recipe.original_form_id {
            match self.fetch_baking_form(conn, form_id) {
                Ok(form) => form,
                Err(e) => {
                    return Ok(Response::new(ScaleRecipeResponse {
                        result: Some(scale_recipe_response::Result::Error(format!(
                            "Failed to fetch original form: {}",
                            e
                        ))),
                    }));
                }
            }
        } else {
            return Ok(Response::new(ScaleRecipeResponse {
                result: Some(scale_recipe_response::Result::Error(
                    "Recipe does not have an original form specified".to_string(),
                )),
            }));
        };

        // Get target form
        let target_form = match self.fetch_baking_form(conn, req.target_form_id) {
            Ok(form) => form,
            Err(e) => {
                return Ok(Response::new(ScaleRecipeResponse {
                    result: Some(scale_recipe_response::Result::Error(format!(
                        "Failed to fetch target form: {}",
                        e
                    ))),
                }));
            }
        };

        // Calculate scaling factor
        let scaling_factor = if let Some(custom) = req.custom_scaling_factor {
            custom
        } else {
            self.form_calculator
                .calculate_scaling_factor(&original_form, &target_form)
        };

        // Scale ingredients
        let scaled_ingredient_sets = self
            .form_calculator
            .scale_ingredient_sets(&recipe.ingredient_sets, scaling_factor);

        // Calculate baking adjustments
        let baking_adjustments = self.form_calculator.calculate_baking_adjustments(
            &original_form,
            &target_form,
            recipe.bake_time_minutes,
            recipe.bake_temperature,
        );

        // Generate warnings
        let warnings = self
            .form_calculator
            .generate_scaling_warnings(scaling_factor, &scaled_ingredient_sets);

        Ok(Response::new(ScaleRecipeResponse {
            result: Some(scale_recipe_response::Result::ScaledRecipe(ScaledRecipe {
                original_recipe: Some(recipe),
                original_form: Some(original_form),
                target_form: Some(target_form),
                scaling_factor,
                scaled_ingredient_sets,
                baking_adjustments: Some(baking_adjustments),
                warnings,
            })),
        }))
    }

    // ==================== Shopping List ====================

    async fn generate_shopping_list(
        &self,
        request: Request<ShoppingListRequest>,
    ) -> Result<Response<ShoppingListResponse>, Status> {
        let req = request.into_inner();
        let list_name = req.list_name.unwrap_or_else(|| "Shopping List".to_string());

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        match self
            .shopping_list_generator
            .generate_list(conn, &list_name, &req.recipes)
        {
            Ok(shopping_list) => Ok(Response::new(ShoppingListResponse {
                result: Some(shopping_list_response::Result::ShoppingList(shopping_list)),
            })),
            Err(e) => Ok(Response::new(ShoppingListResponse {
                result: Some(shopping_list_response::Result::Error(format!(
                    "Failed to generate shopping list: {}",
                    e
                ))),
            })),
        }
    }

    // ==================== Master Ingredients ====================

    async fn get_master_ingredient(
        &self,
        request: Request<GetMasterIngredientRequest>,
    ) -> Result<Response<GetMasterIngredientResponse>, Status> {
        let req = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        match self.fetch_master_ingredient(conn, req.id) {
            Ok(ingredient) => Ok(Response::new(GetMasterIngredientResponse {
                result: Some(get_master_ingredient_response::Result::Ingredient(
                    ingredient,
                )),
            })),
            Err(e) => Ok(Response::new(GetMasterIngredientResponse {
                result: Some(get_master_ingredient_response::Result::Error(e.to_string())),
            })),
        }
    }

    async fn list_master_ingredients(
        &self,
        request: Request<ListMasterIngredientsRequest>,
    ) -> Result<Response<ListMasterIngredientsResponse>, Status> {
        let req = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        let mut query = String::from(
            "SELECT id, name, category, density_g_ml, protein_content, fat_content,
                    moisture_content, gluten_level
             FROM master_ingredients mi WHERE 1=1",
        );

        let mut params_vec: Vec<Box<dyn rusqlite::ToSql>> = Vec::new();

        if let Some(ref category) = req.category {
            query.push_str(" AND mi.category = ?");
            params_vec.push(Box::new(category.clone()));
        }

        if let Some(ref search_query) = req.search_query {
            query.push_str(" AND mi.name LIKE ?");
            params_vec.push(Box::new(format!("%{}%", search_query)));
        }

        if !req.taxonomy_ids.is_empty() {
            let expanded_ids = taxonomy_helpers::expand_taxonomy_ids(conn, &req.taxonomy_ids)
                .unwrap_or_else(|_| req.taxonomy_ids.clone());
            if !expanded_ids.is_empty() {
                let placeholders: Vec<String> =
                    expanded_ids.iter().map(|_| "?".to_string()).collect();
                query.push_str(&format!(
                    " AND mi.id IN (
                        SELECT it.master_ingredient_id
                        FROM ingredient_taxonomies it
                        WHERE it.taxonomy_id IN ({})
                    )",
                    placeholders.join(",")
                ));
                for taxonomy_id in expanded_ids {
                    params_vec.push(Box::new(taxonomy_id));
                }
            }
        }

        query.push_str(" ORDER BY name");

        let mut stmt = match conn.prepare(&query) {
            Ok(s) => s,
            Err(e) => {
                return Ok(Response::new(ListMasterIngredientsResponse {
                    result: Some(list_master_ingredients_response::Result::Error(format!(
                        "Database error: {}",
                        e
                    ))),
                }));
            }
        };

        let param_refs: Vec<&dyn rusqlite::ToSql> = params_vec.iter().map(|p| p.as_ref()).collect();

        let ingredients_result = stmt.query_map(param_refs.as_slice(), |row| {
            let id: i64 = row.get(0)?;
            let name: String = row.get(1)?;
            let category: Option<String> = row.get(2)?;
            let density_g_ml: Option<f64> = row.get(3)?;
            let protein_content: Option<f64> = row.get(4)?;
            let fat_content: Option<f64> = row.get(5)?;
            let moisture_content: Option<f64> = row.get(6)?;
            let gluten_level: Option<String> = row.get(7)?;

            Ok((
                id,
                name,
                category,
                density_g_ml,
                protein_content,
                fat_content,
                moisture_content,
                gluten_level,
            ))
        });

        match ingredients_result {
            Ok(rows) => {
                let mut ingredients = Vec::new();
                for row_result in rows {
                    match row_result {
                        Ok((
                            id,
                            name,
                            category,
                            density_g_ml,
                            protein_content,
                            fat_content,
                            moisture_content,
                            gluten_level,
                        )) => {
                            // Fetch common units
                            let common_units = self
                                .get_ingredient_common_units(conn, id)
                                .unwrap_or_default();

                            // Fetch substitutions
                            let substitutions = self
                                .get_ingredient_substitutions(conn, id)
                                .unwrap_or_default();

                            // Fetch ingredient taxonomy nodes
                            let ingredient_taxonomies =
                                taxonomy_helpers::get_master_ingredient_taxonomy_nodes(
                                    conn,
                                    id,
                                    Some("ingredient"),
                                )
                                .unwrap_or_default();

                            // Backward compat: populate deprecated category field.
                            let mut effective_category = category;
                            if (effective_category.is_none()
                                || effective_category.as_deref() == Some(""))
                                && !ingredient_taxonomies.is_empty()
                            {
                                effective_category = Some(ingredient_taxonomies[0].name.clone());
                            }

                            ingredients.push(MasterIngredient {
                                id: Some(id),
                                name,
                                category: effective_category,
                                density_g_ml,
                                protein_content,
                                fat_content,
                                moisture_content,
                                gluten_level,
                                common_units,
                                substitutions,
                                ingredient_taxonomies,
                            });
                        }
                        Err(e) => {
                            eprintln!("Warning: Failed to fetch ingredient: {}", e);
                        }
                    }
                }

                Ok(Response::new(ListMasterIngredientsResponse {
                    result: Some(list_master_ingredients_response::Result::Ingredients(
                        MasterIngredientList {
                            ingredients: ingredients.clone(),
                            total_count: ingredients.len() as i32,
                        },
                    )),
                }))
            }
            Err(e) => Ok(Response::new(ListMasterIngredientsResponse {
                result: Some(list_master_ingredients_response::Result::Error(format!(
                    "Database error: {}",
                    e
                ))),
            })),
        }
    }

    async fn create_master_ingredient(
        &self,
        request: Request<MasterIngredient>,
    ) -> Result<Response<CreateMasterIngredientResponse>, Status> {
        let ingredient = request.into_inner();

        if ingredient.name.is_empty() {
            return Ok(Response::new(CreateMasterIngredientResponse {
                result: Some(create_master_ingredient_response::Result::Error(
                    "Ingredient name is required".to_string(),
                )),
            }));
        }

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();
        let category_value = ingredient.category.clone().or_else(|| {
            ingredient
                .ingredient_taxonomies
                .first()
                .map(|t| t.name.clone())
        });

        let result = conn.execute(
            "INSERT INTO master_ingredients (name, category, density_g_ml, protein_content,
                                            fat_content, moisture_content, gluten_level)
             VALUES (?, ?, ?, ?, ?, ?, ?)",
            params![
                ingredient.name,
                category_value,
                ingredient.density_g_ml,
                ingredient.protein_content,
                ingredient.fat_content,
                ingredient.moisture_content,
                ingredient.gluten_level,
            ],
        );

        match result {
            Ok(_) => {
                let ingredient_id = conn.last_insert_rowid();

                // Insert common units
                for unit in &ingredient.common_units {
                    if let Err(e) = conn.execute(
                        "INSERT INTO master_ingredient_units (master_ingredient_id, unit) VALUES (?, ?)",
                        params![ingredient_id, unit],
                    ) {
                        eprintln!("Warning: Failed to insert common unit: {}", e);
                    }
                }

                // Insert substitutions
                for sub in &ingredient.substitutions {
                    if let Err(e) = conn.execute(
                        "INSERT INTO ingredient_substitutions (master_ingredient_id, substitute_name, ratio, notes)
                         VALUES (?, ?, ?, ?)",
                        params![ingredient_id, sub.ingredient_name, sub.ratio, sub.notes],
                    ) {
                        eprintln!("Warning: Failed to insert substitution: {}", e);
                    }
                }

                self.insert_master_ingredient_taxonomies(conn, ingredient_id, &ingredient);

                Ok(Response::new(CreateMasterIngredientResponse {
                    result: Some(create_master_ingredient_response::Result::Id(ingredient_id)),
                }))
            }
            Err(e) => Ok(Response::new(CreateMasterIngredientResponse {
                result: Some(create_master_ingredient_response::Result::Error(format!(
                    "Database error: {}",
                    e
                ))),
            })),
        }
    }

    async fn update_master_ingredient(
        &self,
        request: Request<MasterIngredient>,
    ) -> Result<Response<UpdateMasterIngredientResponse>, Status> {
        let ingredient = request.into_inner();

        if ingredient.id.is_none() {
            return Ok(Response::new(UpdateMasterIngredientResponse {
                result: Some(update_master_ingredient_response::Result::Error(
                    "Ingredient ID is required for update".to_string(),
                )),
            }));
        }

        if ingredient.name.is_empty() {
            return Ok(Response::new(UpdateMasterIngredientResponse {
                result: Some(update_master_ingredient_response::Result::Error(
                    "Ingredient name is required".to_string(),
                )),
            }));
        }

        let ingredient_id = ingredient.id.unwrap();
        let db = self.database.lock().unwrap();
        let conn = db.get_connection();
        let category_value = ingredient.category.clone().or_else(|| {
            ingredient
                .ingredient_taxonomies
                .first()
                .map(|t| t.name.clone())
        });

        let result = conn.execute(
            "UPDATE master_ingredients SET name = ?, category = ?, density_g_ml = ?,
                                          protein_content = ?, fat_content = ?,
                                          moisture_content = ?, gluten_level = ?
             WHERE id = ?",
            params![
                ingredient.name,
                category_value,
                ingredient.density_g_ml,
                ingredient.protein_content,
                ingredient.fat_content,
                ingredient.moisture_content,
                ingredient.gluten_level,
                ingredient_id,
            ],
        );

        match result {
            Ok(rows_affected) => {
                if rows_affected == 0 {
                    return Ok(Response::new(UpdateMasterIngredientResponse {
                        result: Some(update_master_ingredient_response::Result::Error(
                            "Ingredient not found".to_string(),
                        )),
                    }));
                }

                // Update common units - delete and re-insert
                if let Err(e) = conn.execute(
                    "DELETE FROM master_ingredient_units WHERE master_ingredient_id = ?",
                    params![ingredient_id],
                ) {
                    eprintln!("Warning: Failed to delete old common units: {}", e);
                }

                for unit in &ingredient.common_units {
                    if let Err(e) = conn.execute(
                        "INSERT INTO master_ingredient_units (master_ingredient_id, unit) VALUES (?, ?)",
                        params![ingredient_id, unit],
                    ) {
                        eprintln!("Warning: Failed to insert common unit: {}", e);
                    }
                }

                // Update substitutions - delete and re-insert
                if let Err(e) = conn.execute(
                    "DELETE FROM ingredient_substitutions WHERE master_ingredient_id = ?",
                    params![ingredient_id],
                ) {
                    eprintln!("Warning: Failed to delete old substitutions: {}", e);
                }

                for sub in &ingredient.substitutions {
                    if let Err(e) = conn.execute(
                        "INSERT INTO ingredient_substitutions (master_ingredient_id, substitute_name, ratio, notes)
                         VALUES (?, ?, ?, ?)",
                        params![ingredient_id, sub.ingredient_name, sub.ratio, sub.notes],
                    ) {
                        eprintln!("Warning: Failed to insert substitution: {}", e);
                    }
                }

                // Update ingredient taxonomy associations - delete old and insert new.
                if let Err(e) = conn.execute(
                    "DELETE FROM ingredient_taxonomies WHERE master_ingredient_id = ?",
                    params![ingredient_id],
                ) {
                    eprintln!("Warning: Failed to delete old ingredient taxonomies: {}", e);
                }
                self.insert_master_ingredient_taxonomies(conn, ingredient_id, &ingredient);

                Ok(Response::new(UpdateMasterIngredientResponse {
                    result: Some(update_master_ingredient_response::Result::Success(true)),
                }))
            }
            Err(e) => Ok(Response::new(UpdateMasterIngredientResponse {
                result: Some(update_master_ingredient_response::Result::Error(format!(
                    "Database error: {}",
                    e
                ))),
            })),
        }
    }

    // ==================== Baking Forms ====================

    async fn get_baking_form(
        &self,
        request: Request<GetBakingFormRequest>,
    ) -> Result<Response<GetBakingFormResponse>, Status> {
        let req = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        match self.fetch_baking_form(conn, req.id) {
            Ok(form) => Ok(Response::new(GetBakingFormResponse {
                result: Some(get_baking_form_response::Result::Form(form)),
            })),
            Err(e) => Ok(Response::new(GetBakingFormResponse {
                result: Some(get_baking_form_response::Result::Error(e.to_string())),
            })),
        }
    }

    async fn list_baking_forms(
        &self,
        request: Request<ListBakingFormsRequest>,
    ) -> Result<Response<ListBakingFormsResponse>, Status> {
        let req = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        let mut query = String::from(
            "SELECT id, name, shape, volume_ml, surface_area_cm2, diameter_cm, length_cm,
                    width_cm, height_cm, is_standard
             FROM baking_forms",
        );

        if let Some(true) = req.standard_only {
            query.push_str(" WHERE is_standard = 1");
        }

        query.push_str(" ORDER BY name");

        let mut stmt = match conn.prepare(&query) {
            Ok(s) => s,
            Err(e) => {
                return Ok(Response::new(ListBakingFormsResponse {
                    result: Some(list_baking_forms_response::Result::Error(format!(
                        "Database error: {}",
                        e
                    ))),
                }));
            }
        };

        let forms_result = stmt.query_map([], |row| {
            Ok(BakingForm {
                id: Some(row.get(0)?),
                name: row.get(1)?,
                shape: row.get(2)?,
                volume_ml: row.get(3)?,
                surface_area_cm2: row.get(4)?,
                diameter_cm: row.get(5)?,
                length_cm: row.get(6)?,
                width_cm: row.get(7)?,
                height_cm: row.get(8)?,
                is_standard: row.get::<_, i32>(9)? == 1,
            })
        });

        match forms_result {
            Ok(forms) => {
                let form_list: Vec<BakingForm> = forms.filter_map(Result::ok).collect();
                Ok(Response::new(ListBakingFormsResponse {
                    result: Some(list_baking_forms_response::Result::Forms(BakingFormList {
                        forms: form_list.clone(),
                        total_count: form_list.len() as i32,
                    })),
                }))
            }
            Err(e) => Ok(Response::new(ListBakingFormsResponse {
                result: Some(list_baking_forms_response::Result::Error(format!(
                    "Database error: {}",
                    e
                ))),
            })),
        }
    }

    async fn create_baking_form(
        &self,
        request: Request<BakingForm>,
    ) -> Result<Response<CreateBakingFormResponse>, Status> {
        let form = request.into_inner();

        if form.name.is_empty() {
            return Ok(Response::new(CreateBakingFormResponse {
                result: Some(create_baking_form_response::Result::Error(
                    "Form name is required".to_string(),
                )),
            }));
        }

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        let result = conn.execute(
            "INSERT INTO baking_forms (name, shape, volume_ml, surface_area_cm2, diameter_cm,
                                       length_cm, width_cm, height_cm, is_standard)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
            params![
                form.name,
                form.shape,
                form.volume_ml,
                form.surface_area_cm2,
                form.diameter_cm,
                form.length_cm,
                form.width_cm,
                form.height_cm,
                form.is_standard as i32,
            ],
        );

        match result {
            Ok(_) => {
                let form_id = conn.last_insert_rowid();
                Ok(Response::new(CreateBakingFormResponse {
                    result: Some(create_baking_form_response::Result::Id(form_id)),
                }))
            }
            Err(e) => Ok(Response::new(CreateBakingFormResponse {
                result: Some(create_baking_form_response::Result::Error(format!(
                    "Database error: {}",
                    e
                ))),
            })),
        }
    }

    // ==================== Measurement Units ====================

    async fn list_measurement_units(
        &self,
        request: Request<ListMeasurementUnitsRequest>,
    ) -> Result<Response<ListMeasurementUnitsResponse>, Status> {
        let req = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        let mut query = String::from(
            "SELECT id, name, abbreviation, physical_entity, to_base_factor, description, is_base_unit
             FROM measurement_units",
        );

        let mut params_vec: Vec<Box<dyn rusqlite::ToSql>> = Vec::new();

        if let Some(entity) = req.physical_entity {
            if entity != 0 {
                let entity_str = physical_entity_to_string(entity);
                query.push_str(" WHERE physical_entity = ?");
                params_vec.push(Box::new(entity_str));
            }
        }

        query.push_str(" ORDER BY physical_entity, name");

        let mut stmt = match conn.prepare(&query) {
            Ok(s) => s,
            Err(e) => {
                return Ok(Response::new(ListMeasurementUnitsResponse {
                    result: Some(list_measurement_units_response::Result::Error(format!(
                        "Database error: {}",
                        e
                    ))),
                }));
            }
        };

        let param_refs: Vec<&dyn rusqlite::ToSql> = params_vec.iter().map(|p| p.as_ref()).collect();

        let units_result =
            stmt.query_map(param_refs.as_slice(), |row| row_to_measurement_unit(row));

        match units_result {
            Ok(rows) => {
                let units: Vec<MeasurementUnit> = rows.filter_map(|r| r.ok()).collect();
                Ok(Response::new(ListMeasurementUnitsResponse {
                    result: Some(list_measurement_units_response::Result::Units(
                        MeasurementUnitList {
                            total_count: units.len() as i32,
                            units,
                        },
                    )),
                }))
            }
            Err(e) => Ok(Response::new(ListMeasurementUnitsResponse {
                result: Some(list_measurement_units_response::Result::Error(format!(
                    "Database error: {}",
                    e
                ))),
            })),
        }
    }

    async fn get_measurement_unit(
        &self,
        request: Request<GetMeasurementUnitRequest>,
    ) -> Result<Response<GetMeasurementUnitResponse>, Status> {
        let req = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        match fetch_measurement_unit(conn, req.id) {
            Ok(unit) => Ok(Response::new(GetMeasurementUnitResponse {
                result: Some(get_measurement_unit_response::Result::Unit(unit)),
            })),
            Err(e) => Ok(Response::new(GetMeasurementUnitResponse {
                result: Some(get_measurement_unit_response::Result::Error(e.to_string())),
            })),
        }
    }

    async fn create_measurement_unit(
        &self,
        request: Request<MeasurementUnit>,
    ) -> Result<Response<CreateMeasurementUnitResponse>, Status> {
        let unit = request.into_inner();

        if unit.name.is_empty() || unit.abbreviation.is_empty() {
            return Ok(Response::new(CreateMeasurementUnitResponse {
                result: Some(create_measurement_unit_response::Result::Error(
                    "Name and abbreviation are required".to_string(),
                )),
            }));
        }

        if unit.to_base_factor <= 0.0 {
            return Ok(Response::new(CreateMeasurementUnitResponse {
                result: Some(create_measurement_unit_response::Result::Error(
                    "to_base_factor must be positive".to_string(),
                )),
            }));
        }

        let entity_str = physical_entity_to_string(unit.physical_entity);

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        let result = conn.execute(
            "INSERT INTO measurement_units (name, abbreviation, physical_entity, to_base_factor, description, is_base_unit)
             VALUES (?, ?, ?, ?, ?, ?)",
            params![
                unit.name,
                unit.abbreviation,
                entity_str,
                unit.to_base_factor,
                unit.description,
                unit.is_base_unit as i32,
            ],
        );

        match result {
            Ok(_) => {
                let id = conn.last_insert_rowid();
                Ok(Response::new(CreateMeasurementUnitResponse {
                    result: Some(create_measurement_unit_response::Result::Id(id)),
                }))
            }
            Err(e) => Ok(Response::new(CreateMeasurementUnitResponse {
                result: Some(create_measurement_unit_response::Result::Error(format!(
                    "Database error: {}",
                    e
                ))),
            })),
        }
    }

    async fn update_measurement_unit(
        &self,
        request: Request<MeasurementUnit>,
    ) -> Result<Response<UpdateMeasurementUnitResponse>, Status> {
        let unit = request.into_inner();

        if unit.id.is_none() {
            return Ok(Response::new(UpdateMeasurementUnitResponse {
                result: Some(update_measurement_unit_response::Result::Error(
                    "Unit ID is required for update".to_string(),
                )),
            }));
        }

        if unit.name.is_empty() || unit.abbreviation.is_empty() {
            return Ok(Response::new(UpdateMeasurementUnitResponse {
                result: Some(update_measurement_unit_response::Result::Error(
                    "Name and abbreviation are required".to_string(),
                )),
            }));
        }

        let unit_id = unit.id.unwrap();
        let entity_str = physical_entity_to_string(unit.physical_entity);

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        let result = conn.execute(
            "UPDATE measurement_units SET name = ?, abbreviation = ?, physical_entity = ?,
                    to_base_factor = ?, description = ?, is_base_unit = ?
             WHERE id = ?",
            params![
                unit.name,
                unit.abbreviation,
                entity_str,
                unit.to_base_factor,
                unit.description,
                unit.is_base_unit as i32,
                unit_id,
            ],
        );

        match result {
            Ok(rows) => {
                if rows == 0 {
                    return Ok(Response::new(UpdateMeasurementUnitResponse {
                        result: Some(update_measurement_unit_response::Result::Error(
                            "Measurement unit not found".to_string(),
                        )),
                    }));
                }

                // Sync the ingredients.unit text field for affected rows
                let _ = conn.execute(
                    "UPDATE ingredients SET unit = ? WHERE unit_id = ?",
                    params![unit.abbreviation, unit_id],
                );

                Ok(Response::new(UpdateMeasurementUnitResponse {
                    result: Some(update_measurement_unit_response::Result::Success(true)),
                }))
            }
            Err(e) => Ok(Response::new(UpdateMeasurementUnitResponse {
                result: Some(update_measurement_unit_response::Result::Error(format!(
                    "Database error: {}",
                    e
                ))),
            })),
        }
    }

    async fn delete_measurement_unit(
        &self,
        request: Request<DeleteMeasurementUnitRequest>,
    ) -> Result<Response<DeleteMeasurementUnitResponse>, Status> {
        let req = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        // Check if unit is in use
        let in_use: i32 = conn
            .query_row(
                "SELECT COUNT(*) FROM ingredients WHERE unit_id = ?",
                params![req.id],
                |row| row.get(0),
            )
            .unwrap_or(0);

        if in_use > 0 {
            return Ok(Response::new(DeleteMeasurementUnitResponse {
                result: Some(delete_measurement_unit_response::Result::Error(format!(
                    "Cannot delete: unit is used by {} ingredient(s)",
                    in_use
                ))),
            }));
        }

        let result = conn.execute(
            "DELETE FROM measurement_units WHERE id = ?",
            params![req.id],
        );

        match result {
            Ok(rows) => {
                if rows == 0 {
                    Ok(Response::new(DeleteMeasurementUnitResponse {
                        result: Some(delete_measurement_unit_response::Result::Error(
                            "Measurement unit not found".to_string(),
                        )),
                    }))
                } else {
                    Ok(Response::new(DeleteMeasurementUnitResponse {
                        result: Some(delete_measurement_unit_response::Result::Success(true)),
                    }))
                }
            }
            Err(e) => Ok(Response::new(DeleteMeasurementUnitResponse {
                result: Some(delete_measurement_unit_response::Result::Error(format!(
                    "Database error: {}",
                    e
                ))),
            })),
        }
    }

    async fn convert_unit(
        &self,
        request: Request<ConvertUnitRequest>,
    ) -> Result<Response<ConvertUnitResponse>, Status> {
        let req = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        let from_unit = match fetch_measurement_unit(conn, req.from_unit_id) {
            Ok(u) => u,
            Err(e) => {
                return Ok(Response::new(ConvertUnitResponse {
                    result: Some(convert_unit_response::Result::Error(format!(
                        "Source unit not found: {}",
                        e
                    ))),
                }));
            }
        };

        let to_unit = match fetch_measurement_unit(conn, req.to_unit_id) {
            Ok(u) => u,
            Err(e) => {
                return Ok(Response::new(ConvertUnitResponse {
                    result: Some(convert_unit_response::Result::Error(format!(
                        "Target unit not found: {}",
                        e
                    ))),
                }));
            }
        };

        if from_unit.physical_entity != to_unit.physical_entity {
            return Ok(Response::new(ConvertUnitResponse {
                result: Some(convert_unit_response::Result::Error(
                    "Cannot convert between different physical entities".to_string(),
                )),
            }));
        }

        let converted = crate::calculator::UnitConverter::convert(
            req.amount,
            from_unit.to_base_factor,
            to_unit.to_base_factor,
        );

        Ok(Response::new(ConvertUnitResponse {
            result: Some(convert_unit_response::Result::Conversion(
                ConvertUnitResult {
                    converted_amount: converted,
                    from_unit: Some(from_unit),
                    to_unit: Some(to_unit),
                },
            )),
        }))
    }

    // ==================== Photo Management ====================

    async fn upload_photo(
        &self,
        request: Request<Streaming<PhotoUploadChunk>>,
    ) -> Result<Response<PhotoUploadResponse>, Status> {
        let mut stream = request.into_inner();

        // Collect all chunks
        let mut recipe_id: Option<i64> = None;
        let mut original_filename: Option<String> = None;
        let mut description: Option<String> = None;
        let mut chunks: Vec<Vec<u8>> = Vec::new();

        while let Some(chunk_result) = stream.next().await {
            match chunk_result {
                Ok(chunk) => {
                    if recipe_id.is_none() {
                        recipe_id = Some(chunk.recipe_id);
                        original_filename = Some(chunk.original_filename.clone());
                        description = chunk.description.clone();
                    }
                    chunks.push(chunk.chunk_data);
                }
                Err(e) => {
                    return Err(Status::invalid_argument(format!(
                        "Failed to receive chunk: {}",
                        e
                    )));
                }
            }
        }

        // Validate we received data
        let recipe_id = recipe_id.ok_or_else(|| Status::invalid_argument("No data received"))?;
        let original_filename =
            original_filename.ok_or_else(|| Status::invalid_argument("No filename received"))?;

        // Combine chunks
        let image_data: Vec<u8> = chunks.into_iter().flatten().collect();

        if image_data.is_empty() {
            return Err(Status::invalid_argument("Empty image data"));
        }

        // Upload photo
        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        match self.photo_manager.upload_photo(
            conn,
            recipe_id,
            &image_data,
            &original_filename,
            description.as_deref(),
        ) {
            Ok(photo) => Ok(Response::new(PhotoUploadResponse {
                result: Some(photo_upload_response::Result::Photo(photo)),
            })),
            Err(e) => Ok(Response::new(PhotoUploadResponse {
                result: Some(photo_upload_response::Result::Error(format!("{}", e))),
            })),
        }
    }

    type GetPhotoStream = tokio_stream::wrappers::ReceiverStream<Result<PhotoChunk, Status>>;

    async fn get_photo(
        &self,
        request: Request<GetPhotoRequest>,
    ) -> Result<Response<Self::GetPhotoStream>, Status> {
        let req = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        // Fetch photo data
        let photo_data = match self
            .photo_manager
            .get_photo(conn, req.photo_id, req.thumbnail)
        {
            Ok(data) => data,
            Err(e) => {
                return Err(Status::not_found(format!("Photo not found: {}", e)));
            }
        };

        // Create streaming response
        let (tx, rx) = tokio::sync::mpsc::channel(4);

        tokio::spawn(async move {
            const CHUNK_SIZE: usize = 64 * 1024; // 64KB chunks
            let total_chunks = (photo_data.len() + CHUNK_SIZE - 1) / CHUNK_SIZE;

            for (index, chunk) in photo_data.chunks(CHUNK_SIZE).enumerate() {
                let is_final = index == total_chunks - 1;
                let photo_chunk = PhotoChunk {
                    chunk_data: chunk.to_vec(),
                    chunk_index: index as i32,
                    is_final_chunk: is_final,
                };

                if tx.send(Ok(photo_chunk)).await.is_err() {
                    break;
                }
            }
        });

        Ok(Response::new(tokio_stream::wrappers::ReceiverStream::new(
            rx,
        )))
    }

    async fn delete_photo(
        &self,
        request: Request<DeletePhotoRequest>,
    ) -> Result<Response<DeletePhotoResponse>, Status> {
        let req = request.into_inner();

        let mut db = self.database.lock().unwrap();
        let conn = db.get_mut_connection();

        match self.photo_manager.delete_photo(conn, req.photo_id) {
            Ok(_) => Ok(Response::new(DeletePhotoResponse {
                result: Some(delete_photo_response::Result::Success(true)),
            })),
            Err(e) => Ok(Response::new(DeletePhotoResponse {
                result: Some(delete_photo_response::Result::Error(format!("{}", e))),
            })),
        }
    }

    async fn set_primary_photo(
        &self,
        request: Request<SetPrimaryPhotoRequest>,
    ) -> Result<Response<SetPrimaryPhotoResponse>, Status> {
        let req = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        match self
            .photo_manager
            .set_primary_photo(conn, req.recipe_id, req.photo_id)
        {
            Ok(_) => Ok(Response::new(SetPrimaryPhotoResponse {
                result: Some(set_primary_photo_response::Result::Success(true)),
            })),
            Err(e) => Ok(Response::new(SetPrimaryPhotoResponse {
                result: Some(set_primary_photo_response::Result::Error(format!("{}", e))),
            })),
        }
    }

    // ==================== Taxonomy Management ====================

    async fn list_taxonomies(
        &self,
        request: Request<ListTaxonomiesRequest>,
    ) -> Result<Response<ListTaxonomiesResponse>, Status> {
        let req = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        let result = if req.include_tree {
            taxonomy_helpers::build_taxonomy_tree(conn, req.taxonomy_type, req.include_counts)
        } else {
            taxonomy_helpers::list_taxonomy_nodes(conn, req.taxonomy_type, req.parent_id)
        };

        match result {
            Ok(nodes) => {
                let total = nodes.len() as i32;
                Ok(Response::new(ListTaxonomiesResponse {
                    result: Some(list_taxonomies_response::Result::Taxonomies(
                        TaxonomyNodeList {
                            nodes,
                            total_count: total,
                        },
                    )),
                }))
            }
            Err(e) => Ok(Response::new(ListTaxonomiesResponse {
                result: Some(list_taxonomies_response::Result::Error(format!(
                    "Failed to list taxonomies: {}",
                    e
                ))),
            })),
        }
    }

    async fn get_taxonomy(
        &self,
        request: Request<GetTaxonomyRequest>,
    ) -> Result<Response<GetTaxonomyResponse>, Status> {
        let req = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        match taxonomy_helpers::get_taxonomy_node(conn, req.id) {
            Ok(node) => Ok(Response::new(GetTaxonomyResponse {
                result: Some(get_taxonomy_response::Result::Taxonomy(node)),
            })),
            Err(e) => Ok(Response::new(GetTaxonomyResponse {
                result: Some(get_taxonomy_response::Result::Error(format!(
                    "Taxonomy node not found: {}",
                    e
                ))),
            })),
        }
    }

    async fn create_taxonomy(
        &self,
        request: Request<CreateTaxonomyRequest>,
    ) -> Result<Response<CreateTaxonomyResponse>, Status> {
        let req = request.into_inner();

        let taxonomy = match req.taxonomy {
            Some(t) => t,
            None => {
                return Ok(Response::new(CreateTaxonomyResponse {
                    result: Some(create_taxonomy_response::Result::Error(
                        "Taxonomy node is required".to_string(),
                    )),
                }));
            }
        };

        if taxonomy.name.is_empty() {
            return Ok(Response::new(CreateTaxonomyResponse {
                result: Some(create_taxonomy_response::Result::Error(
                    "Taxonomy name is required".to_string(),
                )),
            }));
        }

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        match taxonomy_helpers::create_taxonomy_node(conn, &taxonomy) {
            Ok(id) => Ok(Response::new(CreateTaxonomyResponse {
                result: Some(create_taxonomy_response::Result::Id(id)),
            })),
            Err(e) => Ok(Response::new(CreateTaxonomyResponse {
                result: Some(create_taxonomy_response::Result::Error(format!(
                    "Failed to create taxonomy: {}",
                    e
                ))),
            })),
        }
    }

    async fn update_taxonomy(
        &self,
        request: Request<UpdateTaxonomyRequest>,
    ) -> Result<Response<UpdateTaxonomyResponse>, Status> {
        let req = request.into_inner();

        let taxonomy = match req.taxonomy {
            Some(t) => t,
            None => {
                return Ok(Response::new(UpdateTaxonomyResponse {
                    result: Some(update_taxonomy_response::Result::Error(
                        "Taxonomy node is required".to_string(),
                    )),
                }));
            }
        };

        if taxonomy.id.is_none() {
            return Ok(Response::new(UpdateTaxonomyResponse {
                result: Some(update_taxonomy_response::Result::Error(
                    "Taxonomy ID is required for update".to_string(),
                )),
            }));
        }

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        match taxonomy_helpers::update_taxonomy_node(conn, &taxonomy) {
            Ok(success) => Ok(Response::new(UpdateTaxonomyResponse {
                result: Some(update_taxonomy_response::Result::Success(success)),
            })),
            Err(e) => Ok(Response::new(UpdateTaxonomyResponse {
                result: Some(update_taxonomy_response::Result::Error(format!(
                    "Failed to update taxonomy: {}",
                    e
                ))),
            })),
        }
    }

    async fn delete_taxonomy(
        &self,
        request: Request<DeleteTaxonomyRequest>,
    ) -> Result<Response<DeleteTaxonomyResponse>, Status> {
        let req = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        match taxonomy_helpers::delete_taxonomy_node(conn, req.id, req.strategy) {
            Ok(()) => Ok(Response::new(DeleteTaxonomyResponse {
                result: Some(delete_taxonomy_response::Result::Success(true)),
            })),
            Err(e) => Ok(Response::new(DeleteTaxonomyResponse {
                result: Some(delete_taxonomy_response::Result::Error(format!(
                    "Failed to delete taxonomy: {}",
                    e
                ))),
            })),
        }
    }

    async fn move_taxonomy(
        &self,
        request: Request<MoveTaxonomyRequest>,
    ) -> Result<Response<MoveTaxonomyResponse>, Status> {
        let req = request.into_inner();

        let db = self.database.lock().unwrap();
        let conn = db.get_connection();

        match taxonomy_helpers::move_taxonomy_node(
            conn,
            req.id,
            req.new_parent_id,
            req.new_sort_order,
        ) {
            Ok(()) => Ok(Response::new(MoveTaxonomyResponse {
                result: Some(move_taxonomy_response::Result::Success(true)),
            })),
            Err(e) => Ok(Response::new(MoveTaxonomyResponse {
                result: Some(move_taxonomy_response::Result::Error(format!(
                    "Failed to move taxonomy: {}",
                    e
                ))),
            })),
        }
    }
}

// ==================== Helper Methods ====================

impl RecipeServiceImpl {
    fn fetch_recipe(
        &self,
        conn: &rusqlite::Connection,
        recipe_id: i64,
    ) -> Result<Recipe, rusqlite::Error> {
        let mut stmt = conn.prepare(
            "SELECT id, name, description, prep_time_minutes, bake_time_minutes, bake_temperature,
                    servings, category, difficulty, original_form_id, yield_description,
                    primary_photo_id, created_at, updated_at, import_metadata_json
             FROM recipes WHERE id = ?",
        )?;

        let recipe = stmt.query_row(params![recipe_id], |row| {
            let import_metadata_json: Option<String> = row.get(14)?;
            Ok(Recipe {
                id: Some(row.get(0)?),
                name: row.get(1)?,
                description: row.get(2)?,
                prep_time_minutes: row.get(3)?,
                bake_time_minutes: row.get(4)?,
                bake_temperature: row.get(5)?,
                servings: row.get(6)?,
                category: row.get(7)?,
                difficulty: row.get(8)?,
                tags: Vec::new(), // Will be populated separately
                original_form_id: row.get(9)?,
                yield_description: row.get(10)?,
                ingredient_sets: Vec::new(), // Will be populated separately
                instructions: Vec::new(),    // Will be populated separately
                photo_ids: Vec::new(),       // Will be populated separately
                primary_photo_id: row.get(11)?,
                created_at: row.get(12)?,
                updated_at: row.get(13)?,
                categories: Vec::new(),    // Will be populated separately
                taxonomy_tags: Vec::new(), // Will be populated separately
                import_data: import_metadata_json.map(|metadata_json| RecipeImportData {
                    metadata_json: Some(metadata_json),
                    original_media: Vec::new(),
                }),
            })
        })?;

        // Populate tags, ingredient sets, instructions, and photo IDs
        self.populate_recipe_details(conn, recipe)
    }

    fn populate_recipe_details(
        &self,
        conn: &rusqlite::Connection,
        mut recipe: Recipe,
    ) -> Result<Recipe, rusqlite::Error> {
        let recipe_id = recipe.id.unwrap();

        // Fetch tags (legacy)
        recipe.tags = self.get_recipe_tags(conn, recipe_id)?;

        // Fetch taxonomy nodes (categories and tags)
        recipe.categories =
            taxonomy_helpers::get_recipe_taxonomy_nodes(conn, recipe_id, Some("category"))
                .unwrap_or_default();
        recipe.taxonomy_tags =
            taxonomy_helpers::get_recipe_taxonomy_nodes(conn, recipe_id, Some("tag"))
                .unwrap_or_default();

        // Backward compat: populate deprecated category field from first taxonomy category
        if recipe.category.is_none() || recipe.category.as_deref() == Some("") {
            if let Some(first_cat) = recipe.categories.first() {
                recipe.category = Some(first_cat.name.clone());
            }
        }

        // Backward compat: populate deprecated tags from taxonomy tags if legacy tags are empty
        if recipe.tags.is_empty() && !recipe.taxonomy_tags.is_empty() {
            recipe.tags = recipe
                .taxonomy_tags
                .iter()
                .map(|t| t.name.clone())
                .collect();
        }

        // Fetch ingredient sets
        recipe.ingredient_sets = self.get_ingredient_sets(conn, recipe_id)?;

        // Fetch instructions
        recipe.instructions = self.get_instructions(conn, recipe_id)?;

        // Fetch photo IDs
        let mut stmt =
            conn.prepare("SELECT id FROM recipe_photos WHERE recipe_id = ? ORDER BY order_index")?;
        recipe.photo_ids = stmt
            .query_map(params![recipe_id], |row| row.get(0))?
            .filter_map(Result::ok)
            .collect();

        let original_media = self.get_recipe_original_media(conn, recipe_id)?;
        if !original_media.is_empty() {
            if let Some(import_data) = recipe.import_data.as_mut() {
                import_data.original_media = original_media;
            } else {
                recipe.import_data = Some(RecipeImportData {
                    metadata_json: None,
                    original_media,
                });
            }
        }

        Ok(recipe)
    }

    fn persist_recipe_import_data(
        &self,
        conn: &rusqlite::Connection,
        recipe_id: i64,
        import_data: Option<&RecipeImportData>,
    ) -> Result<(), rusqlite::Error> {
        let Some(import_data) = import_data else {
            return Ok(());
        };

        conn.execute(
            "UPDATE recipes SET import_metadata_json = ? WHERE id = ?",
            params![import_data.metadata_json, recipe_id],
        )?;

        conn.execute(
            "DELETE FROM recipe_original_media WHERE recipe_id = ?",
            params![recipe_id],
        )?;

        for media in &import_data.original_media {
            let media_type = media.media_type.trim();
            if media_type.is_empty() {
                continue;
            }
            let created_at = media.created_at.clone().unwrap_or_else(current_timestamp);
            conn.execute(
                "INSERT INTO recipe_original_media
                 (recipe_id, media_type, source_path, source_url, source_title, description, imported_photo_id, created_at)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
                params![
                    recipe_id,
                    media_type,
                    media.source_path,
                    media.source_url,
                    media.source_title,
                    media.description,
                    media.imported_photo_id,
                    created_at,
                ],
            )?;
        }

        Ok(())
    }

    fn get_recipe_original_media(
        &self,
        conn: &rusqlite::Connection,
        recipe_id: i64,
    ) -> Result<Vec<OriginalMediaReference>, rusqlite::Error> {
        let mut stmt = conn.prepare(
            "SELECT id, media_type, source_path, source_url, source_title, description, imported_photo_id, created_at
             FROM recipe_original_media
             WHERE recipe_id = ?
             ORDER BY id",
        )?;

        let rows: Result<Vec<OriginalMediaReference>, _> = stmt
            .query_map(params![recipe_id], |row| {
                Ok(OriginalMediaReference {
                    id: row.get(0)?,
                    media_type: row.get(1)?,
                    source_path: row.get(2)?,
                    source_url: row.get(3)?,
                    source_title: row.get(4)?,
                    description: row.get(5)?,
                    imported_photo_id: row.get(6)?,
                    created_at: row.get(7)?,
                })
            })?
            .collect();
        rows
    }

    fn get_recipe_tags(
        &self,
        conn: &rusqlite::Connection,
        recipe_id: i64,
    ) -> Result<Vec<String>, rusqlite::Error> {
        let mut stmt =
            conn.prepare("SELECT tag FROM recipe_tags WHERE recipe_id = ? ORDER BY tag")?;
        let tags: Result<Vec<String>, _> = stmt
            .query_map(params![recipe_id], |row| row.get(0))?
            .collect();
        tags
    }

    fn get_ingredient_sets(
        &self,
        conn: &rusqlite::Connection,
        recipe_id: i64,
    ) -> Result<Vec<IngredientSet>, rusqlite::Error> {
        let mut stmt = conn.prepare(
            "SELECT id, name FROM ingredient_sets WHERE recipe_id = ? ORDER BY set_order",
        )?;

        let sets = stmt.query_map(params![recipe_id], |row| {
            let set_id: i64 = row.get(0)?;
            let name: Option<String> = row.get(1)?;
            Ok((set_id, name))
        })?;

        let mut ingredient_sets = Vec::new();
        for set_result in sets {
            let (set_id, name) = set_result?;
            let ingredients = self.get_ingredients(conn, set_id)?;

            ingredient_sets.push(IngredientSet {
                id: Some(set_id),
                name,
                ingredients,
            });
        }

        Ok(ingredient_sets)
    }

    fn get_ingredients(
        &self,
        conn: &rusqlite::Connection,
        set_id: i64,
    ) -> Result<Vec<Ingredient>, rusqlite::Error> {
        let mut stmt = conn.prepare(
            "SELECT id, master_ingredient_id, name, quantity, unit, notes, is_sub_recipe, sub_recipe_id, unit_id
             FROM ingredients WHERE set_id = ? ORDER BY ingredient_order"
        )?;

        let raw: Vec<(
            i64,
            Option<i64>,
            String,
            f64,
            String,
            Option<String>,
            i32,
            Option<i64>,
            Option<i64>,
        )> = stmt
            .query_map(params![set_id], |row| {
                Ok((
                    row.get(0)?,
                    row.get(1)?,
                    row.get(2)?,
                    row.get(3)?,
                    row.get(4)?,
                    row.get(5)?,
                    row.get(6)?,
                    row.get(7)?,
                    row.get(8)?,
                ))
            })?
            .filter_map(|r| r.ok())
            .collect();

        let mut ingredients = Vec::new();
        for (id, master_id, name, quantity, unit, notes, is_sub, sub_recipe_id, unit_id) in raw {
            let is_sub_recipe = is_sub == 1;

            // Resolve measurement unit if unit_id is present
            let measurement_unit = if let Some(uid) = unit_id {
                fetch_measurement_unit(conn, uid).ok()
            } else {
                None
            };

            // Resolve sub-recipe name and servings
            let (sub_recipe_name, sub_recipe_servings) = if is_sub_recipe {
                if let Some(sr_id) = sub_recipe_id {
                    let result: Result<(String, Option<i32>), _> = conn.query_row(
                        "SELECT name, servings FROM recipes WHERE id = ?",
                        params![sr_id],
                        |row| Ok((row.get(0)?, row.get(1)?)),
                    );
                    match result {
                        Ok((n, s)) => (Some(n), s),
                        Err(_) => (None, None),
                    }
                } else {
                    (None, None)
                }
            } else {
                (None, None)
            };

            ingredients.push(Ingredient {
                id: Some(id),
                master_ingredient_id: master_id,
                name,
                quantity,
                unit,
                notes,
                is_sub_recipe: Some(is_sub_recipe),
                sub_recipe_id,
                unit_id,
                measurement_unit,
                sub_recipe_name,
                sub_recipe_servings,
            });
        }

        Ok(ingredients)
    }

    fn get_instructions(
        &self,
        conn: &rusqlite::Connection,
        recipe_id: i64,
    ) -> Result<Vec<Instruction>, rusqlite::Error> {
        let mut stmt = conn.prepare(
            "SELECT id, step_number, description, duration_minutes
             FROM instructions WHERE recipe_id = ? ORDER BY step_number",
        )?;

        let instructions: Result<Vec<Instruction>, _> = stmt
            .query_map(params![recipe_id], |row| {
                Ok(Instruction {
                    id: Some(row.get(0)?),
                    step_number: row.get(1)?,
                    description: row.get(2)?,
                    duration_minutes: row.get(3)?,
                })
            })?
            .collect();
        instructions
    }

    /// Insert taxonomy associations for a recipe from its categories and taxonomy_tags fields.
    /// Falls back to legacy category/tags fields if new fields are empty.
    fn insert_recipe_taxonomies(
        &self,
        conn: &rusqlite::Connection,
        recipe_id: i64,
        recipe: &Recipe,
    ) {
        // Insert category associations
        if !recipe.categories.is_empty() {
            for cat in &recipe.categories {
                if let Some(cat_id) = cat.id {
                    if let Err(e) = conn.execute(
                        "INSERT OR IGNORE INTO recipe_taxonomies (recipe_id, taxonomy_id) VALUES (?, ?)",
                        params![recipe_id, cat_id],
                    ) {
                        eprintln!("Warning: Failed to insert category taxonomy: {}", e);
                    }
                }
            }
        } else if let Some(ref category) = recipe.category {
            if !category.is_empty() {
                // Backward compat: resolve string category to taxonomy ID
                if let Ok(id) =
                    taxonomy_helpers::find_or_create_taxonomy(conn, "category", category)
                {
                    let _ = conn.execute(
                        "INSERT OR IGNORE INTO recipe_taxonomies (recipe_id, taxonomy_id) VALUES (?, ?)",
                        params![recipe_id, id],
                    );
                }
            }
        }

        // Insert tag associations
        if !recipe.taxonomy_tags.is_empty() {
            for tag in &recipe.taxonomy_tags {
                if let Some(tag_id) = tag.id {
                    if let Err(e) = conn.execute(
                        "INSERT OR IGNORE INTO recipe_taxonomies (recipe_id, taxonomy_id) VALUES (?, ?)",
                        params![recipe_id, tag_id],
                    ) {
                        eprintln!("Warning: Failed to insert tag taxonomy: {}", e);
                    }
                }
            }
        } else if !recipe.tags.is_empty() {
            // Backward compat: resolve string tags to taxonomy IDs
            for tag in &recipe.tags {
                if let Ok(id) = taxonomy_helpers::find_or_create_taxonomy(conn, "tag", tag) {
                    let _ = conn.execute(
                        "INSERT OR IGNORE INTO recipe_taxonomies (recipe_id, taxonomy_id) VALUES (?, ?)",
                        params![recipe_id, id],
                    );
                }
            }
        }
    }

    /// Insert taxonomy associations for a master ingredient from ingredient_taxonomies.
    /// Falls back to legacy category field if taxonomy nodes are not provided.
    fn insert_master_ingredient_taxonomies(
        &self,
        conn: &rusqlite::Connection,
        ingredient_id: i64,
        ingredient: &MasterIngredient,
    ) {
        if !ingredient.ingredient_taxonomies.is_empty() {
            for taxonomy in &ingredient.ingredient_taxonomies {
                let taxonomy_id = if let Some(id) = taxonomy.id {
                    Some(id)
                } else if !taxonomy.name.is_empty() {
                    taxonomy_helpers::find_or_create_taxonomy(conn, "ingredient", &taxonomy.name)
                        .ok()
                } else {
                    None
                };

                if let Some(tax_id) = taxonomy_id {
                    if let Err(e) = conn.execute(
                        "INSERT OR IGNORE INTO ingredient_taxonomies (master_ingredient_id, taxonomy_id) VALUES (?, ?)",
                        params![ingredient_id, tax_id],
                    ) {
                        eprintln!("Warning: Failed to insert ingredient taxonomy: {}", e);
                    }
                }
            }
        } else if let Some(ref category) = ingredient.category {
            if !category.is_empty() {
                // Backward compat: resolve string category to ingredient taxonomy ID.
                if let Ok(id) =
                    taxonomy_helpers::find_or_create_taxonomy(conn, "ingredient", category)
                {
                    let _ = conn.execute(
                        "INSERT OR IGNORE INTO ingredient_taxonomies (master_ingredient_id, taxonomy_id) VALUES (?, ?)",
                        params![ingredient_id, id],
                    );
                }
            }
        }
    }

    fn insert_ingredient_set(
        &self,
        conn: &rusqlite::Connection,
        recipe_id: i64,
        ingredient_set: &IngredientSet,
        set_order: i32,
    ) -> Result<(), rusqlite::Error> {
        conn.execute(
            "INSERT INTO ingredient_sets (recipe_id, name, set_order) VALUES (?, ?, ?)",
            params![recipe_id, ingredient_set.name, set_order],
        )?;

        let set_id = conn.last_insert_rowid();

        for (ingredient_order, ingredient) in ingredient_set.ingredients.iter().enumerate() {
            // If unit_id is provided, use it directly. Otherwise try to resolve from abbreviation.
            let unit_id = if ingredient.unit_id.is_some() {
                ingredient.unit_id
            } else {
                let resolved: Option<i64> = conn
                    .query_row(
                        "SELECT id FROM measurement_units WHERE abbreviation = ?",
                        params![ingredient.unit],
                        |row| row.get(0),
                    )
                    .ok();
                resolved
            };

            conn.execute(
                "INSERT INTO ingredients (set_id, master_ingredient_id, name, quantity, unit, unit_id,
                                         notes, is_sub_recipe, sub_recipe_id, ingredient_order)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
                params![
                    set_id,
                    ingredient.master_ingredient_id,
                    ingredient.name,
                    ingredient.quantity,
                    ingredient.unit,
                    unit_id,
                    ingredient.notes,
                    ingredient.is_sub_recipe.unwrap_or(false) as i32,
                    ingredient.sub_recipe_id,
                    ingredient_order as i32,
                ],
            )?;
        }

        Ok(())
    }

    fn fetch_baking_form(
        &self,
        conn: &rusqlite::Connection,
        form_id: i64,
    ) -> Result<BakingForm, rusqlite::Error> {
        let mut stmt = conn.prepare(
            "SELECT id, name, shape, volume_ml, surface_area_cm2, diameter_cm, length_cm,
                    width_cm, height_cm, is_standard
             FROM baking_forms WHERE id = ?",
        )?;

        stmt.query_row(params![form_id], |row| {
            Ok(BakingForm {
                id: Some(row.get(0)?),
                name: row.get(1)?,
                shape: row.get(2)?,
                volume_ml: row.get(3)?,
                surface_area_cm2: row.get(4)?,
                diameter_cm: row.get(5)?,
                length_cm: row.get(6)?,
                width_cm: row.get(7)?,
                height_cm: row.get(8)?,
                is_standard: row.get::<_, i32>(9)? == 1,
            })
        })
    }

    fn fetch_master_ingredient(
        &self,
        conn: &rusqlite::Connection,
        ingredient_id: i64,
    ) -> Result<MasterIngredient, rusqlite::Error> {
        let mut stmt = conn.prepare(
            "SELECT id, name, category, density_g_ml, protein_content, fat_content,
                    moisture_content, gluten_level
             FROM master_ingredients WHERE id = ?",
        )?;

        let (
            id,
            name,
            category,
            density_g_ml,
            protein_content,
            fat_content,
            moisture_content,
            gluten_level,
        ) = stmt.query_row(params![ingredient_id], |row| {
            Ok((
                row.get::<_, i64>(0)?,
                row.get::<_, String>(1)?,
                row.get::<_, Option<String>>(2)?,
                row.get::<_, Option<f64>>(3)?,
                row.get::<_, Option<f64>>(4)?,
                row.get::<_, Option<f64>>(5)?,
                row.get::<_, Option<f64>>(6)?,
                row.get::<_, Option<String>>(7)?,
            ))
        })?;

        let common_units = self.get_ingredient_common_units(conn, id)?;
        let substitutions = self.get_ingredient_substitutions(conn, id)?;
        let ingredient_taxonomies =
            taxonomy_helpers::get_master_ingredient_taxonomy_nodes(conn, id, Some("ingredient"))
                .unwrap_or_default();
        let mut effective_category = category;
        if (effective_category.is_none() || effective_category.as_deref() == Some(""))
            && !ingredient_taxonomies.is_empty()
        {
            effective_category = Some(ingredient_taxonomies[0].name.clone());
        }

        Ok(MasterIngredient {
            id: Some(id),
            name,
            category: effective_category,
            density_g_ml,
            protein_content,
            fat_content,
            moisture_content,
            gluten_level,
            common_units,
            substitutions,
            ingredient_taxonomies,
        })
    }

    fn get_ingredient_common_units(
        &self,
        conn: &rusqlite::Connection,
        ingredient_id: i64,
    ) -> Result<Vec<String>, rusqlite::Error> {
        let mut stmt = conn.prepare(
            "SELECT unit FROM master_ingredient_units WHERE master_ingredient_id = ? ORDER BY unit",
        )?;

        let units: Result<Vec<String>, _> = stmt
            .query_map(params![ingredient_id], |row| row.get(0))?
            .collect();
        units
    }

    fn get_ingredient_substitutions(
        &self,
        conn: &rusqlite::Connection,
        ingredient_id: i64,
    ) -> Result<Vec<Substitution>, rusqlite::Error> {
        let mut stmt = conn.prepare(
            "SELECT substitute_name, ratio, notes FROM ingredient_substitutions
             WHERE master_ingredient_id = ? ORDER BY substitute_name",
        )?;

        let substitutions: Result<Vec<Substitution>, _> = stmt
            .query_map(params![ingredient_id], |row| {
                Ok(Substitution {
                    ingredient_name: row.get(0)?,
                    ratio: row.get(1)?,
                    notes: row.get(2)?,
                })
            })?
            .collect();
        substitutions
    }
}

// ==================== Measurement Unit Helpers ====================

fn fetch_measurement_unit(
    conn: &rusqlite::Connection,
    id: i64,
) -> Result<MeasurementUnit, rusqlite::Error> {
    let mut stmt = conn.prepare(
        "SELECT id, name, abbreviation, physical_entity, to_base_factor, description, is_base_unit
         FROM measurement_units WHERE id = ?",
    )?;
    stmt.query_row(params![id], |row| row_to_measurement_unit(row))
}

fn row_to_measurement_unit(row: &rusqlite::Row) -> Result<MeasurementUnit, rusqlite::Error> {
    let entity_str: String = row.get(3)?;
    let physical_entity = string_to_physical_entity(&entity_str);

    Ok(MeasurementUnit {
        id: Some(row.get(0)?),
        name: row.get(1)?,
        abbreviation: row.get(2)?,
        physical_entity,
        to_base_factor: row.get(4)?,
        description: row.get(5)?,
        is_base_unit: row.get::<_, i32>(6)? == 1,
    })
}

fn physical_entity_to_string(entity: i32) -> String {
    match entity {
        1 => "weight".to_string(),
        2 => "volume".to_string(),
        3 => "count".to_string(),
        4 => "length".to_string(),
        5 => "temperature".to_string(),
        _ => "count".to_string(),
    }
}

fn string_to_physical_entity(s: &str) -> i32 {
    match s {
        "weight" => 1,
        "volume" => 2,
        "count" => 3,
        "length" => 4,
        "temperature" => 5,
        _ => 0,
    }
}
