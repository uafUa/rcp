# Recipe Client

A comprehensive gRPC client for the Recipe Service with caching, retry logic, and connection management.

## Features

- **Full gRPC Client**: Complete implementation of all Recipe Service RPC methods
- **Connection Management**: Automatic retry with exponential backoff
- **Client-Side Caching**: TTL-based caching with LRU eviction for recipes, searches, ingredients, and forms
- **Configuration Management**: TOML-based configuration with sensible defaults
- **Error Handling**: User-friendly error types and conversions
- **Async/Await**: Full async support using Tokio
- **Photo Streaming**: Chunked upload/download for large photo files
- **Type Safety**: Strong typing with protobuf-generated types

## Project Structure

```
client/
├── src/
│   ├── lib.rs              # Library entry point
│   ├── config.rs           # Configuration management
│   ├── cache.rs            # Client-side cache manager
│   └── grpc_client.rs      # gRPC client implementation
├── examples/
│   └── client_usage.rs     # Comprehensive usage example
├── config.example.toml     # Example configuration file
├── Cargo.toml
└── README.md
```

## Installation

Add to your `Cargo.toml`:

```toml
[dependencies]
client = { path = "../client" }
tokio = { version = "1", features = ["full"] }
```

## Quick Start

### 1. Configuration

Create a `config.toml` file (or copy from `config.example.toml`):

```toml
[server]
address = "http://127.0.0.1:50051"
use_tls = false
max_message_size = 4194304

[cache]
enabled = true
recipe_ttl_secs = 300
search_ttl_secs = 120
ingredient_ttl_secs = 600
form_ttl_secs = 3600
max_cached_recipes = 100
max_cached_searches = 50
max_cached_ingredients = 500
max_cached_forms = 100

[retry]
enabled = true
max_attempts = 3
initial_delay_ms = 100
max_delay_ms = 5000
backoff_multiplier = 2.0

[timeout]
request_timeout_secs = 30
upload_timeout_secs = 120
download_timeout_secs = 60
```

### 2. Basic Usage

```rust
use client::{RecipeClient, config::ClientConfig};

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    // Load configuration
    let config = ClientConfig::load_or_default("config.toml");

    // Create client
    let mut client = RecipeClient::new(config).await?;

    // List recipes
    let (recipes, total) = client.list_recipes(None, None).await?;
    println!("Found {} recipes", total);

    // Get a specific recipe
    let recipe = client.get_recipe(1).await?;
    println!("Recipe: {}", recipe.recipe.unwrap().name);

    Ok(())
}
```

## API Documentation

### Configuration Module (`config.rs`)

#### `ClientConfig`

Main configuration struct with four sections:

- **`server`**: Connection settings (address, TLS, message size)
- **`cache`**: Cache TTLs and size limits
- **`retry`**: Retry logic configuration
- **`timeout`**: Request timeout settings

**Methods:**
- `load_from_file(path)` - Load from TOML file
- `save_to_file(path)` - Save to TOML file
- `load_or_default(path)` - Load or use defaults if file doesn't exist
- `recipe_cache_ttl()` - Get recipe cache TTL as Duration
- `search_cache_ttl()` - Get search cache TTL as Duration
- `ingredient_cache_ttl()` - Get ingredient cache TTL as Duration
- `form_cache_ttl()` - Get form cache TTL as Duration

### Cache Module (`cache.rs`)

#### `CacheManager`

Thread-safe cache manager with separate caches for different entity types.

**Methods:**

**Recipe Cache:**
- `get_recipe(id)` - Get cached recipe
- `put_recipe(id, recipe)` - Cache a recipe
- `invalidate_recipe(id)` - Remove from cache
- `get_recipe_list()` - Get cached recipe list
- `put_recipe_list(recipes)` - Cache recipe list
- `invalidate_recipe_list()` - Clear recipe list cache

**Search Cache:**
- `search_cache_key(query, filters)` - Generate cache key
- `get_search_results(key)` - Get cached search results
- `put_search_results(key, results)` - Cache search results
- `invalidate_all_searches()` - Clear all search caches

**Ingredient Cache:**
- `get_ingredient(id)` - Get cached ingredient
- `put_ingredient(id, ingredient)` - Cache ingredient
- `invalidate_ingredient(id)` - Remove from cache
- `get_ingredient_list()` - Get cached ingredient list
- `put_ingredient_list(ingredients)` - Cache ingredient list
- `invalidate_ingredient_list()` - Clear ingredient list cache

**Form Cache:**
- `get_form(id)` - Get cached form
- `put_form(id, form)` - Cache form
- `invalidate_form(id)` - Remove from cache
- `get_form_list()` - Get cached form list
- `put_form_list(forms)` - Cache form list
- `invalidate_form_list()` - Clear form list cache

**Management:**
- `clear_all()` - Clear all caches
- `cleanup_expired()` - Remove expired entries
- `stats()` - Get cache statistics

### gRPC Client Module (`grpc_client.rs`)

#### `RecipeClient`

Main client for interacting with the Recipe Service.

**Constructor:**
- `new(config)` - Create a new client with configuration

**Recipe CRUD:**
- `create_recipe(recipe)` - Create a new recipe
- `get_recipe(id)` - Get recipe by ID (cached)
- `list_recipes(limit, offset)` - List recipes (cached)
- `update_recipe(recipe)` - Update existing recipe
- `delete_recipe(id)` - Delete a recipe

**Search:**
- `search_recipes(request)` - Search recipes (cached)

**Recipe Scaling:**
- `scale_recipe(recipe_id, target_form_id, custom_factor)` - Scale recipe to different form

**Shopping List:**
- `generate_shopping_list(request)` - Generate shopping list

**Master Ingredients:**
- `get_master_ingredient(id)` - Get ingredient by ID (cached)
- `list_master_ingredients(category, search_query)` - List ingredients (cached)
- `create_master_ingredient(ingredient)` - Create new ingredient
- `update_master_ingredient(ingredient)` - Update ingredient

**Baking Forms:**
- `get_baking_form(id)` - Get form by ID (cached)
- `list_baking_forms(standard_only)` - List forms (cached)
- `create_baking_form(form)` - Create new form

**Photos:**
- `upload_photo(recipe_id, filename, data, description)` - Upload photo (chunked)
- `download_photo(photo_id, thumbnail)` - Download photo (chunked)
- `delete_photo(photo_id)` - Delete photo
- `set_primary_photo(recipe_id, photo_id)` - Set primary photo

**Utilities:**
- `check_connection()` - Test server connection
- `cache_stats()` - Get cache statistics
- `clear_cache()` - Clear all caches
- `cleanup_cache()` - Clean expired entries

## Advanced Usage

### Custom Configuration

```rust
use client::config::{ClientConfig, ServerConfig, CacheConfig};
use std::time::Duration;

let mut config = ClientConfig::default();
config.server.address = "http://production-server:50051".to_string();
config.cache.recipe_ttl_secs = 600; // 10 minutes
config.retry.max_attempts = 5;

let client = RecipeClient::new(config).await?;
```

### Error Handling

```rust
use client::{ClientError, ClientResult};

match client.get_recipe(999).await {
    Ok(recipe) => println!("Found: {:?}", recipe),
    Err(ClientError::NotFound) => println!("Recipe not found"),
    Err(ClientError::Timeout) => println!("Request timed out"),
    Err(ClientError::ServerError(msg)) => println!("Server error: {}", msg),
    Err(e) => println!("Other error: {}", e),
}
```

### Cache Management

```rust
// Get cache statistics
let stats = client.cache_stats();
println!("Recipes cached: {}/{}", stats.recipes_cached, stats.max_recipes);

// Clean up expired entries
client.cleanup_cache()?;

// Clear all caches
client.clear_cache()?;

// Manually invalidate specific items
client.cache().invalidate_recipe(recipe_id)?;
client.cache().invalidate_all_searches()?;
```

### Photo Upload

```rust
use tokio::fs;

// Read photo file
let photo_data = fs::read("recipe_photo.jpg").await?;

// Upload
let photo_id = client.upload_photo(
    recipe_id,
    "recipe_photo.jpg".to_string(),
    photo_data,
    Some("Finished dish".to_string())
).await?;

// Set as primary photo
client.set_primary_photo(recipe_id, photo_id).await?;
```

### Photo Download

```rust
// Download full-size photo
let photo_data = client.download_photo(photo_id, false).await?;
tokio::fs::write("downloaded_photo.jpg", photo_data).await?;

// Download thumbnail
let thumbnail = client.download_photo(photo_id, true).await?;
tokio::fs::write("thumbnail.jpg", thumbnail).await?;
```

### Recipe Scaling

```rust
// Scale recipe to different form
let scaled = client.scale_recipe(
    recipe_id,
    target_form_id,
    None  // or Some(1.5) for 1.5x scaling
).await?;

println!("Scaling factor: {}", scaled.scaling_factor);
println!("Adjusted bake time: {:?}",
    scaled.baking_adjustments.adjusted_bake_time_minutes);

for ingredient_set in scaled.scaled_ingredient_sets {
    for ingredient in ingredient_set.ingredients {
        println!("{} {} of {}",
            ingredient.quantity,
            ingredient.unit,
            ingredient.name);
    }
}
```

### Shopping List Generation

```rust
use client::{ShoppingListRequest, ShoppingListRecipeItem};

let request = ShoppingListRequest {
    recipes: vec![
        ShoppingListRecipeItem {
            recipe_id: 1,
            target_form_id: Some(5),
            quantity: 2,
        },
        ShoppingListRecipeItem {
            recipe_id: 3,
            target_form_id: None,
            quantity: 1,
        },
    ],
    list_name: Some("Weekend Baking".to_string()),
};

let shopping_list = client.generate_shopping_list(request).await?;

println!("Shopping List: {}", shopping_list.name);
for ingredient in shopping_list.consolidated_ingredients {
    println!("[ ] {} {} of {} (from: {})",
        ingredient.total_quantity,
        ingredient.unit,
        ingredient.name,
        ingredient.source_recipes.join(", "));
}
```

### Search with Filters

```rust
use client::SearchRequest;

let search = SearchRequest {
    text_query: Some("chocolate cake".to_string()),
    categories: vec!["Desserts".to_string()],
    difficulty_levels: vec!["Easy".to_string(), "Medium".to_string()],
    tags: vec!["chocolate".to_string()],
    ingredients: vec!["flour".to_string()],
    max_prep_time: Some(30),
    max_bake_time: Some(60),
    min_servings: Some(4),
    max_servings: Some(12),
};

let results = client.search_recipes(search).await?;

for result in results.recipes {
    let recipe = result.recipe.unwrap();
    println!("{} - Score: {:.2}", recipe.name, result.match_score);
    println!("Matches: {}", result.match_reasons.join(", "));
}
```

## Examples

Run the comprehensive example:

```bash
cargo run --example client_usage
```

This example demonstrates:
1. Configuration loading
2. Client creation
3. Connection testing
4. Recipe CRUD operations
5. Searching
6. Master ingredient management
7. Baking form management
8. Cache statistics
9. Shopping list generation

## Error Types

### `ClientError`

- `ConnectionError(String)` - Connection failed
- `GrpcError(Status)` - gRPC protocol error
- `ServerError(String)` - Server returned error
- `Timeout` - Request timed out
- `RetryLimitExceeded` - Max retry attempts reached
- `InvalidResponse` - Unexpected response format
- `NotFound` - Requested resource not found
- `PhotoUploadError(String)` - Photo upload failed
- `PhotoDownloadError(String)` - Photo download failed
- `CacheError(CacheError)` - Cache operation failed
- `TransportError(TransportError)` - Transport layer error
- `ConfigError(String)` - Configuration error

### `CacheError`

- `Disabled` - Cache is disabled
- `NotFound` - Item not in cache
- `LockError(String)` - Lock acquisition failed
- `Expired` - Item expired

## Performance Considerations

### Caching Strategy

The client implements a multi-tier caching strategy:

1. **Individual Items**: Cached with LRU eviction when limits are reached
2. **Lists**: Cached separately with shorter TTL
3. **Search Results**: Cached by query hash

**Best Practices:**
- Use default TTLs for most cases
- Increase TTLs for rarely-changing data (forms, ingredients)
- Decrease TTLs for frequently-changing data (recipes, searches)
- Monitor cache hit rates with `cache_stats()`
- Clean up periodically with `cleanup_cache()`

### Connection Management

- Connections use automatic retry with exponential backoff
- Failed connections retry up to `max_attempts` times
- Backoff delays increase by `backoff_multiplier` each attempt
- Maximum backoff is capped at `max_delay_ms`

### Timeout Configuration

Different timeouts for different operations:
- **Request timeout**: Normal RPC calls (default: 30s)
- **Upload timeout**: Photo uploads (default: 120s)
- **Download timeout**: Photo downloads (default: 60s)

## Testing

The modules include unit tests. Run with:

```bash
cargo test
```

For integration tests with a running server:

```bash
# Start the server first
cd ../server
cargo run

# In another terminal
cd ../client
cargo test -- --ignored
```

## License

See the main project LICENSE file.
