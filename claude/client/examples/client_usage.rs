//! Comprehensive example of using the Recipe Client
//!
//! Run with: cargo run --example client_usage

use client::{
    config::ClientConfig, Ingredient, IngredientSet, Instruction, Recipe, RecipeClient,
    SearchRequest, ShoppingListRecipeItem, ShoppingListRequest,
};

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    // Initialize logging
    tracing_subscriber::fmt::init();

    println!("=== Recipe Client Example ===\n");

    // 1. Load configuration
    println!("1. Loading configuration...");
    let config = ClientConfig::load_or_default("config.toml");
    println!("   Server: {}", config.server.address);
    println!("   Cache enabled: {}", config.cache.enabled);
    println!();

    // 2. Create client
    println!("2. Connecting to server...");
    let mut client = RecipeClient::new(config).await?;
    println!("   Connected successfully!");
    println!();

    // 3. Check connection
    println!("3. Testing connection...");
    if client.check_connection().await? {
        println!("   Server is reachable");
    } else {
        println!("   Warning: Server may not be reachable");
    }
    println!();

    // 4. List recipes
    println!("4. Listing recipes...");
    match client.list_recipes(Some(10), None).await {
        Ok((recipes, total)) => {
            println!("   Found {} recipes (showing up to 10):", total);
            for recipe in recipes.iter().take(5) {
                println!("   - {} (ID: {})", recipe.name, recipe.id);
            }
        }
        Err(e) => println!("   Error: {}", e),
    }
    println!();

    // 5. Create a new recipe
    println!("5. Creating a new recipe...");
    let new_recipe = Recipe {
        id: None,
        name: "Chocolate Chip Cookies".to_string(),
        description: Some("Classic chocolate chip cookies with a crispy edge and chewy center".to_string()),
        prep_time_minutes: Some(15),
        bake_time_minutes: Some(12),
        bake_temperature: Some(180),
        servings: Some(24),
        category: Some("Desserts".to_string()),
        difficulty: Some("Easy".to_string()),
        tags: vec!["cookies".to_string(), "dessert".to_string(), "chocolate".to_string()],
        original_form_id: None,
        yield_description: Some("24 cookies".to_string()),
        ingredient_sets: vec![IngredientSet {
            id: None,
            name: Some("Dough".to_string()),
            ingredients: vec![
                Ingredient {
                    id: None,
                    master_ingredient_id: None,
                    name: "All-purpose flour".to_string(),
                    quantity: 250.0,
                    unit: "g".to_string(),
                    notes: None,
                    is_sub_recipe: Some(false),
                    sub_recipe_id: None,
                },
                Ingredient {
                    id: None,
                    master_ingredient_id: None,
                    name: "Butter".to_string(),
                    quantity: 170.0,
                    unit: "g".to_string(),
                    notes: Some("softened".to_string()),
                    is_sub_recipe: Some(false),
                    sub_recipe_id: None,
                },
                Ingredient {
                    id: None,
                    master_ingredient_id: None,
                    name: "Brown sugar".to_string(),
                    quantity: 150.0,
                    unit: "g".to_string(),
                    notes: None,
                    is_sub_recipe: Some(false),
                    sub_recipe_id: None,
                },
                Ingredient {
                    id: None,
                    master_ingredient_id: None,
                    name: "Granulated sugar".to_string(),
                    quantity: 100.0,
                    unit: "g".to_string(),
                    notes: None,
                    is_sub_recipe: Some(false),
                    sub_recipe_id: None,
                },
                Ingredient {
                    id: None,
                    master_ingredient_id: None,
                    name: "Eggs".to_string(),
                    quantity: 2.0,
                    unit: "pieces".to_string(),
                    notes: Some("large".to_string()),
                    is_sub_recipe: Some(false),
                    sub_recipe_id: None,
                },
                Ingredient {
                    id: None,
                    master_ingredient_id: None,
                    name: "Vanilla extract".to_string(),
                    quantity: 2.0,
                    unit: "tsp".to_string(),
                    notes: None,
                    is_sub_recipe: Some(false),
                    sub_recipe_id: None,
                },
                Ingredient {
                    id: None,
                    master_ingredient_id: None,
                    name: "Baking soda".to_string(),
                    quantity: 1.0,
                    unit: "tsp".to_string(),
                    notes: None,
                    is_sub_recipe: Some(false),
                    sub_recipe_id: None,
                },
                Ingredient {
                    id: None,
                    master_ingredient_id: None,
                    name: "Salt".to_string(),
                    quantity: 0.5,
                    unit: "tsp".to_string(),
                    notes: None,
                    is_sub_recipe: Some(false),
                    sub_recipe_id: None,
                },
                Ingredient {
                    id: None,
                    master_ingredient_id: None,
                    name: "Chocolate chips".to_string(),
                    quantity: 300.0,
                    unit: "g".to_string(),
                    notes: Some("semi-sweet".to_string()),
                    is_sub_recipe: Some(false),
                    sub_recipe_id: None,
                },
            ],
        }],
        instructions: vec![
            Instruction {
                id: None,
                step_number: 1,
                description: "Preheat oven to 180°C (350°F). Line baking sheets with parchment paper.".to_string(),
                duration_minutes: Some(5),
            },
            Instruction {
                id: None,
                step_number: 2,
                description: "In a large bowl, cream together the softened butter, brown sugar, and granulated sugar until light and fluffy.".to_string(),
                duration_minutes: Some(3),
            },
            Instruction {
                id: None,
                step_number: 3,
                description: "Beat in eggs one at a time, then stir in vanilla extract.".to_string(),
                duration_minutes: Some(2),
            },
            Instruction {
                id: None,
                step_number: 4,
                description: "In a separate bowl, whisk together flour, baking soda, and salt.".to_string(),
                duration_minutes: Some(2),
            },
            Instruction {
                id: None,
                step_number: 5,
                description: "Gradually blend the dry ingredients into the butter mixture. Fold in chocolate chips.".to_string(),
                duration_minutes: Some(3),
            },
            Instruction {
                id: None,
                step_number: 6,
                description: "Drop rounded tablespoons of dough onto prepared baking sheets, spacing them 2 inches apart.".to_string(),
                duration_minutes: Some(5),
            },
            Instruction {
                id: None,
                step_number: 7,
                description: "Bake for 10-12 minutes or until edges are golden brown. Centers will look slightly underdone.".to_string(),
                duration_minutes: Some(12),
            },
            Instruction {
                id: None,
                step_number: 8,
                description: "Cool on baking sheet for 5 minutes before transferring to a wire rack.".to_string(),
                duration_minutes: Some(5),
            },
        ],
        photo_ids: vec![],
        primary_photo_id: None,
        created_at: None,
        updated_at: None,
    };

    match client.create_recipe(new_recipe).await {
        Ok(recipe_id) => {
            println!("   Recipe created with ID: {}", recipe_id);

            // 6. Fetch the created recipe
            println!("\n6. Fetching created recipe...");
            match client.get_recipe(recipe_id).await {
                Ok(recipe_details) => {
                    println!(
                        "   Recipe: {}",
                        recipe_details.recipe.as_ref().unwrap().name
                    );
                    println!(
                        "   Description: {:?}",
                        recipe_details.recipe.as_ref().unwrap().description
                    );
                    println!(
                        "   Prep time: {:?} minutes",
                        recipe_details.recipe.as_ref().unwrap().prep_time_minutes
                    );
                    println!(
                        "   Bake time: {:?} minutes",
                        recipe_details.recipe.as_ref().unwrap().bake_time_minutes
                    );
                }
                Err(e) => println!("   Error fetching recipe: {}", e),
            }

            // 7. Update the recipe
            println!("\n7. Updating recipe...");
            let mut updated_recipe = new_recipe.clone();
            updated_recipe.id = Some(recipe_id);
            updated_recipe.description =
                Some("Updated: The best chocolate chip cookies you'll ever make!".to_string());
            updated_recipe.servings = Some(30);

            match client.update_recipe(updated_recipe).await {
                Ok(_) => println!("   Recipe updated successfully"),
                Err(e) => println!("   Error updating recipe: {}", e),
            }
        }
        Err(e) => println!("   Error creating recipe: {}", e),
    }
    println!();

    // 8. Search recipes
    println!("8. Searching for chocolate recipes...");
    let search_request = SearchRequest {
        text_query: Some("chocolate".to_string()),
        categories: vec![],
        difficulty_levels: vec![],
        tags: vec!["dessert".to_string()],
        ingredients: vec![],
        max_prep_time: None,
        max_bake_time: None,
        min_servings: None,
        max_servings: None,
    };

    match client.search_recipes(search_request).await {
        Ok(results) => {
            println!("   Found {} matching recipes:", results.total_count);
            for result in results.recipes.iter().take(3) {
                if let Some(recipe) = &result.recipe {
                    println!("   - {} (score: {:.2})", recipe.name, result.match_score);
                    println!("     Reasons: {}", result.match_reasons.join(", "));
                }
            }
        }
        Err(e) => println!("   Error searching recipes: {}", e),
    }
    println!();

    // 9. List master ingredients
    println!("9. Listing master ingredients...");
    match client.list_master_ingredients(None, None).await {
        Ok(ingredients) => {
            println!("   Found {} master ingredients", ingredients.len());
            for ing in ingredients.iter().take(5) {
                println!(
                    "   - {} (category: {:?})",
                    ing.name,
                    ing.category.as_ref().unwrap_or(&"None".to_string())
                );
            }
        }
        Err(e) => println!("   Error: {}", e),
    }
    println!();

    // 10. List baking forms
    println!("10. Listing baking forms...");
    match client.list_baking_forms(None).await {
        Ok(forms) => {
            println!("   Found {} baking forms", forms.len());
            for form in forms.iter().take(5) {
                println!(
                    "   - {} ({}, {} ml, {} cm²)",
                    form.name, form.shape, form.volume_ml, form.surface_area_cm2
                );
            }
        }
        Err(e) => println!("   Error: {}", e),
    }
    println!();

    // 11. Cache statistics
    println!("11. Cache statistics:");
    let stats = client.cache_stats();
    println!("   Enabled: {}", stats.enabled);
    println!(
        "   Recipes cached: {}/{}",
        stats.recipes_cached, stats.max_recipes
    );
    println!(
        "   Searches cached: {}/{}",
        stats.searches_cached, stats.max_searches
    );
    println!(
        "   Ingredients cached: {}/{}",
        stats.ingredients_cached, stats.max_ingredients
    );
    println!(
        "   Forms cached: {}/{}",
        stats.forms_cached, stats.max_forms
    );
    println!();

    // 12. Generate shopping list (example)
    println!("12. Generating shopping list...");
    let shopping_request = ShoppingListRequest {
        recipes: vec![ShoppingListRecipeItem {
            recipe_id: 1, // Assuming recipe with ID 1 exists
            target_form_id: None,
            quantity: 2,
        }],
        list_name: Some("Weekend Baking".to_string()),
    };

    match client.generate_shopping_list(shopping_request).await {
        Ok(list) => {
            println!("   Shopping list: {}", list.name);
            println!("   Recipes: {}", list.recipes.len());
            println!(
                "   Consolidated ingredients: {}",
                list.consolidated_ingredients.len()
            );
            for ing in list.consolidated_ingredients.iter().take(5) {
                println!("   - {} {} of {}", ing.total_quantity, ing.unit, ing.name);
            }
        }
        Err(e) => println!("   Error: {}", e),
    }
    println!();

    // 13. Clean up cache
    println!("13. Cleaning up expired cache entries...");
    match client.cleanup_cache() {
        Ok(_) => println!("   Cache cleanup completed"),
        Err(e) => println!("   Error: {}", e),
    }

    println!("\n=== Example completed ===");

    Ok(())
}
