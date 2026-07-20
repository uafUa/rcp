use chrono::Utc;
use rusqlite::{Connection, Result};
use std::path::Path;

pub struct Database {
    conn: Connection,
}

impl Database {
    pub fn new<P: AsRef<Path>>(path: P) -> Result<Self> {
        let conn = Connection::open(path)?;
        let db = Database { conn };
        db.initialize_schema()?;
        Ok(db)
    }

    pub fn new_in_memory() -> Result<Self> {
        let conn = Connection::open_in_memory()?;
        let db = Database { conn };
        db.initialize_schema()?;
        Ok(db)
    }

    fn initialize_schema(&self) -> Result<()> {
        // Enable foreign keys
        self.conn.execute("PRAGMA foreign_keys = ON", [])?;

        // Recipes table
        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS recipes (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                description TEXT,
                prep_time_minutes INTEGER,
                bake_time_minutes INTEGER,
                bake_temperature INTEGER,
                servings INTEGER,
                category TEXT,
                difficulty TEXT,
                original_form_id INTEGER,
                yield_description TEXT,
                primary_photo_id INTEGER,
                import_metadata_json TEXT,
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                FOREIGN KEY (original_form_id) REFERENCES baking_forms(id) ON DELETE SET NULL
            )",
            [],
        )?;

        // Recipe tags table (many-to-many)
        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS recipe_tags (
                recipe_id INTEGER NOT NULL,
                tag TEXT NOT NULL,
                PRIMARY KEY (recipe_id, tag),
                FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
            )",
            [],
        )?;

        // Ingredient sets table
        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS ingredient_sets (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                recipe_id INTEGER NOT NULL,
                name TEXT,
                set_order INTEGER NOT NULL DEFAULT 0,
                FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
            )",
            [],
        )?;

        // Ingredients table
        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS ingredients (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                set_id INTEGER NOT NULL,
                master_ingredient_id INTEGER,
                name TEXT NOT NULL,
                quantity REAL NOT NULL,
                unit TEXT NOT NULL,
                unit_id INTEGER,
                notes TEXT,
                is_sub_recipe INTEGER NOT NULL DEFAULT 0,
                sub_recipe_id INTEGER,
                ingredient_order INTEGER NOT NULL DEFAULT 0,
                FOREIGN KEY (set_id) REFERENCES ingredient_sets(id) ON DELETE CASCADE,
                FOREIGN KEY (master_ingredient_id) REFERENCES master_ingredients(id) ON DELETE SET NULL,
                FOREIGN KEY (unit_id) REFERENCES measurement_units(id) ON DELETE SET NULL,
                FOREIGN KEY (sub_recipe_id) REFERENCES recipes(id) ON DELETE SET NULL
            )",
            [],
        )?;

        // Instructions table
        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS instructions (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                recipe_id INTEGER NOT NULL,
                step_number INTEGER NOT NULL,
                description TEXT NOT NULL,
                duration_minutes INTEGER,
                FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE,
                UNIQUE (recipe_id, step_number)
            )",
            [],
        )?;

        // Master ingredients table
        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS master_ingredients (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL UNIQUE,
                category TEXT,
                density_g_ml REAL,
                protein_content REAL,
                fat_content REAL,
                moisture_content REAL,
                gluten_level TEXT
            )",
            [],
        )?;

        // Master ingredient common units
        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS master_ingredient_units (
                master_ingredient_id INTEGER NOT NULL,
                unit TEXT NOT NULL,
                PRIMARY KEY (master_ingredient_id, unit),
                FOREIGN KEY (master_ingredient_id) REFERENCES master_ingredients(id) ON DELETE CASCADE
            )",
            [],
        )?;

        // Ingredient substitutions
        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS ingredient_substitutions (
                master_ingredient_id INTEGER NOT NULL,
                substitute_name TEXT NOT NULL,
                ratio REAL NOT NULL,
                notes TEXT,
                PRIMARY KEY (master_ingredient_id, substitute_name),
                FOREIGN KEY (master_ingredient_id) REFERENCES master_ingredients(id) ON DELETE CASCADE
            )",
            [],
        )?;

        // Measurement units table
        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS measurement_units (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL UNIQUE,
                abbreviation TEXT NOT NULL UNIQUE,
                physical_entity TEXT NOT NULL CHECK(physical_entity IN ('weight','volume','count','length','temperature')),
                to_base_factor REAL NOT NULL,
                description TEXT,
                is_base_unit INTEGER NOT NULL DEFAULT 0
            )",
            [],
        )?;

        // Baking forms table
        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS baking_forms (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                shape TEXT NOT NULL,
                volume_ml REAL NOT NULL,
                surface_area_cm2 REAL NOT NULL,
                diameter_cm REAL,
                length_cm REAL,
                width_cm REAL,
                height_cm REAL,
                is_standard INTEGER NOT NULL DEFAULT 0
            )",
            [],
        )?;

        // Recipe photos table
        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS recipe_photos (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                recipe_id INTEGER NOT NULL,
                filename TEXT NOT NULL UNIQUE,
                original_filename TEXT NOT NULL,
                file_path TEXT NOT NULL,
                thumbnail_path TEXT NOT NULL,
                file_size_bytes INTEGER NOT NULL,
                width INTEGER NOT NULL,
                height INTEGER NOT NULL,
                mime_type TEXT NOT NULL,
                description TEXT,
                order_index INTEGER NOT NULL DEFAULT 0,
                is_primary INTEGER NOT NULL DEFAULT 0,
                created_at TEXT NOT NULL,
                FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
            )",
            [],
        )?;

        // Imported original media references table
        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS recipe_original_media (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                recipe_id INTEGER NOT NULL,
                media_type TEXT NOT NULL,
                source_path TEXT,
                source_url TEXT,
                source_title TEXT,
                description TEXT,
                imported_photo_id INTEGER,
                created_at TEXT NOT NULL,
                FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE,
                FOREIGN KEY (imported_photo_id) REFERENCES recipe_photos(id) ON DELETE SET NULL
            )",
            [],
        )?;

        // Shopping lists table
        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS shopping_lists (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                created_at TEXT NOT NULL,
                notes TEXT
            )",
            [],
        )?;

        // Shopping list recipes
        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS shopping_list_recipes (
                shopping_list_id INTEGER NOT NULL,
                recipe_id INTEGER NOT NULL,
                target_form_id INTEGER,
                scaling_factor REAL NOT NULL,
                quantity INTEGER NOT NULL DEFAULT 1,
                PRIMARY KEY (shopping_list_id, recipe_id),
                FOREIGN KEY (shopping_list_id) REFERENCES shopping_lists(id) ON DELETE CASCADE,
                FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE,
                FOREIGN KEY (target_form_id) REFERENCES baking_forms(id) ON DELETE SET NULL
            )",
            [],
        )?;

        // Migrate: add unit_id column to ingredients if missing (pre-MU databases)
        self.migrate_ingredients_unit_id()?;

        // Migrate: add taxonomy tables if missing (pre-taxonomy databases)
        self.migrate_taxonomy_tables()?;

        // Migrate: add import metadata/media schema if missing.
        self.migrate_recipe_import_schema()?;

        // Create indexes for better search performance
        self.conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_recipes_category ON recipes(category)",
            [],
        )?;

        self.conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_recipes_difficulty ON recipes(difficulty)",
            [],
        )?;

        self.conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_recipe_tags_tag ON recipe_tags(tag)",
            [],
        )?;

        self.conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_ingredients_name ON ingredients(name)",
            [],
        )?;

        self.conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_master_ingredients_category ON master_ingredients(category)",
            [],
        )?;

        self.conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_measurement_units_entity ON measurement_units(physical_entity)",
            [],
        )?;

        self.conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_ingredients_unit_id ON ingredients(unit_id)",
            [],
        )?;

        self.conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_recipe_original_media_recipe ON recipe_original_media(recipe_id)",
            [],
        )?;

        // Keep the FTS row data readable so recipe_id can be used to join search
        // matches back to recipes and normal DELETE/UPDATE operations remain valid.
        self.migrate_recipe_search_index()?;

        Ok(())
    }

    /// Replaces the original contentless FTS table and rebuilds it from durable data.
    ///
    /// A contentless FTS5 table returns NULL for every stored column, including the
    /// unindexed recipe ID. It also cannot support the normal delete-and-reinsert
    /// update strategy used by the recipe service.
    fn migrate_recipe_search_index(&self) -> Result<()> {
        let existing_sql: Option<String> = self
            .conn
            .query_row(
                "SELECT sql FROM sqlite_master WHERE type = 'table' AND name = 'recipes_fts'",
                [],
                |row| row.get(0),
            )
            .ok();
        let needs_rebuild = existing_sql.is_none()
            || existing_sql.as_deref().is_some_and(|sql| {
                let compact = sql.replace(' ', "").replace('\n', "").to_ascii_lowercase();
                compact.contains("content=''")
            });

        if existing_sql.is_some() && needs_rebuild {
            self.conn.execute("DROP TABLE recipes_fts", [])?;
        }

        self.conn.execute(
            "CREATE VIRTUAL TABLE IF NOT EXISTS recipes_fts USING fts5(
                recipe_id UNINDEXED,
                name,
                description,
                tags,
                tokenize='porter'
            )",
            [],
        )?;

        if needs_rebuild {
            self.conn.execute(
                "INSERT INTO recipes_fts (recipe_id, name, description, tags)
                 SELECT r.id,
                        r.name,
                        COALESCE(r.description, ''),
                        TRIM(
                            COALESCE((
                                SELECT GROUP_CONCAT(rt.tag, ' ')
                                FROM recipe_tags rt
                                WHERE rt.recipe_id = r.id
                            ), '') || ' ' ||
                            COALESCE((
                                SELECT GROUP_CONCAT(t.name, ' ')
                                FROM recipe_taxonomies rtx
                                INNER JOIN taxonomies t ON t.id = rtx.taxonomy_id
                                WHERE rtx.recipe_id = r.id
                            ), '')
                        )
                 FROM recipes r",
                [],
            )?;
        }

        Ok(())
    }

    /// Adds `unit_id` column to the ingredients table if it doesn't already exist.
    /// Needed when upgrading a database created before the Measurement Units feature.
    fn migrate_ingredients_unit_id(&self) -> Result<()> {
        let has_unit_id: bool = self
            .conn
            .prepare("PRAGMA table_info(ingredients)")?
            .query_map([], |row| row.get::<_, String>(1))?
            .filter_map(|r| r.ok())
            .any(|col_name| col_name == "unit_id");

        if !has_unit_id {
            self.conn.execute(
                "ALTER TABLE ingredients ADD COLUMN unit_id INTEGER REFERENCES measurement_units(id) ON DELETE SET NULL",
                [],
            )?;
        }
        Ok(())
    }

    /// Ensures recipe import metadata structures exist for databases created
    /// before import provenance/original-media support.
    fn migrate_recipe_import_schema(&self) -> Result<()> {
        let has_import_metadata_json: bool = self
            .conn
            .prepare("PRAGMA table_info(recipes)")?
            .query_map([], |row| row.get::<_, String>(1))?
            .filter_map(|r| r.ok())
            .any(|col_name| col_name == "import_metadata_json");

        if !has_import_metadata_json {
            self.conn.execute(
                "ALTER TABLE recipes ADD COLUMN import_metadata_json TEXT",
                [],
            )?;
        }

        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS recipe_original_media (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                recipe_id INTEGER NOT NULL,
                media_type TEXT NOT NULL,
                source_path TEXT,
                source_url TEXT,
                source_title TEXT,
                description TEXT,
                imported_photo_id INTEGER,
                created_at TEXT NOT NULL,
                FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE,
                FOREIGN KEY (imported_photo_id) REFERENCES recipe_photos(id) ON DELETE SET NULL
            )",
            [],
        )?;

        // Move legacy import metadata blocks from recipes.description into the
        // dedicated import_metadata_json column when possible.
        let mut stmt = self.conn.prepare(
            "SELECT id, description
             FROM recipes
             WHERE description IS NOT NULL
               AND description LIKE '%[IMPORT_METADATA_BEGIN]%'
               AND description LIKE '%[IMPORT_METADATA_END]%'",
        )?;
        let rows: Result<Vec<(i64, String)>> = stmt
            .query_map([], |row| Ok((row.get(0)?, row.get(1)?)))?
            .collect();

        for (recipe_id, description) in rows? {
            let (clean_description, metadata_json) = extract_legacy_import_metadata(&description);
            let Some(metadata_json) = metadata_json else {
                continue;
            };

            self.conn.execute(
                "UPDATE recipes
                 SET description = ?,
                     import_metadata_json = COALESCE(NULLIF(import_metadata_json, ''), ?)
                 WHERE id = ?",
                rusqlite::params![clean_description, metadata_json, recipe_id],
            )?;
        }

        Ok(())
    }

    /// Creates taxonomy tables and migrates existing category/tag data if needed.
    fn migrate_taxonomy_tables(&self) -> Result<()> {
        let has_taxonomies: bool = self
            .conn
            .query_row(
                "SELECT COUNT(*) FROM sqlite_master WHERE type='table' AND name='taxonomies'",
                [],
                |row| row.get::<_, i32>(0),
            )
            .map(|count| count > 0)
            .unwrap_or(false);

        if !has_taxonomies {
            // Create taxonomies table
            self.conn.execute(
                "CREATE TABLE IF NOT EXISTS taxonomies (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    taxonomy_type TEXT NOT NULL CHECK(taxonomy_type IN ('category', 'tag', 'ingredient')),
                    name TEXT NOT NULL,
                    parent_id INTEGER,
                    description TEXT,
                    icon TEXT,
                    color TEXT,
                    sort_order INTEGER NOT NULL DEFAULT 0,
                    created_at TEXT NOT NULL,
                    FOREIGN KEY (parent_id) REFERENCES taxonomies(id) ON DELETE SET NULL
                )",
                [],
            )?;

            // Create recipe_taxonomies junction table
            self.conn.execute(
                "CREATE TABLE IF NOT EXISTS recipe_taxonomies (
                    recipe_id INTEGER NOT NULL,
                    taxonomy_id INTEGER NOT NULL,
                    PRIMARY KEY (recipe_id, taxonomy_id),
                    FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE,
                    FOREIGN KEY (taxonomy_id) REFERENCES taxonomies(id) ON DELETE CASCADE
                )",
                [],
            )?;

            // Create indexes
            self.conn.execute(
                "CREATE INDEX IF NOT EXISTS idx_taxonomies_type_parent ON taxonomies(taxonomy_type, parent_id)",
                [],
            )?;
            self.conn.execute(
                "CREATE INDEX IF NOT EXISTS idx_taxonomies_parent ON taxonomies(parent_id)",
                [],
            )?;
            self.conn.execute(
                "CREATE INDEX IF NOT EXISTS idx_recipe_taxonomies_taxonomy ON recipe_taxonomies(taxonomy_id)",
                [],
            )?;

            // Migrate existing category data from recipes.category
            let now = Utc::now().to_rfc3339();
            self.conn.execute(
                "INSERT INTO taxonomies (taxonomy_type, name, sort_order, created_at)
                 SELECT DISTINCT 'category', category, 0, ?
                 FROM recipes WHERE category IS NOT NULL AND category != ''",
                rusqlite::params![now],
            )?;

            // Link recipes to their migrated categories
            self.conn.execute(
                "INSERT OR IGNORE INTO recipe_taxonomies (recipe_id, taxonomy_id)
                 SELECT r.id, t.id FROM recipes r
                 INNER JOIN taxonomies t ON t.name = r.category AND t.taxonomy_type = 'category'
                 WHERE r.category IS NOT NULL AND r.category != ''",
                [],
            )?;

            // Migrate existing tag data from recipe_tags
            self.conn.execute(
                "INSERT INTO taxonomies (taxonomy_type, name, sort_order, created_at)
                 SELECT DISTINCT 'tag', tag, 0, ?
                 FROM recipe_tags WHERE tag IS NOT NULL AND tag != ''",
                rusqlite::params![now],
            )?;

            // Link recipes to their migrated tags
            self.conn.execute(
                "INSERT OR IGNORE INTO recipe_taxonomies (recipe_id, taxonomy_id)
                 SELECT rt.recipe_id, t.id FROM recipe_tags rt
                 INNER JOIN taxonomies t ON t.name = rt.tag AND t.taxonomy_type = 'tag'",
                [],
            )?;
        } else {
            // Upgrade older taxonomies table constraint to allow ingredient type.
            let taxonomy_sql: Option<String> = self
                .conn
                .query_row(
                    "SELECT sql FROM sqlite_master WHERE type='table' AND name='taxonomies'",
                    [],
                    |row| row.get(0),
                )
                .ok();

            let needs_constraint_upgrade = taxonomy_sql
                .as_deref()
                .map(|sql| {
                    sql.contains("'category'")
                        && sql.contains("'tag'")
                        && !sql.contains("'ingredient'")
                })
                .unwrap_or(false);

            if needs_constraint_upgrade {
                self.conn.execute("PRAGMA foreign_keys = OFF", [])?;
                self.conn.execute(
                    "CREATE TABLE IF NOT EXISTS taxonomies_new (
                        id INTEGER PRIMARY KEY AUTOINCREMENT,
                        taxonomy_type TEXT NOT NULL CHECK(taxonomy_type IN ('category', 'tag', 'ingredient')),
                        name TEXT NOT NULL,
                        parent_id INTEGER,
                        description TEXT,
                        icon TEXT,
                        color TEXT,
                        sort_order INTEGER NOT NULL DEFAULT 0,
                        created_at TEXT NOT NULL,
                        FOREIGN KEY (parent_id) REFERENCES taxonomies(id) ON DELETE SET NULL
                    )",
                    [],
                )?;
                self.conn.execute(
                    "INSERT INTO taxonomies_new (id, taxonomy_type, name, parent_id, description, icon, color, sort_order, created_at)
                     SELECT id, taxonomy_type, name, parent_id, description, icon, color, sort_order, created_at
                     FROM taxonomies",
                    [],
                )?;
                self.conn.execute("DROP TABLE taxonomies", [])?;
                self.conn
                    .execute("ALTER TABLE taxonomies_new RENAME TO taxonomies", [])?;
                self.conn.execute("PRAGMA foreign_keys = ON", [])?;
            }
        }

        // Ensure taxonomy relationship tables exist.
        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS recipe_taxonomies (
                recipe_id INTEGER NOT NULL,
                taxonomy_id INTEGER NOT NULL,
                PRIMARY KEY (recipe_id, taxonomy_id),
                FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE,
                FOREIGN KEY (taxonomy_id) REFERENCES taxonomies(id) ON DELETE CASCADE
            )",
            [],
        )?;
        self.conn.execute(
            "CREATE TABLE IF NOT EXISTS ingredient_taxonomies (
                master_ingredient_id INTEGER NOT NULL,
                taxonomy_id INTEGER NOT NULL,
                PRIMARY KEY (master_ingredient_id, taxonomy_id),
                FOREIGN KEY (master_ingredient_id) REFERENCES master_ingredients(id) ON DELETE CASCADE,
                FOREIGN KEY (taxonomy_id) REFERENCES taxonomies(id) ON DELETE CASCADE
            )",
            [],
        )?;

        // Ensure taxonomy indexes exist.
        self.conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_taxonomies_type_parent ON taxonomies(taxonomy_type, parent_id)",
            [],
        )?;
        self.conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_taxonomies_parent ON taxonomies(parent_id)",
            [],
        )?;
        self.conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_recipe_taxonomies_taxonomy ON recipe_taxonomies(taxonomy_id)",
            [],
        )?;
        self.conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_ingredient_taxonomies_taxonomy ON ingredient_taxonomies(taxonomy_id)",
            [],
        )?;
        self.conn.execute(
            "CREATE INDEX IF NOT EXISTS idx_ingredient_taxonomies_ingredient ON ingredient_taxonomies(master_ingredient_id)",
            [],
        )?;

        // Backfill ingredient taxonomies from legacy master_ingredients.category values.
        let now = Utc::now().to_rfc3339();
        self.conn.execute(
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
        self.conn.execute(
            "INSERT OR IGNORE INTO ingredient_taxonomies (master_ingredient_id, taxonomy_id)
             SELECT mi.id, t.id
             FROM master_ingredients mi
             INNER JOIN taxonomies t
               ON t.taxonomy_type = 'ingredient'
              AND t.name = mi.category
             WHERE mi.category IS NOT NULL AND mi.category != ''",
            [],
        )?;

        // Seed default taxonomies (idempotent — skips if name already exists).
        self.seed_default_taxonomies(&now)?;

        // Seed standard measurement units (idempotent).
        self.seed_default_measurement_units()?;

        Ok(())
    }

    /// Seeds default recipe categories, ingredient taxonomies, and tags
    /// if they don't already exist.
    fn seed_default_taxonomies(&self, now: &str) -> Result<()> {
        // Default recipe categories
        let categories = [
            ("Bread", 0),
            ("Cake", 1),
            ("Tart", 2),
            ("Cookie", 3),
            ("Pastry", 4),
            ("Viennoiserie", 5),
            ("Dessert", 6),
            ("Component", 7),
        ];
        for (name, sort) in &categories {
            self.conn.execute(
                "INSERT INTO taxonomies (taxonomy_type, name, sort_order, created_at)
                 SELECT 'category', ?, ?, ?
                 WHERE NOT EXISTS (
                     SELECT 1 FROM taxonomies
                     WHERE taxonomy_type = 'category' AND name = ? AND parent_id IS NULL
                 )",
                rusqlite::params![name, sort, now, name],
            )?;
        }

        // Default ingredient taxonomy categories
        let ingredient_cats = [
            ("Flours & Starches", 0),
            ("Sugars & Sweeteners", 1),
            ("Fats & Oils", 2),
            ("Dairy", 3),
            ("Eggs", 4),
            ("Leavening", 5),
            ("Chocolate & Cocoa", 6),
            ("Nuts & Seeds", 7),
            ("Fruits", 8),
            ("Spices & Flavorings", 9),
            ("Liquids", 10),
            ("Other", 11),
        ];
        for (name, sort) in &ingredient_cats {
            self.conn.execute(
                "INSERT INTO taxonomies (taxonomy_type, name, sort_order, created_at)
                 SELECT 'ingredient', ?, ?, ?
                 WHERE NOT EXISTS (
                     SELECT 1 FROM taxonomies
                     WHERE taxonomy_type = 'ingredient' AND name = ? AND parent_id IS NULL
                 )",
                rusqlite::params![name, sort, now, name],
            )?;
        }

        Ok(())
    }

    /// Seeds standard measurement units if the table is empty.
    fn seed_default_measurement_units(&self) -> Result<()> {
        let count: i32 =
            self.conn
                .query_row("SELECT COUNT(*) FROM measurement_units", [], |row| {
                    row.get(0)
                })?;
        if count > 0 {
            return Ok(());
        }

        // (name, abbreviation, physical_entity, to_base_factor, is_base_unit)
        // Base units: g (weight), ml (volume), pc (count)
        let units: &[(&str, &str, &str, f64, bool)] = &[
            // Weight — base unit: gram
            ("gram", "g", "weight", 1.0, true),
            ("kilogram", "kg", "weight", 1000.0, false),
            ("milligram", "mg", "weight", 0.001, false),
            ("ounce", "oz", "weight", 28.3495, false),
            ("pound", "lb", "weight", 453.592, false),
            // Volume — base unit: milliliter
            ("milliliter", "ml", "volume", 1.0, true),
            ("liter", "L", "volume", 1000.0, false),
            ("teaspoon", "tsp", "volume", 4.92892, false),
            ("tablespoon", "tbsp", "volume", 14.7868, false),
            ("cup", "cup", "volume", 236.588, false),
            ("fluid ounce", "fl oz", "volume", 29.5735, false),
            ("deciliter", "dl", "volume", 100.0, false),
            // Count — base unit: piece
            ("piece", "pc", "count", 1.0, true),
            ("dozen", "dozen", "count", 12.0, false),
            ("pinch", "pinch", "count", 1.0, false),
            ("sprig", "sprig", "count", 1.0, false),
            ("whole", "whole", "count", 1.0, false),
            ("batch", "batch", "count", 1.0, false),
        ];

        for (name, abbr, entity, factor, is_base) in units {
            self.conn.execute(
                "INSERT INTO measurement_units (name, abbreviation, physical_entity, to_base_factor, is_base_unit)
                 VALUES (?, ?, ?, ?, ?)",
                rusqlite::params![name, abbr, entity, factor, *is_base as i32],
            )?;
        }

        Ok(())
    }

    pub fn get_connection(&self) -> &Connection {
        &self.conn
    }

    pub fn get_mut_connection(&mut self) -> &mut Connection {
        &mut self.conn
    }
}

// Helper function to get current timestamp
pub fn current_timestamp() -> String {
    Utc::now().to_rfc3339()
}

fn extract_legacy_import_metadata(description: &str) -> (String, Option<String>) {
    const BEGIN: &str = "[IMPORT_METADATA_BEGIN]";
    const END: &str = "[IMPORT_METADATA_END]";

    let Some(begin_idx) = description.find(BEGIN) else {
        return (description.trim().to_string(), None);
    };
    let Some(end_idx) = description.find(END) else {
        return (description.trim().to_string(), None);
    };
    if end_idx <= begin_idx {
        return (description.trim().to_string(), None);
    }

    let metadata_start = begin_idx + BEGIN.len();
    let metadata_json = description[metadata_start..end_idx].trim();
    if metadata_json.is_empty() {
        return (description.trim().to_string(), None);
    }

    let mut clean = String::new();
    let before = description[..begin_idx].trim();
    let after = description[end_idx + END.len()..].trim();
    if !before.is_empty() {
        clean.push_str(before);
    }
    if !after.is_empty() {
        if !clean.is_empty() {
            clean.push_str("\n\n");
        }
        clean.push_str(after);
    }

    (clean, Some(metadata_json.to_string()))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_create_database() {
        let db = Database::new_in_memory();
        assert!(db.is_ok());
    }

    #[test]
    fn test_schema_initialization() {
        let db = Database::new_in_memory().unwrap();

        // Test that tables exist
        let table_count: i32 = db
            .conn
            .query_row(
                "SELECT COUNT(*) FROM sqlite_master WHERE type='table'",
                [],
                |row| row.get(0),
            )
            .unwrap();

        assert!(table_count > 0);
    }

    #[test]
    fn contentless_search_index_is_rebuilt_with_readable_recipe_ids() {
        let db = Database::new_in_memory().unwrap();
        db.conn
            .execute(
                "INSERT INTO recipes (name, description, created_at, updated_at)
                 VALUES ('Legacy Pie', 'Migrated recipe', 'now', 'now')",
                [],
            )
            .unwrap();
        let recipe_id = db.conn.last_insert_rowid();
        db.conn.execute("DROP TABLE recipes_fts", []).unwrap();
        db.conn
            .execute(
                "CREATE VIRTUAL TABLE recipes_fts USING fts5(
                    recipe_id UNINDEXED,
                    name,
                    description,
                    tags,
                    content='',
                    tokenize='porter'
                )",
                [],
            )
            .unwrap();
        db.conn
            .execute(
                "INSERT INTO recipes_fts (recipe_id, name, description, tags)
                 VALUES (?, 'Legacy Pie', 'Migrated recipe', 'dessert')",
                [recipe_id],
            )
            .unwrap();

        db.migrate_recipe_search_index().unwrap();

        assert_eq!(
            db.conn
                .query_row(
                    "SELECT recipe_id FROM recipes_fts WHERE recipes_fts MATCH 'legacy'",
                    [],
                    |row| row.get::<_, i64>(0),
                )
                .unwrap(),
            recipe_id
        );
        let schema: String = db
            .conn
            .query_row(
                "SELECT sql FROM sqlite_master WHERE type = 'table' AND name = 'recipes_fts'",
                [],
                |row| row.get(0),
            )
            .unwrap();
        assert!(!schema.replace(' ', "").contains("content=''"));
    }

    #[test]
    fn test_extract_legacy_import_metadata() {
        let input = "Visible description\n\n[IMPORT_METADATA_BEGIN]\n{\"schema\":\"x\"}\n[IMPORT_METADATA_END]";
        let (clean, meta) = extract_legacy_import_metadata(input);
        assert_eq!(clean, "Visible description");
        assert_eq!(meta.as_deref(), Some("{\"schema\":\"x\"}"));
    }

    #[test]
    fn test_extract_legacy_import_metadata_missing_block() {
        let input = "Description only";
        let (clean, meta) = extract_legacy_import_metadata(input);
        assert_eq!(clean, "Description only");
        assert!(meta.is_none());
    }
}
