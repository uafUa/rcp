//! UI Logic and State Management
//!
//! Provides state management and event handling for the Slint UI,
//! integrating with the gRPC client and cache manager.

use std::sync::Arc;
use tokio::sync::RwLock;

use client::{ClientError, ClientResult, RecipeClient};
use shared::{
    BakingForm, ConsolidatedIngredient, IngredientSet, Instruction, MasterIngredient, Recipe,
    RecipeSummary, SearchRequest, ShoppingListRecipeItem, ShoppingListRequest,
};

// Import the Slint-generated types
slint::include_modules!();

/// Application state manager
pub struct AppState {
    /// gRPC client (wrapped in Arc<RwLock> for async access)
    pub client: Arc<RwLock<RecipeClient>>,

    /// UI handle (weak reference to avoid circular dependency)
    ui_handle: slint::Weak<AppWindow>,

    /// Currently selected recipe ID
    selected_recipe_id: Option<i64>,

    /// Currently selected form index for scaling
    selected_form_index: Option<usize>,

    /// All loaded baking forms
    baking_forms: Vec<BakingForm>,
}

impl AppState {
    /// Create a new application state
    pub fn new(client: RecipeClient, ui_handle: slint::Weak<AppWindow>) -> Self {
        Self {
            client: Arc::new(RwLock::new(client)),
            ui_handle,
            selected_recipe_id: None,
            selected_form_index: None,
            baking_forms: Vec::new(),
        }
    }

    /// Set status message in UI
    fn set_status(&self, message: &str, status_type: &str) {
        if let Some(ui) = self.ui_handle.upgrade() {
            ui.set_status_message(message.into());
            ui.set_status_type(status_type.into());

            // Clear message after 3 seconds
            let ui_weak = self.ui_handle.clone();
            tokio::spawn(async move {
                tokio::time::sleep(tokio::time::Duration::from_secs(3)).await;
                if let Some(ui) = ui_weak.upgrade() {
                    ui.set_status_message("".into());
                }
            });
        }
    }

    /// Set loading state
    fn set_loading(&self, loading: bool) {
        if let Some(ui) = self.ui_handle.upgrade() {
            ui.set_loading(loading);
        }
    }

    /// Load and display recipes
    pub async fn refresh_recipes(&mut self) -> ClientResult<()> {
        self.set_loading(true);

        let mut client = self.client.write().await;
        match client.list_recipes(None, None).await {
            Ok((summaries, total)) => {
                let recipe_data: Vec<RecipeSummaryData> = summaries
                    .iter()
                    .map(|r| self.recipe_summary_to_data(r))
                    .collect();

                if let Some(ui) = self.ui_handle.upgrade() {
                    let model = std::rc::Rc::new(slint::VecModel::from(recipe_data));
                    ui.set_recipes(model.into());
                    ui.set_total_recipes(total as i32);
                }

                self.set_loading(false);
                self.set_status(&format!("Loaded {} recipes", total), "success");
                Ok(())
            }
            Err(e) => {
                self.set_loading(false);
                self.set_status(&format!("Error loading recipes: {}", e), "error");
                Err(e)
            }
        }
    }

    /// Search recipes
    pub async fn search_recipes(&mut self, query: String) -> ClientResult<()> {
        if query.is_empty() {
            return self.refresh_recipes().await;
        }

        self.set_loading(true);

        let search_request = SearchRequest {
            text_query: Some(query.clone()),
            categories: vec![],
            difficulty_levels: vec![],
            tags: vec![],
            ingredients: vec![],
            max_prep_time: None,
            max_bake_time: None,
            min_servings: None,
            max_servings: None,
            category_ids: vec![],
            tag_ids: vec![],
        };

        let mut client = self.client.write().await;
        match client.search_recipes(search_request).await {
            Ok(results) => {
                let recipe_data: Vec<RecipeSummaryData> = results
                    .recipes
                    .iter()
                    .filter_map(|r| r.recipe.as_ref())
                    .map(|r| self.recipe_summary_to_data(r))
                    .collect();

                let count = recipe_data.len();

                if let Some(ui) = self.ui_handle.upgrade() {
                    let model = std::rc::Rc::new(slint::VecModel::from(recipe_data));
                    ui.set_recipes(model.into());
                    ui.set_total_recipes(count as i32);
                }

                self.set_loading(false);
                self.set_status(&format!("Found {} recipes", count), "info");
                Ok(())
            }
            Err(e) => {
                self.set_loading(false);
                self.set_status(&format!("Search error: {}", e), "error");
                Err(e)
            }
        }
    }

    /// Filter recipes
    pub async fn filter_recipes(&mut self, filter_type: String, value: String) -> ClientResult<()> {
        if value == "All" {
            return self.refresh_recipes().await;
        }

        self.set_loading(true);

        let search_request = if filter_type == "category" {
            SearchRequest {
                text_query: None,
                categories: vec![value.clone()],
                difficulty_levels: vec![],
                tags: vec![],
                ingredients: vec![],
                max_prep_time: None,
                max_bake_time: None,
                min_servings: None,
                max_servings: None,
                category_ids: vec![],
                tag_ids: vec![],
            }
        } else if filter_type == "difficulty" {
            SearchRequest {
                text_query: None,
                categories: vec![],
                difficulty_levels: vec![value.clone()],
                tags: vec![],
                ingredients: vec![],
                max_prep_time: None,
                max_bake_time: None,
                min_servings: None,
                max_servings: None,
                category_ids: vec![],
                tag_ids: vec![],
            }
        } else {
            return self.refresh_recipes().await;
        };

        let mut client = self.client.write().await;
        match client.search_recipes(search_request).await {
            Ok(results) => {
                let recipe_data: Vec<RecipeSummaryData> = results
                    .recipes
                    .iter()
                    .filter_map(|r| r.recipe.as_ref())
                    .map(|r| self.recipe_summary_to_data(r))
                    .collect();

                let count = recipe_data.len();

                if let Some(ui) = self.ui_handle.upgrade() {
                    let model = std::rc::Rc::new(slint::VecModel::from(recipe_data));
                    ui.set_recipes(model.into());
                    ui.set_total_recipes(count as i32);
                }

                self.set_loading(false);
                self.set_status(&format!("Found {} recipes", count), "info");
                Ok(())
            }
            Err(e) => {
                self.set_loading(false);
                self.set_status(&format!("Filter error: {}", e), "error");
                Err(e)
            }
        }
    }

    /// Load and display recipe details
    pub async fn select_recipe(&mut self, recipe_id: i64) -> ClientResult<()> {
        self.set_loading(true);
        self.selected_recipe_id = Some(recipe_id);

        let mut client = self.client.write().await;
        match client.get_recipe(recipe_id).await {
            Ok(details) => {
                if let Some(recipe) = details.recipe {
                    let recipe_data =
                        self.recipe_to_detail_data(&recipe, details.original_form.as_ref());
                    let ingredient_sets = self.ingredient_sets_to_data(&recipe.ingredient_sets);
                    let instructions = self.instructions_to_data(&recipe.instructions);

                    if let Some(ui) = self.ui_handle.upgrade() {
                        ui.set_current_recipe(recipe_data);

                        let sets_model = std::rc::Rc::new(slint::VecModel::from(ingredient_sets));
                        ui.set_current_ingredient_sets(sets_model.into());

                        let instr_model = std::rc::Rc::new(slint::VecModel::from(instructions));
                        ui.set_current_instructions(instr_model.into());
                    }

                    self.set_loading(false);
                    self.set_status(&format!("Loaded recipe: {}", recipe.name), "success");
                    Ok(())
                } else {
                    self.set_loading(false);
                    self.set_status("Recipe not found", "error");
                    Err(ClientError::NotFound)
                }
            }
            Err(e) => {
                self.set_loading(false);
                self.set_status(&format!("Error loading recipe: {}", e), "error");
                Err(e)
            }
        }
    }

    /// Load master ingredients
    pub async fn refresh_ingredients(&mut self) -> ClientResult<()> {
        self.set_loading(true);

        let mut client = self.client.write().await;
        match client.list_master_ingredients(None, None).await {
            Ok(ingredients) => {
                let ingredient_data: Vec<MasterIngredientData> = ingredients
                    .iter()
                    .map(|i| self.master_ingredient_to_data(i))
                    .collect();

                let total = ingredients.len();

                if let Some(ui) = self.ui_handle.upgrade() {
                    let model = std::rc::Rc::new(slint::VecModel::from(ingredient_data));
                    ui.set_master_ingredients(model.into());
                    ui.set_total_ingredients(total as i32);
                }

                self.set_loading(false);
                self.set_status(&format!("Loaded {} ingredients", total), "success");
                Ok(())
            }
            Err(e) => {
                self.set_loading(false);
                self.set_status(&format!("Error loading ingredients: {}", e), "error");
                Err(e)
            }
        }
    }

    /// Search ingredients
    pub async fn search_ingredients(&mut self, query: String) -> ClientResult<()> {
        if query.is_empty() {
            return self.refresh_ingredients().await;
        }

        self.set_loading(true);

        let mut client = self.client.write().await;
        match client
            .list_master_ingredients(None, Some(query.clone()))
            .await
        {
            Ok(ingredients) => {
                let ingredient_data: Vec<MasterIngredientData> = ingredients
                    .iter()
                    .map(|i| self.master_ingredient_to_data(i))
                    .collect();

                let total = ingredients.len();

                if let Some(ui) = self.ui_handle.upgrade() {
                    let model = std::rc::Rc::new(slint::VecModel::from(ingredient_data));
                    ui.set_master_ingredients(model.into());
                    ui.set_total_ingredients(total as i32);
                }

                self.set_loading(false);
                self.set_status(&format!("Found {} ingredients", total), "success");
                Ok(())
            }
            Err(e) => {
                self.set_loading(false);
                self.set_status(&format!("Search error: {}", e), "error");
                Err(e)
            }
        }
    }

    /// Filter ingredients by category
    pub async fn filter_ingredients(&mut self, category: String) -> ClientResult<()> {
        if category == "All" {
            return self.refresh_ingredients().await;
        }

        self.set_loading(true);

        let mut client = self.client.write().await;
        match client
            .list_master_ingredients(Some(category.clone()), None)
            .await
        {
            Ok(ingredients) => {
                let ingredient_data: Vec<MasterIngredientData> = ingredients
                    .iter()
                    .map(|i| self.master_ingredient_to_data(i))
                    .collect();

                let total = ingredients.len();

                if let Some(ui) = self.ui_handle.upgrade() {
                    let model = std::rc::Rc::new(slint::VecModel::from(ingredient_data));
                    ui.set_master_ingredients(model.into());
                    ui.set_total_ingredients(total as i32);
                }

                self.set_loading(false);
                self.set_status(&format!("Found {} ingredients", total), "success");
                Ok(())
            }
            Err(e) => {
                self.set_loading(false);
                self.set_status(&format!("Filter error: {}", e), "error");
                Err(e)
            }
        }
    }

    /// Load baking forms
    pub async fn refresh_forms(&mut self) -> ClientResult<()> {
        self.set_loading(true);

        let mut client = self.client.write().await;
        match client.list_baking_forms(None).await {
            Ok(forms) => {
                self.baking_forms = forms.clone();

                let form_data: Vec<BakingFormData> =
                    forms.iter().map(|f| self.baking_form_to_data(f)).collect();

                if let Some(ui) = self.ui_handle.upgrade() {
                    let model = std::rc::Rc::new(slint::VecModel::from(form_data));
                    ui.set_baking_forms(model.into());
                }

                self.set_loading(false);
                Ok(())
            }
            Err(e) => {
                self.set_loading(false);
                self.set_status(&format!("Error loading forms: {}", e), "error");
                Err(e)
            }
        }
    }

    /// Select form for scaling
    pub fn select_form_for_scaling(&mut self, index: usize) {
        self.selected_form_index = Some(index);
    }

    /// Calculate recipe scaling
    pub async fn calculate_scaling(&mut self) -> ClientResult<()> {
        let recipe_id = match self.selected_recipe_id {
            Some(id) => id,
            None => {
                self.set_status("No recipe selected", "error");
                return Err(ClientError::InvalidResponse);
            }
        };

        let form_index = match self.selected_form_index {
            Some(idx) => idx,
            None => {
                self.set_status("No form selected", "error");
                return Err(ClientError::InvalidResponse);
            }
        };

        if form_index >= self.baking_forms.len() {
            self.set_status("Invalid form selection", "error");
            return Err(ClientError::InvalidResponse);
        }

        let target_form = &self.baking_forms[form_index];
        let target_form_id = target_form.id.unwrap_or(0);

        self.set_loading(true);

        let mut client = self.client.write().await;
        match client.scale_recipe(recipe_id, target_form_id, None).await {
            Ok(scaled) => {
                let scaled_data = ScaledRecipeData {
                    scaling_factor: scaled.scaling_factor as f32,
                    original_form: scaled
                        .original_form
                        .as_ref()
                        .map(|f| f.name.clone())
                        .unwrap_or_else(|| "Unknown".to_string())
                        .into(),
                    target_form: scaled
                        .target_form
                        .as_ref()
                        .map(|f| f.name.clone())
                        .unwrap_or_else(|| "Unknown".to_string())
                        .into(),
                    adjusted_bake_time: scaled
                        .baking_adjustments
                        .as_ref()
                        .and_then(|a| a.adjusted_bake_time_minutes)
                        .unwrap_or(0),
                    adjusted_temp: scaled
                        .baking_adjustments
                        .as_ref()
                        .and_then(|a| a.adjusted_temperature)
                        .unwrap_or(0),
                    warnings: scaled.warnings.join(", ").into(),
                };

                if let Some(ui) = self.ui_handle.upgrade() {
                    ui.set_scaled_recipe(scaled_data);
                }

                self.set_loading(false);
                self.set_status("Scaling calculated successfully", "success");
                Ok(())
            }
            Err(e) => {
                self.set_loading(false);
                self.set_status(&format!("Scaling error: {}", e), "error");
                Err(e)
            }
        }
    }

    /// Generate shopping list
    pub async fn generate_shopping_list(
        &mut self,
        recipe_ids: Vec<(i64, i32)>,
    ) -> ClientResult<()> {
        self.set_loading(true);

        let items: Vec<ShoppingListRecipeItem> = recipe_ids
            .iter()
            .map(|(id, qty)| ShoppingListRecipeItem {
                recipe_id: *id,
                target_form_id: None,
                quantity: *qty,
            })
            .collect();

        let request = ShoppingListRequest {
            recipes: items,
            list_name: Some("My Shopping List".to_string()),
        };

        let mut client = self.client.write().await;
        match client.generate_shopping_list(request).await {
            Ok(shopping_list) => {
                let list_data: Vec<ShoppingListItemData> = shopping_list
                    .consolidated_ingredients
                    .iter()
                    .map(|item| self.consolidated_ingredient_to_data(item))
                    .collect();

                if let Some(ui) = self.ui_handle.upgrade() {
                    let model = std::rc::Rc::new(slint::VecModel::from(list_data));
                    ui.set_shopping_list(model.into());
                }

                self.set_loading(false);
                self.set_status("Shopping list generated", "success");
                Ok(())
            }
            Err(e) => {
                self.set_loading(false);
                self.set_status(&format!("Error generating list: {}", e), "error");
                Err(e)
            }
        }
    }

    // ==================== Data Conversion Methods ====================

    fn recipe_summary_to_data(&self, recipe: &RecipeSummary) -> RecipeSummaryData {
        RecipeSummaryData {
            id: recipe.id as i32,
            name: recipe.name.clone().into(),
            category: recipe.category.clone().unwrap_or_default().into(),
            difficulty: recipe.difficulty.clone().unwrap_or_default().into(),
            tags: recipe.tags.join(", ").into(),
            total_time: recipe.total_time_minutes.unwrap_or(0),
            servings: recipe.servings.unwrap_or(0),
            has_photo: recipe.primary_photo_id.is_some(),
        }
    }

    fn recipe_to_detail_data(
        &self,
        recipe: &Recipe,
        form: Option<&BakingForm>,
    ) -> RecipeDetailData {
        RecipeDetailData {
            id: recipe.id.unwrap_or(0) as i32,
            name: recipe.name.clone().into(),
            description: recipe.description.clone().unwrap_or_default().into(),
            prep_time: recipe.prep_time_minutes.unwrap_or(0),
            bake_time: recipe.bake_time_minutes.unwrap_or(0),
            bake_temp: recipe.bake_temperature.unwrap_or(0),
            servings: recipe.servings.unwrap_or(0),
            category: recipe.category.clone().unwrap_or_default().into(),
            difficulty: recipe.difficulty.clone().unwrap_or_default().into(),
            tags: recipe.tags.join(", ").into(),
            yield_description: recipe.yield_description.clone().unwrap_or_default().into(),
            form_name: form.map(|f| f.name.clone()).unwrap_or_default().into(),
            created_at: recipe.created_at.clone().unwrap_or_default().into(),
            updated_at: recipe.updated_at.clone().unwrap_or_default().into(),
        }
    }

    fn ingredient_sets_to_data(&self, sets: &[IngredientSet]) -> Vec<IngredientSetData> {
        sets.iter()
            .map(|set| IngredientSetData {
                id: set.id.unwrap_or(0) as i32,
                name: set.name.clone().unwrap_or_default().into(),
                ingredient_count: set.ingredients.len() as i32,
            })
            .collect()
    }

    fn instructions_to_data(&self, instructions: &[Instruction]) -> Vec<InstructionData> {
        instructions
            .iter()
            .map(|instr| InstructionData {
                step_number: instr.step_number,
                description: instr.description.clone().into(),
                duration: instr.duration_minutes.unwrap_or(0),
            })
            .collect()
    }

    fn baking_form_to_data(&self, form: &BakingForm) -> BakingFormData {
        BakingFormData {
            id: form.id.unwrap_or(0) as i32,
            name: form.name.clone().into(),
            shape: form.shape.clone().into(),
            volume: form.volume_ml as f32,
            surface_area: form.surface_area_cm2 as f32,
            diameter: form.diameter_cm.unwrap_or(0.0) as f32,
            length: form.length_cm.unwrap_or(0.0) as f32,
            width: form.width_cm.unwrap_or(0.0) as f32,
            height: form.height_cm.unwrap_or(0.0) as f32,
            is_standard: form.is_standard,
        }
    }

    fn master_ingredient_to_data(&self, ingredient: &MasterIngredient) -> MasterIngredientData {
        MasterIngredientData {
            id: ingredient.id.unwrap_or(0) as i32,
            name: ingredient.name.clone().into(),
            category: ingredient.category.clone().unwrap_or_default().into(),
            density: ingredient.density_g_ml.unwrap_or(0.0) as f32,
            protein: ingredient.protein_content.unwrap_or(0.0) as f32,
            fat: ingredient.fat_content.unwrap_or(0.0) as f32,
            moisture: ingredient.moisture_content.unwrap_or(0.0) as f32,
            gluten_level: ingredient.gluten_level.clone().unwrap_or_default().into(),
            common_units: ingredient.common_units.join(", ").into(),
        }
    }

    fn consolidated_ingredient_to_data(
        &self,
        item: &ConsolidatedIngredient,
    ) -> ShoppingListItemData {
        ShoppingListItemData {
            name: item.name.clone().into(),
            quantity: item.total_quantity as f32,
            unit: item.unit.clone().into(),
            category: item.category.clone().into(),
            source_recipes: item.source_recipes.join(", ").into(),
            is_checked: item.is_checked,
        }
    }
}

/// Initialize UI callbacks and connect to application logic
pub fn setup_callbacks(ui: &AppWindow, state: Arc<RwLock<AppState>>) {
    // Recipe callbacks
    {
        let state = state.clone();
        ui.on_refresh_recipes(move || {
            let state = state.clone();
            tokio::spawn(async move {
                let mut state = state.write().await;
                let _ = state.refresh_recipes().await;
            });
        });
    }

    {
        let state = state.clone();
        ui.on_search_recipes(move |query| {
            let state = state.clone();
            let query = query.to_string();
            tokio::spawn(async move {
                let mut state = state.write().await;
                let _ = state.search_recipes(query).await;
            });
        });
    }

    {
        let state = state.clone();
        ui.on_filter_recipes(move |filter_type, value| {
            let state = state.clone();
            let filter_type = filter_type.to_string();
            let value = value.to_string();
            tokio::spawn(async move {
                let mut state = state.write().await;
                let _ = state.filter_recipes(filter_type, value).await;
            });
        });
    }

    {
        let state = state.clone();
        ui.on_select_recipe(move |id| {
            let state = state.clone();
            tokio::spawn(async move {
                let mut state = state.write().await;
                let _ = state.select_recipe(id as i64).await;
            });
        });
    }

    // Ingredient callbacks
    {
        let state = state.clone();
        ui.on_refresh_ingredients(move || {
            let state = state.clone();
            tokio::spawn(async move {
                let mut state = state.write().await;
                let _ = state.refresh_ingredients().await;
            });
        });
    }

    {
        let state = state.clone();
        ui.on_search_ingredients(move |query| {
            let state = state.clone();
            let query = query.to_string();
            tokio::spawn(async move {
                let mut state = state.write().await;
                let _ = state.search_ingredients(query).await;
            });
        });
    }

    {
        let state = state.clone();
        ui.on_filter_ingredients(move |category| {
            let state = state.clone();
            let category = category.to_string();
            tokio::spawn(async move {
                let mut state = state.write().await;
                let _ = state.filter_ingredients(category).await;
            });
        });
    }

    // Form callbacks
    {
        let state = state.clone();
        ui.on_refresh_forms(move || {
            let state = state.clone();
            tokio::spawn(async move {
                let mut state = state.write().await;
                let _ = state.refresh_forms().await;
            });
        });
    }

    {
        let state = state.clone();
        ui.on_select_form_for_scaling(move |index| {
            let state = state.clone();
            tokio::spawn(async move {
                let mut state = state.write().await;
                state.select_form_for_scaling(index as usize);
            });
        });
    }

    {
        let state = state.clone();
        ui.on_calculate_scaling(move || {
            let state = state.clone();
            tokio::spawn(async move {
                let mut state = state.write().await;
                let _ = state.calculate_scaling().await;
            });
        });
    }

    // Placeholder callbacks for create/edit/delete operations
    ui.on_create_recipe(|| {
        tracing::info!("Create recipe requested (not implemented)");
    });

    ui.on_edit_recipe(|_id| {
        tracing::info!("Edit recipe requested (not implemented)");
    });

    ui.on_delete_recipe(|_id| {
        tracing::info!("Delete recipe requested (not implemented)");
    });

    ui.on_create_ingredient(|| {
        tracing::info!("Create ingredient requested (not implemented)");
    });

    ui.on_clear_shopping_list(|| {
        tracing::info!("Clear shopping list requested (not implemented)");
    });

    ui.on_export_shopping_list(|| {
        tracing::info!("Export shopping list requested (not implemented)");
    });
}
