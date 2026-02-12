use crate::calculator::{FormCalculator, UnitConverter};
use crate::database::current_timestamp;
use rusqlite::{params, Connection, Result};
use shared::{
    BakingForm, ConsolidatedIngredient, ShoppingList, ShoppingListRecipe, ShoppingListRecipeItem,
};
use std::collections::{HashMap, HashSet};

pub struct ShoppingListGenerator {
    calculator: FormCalculator,
}

impl ShoppingListGenerator {
    pub fn new() -> Self {
        ShoppingListGenerator {
            calculator: FormCalculator::new(),
        }
    }

    pub fn generate_list(
        &self,
        conn: &Connection,
        list_name: &str,
        recipe_items: &[ShoppingListRecipeItem],
    ) -> Result<ShoppingList> {
        let mut shopping_recipes = Vec::new();
        let mut ingredient_map: HashMap<String, ConsolidatedIngredientBuilder> = HashMap::new();

        for item in recipe_items {
            // Get recipe details
            let recipe = self.get_recipe_details(conn, item.recipe_id)?;

            // Get forms if scaling is needed
            let original_form = if let Some(form_id) = recipe.original_form_id {
                Some(self.get_baking_form(conn, form_id)?)
            } else {
                None
            };

            let target_form = if let Some(form_id) = item.target_form_id {
                Some(self.get_baking_form(conn, form_id)?)
            } else {
                original_form.clone()
            };

            // Calculate scaling factor
            let scaling_factor = if let (Some(orig), Some(target)) = (&original_form, &target_form)
            {
                self.calculator.calculate_scaling_factor(orig, target)
            } else {
                1.0
            };

            // Apply quantity multiplier
            let total_scaling = scaling_factor * item.quantity as f64;

            // Add to shopping list recipes
            shopping_recipes.push(ShoppingListRecipe {
                recipe_id: recipe.id,
                recipe_name: recipe.name.clone(),
                target_form,
                scaling_factor: total_scaling,
                quantity: item.quantity,
            });

            // Get ingredients recursively (expands sub-recipes)
            let mut seen_ids = HashSet::new();
            seen_ids.insert(item.recipe_id);
            let ingredients = self.get_recipe_ingredients_recursive(
                conn,
                item.recipe_id,
                total_scaling,
                &recipe.name,
                &mut seen_ids,
                0,
            )?;

            for flat in ingredients {
                let key = self.make_consolidation_key(&flat);

                ingredient_map
                    .entry(key)
                    .or_insert_with(|| ConsolidatedIngredientBuilder {
                        master_ingredient_id: flat.master_ingredient_id,
                        name: flat.name.clone(),
                        unit: flat.unit.clone(),
                        unit_id: flat.unit_id,
                        category: flat.category.clone(),
                        total_quantity: 0.0,
                        source_recipes: Vec::new(),
                    })
                    .add_quantity(flat.scaled_quantity, &flat.source_recipe);
            }
        }

        // Convert map to consolidated ingredients
        let mut consolidated_ingredients: Vec<ConsolidatedIngredient> = ingredient_map
            .into_iter()
            .map(|(_, builder)| builder.build())
            .collect();

        // Sort by category and name
        consolidated_ingredients.sort_by(|a, b| {
            a.category
                .cmp(&b.category)
                .then_with(|| a.name.cmp(&b.name))
        });

        Ok(ShoppingList {
            id: None,
            name: list_name.to_string(),
            recipes: shopping_recipes,
            consolidated_ingredients,
            created_at: current_timestamp(),
        })
    }

    /// Recursively collect all flat ingredients, expanding sub-recipes.
    fn get_recipe_ingredients_recursive(
        &self,
        conn: &Connection,
        recipe_id: i64,
        scaling: f64,
        source_recipe_name: &str,
        seen_ids: &mut HashSet<i64>,
        depth: usize,
    ) -> Result<Vec<FlatIngredient>> {
        const MAX_DEPTH: usize = 10;
        if depth > MAX_DEPTH {
            return Ok(Vec::new());
        }

        let mut results = Vec::new();

        let raw_ingredients = self.get_recipe_ingredients_raw(conn, recipe_id)?;

        for ing in raw_ingredients {
            if ing.is_sub_recipe {
                if let Some(sub_id) = ing.sub_recipe_id {
                    if seen_ids.contains(&sub_id) {
                        // Circular reference detected, skip
                        continue;
                    }
                    seen_ids.insert(sub_id);

                    // Get sub-recipe servings for scaling
                    let sub_recipe = self.get_recipe_details(conn, sub_id)?;
                    let sub_servings = sub_recipe.servings.unwrap_or(1) as f64;

                    // Scale: parent requests `ing.quantity` batches of a recipe with `sub_servings` servings
                    let sub_scaling = scaling * ing.quantity / sub_servings.max(1.0);

                    let chain = format!("{} > {}", source_recipe_name, sub_recipe.name);

                    let sub_ingredients = self.get_recipe_ingredients_recursive(
                        conn,
                        sub_id,
                        sub_scaling,
                        &chain,
                        seen_ids,
                        depth + 1,
                    )?;
                    results.extend(sub_ingredients);

                    seen_ids.remove(&sub_id);
                }
            } else {
                // Convert to base unit if different units of the same entity exist
                let scaled_quantity = ing.quantity * scaling;

                results.push(FlatIngredient {
                    master_ingredient_id: ing.master_ingredient_id,
                    name: ing.name,
                    scaled_quantity,
                    unit: ing.unit,
                    unit_id: ing.unit_id,
                    physical_entity: ing.physical_entity,
                    to_base_factor: ing.to_base_factor,
                    category: ing.category,
                    source_recipe: source_recipe_name.to_string(),
                });
            }
        }

        Ok(results)
    }

    /// Build consolidation key. If unit_id is available, use name+unit_id; otherwise name+unit string.
    fn make_consolidation_key(&self, flat: &FlatIngredient) -> String {
        if let Some(uid) = flat.unit_id {
            format!("{}::uid:{}", flat.name.to_lowercase(), uid)
        } else {
            format!("{}::{}", flat.name.to_lowercase(), flat.unit)
        }
    }

    fn get_recipe_details(&self, conn: &Connection, recipe_id: i64) -> Result<RecipeDetails> {
        let mut stmt =
            conn.prepare("SELECT id, name, original_form_id, servings FROM recipes WHERE id = ?")?;

        stmt.query_row(params![recipe_id], |row| {
            Ok(RecipeDetails {
                id: row.get(0)?,
                name: row.get(1)?,
                original_form_id: row.get(2)?,
                servings: row.get(3)?,
            })
        })
    }

    fn get_recipe_ingredients_raw(
        &self,
        conn: &Connection,
        recipe_id: i64,
    ) -> Result<Vec<RawIngredientDetails>> {
        let mut stmt = conn.prepare(
            "SELECT ing.master_ingredient_id, ing.name, ing.quantity, ing.unit, mi.category,
                    ing.is_sub_recipe, ing.sub_recipe_id, ing.unit_id,
                    mu.physical_entity, mu.to_base_factor
             FROM ingredient_sets iset
             INNER JOIN ingredients ing ON ing.set_id = iset.id
             LEFT JOIN master_ingredients mi ON mi.id = ing.master_ingredient_id
             LEFT JOIN measurement_units mu ON mu.id = ing.unit_id
             WHERE iset.recipe_id = ?
             ORDER BY iset.set_order, ing.ingredient_order",
        )?;

        let ingredients = stmt.query_map(params![recipe_id], |row| {
            Ok(RawIngredientDetails {
                master_ingredient_id: row.get(0)?,
                name: row.get(1)?,
                quantity: row.get(2)?,
                unit: row.get(3)?,
                category: row.get(4).unwrap_or_else(|_| "Other".to_string()),
                is_sub_recipe: row.get::<_, i32>(5).unwrap_or(0) == 1,
                sub_recipe_id: row.get(6)?,
                unit_id: row.get(7)?,
                physical_entity: row.get(8).ok(),
                to_base_factor: row.get(9).ok(),
            })
        })?;

        ingredients.collect()
    }

    fn get_baking_form(&self, conn: &Connection, form_id: i64) -> Result<BakingForm> {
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

    pub fn save_shopping_list(&self, conn: &mut Connection, list: &ShoppingList) -> Result<i64> {
        let tx = conn.transaction()?;

        // Insert shopping list
        tx.execute(
            "INSERT INTO shopping_lists (name, created_at, notes) VALUES (?, ?, NULL)",
            params![list.name, list.created_at],
        )?;

        let list_id = tx.last_insert_rowid();

        // Insert shopping list recipes
        for recipe in &list.recipes {
            tx.execute(
                "INSERT INTO shopping_list_recipes
                 (shopping_list_id, recipe_id, target_form_id, scaling_factor, quantity)
                 VALUES (?, ?, ?, ?, ?)",
                params![
                    list_id,
                    recipe.recipe_id,
                    recipe.target_form.as_ref().and_then(|f| f.id),
                    recipe.scaling_factor,
                    recipe.quantity
                ],
            )?;
        }

        tx.commit()?;
        Ok(list_id)
    }
}

struct RecipeDetails {
    id: i64,
    name: String,
    original_form_id: Option<i64>,
    servings: Option<i32>,
}

struct RawIngredientDetails {
    master_ingredient_id: Option<i64>,
    name: String,
    quantity: f64,
    unit: String,
    category: String,
    is_sub_recipe: bool,
    sub_recipe_id: Option<i64>,
    unit_id: Option<i64>,
    physical_entity: Option<String>,
    to_base_factor: Option<f64>,
}

struct FlatIngredient {
    master_ingredient_id: Option<i64>,
    name: String,
    scaled_quantity: f64,
    unit: String,
    unit_id: Option<i64>,
    physical_entity: Option<String>,
    to_base_factor: Option<f64>,
    category: String,
    source_recipe: String,
}

struct ConsolidatedIngredientBuilder {
    master_ingredient_id: Option<i64>,
    name: String,
    unit: String,
    unit_id: Option<i64>,
    category: String,
    total_quantity: f64,
    source_recipes: Vec<String>,
}

impl ConsolidatedIngredientBuilder {
    fn add_quantity(&mut self, quantity: f64, recipe_name: &str) {
        self.total_quantity += quantity;
        if !self.source_recipes.contains(&recipe_name.to_string()) {
            self.source_recipes.push(recipe_name.to_string());
        }
    }

    fn build(self) -> ConsolidatedIngredient {
        ConsolidatedIngredient {
            master_ingredient_id: self.master_ingredient_id,
            name: self.name,
            total_quantity: self.total_quantity,
            unit: self.unit,
            category: self.category,
            source_recipes: self.source_recipes,
            is_checked: false,
            unit_id: self.unit_id,
            measurement_unit: None,
        }
    }
}
