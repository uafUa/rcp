# Recipe Management Enhancement - Design Document

## Overview

This design implements a comprehensive pastry recipe management system with form-based scaling, advanced search capabilities, ingredient management, and shopping list generation. The system extends the existing client-server architecture while maintaining clean separation of concerns and ensuring precise calculations essential for pastry work.

## Recent Implementation Updates (2026-02)

The current implementation includes the following taxonomy and ingredient enhancements:

1. Taxonomy model expanded from 2 types to 3 types:
   - `category` (recipe classification)
   - `tag` (recipe labeling)
   - `ingredient` (master ingredient classification)
2. Ingredient classification migrated to many-to-many taxonomy associations via `ingredient_taxonomies`.
3. Ingredient list filtering now supports taxonomy-based filtering using `taxonomy_ids` with recursive descendant expansion.
4. Taxonomy management UI now includes separate trees for Categories, Ingredients, and Tags.
5. Inline taxonomy rename behavior updated:
   - clicking a taxonomy name enters inline edit mode
   - blur without changes cancels and closes editor
   - hover/tap highlight is constrained to the text area
6. Ingredient taxonomy usage counts are computed and shown from ingredient associations (not recipe associations).
7. Legacy compatibility remains:
   - `master_ingredients.category` is retained as fallback
   - taxonomy backfill from legacy ingredient categories is performed in migrations
8. Client import workflow (phase 2) updated on Recipes page:
   - file selection supports both `.json` and `.jsonl`
   - dry-run preview includes aggregate counts and recipe-level conflict detection
   - preview supports per-conflict actions: `Update`, `Skip`, `Rename`
   - import uses idempotent upsert strategy:
     - taxonomy/master ingredient entities reuse existing normalized names (create missing only)
     - recipes are created, updated, skipped, or renamed based on conflict actions
   - sub-recipe references are resolved in a second pass using `is_sub_recipe + sub_recipe_ref`, including cross-file dependencies in the same batch
   - provenance/source metadata from `recipe.sources[]` is persisted in dedicated import metadata storage (`recipes.import_metadata_json`) instead of recipe description text
   - original media references from import payloads are persisted in `recipe_original_media` for post-import review/audit
   - unit normalization supports built-in aliases plus optional `unit-mapping.json` override
   - media path resolution supports bundle-relative paths from import file location
   - image upload from `recipe.media[]` runs for newly created recipes and supports update-mode policy selection:
     - `Skip` (idempotent default)
     - `Append` (keep existing + add imported media)
     - `Replace` (delete existing media, then upload imported media)

## Architecture

### High-Level Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│ Flutter Client  │◄──►│  Server (gRPC)  │◄──►│ SQLite Database │
│ (Dart)          │    │  (Rust/tonic)   │    │                 │
│ • Recipe CRUD   │    │ • Recipe API    │    │ • Recipes       │
│ • Inline Scale  │    │ • Form Calc     │    │ • Forms         │
│ • Shopping List │    │ • Ingredient    │    │ • Ingredients   │
│ • Ingredients   │    │   Management    │    │ • Meas. Units   │
│ • Meas. Units   │    │ • Unit Convert  │    │ • Categories    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
        │                        │
        │                        │
        ▼                        ▼
┌─────────────────┐    ┌─────────────────┐
│ Protocol Buffers│    │ tonic (gRPC)    │
│                 │    │                 │
│ • Message Types │    │ • Service Impl  │
│ • Service Def   │    │ • Transport     │
│ • Validation    │    │ • Error Handling│
└─────────────────┘    └─────────────────┘
```

### Component Architecture

#### Client Layer (Flutter/Dart)

Cross-platform client targeting Android, iOS, and Windows desktop. Uses Material Design 3
with a responsive layout (mobile < 768px, tablet 768-1024px, desktop > 1024px).

- **Navigation**: Desktop sidebar includes Recipes, Shopping, Ingredients, Forms, Units, and Taxonomy; mobile bottom navigation keeps the 5 core items (Recipes, Shopping, Ingredients, Forms, Units)
- **Taxonomy Management**: Dedicated taxonomy page with 3 tabs (Categories, Ingredients, Tags)
- **Recipe Detail with Inline Scaling**: Recipe detail page includes a form dropdown above the ingredients list. Selecting a target form recalculates ingredient quantities live based on volume ratio to the recipe's original form.
- **Recipe List**: Grid/list view with text search, taxonomy filters (category/tag), and difficulty filters
- **Shopping List Manager**: Multi-recipe list generation with consolidated ingredients
- **Ingredient Library**: Browse and filter master ingredients by ingredient taxonomy (with legacy category fallback)
- **Form Library**: Browse baking forms by shape type
- **State Management**: Provider pattern (ChangeNotifier) for recipes, ingredients, shopping list, and taxonomy trees
- **Routing**: go_router with ShellRoute for main pages, standalone routes for detail views

#### Replacement Client Evaluation

Flutter remains the active product and behavioral reference. The completed
Rust/Slint evaluation under `client/` is frozen after Slint 1.17.1's stable
Skia/OpenGL Android renderer reproducibly lost frame contents on the physical
Galaxy Tab. WGPU avoided that failure but required an unstable renderer feature
and materially increased debug packaging size.

The approved candidate is a staged Qt 6.11/QML/C++ replacement under
`qt_client/`, governed by `doc/qt-client-migration.md`. Its completed POC is
recorded in `doc/qt-client-poc.md`. It uses Qt Protobuf and Qt GRPC under GPLv3.
The POC recipe library, Stage 1 recipe detail/scaling, Stage 2 ingredient,
baking-form, and measurement-unit libraries, and Stage 3 shopping/taxonomy
workspaces pass on Windows and physical Android. Stage 4 import/media also
passes its Windows live disposable-server contract and the complete Android
document-picker, preview, conflict, rotation, execution, provenance-review, and
background/resume flow on a Galaxy Tab SM-X920. iOS and release gates remain.

The Qt client separates QML presentation, QObject view models, a transport
gateway, generated protobuf/gRPC code, and native platform adapters. A shared
typed reference-library controller owns section data, search, and filter state
for ingredients, baking forms, and measurement units. A session-only shopping
controller owns recipe selection, batch counts, generated rows, and checked
state while the server owns consolidation. A taxonomy controller owns typed
trees, flattening/collapse state, mutation validation, and authoritative reloads
for Category, Ingredient, and Tag data. Import is split into a background bundle
loader, typed preview analysis, an `ImportController` state machine, and an
explicit asynchronous gRPC executor. The executor owns conflict decisions,
two-pass recipe linking, provenance, media policies, and streamed uploads. QML
must not own RPC operation lifetimes or generated wire models directly. Network,
archive, and image work must remain off the Qt GUI thread.

#### Frozen Rust + Slint Evaluation

The evaluated client is implemented under `client/` with separate
transport, state/controller, view-model, import, platform-adapter, and Slint UI
layers. It targets Windows through the Winit backend, Android through
NativeActivity, and iOS through Winit plus Skia. Platform-specific integration
is kept under `client/src/platform/` and `client/platform/` rather than mixed
into import or domain logic.

The client pins Slint 1.17.1. Android currently enables WGPU 29 because the
stable Skia/OpenGL renderer reproducibly lost frame contents during physical
Galaxy Tab testing. The root paints an explicit full-window canvas behind its
safe-area layouts so system-inset regions are not dependent on backend window
background behavior.

- **Connection security**: tonic/rustls validates HTTPS using native trust roots
  and an optional private CA PEM; HTTP remains available for explicit local
  development endpoints.
- **Mobile composition**: root layouts consume Slint safe-area insets, scrollable
  surfaces enable touch drag-panning, and keyboard-aware dialogs avoid the
  platform-reported keyboard rectangle.
- **Lifecycle**: Android resume events invalidate the current connection and
  refresh server-backed state after the initial launch event.
- **Packaging**: Android uses a thin Gradle `RecipeActivity` host around the Rust
  library built by `cargo-apk`; iOS uses a checked-in Xcodegen source that
  delegates device/simulator builds to Cargo. Android release signing reads all
  keystore credentials from environment variables, and debug symbols are removed
  from the staged Rust library before APK packaging.
- **Accessibility**: Slint accessibility metadata is present on custom controls,
  but Slint 1.17.1's Android backend does not publish an Android accessibility
  node tree. TalkBack support is therefore unavailable; by owner decision,
  accessibility parity is a known non-blocking limitation rather than a release gate.
- **Import containers**: JSON and JSONL paths remain supported for desktop and
  development. A bounded, traversal-safe ZIP container keeps manifests, unit
  mappings, and media together for mobile document-provider transfer. Windows
  and Android select these formats natively. Android copies the selected ZIP to
  bounded app-private cache storage before Rust parses it; iOS selection remains
  pending.

#### Server Layer (Rust + gRPC)
- **gRPC Service Layer**: tonic-based service implementations
- **Recipe Service**: Extended CRUD operations with search via gRPC
- **Form Calculator Service**: Volume and scaling calculations
- **Ingredient Service**: Master ingredient management
- **Taxonomy Service**: Hierarchical taxonomy CRUD and tree retrieval with usage counts
- **Measurement Unit Service**: MU CRUD, unit conversion, base-factor lookups
- **Unit Converter**: Stateless conversion via base-factor math (`amount * from_factor / to_factor`)
- **Shopping List Service**: List generation with recursive sub-recipe roll-up
- **Search Engine**: Multi-criteria recipe search
- **Protocol Buffer Definitions**: Shared message types and service contracts

#### Data Layer (SQLite)
- **Enhanced Recipe Schema**: taxonomy-linked categories/tags plus legacy compatibility fields
- **Form Database**: Baking forms with dimensions and volumes
- **Ingredient Master List**: Pastry-specific ingredient properties + ingredient taxonomy assignments
- **Taxonomy Tables**: `taxonomies`, `recipe_taxonomies`, `ingredient_taxonomies`
- **Measurement Units**: Physical-entity-grouped units with base-factor conversion
- **Sub-Recipe References**: Self-referential `sub_recipe_id` FK on ingredients table
- **Search Indexes**: Optimized for fast recipe discovery
- **Import Provenance**: `recipes.import_metadata_json` plus `recipe_original_media` table for source/media traceability

### Taxonomy and Ingredient Classification (Current)

The implementation uses one hierarchical taxonomy table (`taxonomies`) with
`taxonomy_type` values: `category`, `tag`, `ingredient`.

- Recipe associations:
  - `recipe_taxonomies(recipe_id, taxonomy_id)`
- Master ingredient associations:
  - `ingredient_taxonomies(master_ingredient_id, taxonomy_id)`
- Backward compatibility:
  - legacy fields (`recipes.category`, `recipe_tags`, `master_ingredients.category`) remain supported
  - migrations backfill taxonomy links from legacy values

Filtering behavior:

1. Recipe category and tag filtering expands selected taxonomy IDs to include descendants.
2. Ingredient library filtering uses `ListMasterIngredientsRequest.taxonomy_ids` and applies descendant expansion server-side.
3. Multiple selected taxonomy nodes of the same type use OR semantics.

Usage count behavior:

1. Category/tag counts are computed from `recipe_taxonomies`.
2. Ingredient taxonomy counts are computed from `ingredient_taxonomies`.
3. Tree nodes expose both direct and aggregated (including descendants) counts.

Taxonomy inline edit UX:

1. Clicking a node name enters inline rename mode.
2. Losing focus with unchanged value cancels/closes the editor.
3. Name hover/tap highlight is constrained to text width (not full row width).
4. Explicit Move is the cross-platform reparenting operation and excludes the
   selected node plus its descendants from possible parents.
5. Delete requires confirmation and uses server-side child reparenting.

Detailed table-level database mapping for import/migration tooling is documented in:
`doc/import-db-model.md`.

## gRPC Service Architecture

### Protocol Buffer Service Definition

The system uses Protocol Buffers to define the service interface and message types, ensuring type safety and efficient serialization:

```protobuf
syntax = "proto3";
package recipe;

service RecipeService {
  // Recipes
  rpc CreateRecipe(Recipe) returns (CreateRecipeResponse);
  rpc GetRecipe(GetRecipeRequest) returns (GetRecipeResponse);
  rpc ListRecipes(ListRecipesRequest) returns (ListRecipesResponse);
  rpc UpdateRecipe(Recipe) returns (UpdateRecipeResponse);
  rpc DeleteRecipe(DeleteRecipeRequest) returns (DeleteRecipeResponse);
  rpc SearchRecipes(SearchRequest) returns (SearchResponse);
  rpc ScaleRecipe(ScaleRecipeRequest) returns (ScaleRecipeResponse);
  rpc GenerateShoppingList(ShoppingListRequest) returns (ShoppingListResponse);

  // Master ingredients
  rpc GetMasterIngredient(GetMasterIngredientRequest) returns (GetMasterIngredientResponse);
  rpc ListMasterIngredients(ListMasterIngredientsRequest) returns (ListMasterIngredientsResponse);
  rpc CreateMasterIngredient(MasterIngredient) returns (CreateMasterIngredientResponse);
  rpc UpdateMasterIngredient(MasterIngredient) returns (UpdateMasterIngredientResponse);

  // Taxonomy
  rpc ListTaxonomies(ListTaxonomiesRequest) returns (ListTaxonomiesResponse);
  rpc GetTaxonomy(GetTaxonomyRequest) returns (GetTaxonomyResponse);
  rpc CreateTaxonomy(CreateTaxonomyRequest) returns (CreateTaxonomyResponse);
  rpc UpdateTaxonomy(UpdateTaxonomyRequest) returns (UpdateTaxonomyResponse);
  rpc DeleteTaxonomy(DeleteTaxonomyRequest) returns (DeleteTaxonomyResponse);
  rpc MoveTaxonomy(MoveTaxonomyRequest) returns (MoveTaxonomyResponse);
}

enum TaxonomyType {
  TAXONOMY_TYPE_UNSPECIFIED = 0;
  TAXONOMY_TYPE_CATEGORY = 1;
  TAXONOMY_TYPE_TAG = 2;
  TAXONOMY_TYPE_INGREDIENT = 3;
}

message ListMasterIngredientsRequest {
  optional string category = 1;      // legacy compatibility
  optional string search_query = 2;
  repeated int64 taxonomy_ids = 3;   // ingredient taxonomy filters
}
```

### gRPC Service Implementation

The server implements the gRPC service using tonic, Rust's high-performance gRPC framework:

```rust
use tonic::{Request, Response, Status};
use shared::recipe_service_server::RecipeService;

#[derive(Clone)]
pub struct RecipeServiceImpl {
    db: Database,
    form_calculator: FormCalculator,
    search_engine: SearchEngine,
    photo_manager: PhotoManager,
}

#[tonic::async_trait]
impl RecipeService for RecipeServiceImpl {
    async fn create_recipe(
        &self,
        request: Request<Recipe>,
    ) -> Result<Response<CreateRecipeResponse>, Status> {
        let recipe = request.into_inner();
        
        // Validate recipe data
        if recipe.name.is_empty() {
            return Err(Status::invalid_argument("Recipe name is required"));
        }
        
        match self.db.create_recipe(&recipe) {
            Ok(id) => Ok(Response::new(CreateRecipeResponse {
                result: Some(create_recipe_response::Result::Id(id)),
            })),
            Err(e) => Ok(Response::new(CreateRecipeResponse {
                result: Some(create_recipe_response::Result::Error(
                    format!("Failed to create recipe: {}", e)
                )),
            })),
        }
    }
    
    async fn search_recipes(
        &self,
        request: Request<SearchRequest>,
    ) -> Result<Response<SearchResponse>, Status> {
        let search_criteria = request.into_inner();
        
        match self.search_engine.search(&search_criteria) {
            Ok(results) => Ok(Response::new(SearchResponse {
                result: Some(search_response::Result::Results(SearchResults {
                    recipes: results,
                    total_count: results.len() as i32,
                })),
            })),
            Err(e) => Ok(Response::new(SearchResponse {
                result: Some(search_response::Result::Error(
                    format!("Search failed: {}", e)
                )),
            })),
        }
    }
}
```

### Client-Side gRPC Integration (Flutter/Dart)

The Flutter client uses the `grpc` Dart package with protobuf-generated stubs.
The default app flow runs against the gRPC server; mock data mode remains available
only as a development fallback in `RecipeService`.

```dart
// lib/services/grpc_service.dart - Connection management
class GrpcService {
  ClientChannel? _channel;

  Future<void> connect({String host = 'localhost', int port = 50051}) async {
    _channel = ClientChannel(host, port: port,
      options: const ChannelOptions(credentials: ChannelCredentials.insecure()));
  }
}

// lib/services/recipe_service.dart - Business logic with mock fallback
class RecipeService {
  final GrpcService _grpcService;
  bool _useMockData = false;  // Default to live gRPC; keep mock fallback for dev/testing

  Future<List<Recipe>> listRecipes() async {
    if (_useMockData) return mockRecipes;
    // gRPC call when connected
  }

  Future<List<BakingForm>> listBakingForms() async {
    if (_useMockData) return mockBakingForms;
    // gRPC call when connected
  }
}

// State management via Provider pattern
// RecipeProvider, IngredientProvider, ShoppingListProvider
// each wrap RecipeService and expose state via ChangeNotifier
```

### Error Handling and Status Codes

The gRPC implementation uses proper status codes for different error conditions:

```rust
impl From<DatabaseError> for Status {
    fn from(err: DatabaseError) -> Self {
        match err {
            DatabaseError::NotFound => Status::not_found("Recipe not found"),
            DatabaseError::InvalidData(msg) => Status::invalid_argument(msg),
            DatabaseError::Conflict(msg) => Status::already_exists(msg),
            DatabaseError::Internal(msg) => Status::internal(msg),
        }
    }
}
```

### Performance Optimizations

- **Streaming**: Large data transfers use gRPC streaming
- **Connection Pooling**: Client maintains persistent connections
- **Compression**: gRPC compression enabled for large payloads
- **Caching**: Client-side caching reduces server load
- **Batch Operations**: Multiple operations combined into single calls

## Data Models

### Enhanced Recipe Model (Protocol Buffer)

The Recipe model is defined in Protocol Buffers for efficient serialization and cross-language compatibility:

```protobuf
message Recipe {
    optional int64 id = 1;
    string name = 2;
    optional string description = 3;
    optional string category = 4;
    optional string difficulty = 5;
    repeated string tags = 6;
    optional int32 prep_time_minutes = 7;
    optional int32 bake_time_minutes = 8;
    optional int32 bake_temperature = 9;
    optional int32 servings = 10;
    optional string original_form_id = 11;  // Links to BakingForm for inline scaling
    optional string yield_description = 12;
    repeated RecipePhoto photos = 13;
    optional int64 primary_photo_id = 14;
    optional string created_at = 15;
    optional string updated_at = 16;
}
```

The corresponding Rust struct is generated automatically by prost:

```rust
// Generated by prost from the .proto file
#[derive(Clone, PartialEq, ::prost::Message)]
pub struct Recipe {
    #[prost(int64, optional, tag = "1")]
    pub id: ::core::option::Option<i64>,
    #[prost(string, tag = "2")]
    pub name: ::prost::alloc::string::String,
    #[prost(string, optional, tag = "3")]
    pub description: ::core::option::Option<::prost::alloc::string::String>,
    // ... other fields
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct RecipePhoto {
    pub id: Option<i64>,
    pub recipe_id: i64,
    pub filename: String,
    pub original_filename: String,
    pub file_path: String,
    pub thumbnail_path: String,
    pub file_size_bytes: u64,
    pub width: u32,
    pub height: u32,
    pub mime_type: String,
    pub description: Option<String>,
    pub order_index: i32,
    pub is_primary: bool,
    pub created_at: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub enum RecipeCategory {
    Cakes,
    Cookies,
    Breads,
    Tarts,
    Pastries,
    Desserts,
    Custom(String),
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub enum DifficultyLevel {
    Beginner,
    Intermediate,
    Advanced,
    Professional,
}
```

### Baking Form Model

```rust
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct BakingForm {
    pub id: Option<i64>,
    pub name: String,
    pub shape: FormShape,
    pub dimensions: FormDimensions,
    pub volume_ml: f64,
    pub surface_area_cm2: f64,
    pub is_standard: bool, // predefined vs custom
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub enum FormShape {
    Round { diameter_cm: f64, height_cm: f64 },
    Rectangular { length_cm: f64, width_cm: f64, height_cm: f64 },
    Square { side_cm: f64, height_cm: f64 },
    Loaf { length_cm: f64, width_cm: f64, height_cm: f64 },
    Bundt { diameter_cm: f64, height_cm: f64 },
    Custom { volume_ml: f64, surface_area_cm2: f64 },
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct FormDimensions {
    pub volume_ml: f64,
    pub surface_area_cm2: f64,
    pub depth_factor: f64, // affects baking time
}
```

### Enhanced Ingredient Model

```rust
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Ingredient {
    pub id: Option<i64>,
    pub set_id: i64,
    pub master_ingredient_id: Option<i64>, // Link to master ingredient
    pub name: String,
    pub quantity: f64,
    pub unit: String,                       // Backward-compatible text unit
    pub unit_id: Option<i64>,               // FK to measurement_units table
    pub measurement_unit: Option<MeasurementUnit>, // Resolved MU entity
    pub is_sub_recipe: bool,
    pub sub_recipe_id: Option<i64>,         // FK to recipes table (self-referential)
    pub sub_recipe_name: Option<String>,    // Resolved sub-recipe name
    pub sub_recipe_servings: Option<i32>,   // Sub-recipe's servings count
    pub notes: Option<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct MasterIngredient {
    pub id: Option<i64>,
    pub name: String,
    pub category: Option<String>, // Legacy fallback
    pub properties: IngredientProperties,
    pub common_units: Vec<String>,
    pub substitutions: Vec<IngredientSubstitution>,
    pub ingredient_taxonomies: Vec<TaxonomyNode>, // taxonomy_type = ingredient
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct IngredientProperties {
    pub density_g_ml: Option<f64>,
    pub protein_content: Option<f64>,
    pub fat_content: Option<f64>,
    pub moisture_content: Option<f64>,
    pub gluten_content: Option<GlutenLevel>,
}
```

### Search and Filter Models

```rust
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct RecipeSearchCriteria {
    pub text_query: Option<String>,
    pub categories: Vec<String>,     // legacy compatibility
    pub difficulty_levels: Vec<DifficultyLevel>,
    pub tags: Vec<String>,
    pub ingredients: Vec<String>,
    pub max_prep_time: Option<i32>,
    pub max_bake_time: Option<i32>,
    pub min_servings: Option<i32>,
    pub max_servings: Option<i32>,
    pub category_ids: Vec<i64>,     // taxonomy ids
    pub tag_ids: Vec<i64>,          // taxonomy ids
    pub available_forms: Vec<i64>,  // Form IDs user has available
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct IngredientSearchCriteria {
    pub search_query: Option<String>,
    pub legacy_category: Option<String>, // compatibility path
    pub taxonomy_ids: Vec<i64>,          // ingredient taxonomy ids
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct SearchResult {
    pub recipe: Recipe,
    pub match_score: f64,
    pub match_reasons: Vec<String>, // Why this recipe matched
    pub suggested_forms: Vec<BakingForm>, // Alternative forms for this recipe
}
```

### Shopping List Models

```rust
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ShoppingList {
    pub id: Option<i64>,
    pub name: String,
    pub recipes: Vec<ShoppingListRecipe>,
    pub consolidated_ingredients: Vec<ConsolidatedIngredient>,
    pub created_at: String,
    pub notes: Option<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ShoppingListRecipe {
    pub recipe_id: i64,
    pub recipe_name: String,
    pub target_form: BakingForm,
    pub scaling_factor: f64,
    pub quantity: i32, // How many of this recipe to make
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ConsolidatedIngredient {
    pub master_ingredient_id: Option<i64>,
    pub name: String,
    pub total_quantity: f64,
    pub unit: String,
    pub unit_id: Option<i64>,                      // FK to measurement_units
    pub measurement_unit: Option<MeasurementUnit>,  // Resolved MU entity
    pub category: String, // Legacy/free-form category label for display grouping
    pub source_recipes: Vec<String>, // Source chains, e.g. "Fruit Tart > Pastry Cream"
    pub is_checked: bool,
}
```

## Components and Interfaces

### Form Calculator Component

The core innovation of this system - handles all form-based scaling calculations:

```rust
pub struct FormCalculator {
    standard_forms: Vec<BakingForm>,
}

impl FormCalculator {
    pub fn calculate_scaling_factor(&self, from_form: &BakingForm, to_form: &BakingForm) -> f64 {
        // Primary scaling based on volume
        let volume_ratio = to_form.volume_ml / from_form.volume_ml;
        
        // Adjust for surface area differences (affects moisture loss)
        let surface_ratio = to_form.surface_area_cm2 / from_form.surface_area_cm2;
        
        // Complex calculation considering both volume and surface area
        self.calculate_adjusted_scaling(volume_ratio, surface_ratio)
    }
    
    pub fn estimate_baking_adjustments(&self, original_form: &BakingForm, new_form: &BakingForm, 
                                     original_time: i32, original_temp: i32) -> BakingAdjustments {
        // Calculate time and temperature adjustments based on form differences
    }
    
    pub fn scale_ingredients(&self, ingredients: &[Ingredient], scaling_factor: f64) -> Vec<Ingredient> {
        // Scale ingredients with appropriate precision and rounding
    }
}

#[derive(Debug, Clone)]
pub struct BakingAdjustments {
    pub time_adjustment_percent: f64,
    pub temperature_adjustment: i32,
    pub notes: Vec<String>,
}
```

### Search Engine Component

```rust
pub struct RecipeSearchEngine {
    // Full-text search index
    // Category indexes
    // Ingredient indexes
}

impl RecipeSearchEngine {
    pub fn search(&self, criteria: &RecipeSearchCriteria) -> Vec<SearchResult> {
        // Multi-criteria search with scoring
        // Text matching in names and descriptions
        // Ingredient matching
        // Category and tag filtering
        // Time and serving constraints
    }
    
    pub fn suggest_alternatives(&self, recipe_id: i64, available_forms: &[BakingForm]) -> Vec<FormSuggestion> {
        // Suggest alternative forms for a recipe
    }
}
```

### Shopping List Generator

```rust
pub struct ShoppingListGenerator {
    ingredient_consolidator: IngredientConsolidator,
    unit_converter: UnitConverter,
}

impl ShoppingListGenerator {
    pub fn generate_list(&self, recipes: &[ShoppingListRecipe]) -> ShoppingList {
        // Scale each recipe according to target form and quantity
        // Recursively expand sub-recipe ingredients (see Sub-Recipe Architecture)
        // Convert same-entity units to base unit before consolidation
        // Consolidate duplicate ingredients using unit_id as consolidation key
        // Track source chains (e.g., "Fruit Tart > Pastry Cream")
        // Organize by ingredient category
    }

    fn get_recipe_ingredients_recursive(
        &self, recipe_id: i64, scaling: f64,
        source_chain: &str, seen_ids: &mut HashSet<i64>, depth: usize,
    ) -> Vec<FlatIngredient> {
        // Depth guard: max 10 levels to prevent runaway recursion
        // Cycle detection: skip if recipe_id already in seen_ids
        // For is_sub_recipe ingredients: recursively expand with
        //   sub_scaling = scaling * ingredient.quantity / sub_recipe.servings
        // For regular ingredients: scale quantity and collect
    }

    pub fn optimize_quantities(&self, ingredients: &[ConsolidatedIngredient]) -> Vec<ConsolidatedIngredient> {
        // Round to practical purchase quantities
        // Suggest bulk buying opportunities
    }
}
```

## Measurement Units Architecture

### Data Model

Each measurement unit belongs to a physical entity (weight, volume, count, length, temperature) and stores a conversion factor relative to that entity's base unit.

```
measurement_units
├── id              INTEGER PRIMARY KEY
├── name            TEXT NOT NULL UNIQUE        (e.g., "kilogram")
├── abbreviation    TEXT NOT NULL UNIQUE        (e.g., "kg")
├── physical_entity TEXT NOT NULL               (weight|volume|count|length|temperature)
├── to_base_factor  REAL NOT NULL               (e.g., 1000.0 for kg→g)
├── description     TEXT                        (optional)
└── is_base_unit    INTEGER NOT NULL DEFAULT 0  (exactly one per entity)
```

**Base units**: gram (weight), milliliter (volume), piece (count)

### Conversion Formula

All conversions go through the base unit for the physical entity:

```
result = amount × from_unit.to_base_factor / to_unit.to_base_factor
```

Example: Convert 2.5 kg to ounces:
```
2.5 × 1000.0 / 28.3495 = 88.18 oz
```

Conversions are only valid within the same physical entity. Attempting to convert between different entities (e.g., weight → volume) returns an error.

### Unit-Aware Rounding

The `UnitConverter::smart_round()` function applies entity-specific precision:
- **Weight**: round to 1g for amounts > 10g, 0.1g for smaller amounts
- **Volume**: round to 1ml for amounts > 50ml, 0.1ml for smaller amounts
- **Count**: round to nearest 0.25

### Integration Points

1. **Ingredient storage**: `ingredients.unit_id` FK references `measurement_units.id`. The text `ingredients.unit` field is kept for backward compatibility and display.
2. **Ingredient creation**: If only a text `unit` is provided, the server auto-resolves `unit_id` by matching `measurement_units.abbreviation`.
3. **Shopping list consolidation**: When merging ingredients with different units of the same physical entity, quantities are converted to the base unit before summing.
4. **Inline scaling**: Scaled quantities use `smart_round()` for display-friendly values.
5. **gRPC API**: 6 RPCs for CRUD, plus `ConvertUnit` for ad-hoc conversion.

### Seeded Units (18 total)

| Entity | Units |
|--------|-------|
| Weight | g (base), kg, mg, oz, lb |
| Volume | ml (base), L, tsp, tbsp, cup, fl oz, dl |
| Count  | pc (base), dozen, pinch, sprig, whole, batch |

---

## Sub-Recipe Architecture

### Concept

A sub-recipe is a recipe used as an ingredient in another recipe. For example, a "Classic Fruit Tart" recipe might include "Pastry Cream" as a sub-recipe ingredient. The sub-recipe is a full recipe with its own ingredients, instructions, and servings count.

### Data Model

Sub-recipes use existing fields on the `ingredients` table:

```
ingredients
├── ...
├── is_sub_recipe   INTEGER NOT NULL DEFAULT 0  (1 = sub-recipe reference)
├── sub_recipe_id   INTEGER                     (FK → recipes.id)
└── quantity         REAL                        (number of batches/servings to use)
```

When `is_sub_recipe = 1`, the ingredient row references another recipe via `sub_recipe_id`. The `quantity` field indicates how many batches of the sub-recipe to include. The `name` field stores the sub-recipe name for display, and `unit` is typically "batch".

### Resolution Flow

When fetching a recipe's ingredients (`get_ingredients`):

```
1. Read ingredient rows from DB
2. For each row where is_sub_recipe = 1:
   a. Fetch sub_recipe_id → get recipe name and servings
   b. Populate sub_recipe_name and sub_recipe_servings on the response
3. Client can then:
   a. Display the sub-recipe as an expandable row
   b. Show the sub-recipe's own ingredients (indented, scaled)
   c. Link to the sub-recipe's detail page
```

### Recursive Expansion (Shopping List)

When generating a shopping list, sub-recipe ingredients are recursively expanded into flat ingredient lists:

```
expand(recipe, scaling_factor, source_chain, seen_ids, depth):
  if depth > 10 or recipe.id in seen_ids: STOP (cycle/depth guard)
  add recipe.id to seen_ids

  for each ingredient in recipe:
    if ingredient.is_sub_recipe:
      sub_scaling = scaling_factor × ingredient.quantity / sub_recipe.servings
      expand(sub_recipe, sub_scaling, source_chain + " > " + sub_recipe.name, seen_ids, depth+1)
    else:
      emit FlatIngredient {
        name, quantity × scaling_factor, unit, unit_id,
        source: source_chain
      }

  remove recipe.id from seen_ids  // allow same sub-recipe in parallel branches
```

**Cycle detection**: Uses `HashSet<i64>` of recipe IDs currently in the expansion stack. If a recipe appears again, expansion stops for that branch.

**Depth guard**: Maximum 10 levels of nesting to prevent runaway recursion.

**Source chain tracking**: Each expanded ingredient carries a source chain string (e.g., "Classic Fruit Tart > Pastry Cream") displayed in the shopping list UI.

### Sample Data

The system seeds two recipes demonstrating sub-recipe composition:

- **Pastry Cream** (category: "Components", servings: 4) — 6 ingredients: milk, sugar, egg yolks, cornstarch, butter, vanilla
- **Classic Fruit Tart** (category: "Tarts", servings: 8) — includes Pastry Cream as a sub-recipe ingredient (1 batch), plus its own direct ingredients (flour, butter, sugar, egg, mixed berries, apricot jam)

---

### Photo Management Component

```rust
pub struct PhotoManager {
    storage_path: String,
    thumbnail_size: (u32, u32),
    max_file_size: u64,
}

impl PhotoManager {
    pub fn upload_photo(&self, recipe_id: i64, image_data: &[u8], filename: &str) -> Result<RecipePhoto, PhotoError> {
        // Validate image format and size
        // Generate unique filename to prevent conflicts
        // Create thumbnail version
        // Save both original and thumbnail
        // Return RecipePhoto metadata
    }
    
    pub fn delete_photo(&self, photo: &RecipePhoto) -> Result<(), PhotoError> {
        // Remove both original and thumbnail files
        // Clean up database references
    }
    
    pub fn get_photo_path(&self, photo: &RecipePhoto, thumbnail: bool) -> String {
        // Return file system path for photo or thumbnail
    }
    
    pub fn optimize_photo(&self, photo: &RecipePhoto) -> Result<(), PhotoError> {
        // Compress image for better performance
        // Regenerate thumbnail if needed
    }
    
    pub fn reorder_photos(&self, recipe_id: i64, photo_order: Vec<i64>) -> Result<(), PhotoError> {
        // Update order_index for recipe photos
        // Validate photo ownership
    }
}

#[derive(Debug)]
pub enum PhotoError {
    InvalidFormat,
    FileTooLarge,
    StorageError(String),
    NotFound,
    PermissionDenied,
}
```

### Client-Side Cache Manager

```rust
use std::collections::HashMap;
use std::time::{Duration, Instant};
use tokio::sync::RwLock;

pub struct CacheManager {
    recipe_cache: RwLock<HashMap<i64, CachedItem<Recipe>>>,
    recipe_details_cache: RwLock<HashMap<i64, CachedItem<RecipeWithDetails>>>,
    search_cache: RwLock<HashMap<String, CachedItem<Vec<SearchResult>>>>,
    form_cache: RwLock<HashMap<i64, CachedItem<BakingForm>>>,
    ingredient_cache: RwLock<HashMap<i64, CachedItem<MasterIngredient>>>,
    photo_cache: RwLock<HashMap<i64, CachedItem<Vec<u8>>>>, // Photo data cache
    shopping_list_cache: RwLock<HashMap<i64, CachedItem<ShoppingList>>>,
    cache_config: CacheConfig,
}

#[derive(Debug, Clone)]
pub struct CachedItem<T> {
    pub data: T,
    pub cached_at: Instant,
    pub last_accessed: Instant,
    pub access_count: u32,
    pub etag: Option<String>, // For server-side change detection
}

#[derive(Debug, Clone)]
pub struct CacheConfig {
    pub recipe_ttl: Duration,
    pub search_ttl: Duration,
    pub photo_ttl: Duration,
    pub max_memory_mb: usize,
    pub max_photo_cache_items: usize,
    pub cleanup_interval: Duration,
}

impl Default for CacheConfig {
    fn default() -> Self {
        Self {
            recipe_ttl: Duration::from_secs(300), // 5 minutes
            search_ttl: Duration::from_secs(60),  // 1 minute
            photo_ttl: Duration::from_secs(3600), // 1 hour
            max_memory_mb: 100,
            max_photo_cache_items: 50,
            cleanup_interval: Duration::from_secs(60),
        }
    }
}

impl CacheManager {
    pub fn new(config: CacheConfig) -> Self {
        let cache_manager = Self {
            recipe_cache: RwLock::new(HashMap::new()),
            recipe_details_cache: RwLock::new(HashMap::new()),
            search_cache: RwLock::new(HashMap::new()),
            form_cache: RwLock::new(HashMap::new()),
            ingredient_cache: RwLock::new(HashMap::new()),
            photo_cache: RwLock::new(HashMap::new()),
            shopping_list_cache: RwLock::new(HashMap::new()),
            cache_config: config,
        };
        
        // Start background cleanup task
        cache_manager.start_cleanup_task();
        cache_manager
    }
    
    // Recipe caching
    pub async fn get_recipe(&self, id: i64) -> Option<Recipe> {
        let mut cache = self.recipe_cache.write().await;
        if let Some(item) = cache.get_mut(&id) {
            if !self.is_expired(&item.cached_at, self.cache_config.recipe_ttl) {
                item.last_accessed = Instant::now();
                item.access_count += 1;
                return Some(item.data.clone());
            } else {
                cache.remove(&id);
            }
        }
        None
    }
    
    pub async fn cache_recipe(&self, recipe: Recipe) {
        if let Some(id) = recipe.id {
            let mut cache = self.recipe_cache.write().await;
            cache.insert(id, CachedItem {
                data: recipe,
                cached_at: Instant::now(),
                last_accessed: Instant::now(),
                access_count: 1,
                etag: None,
            });
        }
    }
    
    // Recipe details caching (with ingredients, steps, photos)
    pub async fn get_recipe_details(&self, id: i64) -> Option<RecipeWithDetails> {
        let mut cache = self.recipe_details_cache.write().await;
        if let Some(item) = cache.get_mut(&id) {
            if !self.is_expired(&item.cached_at, self.cache_config.recipe_ttl) {
                item.last_accessed = Instant::now();
                item.access_count += 1;
                return Some(item.data.clone());
            } else {
                cache.remove(&id);
            }
        }
        None
    }
    
    pub async fn cache_recipe_details(&self, recipe_details: RecipeWithDetails) {
        if let Some(id) = recipe_details.recipe.id {
            let mut cache = self.recipe_details_cache.write().await;
            cache.insert(id, CachedItem {
                data: recipe_details,
                cached_at: Instant::now(),
                last_accessed: Instant::now(),
                access_count: 1,
                etag: None,
            });
        }
    }
    
    // Search result caching
    pub async fn get_search_results(&self, query_hash: &str) -> Option<Vec<SearchResult>> {
        let mut cache = self.search_cache.write().await;
        if let Some(item) = cache.get_mut(query_hash) {
            if !self.is_expired(&item.cached_at, self.cache_config.search_ttl) {
                item.last_accessed = Instant::now();
                item.access_count += 1;
                return Some(item.data.clone());
            } else {
                cache.remove(query_hash);
            }
        }
        None
    }
    
    pub async fn cache_search_results(&self, query_hash: String, results: Vec<SearchResult>) {
        let mut cache = self.search_cache.write().await;
        cache.insert(query_hash, CachedItem {
            data: results,
            cached_at: Instant::now(),
            last_accessed: Instant::now(),
            access_count: 1,
            etag: None,
        });
    }
    
    // Photo caching (binary data)
    pub async fn get_photo(&self, photo_id: i64) -> Option<Vec<u8>> {
        let mut cache = self.photo_cache.write().await;
        if let Some(item) = cache.get_mut(&photo_id) {
            if !self.is_expired(&item.cached_at, self.cache_config.photo_ttl) {
                item.last_accessed = Instant::now();
                item.access_count += 1;
                return Some(item.data.clone());
            } else {
                cache.remove(&photo_id);
            }
        }
        None
    }
    
    pub async fn cache_photo(&self, photo_id: i64, photo_data: Vec<u8>) {
        let mut cache = self.photo_cache.write().await;
        
        // Enforce photo cache size limit
        if cache.len() >= self.cache_config.max_photo_cache_items {
            self.evict_least_used_photos(&mut cache).await;
        }
        
        cache.insert(photo_id, CachedItem {
            data: photo_data,
            cached_at: Instant::now(),
            last_accessed: Instant::now(),
            access_count: 1,
            etag: None,
        });
    }
    
    // Form caching
    pub async fn get_form(&self, id: i64) -> Option<BakingForm> {
        let cache = self.form_cache.read().await;
        cache.get(&id).map(|item| item.data.clone())
    }
    
    pub async fn cache_form(&self, form: BakingForm) {
        if let Some(id) = form.id {
            let mut cache = self.form_cache.write().await;
            cache.insert(id, CachedItem {
                data: form,
                cached_at: Instant::now(),
                last_accessed: Instant::now(),
                access_count: 1,
                etag: None,
            });
        }
    }
    
    // Cache invalidation
    pub async fn invalidate_recipe(&self, id: i64) {
        let mut recipe_cache = self.recipe_cache.write().await;
        let mut details_cache = self.recipe_details_cache.write().await;
        recipe_cache.remove(&id);
        details_cache.remove(&id);
    }
    
    pub async fn invalidate_search_cache(&self) {
        let mut cache = self.search_cache.write().await;
        cache.clear();
    }
    
    pub async fn clear_all_caches(&self) {
        let mut recipe_cache = self.recipe_cache.write().await;
        let mut details_cache = self.recipe_details_cache.write().await;
        let mut search_cache = self.search_cache.write().await;
        let mut photo_cache = self.photo_cache.write().await;
        let mut shopping_cache = self.shopping_list_cache.write().await;
        
        recipe_cache.clear();
        details_cache.clear();
        search_cache.clear();
        photo_cache.clear();
        shopping_cache.clear();
    }
    
    // Cache management utilities
    fn is_expired(&self, cached_at: &Instant, ttl: Duration) -> bool {
        cached_at.elapsed() > ttl
    }
    
    async fn evict_least_used_photos(&self, cache: &mut HashMap<i64, CachedItem<Vec<u8>>>) {
        // Remove 25% of least recently used photos
        let mut items: Vec<_> = cache.iter().collect();
        items.sort_by_key(|(_, item)| item.last_accessed);
        
        let remove_count = cache.len() / 4;
        for (id, _) in items.iter().take(remove_count) {
            cache.remove(id);
        }
    }
    
    fn start_cleanup_task(&self) {
        // Background task to periodically clean expired items
        // Implementation would spawn a tokio task
    }
    
    // Cache statistics for monitoring
    pub async fn get_cache_stats(&self) -> CacheStats {
        let recipe_count = self.recipe_cache.read().await.len();
        let details_count = self.recipe_details_cache.read().await.len();
        let search_count = self.search_cache.read().await.len();
        let photo_count = self.photo_cache.read().await.len();
        
        CacheStats {
            recipe_count,
            details_count,
            search_count,
            photo_count,
            estimated_memory_mb: self.estimate_memory_usage().await,
        }
    }
    
    async fn estimate_memory_usage(&self) -> usize {
        // Rough estimation of cache memory usage
        let photo_cache = self.photo_cache.read().await;
        let photo_memory: usize = photo_cache.values()
            .map(|item| item.data.len())
            .sum();
        
        // Add rough estimates for other caches
        photo_memory / (1024 * 1024) + 10 // Convert to MB and add overhead
    }
}

#[derive(Debug)]
pub struct CacheStats {
    pub recipe_count: usize,
    pub details_count: usize,
    pub search_count: usize,
    pub photo_count: usize,
    pub estimated_memory_mb: usize,
}

// gRPC-aware service layer with caching
pub struct CachedRecipeService {
    client: RecipeServiceClient<Channel>,
    cache: CacheManager,
}

impl CachedRecipeService {
    pub async fn new(server_addr: &str, cache: CacheManager) -> Result<Self, Box<dyn std::error::Error>> {
        let channel = Channel::from_shared(server_addr.to_string())?
            .connect()
            .await?;
        let client = RecipeServiceClient::new(channel);
        
        Ok(Self { client, cache })
    }
    
    pub async fn get_recipe(&mut self, id: i64) -> Result<Option<RecipeWithDetails>, String> {
        // Try cache first
        if let Some(cached) = self.cache.get_recipe_details(id).await {
            return Ok(Some(cached));
        }
        
        // Fetch from server via gRPC
        let request = GetRecipeRequest { id };
        match self.client.get_recipe(request).await {
            Ok(response) => {
                let response = response.into_inner();
                match response.result {
                    Some(get_recipe_response::Result::Recipe(recipe_details)) => {
                        // Cache the result
                        self.cache.cache_recipe_details(recipe_details.clone()).await;
                        Ok(Some(recipe_details))
                    }
                    Some(get_recipe_response::Result::Error(e)) => Err(e),
                    None => Ok(None),
                }
            }
            Err(status) => Err(format!("gRPC error: {}", status.message())),
        }
    }
    
    pub async fn search_recipes(&mut self, criteria: &RecipeSearchCriteria) -> Result<Vec<SearchResult>, String> {
        // Create cache key from search criteria
        let query_hash = self.hash_search_criteria(criteria);
        
        // Try cache first
        if let Some(cached) = self.cache.get_search_results(&query_hash).await {
            return Ok(cached);
        }
        
        // Fetch from server via gRPC
        let request = SearchRequest {
            criteria: Some(criteria.clone()),
        };
        match self.client.search_recipes(request).await {
            Ok(response) => {
                let response = response.into_inner();
                match response.result {
                    Some(search_response::Result::Results(search_results)) => {
                        let results = search_results.recipes;
                        // Cache the results
                        self.cache.cache_search_results(query_hash, results.clone()).await;
                        Ok(results)
                    }
                    Some(search_response::Result::Error(e)) => Err(e),
                    None => Ok(Vec::new()),
                }
            }
            Err(status) => Err(format!("gRPC error: {}", status.message())),
        }
    }
    
    fn hash_search_criteria(&self, criteria: &RecipeSearchCriteria) -> String {
        // Create a hash of the search criteria for cache key
        use std::collections::hash_map::DefaultHasher;
        use std::hash::{Hash, Hasher};
        
        let mut hasher = DefaultHasher::new();
        format!("{:?}", criteria).hash(&mut hasher);
        format!("{:x}", hasher.finish())
    }
}
```

## User Interface Design

### Recipe List View

Desktop shows a grid of recipe cards; mobile shows a list with thumbnail+title rows.
Filter chips for category and difficulty, plus a search field.

```
┌─────────────────────────────────────────────────────────────┐
│ Search: [_______________]                                   │
│ [All] [Bread] [Cake] [Pastry] [Dessert]   Difficulty: [All▼]│
├─────────────────────────────────────────────────────────────┤
│ ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│ │ [Photo]      │  │ [Photo]      │  │ [Photo]      │       │
│ │              │  │              │  │              │       │
│ │ Sourdough    │  │ Croissants   │  │ Lava Cake    │       │
│ │ 24h | Adv.   │  │ 12h | Adv.   │  │ 30m | Inter. │       │
│ │ [sourdough]  │  │ [laminated]  │  │ [chocolate]  │       │
│ └──────────────┘  └──────────────┘  └──────────────┘       │
│                                                             │
│ Clicking a card navigates to the recipe detail page.        │
│ Broken/missing images show a restaurant icon placeholder.   │
└─────────────────────────────────────────────────────────────┘
```

### Recipe Detail View

Desktop layout shows header+actions on the left, ingredients+instructions on the right.
Mobile stacks all sections vertically. The hero image fills a SliverAppBar.

```
┌─────────────────────────────────────────────────────────────┐
│ [<- Back]           [Hero Photo - SliverAppBar]             │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  LEFT COLUMN                │  RIGHT COLUMN                 │
│                             │                               │
│  Chocolate Layer Cake       │  Ingredients                  │
│  Rich, moist chocolate...   │  ┌ Scale to form: [▼ ...] ┐  │
│                             │  │ (i) Original form: ...  │  │
│  [dessert] [Intermediate]   │  └────────────────────────┘  │
│  29 min  |  4 servings      │  ──────────────────────────  │
│                             │  ● 200 g Dark chocolate      │
│  [Add to Shopping List]     │  ● 100 g Unsalted butter     │
│                             │  ● 3 pc Eggs                  │
│                             │  ● ...                        │
│                             │                               │
│                             │  Instructions                 │
│                             │  1. Preheat oven to 220°C...  │
│                             │  2. Melt chocolate and...     │
└─────────────────────────────────────────────────────────────┘
```

### Inline Form Scaling (Embedded in Recipe Detail)

Scaling is integrated directly into the recipe detail page rather than a separate view.
A form dropdown appears above the ingredients list for recipes that have an `original_form_id`.

```
┌─────────────────────────────────────────────────────────────┐
│ Ingredients                                                 │
├─────────────────────────────────────────────────────────────┤
│ Scale to form:                                              │
│ ┌─────────────────────────────────────────────────────────┐ │
│ │ Round 24cm (3170ml)                               [▼]  │ │
│ └─────────────────────────────────────────────────────────┘ │
│ (i) Original form: Round 20cm                      1.44x   │
│                                                             │
│ ─────────────────────────────────────────────────────────── │
│                                                             │
│ ● 324 g  Self-raising flour  [was 225]                     │
│ ● 324 g  Caster sugar  [was 225]                           │
│ ● 324 g  Unsalted butter (softened)  [was 225]             │
│ ● 5.8 pc  Eggs  [was 4]                                    │
│ ● 1.4 tsp  Vanilla extract  [was 1]                        │
│ ● 216 g  Strawberry jam  [was 150]                          │
│ ● 288 ml  Whipped cream  [was 200]                          │
│                                                             │
│ Dropdown items show:                                        │
│  - Round 20cm (2200ml)  (original form)  <- bold, blue     │
│  - Round 24cm (3170ml)                                      │
│  - Round 26cm (3720ml)                                      │
│  - Rectangular 30x20cm (3000ml)                             │
│  - ...                                                      │
└─────────────────────────────────────────────────────────────┘

When original form is selected (or no form selected):
  - Ingredients show original quantities (no "[was X]" suffix)
  - Bullet dots are blue
  - Text: "Showing original quantities"

When a different form is selected:
  - Ingredients show scaled quantities in green
  - Each line appends "[was X]" showing the original amount
  - Below dropdown: "Original form: <name>" + scaling factor badge
```

### Shopping List Interface

```
┌─────────────────────────────────────────────────────────────┐
│ Shopping List: "Weekend Baking"                              │
│ Created: Today   3 recipes   Scaled for: 8" pans            │
├─────────────────────────────────────────────────────────────┤
│ FLOURS & STARCHES                                           │
│ ☐ All-purpose flour   850g                                  │
│   Source: Choc Cake, Vanilla, Fruit Tart                    │
│ ☐ Cake flour          200g                                  │
│   Source: Vanilla Cake                                      │
│ ☐ Cornstarch           40g                                  │
│   Source: Fruit Tart > Pastry Cream                         │
│                                                             │
│ FATS & DAIRY                                                │
│ ☐ Unsalted butter     450g                                  │
│   Source: All recipes, Fruit Tart > Pastry Cream            │
│ ☐ Heavy cream        500ml                                  │
│   Source: Choc Cake frosting                                │
│ ☐ Whole Milk         500ml                                  │
│   Source: Fruit Tart > Pastry Cream                         │
│ ☐ Eggs               12 pc                                  │
│   Source: All recipes                                       │
│                                                             │
│ [Export PDF] [Share] [Mark All Bought] [Clear Checked]      │
│                                    [Group by source]        │
└─────────────────────────────────────────────────────────────┘

Source chain shows ">" separators for sub-recipe origins.
When an ingredient appears from both direct and sub-recipe sources,
all chains are listed (e.g., "Fruit Tart, Fruit Tart > Pastry Cream").
```

## Testing Strategy

### gRPC Service Testing

The gRPC services are tested at multiple levels to ensure reliability and performance:

#### Unit Tests
```rust
#[cfg(test)]
mod tests {
    use super::*;
    use tonic::Request;
    
    #[tokio::test]
    async fn test_create_recipe_success() {
        let db = Database::new_in_memory().unwrap();
        let service = RecipeServiceImpl::new(db);
        
        let recipe = Recipe {
            id: None,
            name: "Test Recipe".to_string(),
            description: Some("A test recipe".to_string()),
            ..Default::default()
        };
        
        let request = Request::new(recipe);
        let response = service.create_recipe(request).await.unwrap();
        let response = response.into_inner();
        
        match response.result {
            Some(create_recipe_response::Result::Id(id)) => {
                assert!(id > 0);
            }
            _ => panic!("Expected recipe ID"),
        }
    }
    
    #[tokio::test]
    async fn test_create_recipe_validation() {
        let db = Database::new_in_memory().unwrap();
        let service = RecipeServiceImpl::new(db);
        
        let recipe = Recipe {
            name: "".to_string(), // Invalid empty name
            ..Default::default()
        };
        
        let request = Request::new(recipe);
        let result = service.create_recipe(request).await;
        
        assert!(result.is_err());
        assert_eq!(result.unwrap_err().code(), tonic::Code::InvalidArgument);
    }
}
```

#### Integration Tests
```rust
#[cfg(test)]
mod integration_tests {
    use super::*;
    use tonic::transport::Server;
    use tokio::net::TcpListener;
    
    async fn start_test_server() -> String {
        let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
        let addr = listener.local_addr().unwrap();
        
        let db = Database::new_in_memory().unwrap();
        let service = RecipeServiceImpl::new(db);
        
        tokio::spawn(async move {
            Server::builder()
                .add_service(RecipeServiceServer::new(service))
                .serve_with_incoming(tokio_stream::wrappers::TcpListenerStream::new(listener))
                .await
                .unwrap();
        });
        
        format!("http://{}", addr)
    }
    
    #[tokio::test]
    async fn test_full_recipe_workflow() {
        let server_addr = start_test_server().await;
        tokio::time::sleep(tokio::time::Duration::from_millis(100)).await;
        
        let channel = Channel::from_shared(server_addr).unwrap()
            .connect()
            .await
            .unwrap();
        let mut client = RecipeServiceClient::new(channel);
        
        // Create recipe
        let recipe = Recipe {
            name: "Integration Test Recipe".to_string(),
            description: Some("Testing gRPC integration".to_string()),
            ..Default::default()
        };
        
        let response = client.create_recipe(recipe.clone()).await.unwrap();
        let recipe_id = match response.into_inner().result {
            Some(create_recipe_response::Result::Id(id)) => id,
            _ => panic!("Failed to create recipe"),
        };
        
        // Get recipe
        let get_request = GetRecipeRequest { id: recipe_id };
        let response = client.get_recipe(get_request).await.unwrap();
        let retrieved_recipe = match response.into_inner().result {
            Some(get_recipe_response::Result::Recipe(details)) => details,
            _ => panic!("Failed to get recipe"),
        };
        
        assert_eq!(retrieved_recipe.recipe.unwrap().name, recipe.name);
    }
}
```

## Error Handling

### gRPC Error Handling

The system implements comprehensive error handling for gRPC operations:

```rust
// Custom error types for different failure modes
#[derive(Debug, thiserror::Error)]
pub enum RecipeError {
    #[error("Recipe not found: {id}")]
    NotFound { id: i64 },
    
    #[error("Invalid recipe data: {message}")]
    InvalidData { message: String },
    
    #[error("Database error: {source}")]
    Database { source: DatabaseError },
    
    #[error("Network error: {source}")]
    Network { source: tonic::Status },
    
    #[error("Serialization error: {source}")]
    Serialization { source: prost::DecodeError },
}

// Convert to gRPC status codes
impl From<RecipeError> for tonic::Status {
    fn from(err: RecipeError) -> Self {
        match err {
            RecipeError::NotFound { .. } => {
                tonic::Status::not_found(err.to_string())
            }
            RecipeError::InvalidData { .. } => {
                tonic::Status::invalid_argument(err.to_string())
            }
            RecipeError::Database { .. } => {
                tonic::Status::internal(err.to_string())
            }
            RecipeError::Network { source } => source,
            RecipeError::Serialization { .. } => {
                tonic::Status::invalid_argument(err.to_string())
            }
        }
    }
}
```

### Client-Side Error Recovery

```rust
impl RecipeClient {
    async fn create_recipe_with_retry(&mut self, recipe: Recipe, max_retries: u32) -> Result<i64, RecipeError> {
        let mut attempts = 0;
        
        loop {
            match self.client.create_recipe(recipe.clone()).await {
                Ok(response) => {
                    let response = response.into_inner();
                    match response.result {
                        Some(create_recipe_response::Result::Id(id)) => return Ok(id),
                        Some(create_recipe_response::Result::Error(e)) => {
                            return Err(RecipeError::InvalidData { message: e });
                        }
                        None => {
                            return Err(RecipeError::InvalidData { 
                                message: "No response from server".to_string() 
                            });
                        }
                    }
                }
                Err(status) => {
                    attempts += 1;
                    
                    // Retry on transient errors
                    if attempts < max_retries && self.is_retryable_error(&status) {
                        let delay = std::time::Duration::from_millis(100 * attempts as u64);
                        tokio::time::sleep(delay).await;
                        continue;
                    }
                    
                    return Err(RecipeError::Network { source: status });
                }
            }
        }
    }
    
    fn is_retryable_error(&self, status: &tonic::Status) -> bool {
        matches!(
            status.code(),
            tonic::Code::Unavailable | tonic::Code::DeadlineExceeded | tonic::Code::Internal
        )
    }
}
```

### Form Scaling Validation
- Warn when scaling factor is extreme (< 0.25× or > 4×)
- Alert for ingredient quantities that become impractical (< 1g or > 2kg)
- Validate that target form can physically contain the scaled recipe
- Check for ingredients that don't scale linearly (leavening agents)

### Search Performance
- Implement search result caching
- Use database indexes for common search patterns
- Limit search results to prevent UI overload
- Provide search suggestions and auto-complete

### Data Consistency
- Validate form dimensions and calculate volumes automatically
- Ensure ingredient master list consistency across recipes
- Handle recipe deletion with form and shopping list references
- Backup and restore functionality for recipe collections

## Testing Strategy

### Unit Tests
- Form calculation accuracy with various shapes and sizes
- Ingredient scaling with different units and quantities
- Search algorithm correctness and performance
- Shopping list consolidation logic

### Integration Tests
- End-to-end recipe scaling workflow
- Multi-recipe shopping list generation
- Search with complex filter combinations
- Form database management operations

### User Acceptance Tests
- Professional baker workflow validation
- Form scaling accuracy verification
- Search result relevance testing
- Shopping list practical usability

This design provides a solid foundation for implementing sophisticated pastry recipe management with the precision and flexibility that professional baking requires.
