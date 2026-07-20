mod calculator;
mod config;
mod database;
mod photo;
mod search;
mod services;
mod shopping;

use config::ServerConfig;
use database::Database;
use services::RecipeServiceImpl;
use shared::RecipeServiceServer;
use std::fs;
use std::path::Path;
use std::sync::{Arc, Mutex};
use tonic::transport::Server;

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    // Initialize logging
    tracing_subscriber::fmt::init();

    tracing::info!("Starting Recipe Management Server...");

    // Load configuration
    let config_path = "config.toml";
    let config = if Path::new(config_path).exists() {
        tracing::info!("Loading configuration from {}", config_path);
        ServerConfig::load(config_path)?
    } else {
        tracing::info!("No config file found, using defaults");
        let config = ServerConfig::default();
        config.save(config_path)?;
        tracing::info!("Created default config at {}", config_path);
        config
    };

    // Ensure data directories exist
    if let Some(parent) = Path::new(&config.database.path).parent() {
        fs::create_dir_all(parent)?;
    }
    fs::create_dir_all(&config.photos.storage_path)?;

    // Initialize database
    tracing::info!("Initializing database at {}", config.database.path);
    let db = Database::new(&config.database.path)?;
    let db = Arc::new(Mutex::new(db));

    // Populate sample data if database is empty
    if should_populate_sample_data(&db)? {
        tracing::info!("Database is empty, populating with sample data...");
        populate_sample_data(&db)?;
        tracing::info!("Sample data populated successfully");
    }

    // Create gRPC service
    let service = RecipeServiceImpl::new(db.clone(), config.photos.storage_path.clone())?;

    let addr = config.server_address().parse()?;
    tracing::info!("Server listening on {}", addr);

    // Start gRPC server
    Server::builder()
        .add_service(RecipeServiceServer::new(service))
        .serve(addr)
        .await?;

    Ok(())
}

fn should_populate_sample_data(
    db: &Arc<Mutex<Database>>,
) -> Result<bool, Box<dyn std::error::Error>> {
    let db = db.lock().unwrap();
    let count: i32 = db
        .get_connection()
        .query_row("SELECT COUNT(*) FROM recipes", [], |row| row.get(0))?;
    Ok(count == 0)
}

fn populate_sample_data(db: &Arc<Mutex<Database>>) -> Result<(), Box<dyn std::error::Error>> {
    let mut db = db.lock().unwrap();
    let conn = db.get_mut_connection();

    // Schema initialization normally seeds units first. Keep this fallback for
    // older databases whose schema exists but whose unit table is still empty.
    let unit_count: i64 = conn.query_row("SELECT COUNT(*) FROM measurement_units", [], |row| {
        row.get(0)
    })?;
    if unit_count == 0 {
        populate_measurement_units(conn)?;
    }

    // Populate standard baking forms
    populate_baking_forms(conn)?;

    // Populate master ingredients
    populate_master_ingredients(conn)?;

    // Populate ingredient taxonomy nodes and links from ingredient categories.
    populate_default_ingredient_taxonomies(conn)?;

    // Populate default taxonomy categories (before recipes so they can reference them)
    populate_default_taxonomies(conn)?;

    // Populate sample recipes (including sub-recipes)
    populate_sample_recipes(conn)?;

    // Backfill unit_id on ingredients based on abbreviation match
    backfill_ingredient_unit_ids(conn)?;

    Ok(())
}

fn populate_baking_forms(
    conn: &mut rusqlite::Connection,
) -> Result<(), Box<dyn std::error::Error>> {
    use std::f64::consts::PI;

    let forms = vec![
        // Round pans (diameter in cm, height in cm)
        (
            "6\" Round Pan",
            "round",
            15.24,
            5.0,
            Some(15.24),
            None,
            None,
            Some(5.0),
        ),
        (
            "8\" Round Pan",
            "round",
            20.32,
            5.0,
            Some(20.32),
            None,
            None,
            Some(5.0),
        ),
        (
            "9\" Round Pan",
            "round",
            22.86,
            5.0,
            Some(22.86),
            None,
            None,
            Some(5.0),
        ),
        (
            "10\" Round Pan",
            "round",
            25.4,
            5.0,
            Some(25.4),
            None,
            None,
            Some(5.0),
        ),
        (
            "12\" Round Pan",
            "round",
            30.48,
            5.0,
            Some(30.48),
            None,
            None,
            Some(5.0),
        ),
        // Rectangular pans (length x width x height in cm)
        (
            "9x13 Pan",
            "rectangular",
            33.0,
            7.0,
            None,
            Some(33.0),
            Some(23.0),
            Some(7.0),
        ),
        (
            "8x8 Square Pan",
            "square",
            20.0,
            5.0,
            None,
            Some(20.0),
            Some(20.0),
            Some(5.0),
        ),
        (
            "9x9 Square Pan",
            "square",
            23.0,
            5.0,
            None,
            Some(23.0),
            Some(23.0),
            Some(5.0),
        ),
        // Loaf pans
        (
            "Standard Loaf Pan",
            "loaf",
            23.0,
            6.0,
            None,
            Some(23.0),
            Some(13.0),
            Some(6.0),
        ),
        (
            "Large Loaf Pan",
            "loaf",
            25.0,
            7.0,
            None,
            Some(25.0),
            Some(15.0),
            Some(7.0),
        ),
        // Bundt pans
        (
            "10\" Bundt Pan",
            "bundt",
            25.4,
            7.5,
            Some(25.4),
            None,
            None,
            Some(7.5),
        ),
        (
            "12\" Bundt Pan",
            "bundt",
            30.48,
            8.0,
            Some(30.48),
            None,
            None,
            Some(8.0),
        ),
    ];

    let forms_count = forms.len();

    for (name, shape, dim1, dim2, diameter, length, width, height) in forms {
        // Calculate volume based on shape
        let volume_ml = match shape {
            "round" => {
                let radius = dim1 / 2.0;
                PI * radius * radius * dim2
            }
            "bundt" => {
                let radius = dim1 / 2.0;
                0.75 * PI * radius * radius * dim2
            }
            "rectangular" | "square" | "loaf" => dim1 * width.unwrap_or(dim1) * dim2,
            _ => 1000.0,
        };

        let surface_area_cm2 = match shape {
            "round" => {
                let radius = dim1 / 2.0;
                PI * radius * radius
            }
            "rectangular" | "loaf" => dim1 * width.unwrap_or(dim1),
            "square" => dim1 * dim1,
            "bundt" => PI * (dim1 / 2.0) * (dim1 / 2.0),
            _ => 100.0,
        };

        conn.execute(
            "INSERT INTO baking_forms (name, shape, volume_ml, surface_area_cm2, diameter_cm, length_cm, width_cm, height_cm, is_standard)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1)",
            rusqlite::params![name, shape, volume_ml, surface_area_cm2, diameter, length, width, height],
        )?;
    }

    tracing::info!("Populated {} standard baking forms", forms_count);
    Ok(())
}

fn populate_master_ingredients(
    conn: &mut rusqlite::Connection,
) -> Result<(), Box<dyn std::error::Error>> {
    let ingredients = vec![
        // Flours
        (
            "All-Purpose Flour",
            "Flours",
            Some(0.593),
            Some(10.0),
            None,
            None,
            Some("Medium"),
        ),
        (
            "Bread Flour",
            "Flours",
            Some(0.593),
            Some(13.0),
            None,
            None,
            Some("High"),
        ),
        (
            "Cake Flour",
            "Flours",
            Some(0.528),
            Some(8.0),
            None,
            None,
            Some("Low"),
        ),
        (
            "Whole Wheat Flour",
            "Flours",
            Some(0.593),
            Some(14.0),
            None,
            None,
            Some("High"),
        ),
        // Sugars
        (
            "Granulated Sugar",
            "Sugars",
            Some(0.845),
            None,
            None,
            None,
            None,
        ),
        (
            "Brown Sugar",
            "Sugars",
            Some(0.845),
            None,
            None,
            Some(3.0),
            None,
        ),
        (
            "Powdered Sugar",
            "Sugars",
            Some(0.560),
            None,
            None,
            Some(0.5),
            None,
        ),
        // Fats
        (
            "Unsalted Butter",
            "Fats",
            Some(0.911),
            None,
            Some(80.0),
            Some(15.0),
            None,
        ),
        (
            "Vegetable Oil",
            "Fats",
            Some(0.920),
            None,
            Some(100.0),
            None,
            None,
        ),
        // Dairy
        (
            "Whole Milk",
            "Dairy",
            Some(1.030),
            Some(3.2),
            Some(3.5),
            Some(87.0),
            None,
        ),
        (
            "Heavy Cream",
            "Dairy",
            Some(1.005),
            Some(2.7),
            Some(36.0),
            Some(57.0),
            None,
        ),
        (
            "Buttermilk",
            "Dairy",
            Some(1.030),
            Some(3.3),
            Some(0.9),
            Some(90.0),
            None,
        ),
        // Eggs
        (
            "Large Eggs",
            "Eggs",
            None,
            Some(12.6),
            Some(9.5),
            Some(76.0),
            None,
        ),
        (
            "Egg Whites",
            "Eggs",
            None,
            Some(10.9),
            Some(0.2),
            Some(87.0),
            None,
        ),
        (
            "Egg Yolks",
            "Eggs",
            None,
            Some(15.9),
            Some(26.5),
            Some(49.0),
            None,
        ),
        // Leavening Agents
        (
            "Baking Powder",
            "LeavenAgents",
            Some(0.900),
            None,
            None,
            None,
            None,
        ),
        (
            "Baking Soda",
            "LeavenAgents",
            Some(2.200),
            None,
            None,
            None,
            None,
        ),
        (
            "Active Dry Yeast",
            "LeavenAgents",
            Some(0.450),
            None,
            None,
            None,
            None,
        ),
        // Chocolate
        (
            "Dark Chocolate",
            "Chocolate",
            None,
            Some(5.0),
            Some(43.0),
            Some(1.0),
            None,
        ),
        (
            "Cocoa Powder",
            "Chocolate",
            Some(0.420),
            Some(20.0),
            Some(14.0),
            Some(3.0),
            None,
        ),
        // Flavorings
        (
            "Vanilla Extract",
            "Flavorings",
            Some(0.879),
            None,
            None,
            Some(35.0),
            None,
        ),
        ("Salt", "Flavorings", Some(2.165), None, None, None, None),
    ];

    let ingredients_count = ingredients.len();

    for (name, category, density, protein, fat, moisture, gluten) in ingredients {
        conn.execute(
            "INSERT INTO master_ingredients (name, category, density_g_ml, protein_content, fat_content, moisture_content, gluten_level)
             VALUES (?, ?, ?, ?, ?, ?, ?)",
            rusqlite::params![name, category, density, protein, fat, moisture, gluten],
        )?;

        let ingredient_id = conn.last_insert_rowid();

        // Add common units
        let units = match category {
            "Flours" | "Sugars" | "Chocolate" => vec!["g", "cup", "oz"],
            "Fats" => vec!["g", "cup", "tbsp", "oz"],
            "Dairy" => vec!["ml", "cup", "tbsp"],
            "Eggs" => vec!["whole", "g"],
            "LeavenAgents" | "Flavorings" => vec!["g", "tsp", "tbsp"],
            _ => vec!["g", "cup"],
        };

        for unit in units {
            conn.execute(
                "INSERT INTO master_ingredient_units (master_ingredient_id, unit) VALUES (?, ?)",
                rusqlite::params![ingredient_id, unit],
            )?;
        }
    }

    // Add some substitutions
    let substitutions = vec![
        (
            "All-Purpose Flour",
            "Bread Flour",
            1.0,
            Some("Slightly higher protein"),
        ),
        (
            "All-Purpose Flour",
            "Cake Flour",
            1.1,
            Some("Add 2 tbsp cornstarch per cup"),
        ),
        (
            "Unsalted Butter",
            "Vegetable Oil",
            0.75,
            Some("Reduce liquid slightly"),
        ),
        (
            "Whole Milk",
            "Buttermilk",
            1.0,
            Some("Add 1 tbsp lemon juice per cup"),
        ),
        (
            "Baking Powder",
            "Baking Soda",
            0.25,
            Some("Add acid ingredient"),
        ),
    ];

    for (ingredient_name, substitute, ratio, notes) in substitutions {
        let ingredient_id: i64 = conn.query_row(
            "SELECT id FROM master_ingredients WHERE name = ?",
            rusqlite::params![ingredient_name],
            |row| row.get(0),
        )?;

        conn.execute(
            "INSERT INTO ingredient_substitutions (master_ingredient_id, substitute_name, ratio, notes) VALUES (?, ?, ?, ?)",
            rusqlite::params![ingredient_id, substitute, ratio, notes],
        )?;
    }

    tracing::info!("Populated {} master ingredients", ingredients_count);
    Ok(())
}

fn populate_default_taxonomies(
    conn: &mut rusqlite::Connection,
) -> Result<(), Box<dyn std::error::Error>> {
    use crate::database::current_timestamp;

    let now = current_timestamp();
    let default_categories = vec![
        ("Bread", 1),
        ("Cake", 2),
        ("Tart", 3),
        ("Cookie", 4),
        ("Pastry", 5),
        ("Viennoiserie", 6),
        ("Component", 7),
    ];

    for (name, sort_order) in &default_categories {
        conn.execute(
            "INSERT INTO taxonomies (taxonomy_type, name, sort_order, created_at) VALUES ('category', ?, ?, ?)",
            rusqlite::params![name, sort_order, now],
        )?;
    }

    tracing::info!(
        "Populated {} default category taxonomy nodes",
        default_categories.len()
    );
    Ok(())
}

fn populate_default_ingredient_taxonomies(
    conn: &mut rusqlite::Connection,
) -> Result<(), Box<dyn std::error::Error>> {
    use crate::database::current_timestamp;

    let now = current_timestamp();

    conn.execute(
        "INSERT INTO taxonomies (taxonomy_type, name, sort_order, created_at)
         SELECT 'ingredient', mi.category, 0, ?
         FROM master_ingredients mi
         WHERE mi.category IS NOT NULL
           AND mi.category != ''
           AND NOT EXISTS (
               SELECT 1 FROM taxonomies t
               WHERE t.taxonomy_type = 'ingredient'
                 AND t.name = mi.category
                 AND t.parent_id IS NULL
           )
         GROUP BY mi.category",
        rusqlite::params![now],
    )?;

    let linked = conn.execute(
        "INSERT OR IGNORE INTO ingredient_taxonomies (master_ingredient_id, taxonomy_id)
         SELECT mi.id, t.id
         FROM master_ingredients mi
         INNER JOIN taxonomies t ON t.taxonomy_type = 'ingredient' AND t.name = mi.category
         WHERE mi.category IS NOT NULL AND mi.category != ''",
        [],
    )?;

    tracing::info!(
        "Linked {} ingredient-taxonomy relations from default ingredient categories",
        linked
    );
    Ok(())
}

fn populate_sample_recipes(
    conn: &mut rusqlite::Connection,
) -> Result<(), Box<dyn std::error::Error>> {
    use crate::database::current_timestamp;

    // Get form IDs
    let round_9_id: i64 = conn.query_row(
        "SELECT id FROM baking_forms WHERE name = '9\" Round Pan'",
        [],
        |row| row.get(0),
    )?;

    let loaf_id: i64 = conn.query_row(
        "SELECT id FROM baking_forms WHERE name = 'Standard Loaf Pan'",
        [],
        |row| row.get(0),
    )?;

    // Sample Recipe 1: Chocolate Cake
    conn.execute(
        "INSERT INTO recipes (name, description, prep_time_minutes, bake_time_minutes, bake_temperature,
                              servings, category, difficulty, original_form_id, yield_description, created_at, updated_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
        rusqlite::params![
            "Classic Chocolate Cake",
            "Rich, moist chocolate layer cake perfect for celebrations. The secret is using coffee to enhance the chocolate flavor.",
            30, 35, 350, 12, "Cakes", "Intermediate", round_9_id,
            "One 9-inch layer cake", current_timestamp(), current_timestamp()
        ],
    )?;
    let recipe1_id = conn.last_insert_rowid();

    // Add tags
    for tag in &["chocolate", "celebration", "layer-cake"] {
        conn.execute(
            "INSERT INTO recipe_tags (recipe_id, tag) VALUES (?, ?)",
            rusqlite::params![recipe1_id, tag],
        )?;
    }

    // Link to taxonomy: category=Cake, tags
    link_recipe_to_taxonomy(conn, recipe1_id, "category", "Cake")?;
    for tag in &["chocolate", "celebration", "layer-cake"] {
        link_recipe_to_taxonomy(conn, recipe1_id, "tag", tag)?;
    }

    // Add ingredient set
    conn.execute(
        "INSERT INTO ingredient_sets (recipe_id, name, set_order) VALUES (?, ?, ?)",
        rusqlite::params![recipe1_id, "Dry Ingredients", 0],
    )?;
    let set1_id = conn.last_insert_rowid();

    let dry_ingredients = vec![
        ("All-Purpose Flour", 250.0, "g", 0),
        ("Granulated Sugar", 350.0, "g", 1),
        ("Cocoa Powder", 75.0, "g", 2),
        ("Baking Powder", 8.0, "g", 3),
        ("Baking Soda", 6.0, "g", 4),
        ("Salt", 5.0, "g", 5),
    ];

    for (name, quantity, unit, order) in dry_ingredients {
        conn.execute(
            "INSERT INTO ingredients (set_id, name, quantity, unit, is_sub_recipe, ingredient_order) VALUES (?, ?, ?, ?, 0, ?)",
            rusqlite::params![set1_id, name, quantity, unit, order],
        )?;
    }

    // Wet ingredients
    conn.execute(
        "INSERT INTO ingredient_sets (recipe_id, name, set_order) VALUES (?, ?, ?)",
        rusqlite::params![recipe1_id, "Wet Ingredients", 1],
    )?;
    let set2_id = conn.last_insert_rowid();

    let wet_ingredients = vec![
        ("Large Eggs", 2.0, "whole", 0),
        ("Whole Milk", 240.0, "ml", 1),
        ("Vegetable Oil", 120.0, "ml", 2),
        ("Vanilla Extract", 10.0, "ml", 3),
        ("Hot Coffee", 240.0, "ml", 4),
    ];

    for (name, quantity, unit, order) in wet_ingredients {
        conn.execute(
            "INSERT INTO ingredients (set_id, name, quantity, unit, is_sub_recipe, ingredient_order) VALUES (?, ?, ?, ?, 0, ?)",
            rusqlite::params![set2_id, name, quantity, unit, order],
        )?;
    }

    // Add instructions
    let instructions = vec![
        (
            1,
            "Preheat oven to 350°F (175°C). Grease and flour a 9-inch round pan.",
            Some(5),
        ),
        (
            2,
            "In a large bowl, whisk together all dry ingredients.",
            Some(5),
        ),
        (
            3,
            "In another bowl, beat eggs, then add milk, oil, and vanilla.",
            Some(5),
        ),
        (
            4,
            "Pour wet ingredients into dry ingredients and mix until just combined.",
            Some(3),
        ),
        (
            5,
            "Carefully stir in hot coffee - the batter will be thin.",
            Some(2),
        ),
        (
            6,
            "Pour into prepared pan and bake for 30-35 minutes until toothpick comes out clean.",
            Some(35),
        ),
        (
            7,
            "Cool in pan for 10 minutes, then turn out onto wire rack to cool completely.",
            Some(10),
        ),
    ];

    for (step, desc, duration) in instructions {
        conn.execute(
            "INSERT INTO instructions (recipe_id, step_number, description, duration_minutes) VALUES (?, ?, ?, ?)",
            rusqlite::params![recipe1_id, step, desc, duration],
        )?;
    }

    // Sample Recipe 2: Banana Bread
    conn.execute(
        "INSERT INTO recipes (name, description, prep_time_minutes, bake_time_minutes, bake_temperature,
                              servings, category, difficulty, original_form_id, yield_description, created_at, updated_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
        rusqlite::params![
            "Classic Banana Bread",
            "Moist and flavorful banana bread made with overripe bananas. Perfect for breakfast or snacking.",
            15, 60, 350, 10, "Breads", "Beginner", loaf_id,
            "One standard loaf", current_timestamp(), current_timestamp()
        ],
    )?;
    let recipe2_id = conn.last_insert_rowid();

    for tag in &["banana", "quick-bread", "breakfast"] {
        conn.execute(
            "INSERT INTO recipe_tags (recipe_id, tag) VALUES (?, ?)",
            rusqlite::params![recipe2_id, tag],
        )?;
    }

    // Link to taxonomy: category=Bread, tags
    link_recipe_to_taxonomy(conn, recipe2_id, "category", "Bread")?;
    for tag in &["banana", "quick-bread", "breakfast"] {
        link_recipe_to_taxonomy(conn, recipe2_id, "tag", tag)?;
    }

    // Sample Recipe 3: Pastry Cream (sub-recipe / component)
    conn.execute(
        "INSERT INTO recipes (name, description, prep_time_minutes, bake_time_minutes, bake_temperature,
                              servings, category, difficulty, yield_description, created_at, updated_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
        rusqlite::params![
            "Pastry Cream",
            "Classic vanilla pastry cream (crème pâtissière). A versatile component used in tarts, éclairs, and cakes.",
            10, 5, 0, 4, "Components", "Intermediate",
            "About 500ml pastry cream", current_timestamp(), current_timestamp()
        ],
    )?;
    let recipe3_id = conn.last_insert_rowid();

    for tag in &["component", "cream", "vanilla", "filling"] {
        conn.execute(
            "INSERT INTO recipe_tags (recipe_id, tag) VALUES (?, ?)",
            rusqlite::params![recipe3_id, tag],
        )?;
    }

    // Link to taxonomy: category=Component, tags
    link_recipe_to_taxonomy(conn, recipe3_id, "category", "Component")?;
    for tag in &["component", "cream", "vanilla", "filling"] {
        link_recipe_to_taxonomy(conn, recipe3_id, "tag", tag)?;
    }

    conn.execute(
        "INSERT INTO ingredient_sets (recipe_id, name, set_order) VALUES (?, ?, ?)",
        rusqlite::params![recipe3_id, "Pastry Cream", 0],
    )?;
    let set3_id = conn.last_insert_rowid();

    let pastry_cream_ingredients = vec![
        ("Whole Milk", 500.0, "ml", 0),
        ("Granulated Sugar", 100.0, "g", 1),
        ("Egg Yolks", 4.0, "pc", 2),
        ("Cornstarch", 40.0, "g", 3),
        ("Unsalted Butter", 30.0, "g", 4),
        ("Vanilla Extract", 5.0, "ml", 5),
    ];

    for (name, quantity, unit, order) in pastry_cream_ingredients {
        conn.execute(
            "INSERT INTO ingredients (set_id, name, quantity, unit, is_sub_recipe, ingredient_order) VALUES (?, ?, ?, ?, 0, ?)",
            rusqlite::params![set3_id, name, quantity, unit, order],
        )?;
    }

    let pastry_cream_instructions = vec![
        (1, "Heat milk in a saucepan until it just begins to simmer.", Some(5)),
        (2, "Whisk egg yolks with sugar until pale, then whisk in cornstarch.", Some(3)),
        (3, "Slowly pour hot milk into egg mixture while whisking constantly.", Some(2)),
        (4, "Return mixture to saucepan and cook over medium heat, stirring constantly, until thickened.", Some(5)),
        (5, "Remove from heat, stir in butter and vanilla. Press plastic wrap directly on surface and refrigerate.", Some(2)),
    ];

    for (step, desc, duration) in pastry_cream_instructions {
        conn.execute(
            "INSERT INTO instructions (recipe_id, step_number, description, duration_minutes) VALUES (?, ?, ?, ?)",
            rusqlite::params![recipe3_id, step, desc, duration],
        )?;
    }

    // Sample Recipe 4: Fruit Tart (uses Pastry Cream as sub-recipe)
    let round_9_id_for_tart: i64 = conn.query_row(
        "SELECT id FROM baking_forms WHERE name = '9\" Round Pan'",
        [],
        |row| row.get(0),
    )?;

    conn.execute(
        "INSERT INTO recipes (name, description, prep_time_minutes, bake_time_minutes, bake_temperature,
                              servings, category, difficulty, original_form_id, yield_description, created_at, updated_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
        rusqlite::params![
            "Classic Fruit Tart",
            "Elegant fruit tart with buttery crust, silky pastry cream, and fresh seasonal fruits.",
            45, 25, 375, 8, "Tarts", "Advanced", round_9_id_for_tart,
            "One 9-inch tart", current_timestamp(), current_timestamp()
        ],
    )?;
    let recipe4_id = conn.last_insert_rowid();

    for tag in &["tart", "fruit", "pastry", "dessert"] {
        conn.execute(
            "INSERT INTO recipe_tags (recipe_id, tag) VALUES (?, ?)",
            rusqlite::params![recipe4_id, tag],
        )?;
    }

    // Link to taxonomy: category=Tart, tags
    link_recipe_to_taxonomy(conn, recipe4_id, "category", "Tart")?;
    for tag in &["tart", "fruit", "pastry", "dessert"] {
        link_recipe_to_taxonomy(conn, recipe4_id, "tag", tag)?;
    }

    // Tart crust ingredients
    conn.execute(
        "INSERT INTO ingredient_sets (recipe_id, name, set_order) VALUES (?, ?, ?)",
        rusqlite::params![recipe4_id, "Tart Crust", 0],
    )?;
    let set4_crust_id = conn.last_insert_rowid();

    let tart_crust_ingredients = vec![
        ("All-Purpose Flour", 250.0, "g", 0),
        ("Unsalted Butter", 125.0, "g", 1),
        ("Powdered Sugar", 75.0, "g", 2),
        ("Large Eggs", 1.0, "pc", 3),
        ("Salt", 2.0, "g", 4),
    ];

    for (name, quantity, unit, order) in tart_crust_ingredients {
        conn.execute(
            "INSERT INTO ingredients (set_id, name, quantity, unit, is_sub_recipe, ingredient_order) VALUES (?, ?, ?, ?, 0, ?)",
            rusqlite::params![set4_crust_id, name, quantity, unit, order],
        )?;
    }

    // Filling - sub-recipe reference to Pastry Cream
    conn.execute(
        "INSERT INTO ingredient_sets (recipe_id, name, set_order) VALUES (?, ?, ?)",
        rusqlite::params![recipe4_id, "Filling", 1],
    )?;
    let set4_filling_id = conn.last_insert_rowid();

    // Sub-recipe ingredient: Pastry Cream (1 full batch = 4 servings)
    conn.execute(
        "INSERT INTO ingredients (set_id, name, quantity, unit, is_sub_recipe, sub_recipe_id, ingredient_order) VALUES (?, ?, ?, ?, 1, ?, ?)",
        rusqlite::params![set4_filling_id, "Pastry Cream", 1.0, "batch", recipe3_id, 0],
    )?;

    // Topping ingredients
    conn.execute(
        "INSERT INTO ingredient_sets (recipe_id, name, set_order) VALUES (?, ?, ?)",
        rusqlite::params![recipe4_id, "Topping", 2],
    )?;
    let set4_topping_id = conn.last_insert_rowid();

    let tart_topping_ingredients = vec![
        ("Fresh Strawberries", 200.0, "g", 0),
        ("Fresh Blueberries", 100.0, "g", 1),
        ("Apricot Jam", 60.0, "g", 2),
    ];

    for (name, quantity, unit, order) in tart_topping_ingredients {
        conn.execute(
            "INSERT INTO ingredients (set_id, name, quantity, unit, is_sub_recipe, ingredient_order) VALUES (?, ?, ?, ?, 0, ?)",
            rusqlite::params![set4_topping_id, name, quantity, unit, order],
        )?;
    }

    let tart_instructions = vec![
        (1, "Make the tart crust: Mix flour, sugar, and salt. Cut in cold butter until crumbly. Add egg and mix until dough forms.", Some(10)),
        (2, "Wrap dough in plastic and refrigerate for at least 30 minutes.", Some(30)),
        (3, "Roll out dough and press into a 9-inch tart pan. Prick the bottom with a fork.", Some(10)),
        (4, "Blind bake the crust at 375°F for 15 minutes with pie weights, then 10 more minutes without.", Some(25)),
        (5, "Let crust cool completely.", Some(20)),
        (6, "Fill the cooled crust with pastry cream and spread evenly.", Some(5)),
        (7, "Arrange fresh fruits on top in a decorative pattern.", Some(10)),
        (8, "Heat apricot jam and brush over fruits for a glossy finish.", Some(5)),
    ];

    for (step, desc, duration) in tart_instructions {
        conn.execute(
            "INSERT INTO instructions (recipe_id, step_number, description, duration_minutes) VALUES (?, ?, ?, ?)",
            rusqlite::params![recipe4_id, step, desc, duration],
        )?;
    }

    // Update FTS index for all recipes (include category name in tags for searchability)
    conn.execute(
        "INSERT INTO recipes_fts (recipe_id, name, description, tags) VALUES (?, ?, ?, ?)",
        rusqlite::params![
            recipe1_id,
            "Classic Chocolate Cake",
            "Rich, moist chocolate layer cake perfect for celebrations",
            "Cake chocolate celebration layer-cake"
        ],
    )?;

    conn.execute(
        "INSERT INTO recipes_fts (recipe_id, name, description, tags) VALUES (?, ?, ?, ?)",
        rusqlite::params![
            recipe2_id,
            "Classic Banana Bread",
            "Moist and flavorful banana bread made with overripe bananas",
            "Bread banana quick-bread breakfast"
        ],
    )?;

    conn.execute(
        "INSERT INTO recipes_fts (recipe_id, name, description, tags) VALUES (?, ?, ?, ?)",
        rusqlite::params![
            recipe3_id,
            "Pastry Cream",
            "Classic vanilla pastry cream used in tarts and cakes",
            "Component component cream vanilla filling"
        ],
    )?;

    conn.execute(
        "INSERT INTO recipes_fts (recipe_id, name, description, tags) VALUES (?, ?, ?, ?)",
        rusqlite::params![
            recipe4_id,
            "Classic Fruit Tart",
            "Elegant fruit tart with buttery crust and pastry cream",
            "Tart tart fruit pastry dessert"
        ],
    )?;

    tracing::info!("Populated 4 sample recipes (including 1 sub-recipe component)");
    Ok(())
}

fn populate_measurement_units(
    conn: &mut rusqlite::Connection,
) -> Result<(), Box<dyn std::error::Error>> {
    let units = vec![
        // Weight (base: g = 1.0)
        ("gram", "g", "weight", 1.0, Some("Base weight unit"), true),
        ("kilogram", "kg", "weight", 1000.0, None, false),
        ("milligram", "mg", "weight", 0.001, None, false),
        ("ounce", "oz", "weight", 28.3495, None, false),
        ("pound", "lb", "weight", 453.592, None, false),
        // Volume (base: ml = 1.0)
        (
            "milliliter",
            "ml",
            "volume",
            1.0,
            Some("Base volume unit"),
            true,
        ),
        ("liter", "L", "volume", 1000.0, None, false),
        ("teaspoon", "tsp", "volume", 4.929, None, false),
        ("tablespoon", "tbsp", "volume", 14.787, None, false),
        ("cup", "cup", "volume", 236.588, None, false),
        ("fluid ounce", "fl oz", "volume", 29.5735, None, false),
        ("deciliter", "dl", "volume", 100.0, None, false),
        // Count (base: pc = 1.0)
        ("piece", "pc", "count", 1.0, Some("Base count unit"), true),
        ("dozen", "dozen", "count", 12.0, None, false),
        (
            "pinch",
            "pinch",
            "count",
            1.0,
            Some("Small imprecise amount"),
            false,
        ),
        (
            "sprig",
            "sprig",
            "count",
            1.0,
            Some("A small stem with leaves"),
            false,
        ),
        (
            "whole",
            "whole",
            "count",
            1.0,
            Some("Whole item (e.g., egg)"),
            false,
        ),
        (
            "batch",
            "batch",
            "count",
            1.0,
            Some("One full recipe batch"),
            false,
        ),
    ];

    let count = units.len();

    for (name, abbreviation, entity, factor, description, is_base) in units {
        conn.execute(
            "INSERT INTO measurement_units (name, abbreviation, physical_entity, to_base_factor, description, is_base_unit)
             VALUES (?, ?, ?, ?, ?, ?)",
            rusqlite::params![name, abbreviation, entity, factor, description, is_base as i32],
        )?;
    }

    tracing::info!("Populated {} measurement units", count);
    Ok(())
}

fn backfill_ingredient_unit_ids(
    conn: &mut rusqlite::Connection,
) -> Result<(), Box<dyn std::error::Error>> {
    let updated = conn.execute(
        "UPDATE ingredients SET unit_id = (
            SELECT id FROM measurement_units WHERE abbreviation = ingredients.unit
        ) WHERE unit_id IS NULL",
        [],
    )?;

    tracing::info!("Backfilled unit_id on {} ingredients", updated);
    Ok(())
}

/// Helper: find a taxonomy node by type+name and link it to a recipe.
/// Creates the taxonomy node if it doesn't exist yet.
fn link_recipe_to_taxonomy(
    conn: &mut rusqlite::Connection,
    recipe_id: i64,
    taxonomy_type: &str,
    name: &str,
) -> Result<(), Box<dyn std::error::Error>> {
    use crate::database::current_timestamp;

    // Find existing taxonomy node
    let existing: Option<i64> = conn
        .query_row(
            "SELECT id FROM taxonomies WHERE taxonomy_type = ? AND name = ?",
            rusqlite::params![taxonomy_type, name],
            |row| row.get(0),
        )
        .ok();

    let taxonomy_id = if let Some(id) = existing {
        id
    } else {
        // Create new taxonomy node
        conn.execute(
            "INSERT INTO taxonomies (taxonomy_type, name, sort_order, created_at) VALUES (?, ?, 0, ?)",
            rusqlite::params![taxonomy_type, name, current_timestamp()],
        )?;
        conn.last_insert_rowid()
    };

    conn.execute(
        "INSERT OR IGNORE INTO recipe_taxonomies (recipe_id, taxonomy_id) VALUES (?, ?)",
        rusqlite::params![recipe_id, taxonomy_id],
    )?;

    Ok(())
}
