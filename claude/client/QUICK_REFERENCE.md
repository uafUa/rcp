# Recipe Client Quick Reference

## Setup

```rust
use client::{RecipeClient, config::ClientConfig};

// Load config and create client
let config = ClientConfig::load_or_default("config.toml");
let mut client = RecipeClient::new(config).await?;
```

## Recipe Operations

```rust
// Create
let recipe = Recipe { /* ... */ };
let id = client.create_recipe(recipe).await?;

// Read
let recipe = client.get_recipe(id).await?;
let (recipes, total) = client.list_recipes(None, None).await?;

// Update
let mut recipe = client.get_recipe(id).await?.recipe.unwrap();
recipe.name = "Updated Name".to_string();
client.update_recipe(recipe).await?;

// Delete
client.delete_recipe(id).await?;
```

## Search

```rust
use client::SearchRequest;

let results = client.search_recipes(SearchRequest {
    text_query: Some("chocolate".to_string()),
    categories: vec!["Desserts".to_string()],
    tags: vec!["easy".to_string()],
    max_prep_time: Some(30),
    ..Default::default()
}).await?;
```

## Recipe Scaling

```rust
let scaled = client.scale_recipe(
    recipe_id,
    target_form_id,
    None  // or Some(1.5) for custom factor
).await?;
```

## Shopping List

```rust
use client::{ShoppingListRequest, ShoppingListRecipeItem};

let list = client.generate_shopping_list(ShoppingListRequest {
    recipes: vec![
        ShoppingListRecipeItem {
            recipe_id: 1,
            target_form_id: None,
            quantity: 2,
        },
    ],
    list_name: Some("My List".to_string()),
}).await?;
```

## Master Ingredients

```rust
// Get by ID
let ingredient = client.get_master_ingredient(id).await?;

// List all
let ingredients = client.list_master_ingredients(None, None).await?;

// Create
let ingredient = MasterIngredient { /* ... */ };
let id = client.create_master_ingredient(ingredient).await?;

// Update
client.update_master_ingredient(ingredient).await?;
```

## Baking Forms

```rust
// Get by ID
let form = client.get_baking_form(id).await?;

// List all
let forms = client.list_baking_forms(None).await?;

// List standard only
let standard_forms = client.list_baking_forms(Some(true)).await?;

// Create
let form = BakingForm { /* ... */ };
let id = client.create_baking_form(form).await?;
```

## Photos

```rust
// Upload
let photo_data = tokio::fs::read("photo.jpg").await?;
let photo_id = client.upload_photo(
    recipe_id,
    "photo.jpg".to_string(),
    photo_data,
    Some("Description".to_string())
).await?;

// Download
let data = client.download_photo(photo_id, false).await?;
let thumbnail = client.download_photo(photo_id, true).await?;

// Set primary
client.set_primary_photo(recipe_id, photo_id).await?;

// Delete
client.delete_photo(photo_id).await?;
```

## Cache Management

```rust
// Get statistics
let stats = client.cache_stats();
println!("Recipes cached: {}/{}", stats.recipes_cached, stats.max_recipes);

// Clean up expired entries
client.cleanup_cache()?;

// Clear all caches
client.clear_cache()?;

// Manual invalidation
client.cache().invalidate_recipe(id)?;
client.cache().invalidate_all_searches()?;
```

## Error Handling

```rust
use client::ClientError;

match client.get_recipe(id).await {
    Ok(recipe) => { /* success */ },
    Err(ClientError::NotFound) => { /* handle not found */ },
    Err(ClientError::Timeout) => { /* handle timeout */ },
    Err(ClientError::ServerError(msg)) => { /* handle server error */ },
    Err(e) => { /* handle other errors */ },
}
```

## Configuration

```toml
[server]
address = "http://127.0.0.1:50051"

[cache]
enabled = true
recipe_ttl_secs = 300
max_cached_recipes = 100

[retry]
enabled = true
max_attempts = 3

[timeout]
request_timeout_secs = 30
```

## Connection Testing

```rust
// Check if server is reachable
if client.check_connection().await? {
    println!("Connected!");
}
```

## Common Patterns

### Creating a Recipe with Ingredients

```rust
use client::{Recipe, IngredientSet, Ingredient, Instruction};

let recipe = Recipe {
    id: None,
    name: "My Recipe".to_string(),
    description: Some("Description".to_string()),
    prep_time_minutes: Some(15),
    bake_time_minutes: Some(30),
    bake_temperature: Some(180),
    servings: Some(4),
    category: Some("Main".to_string()),
    difficulty: Some("Medium".to_string()),
    tags: vec!["dinner".to_string()],
    ingredient_sets: vec![
        IngredientSet {
            id: None,
            name: Some("Main Ingredients".to_string()),
            ingredients: vec![
                Ingredient {
                    id: None,
                    master_ingredient_id: None,
                    name: "Flour".to_string(),
                    quantity: 500.0,
                    unit: "g".to_string(),
                    notes: None,
                    is_sub_recipe: Some(false),
                    sub_recipe_id: None,
                },
            ],
        },
    ],
    instructions: vec![
        Instruction {
            id: None,
            step_number: 1,
            description: "Mix ingredients".to_string(),
            duration_minutes: Some(5),
        },
    ],
    ..Default::default()
};

let id = client.create_recipe(recipe).await?;
```

### Async UI Integration

```rust
use std::sync::Arc;
use tokio::sync::RwLock;

struct AppState {
    client: Arc<RwLock<RecipeClient>>,
}

// In UI callback
async fn load_recipe(state: Arc<AppState>, id: i64) {
    let mut client = state.client.write().await;
    match client.get_recipe(id).await {
        Ok(recipe) => { /* update UI */ },
        Err(e) => { /* show error */ },
    }
}
```

### Background Cache Cleanup

```rust
let client_clone = client.clone();
tokio::spawn(async move {
    let mut interval = tokio::time::interval(
        tokio::time::Duration::from_secs(300)
    );
    loop {
        interval.tick().await;
        let _ = client_clone.cleanup_cache();
    }
});
```

## Type Aliases

```rust
// All protobuf types are re-exported
use client::{
    Recipe,
    RecipeSummary,
    RecipeWithDetails,
    Ingredient,
    IngredientSet,
    Instruction,
    MasterIngredient,
    BakingForm,
    SearchRequest,
    SearchResults,
    ShoppingList,
    // ... and more
};
```

## Default Values

- **Server Address**: `http://127.0.0.1:50051`
- **Recipe Cache TTL**: 5 minutes
- **Search Cache TTL**: 2 minutes
- **Ingredient Cache TTL**: 10 minutes
- **Form Cache TTL**: 1 hour
- **Max Cached Recipes**: 100
- **Max Cached Searches**: 50
- **Request Timeout**: 30 seconds
- **Upload Timeout**: 120 seconds
- **Retry Attempts**: 3
- **Initial Retry Delay**: 100ms

## Tips

1. **Always handle NotFound errors** - Recipes can be deleted
2. **Use cache statistics** to tune TTL and size limits
3. **Run cleanup_cache()** periodically in background
4. **Clone the client** for use across async tasks
5. **Use appropriate timeouts** - uploads need more time
6. **Enable tracing** for debugging connection issues
7. **Check connection** before showing UI
8. **Invalidate caches** when data changes externally
9. **Use search cache** for repeated searches
10. **Batch operations** in shopping lists when possible
