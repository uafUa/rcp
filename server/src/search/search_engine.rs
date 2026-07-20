use crate::services::taxonomy_helpers;
use rusqlite::{params, Connection, Result};
use shared::{RecipeSummary, SearchRequest, SearchResult};

pub struct SearchEngine;

impl SearchEngine {
    pub fn new() -> Self {
        SearchEngine
    }

    pub fn search(&self, conn: &Connection, criteria: &SearchRequest) -> Result<Vec<SearchResult>> {
        let mut query = String::from(
            "SELECT DISTINCT r.id, r.name, r.category, r.difficulty, r.prep_time_minutes,
                    r.bake_time_minutes, r.servings, r.primary_photo_id
             FROM recipes r",
        );

        let mut joins = Vec::new();
        let mut condition_strings = Vec::new();
        let mut params: Vec<Box<dyn rusqlite::ToSql>> = Vec::new();

        // Text search
        if let Some(ref text_query) = criteria.text_query {
            if !text_query.is_empty() {
                condition_strings.push(
                    "(r.name LIKE ? OR r.description LIKE ? OR r.id IN (
                        SELECT recipe_id FROM recipes_fts WHERE recipes_fts MATCH ?
                    ))"
                    .to_string(),
                );
                let pattern = format!("%{}%", text_query);
                params.push(Box::new(pattern.clone()));
                params.push(Box::new(pattern));
                // Quoting makes punctuation in user-entered text literal FTS input
                // instead of exposing FTS5 operators or malformed expressions.
                params.push(Box::new(format!("\"{}\"", text_query.replace('"', "\"\""))));
            }
        }

        // Category filter — hierarchical via taxonomy IDs
        // Merge legacy string categories with new category_ids
        let mut all_category_ids = criteria.category_ids.clone();
        if !criteria.categories.is_empty() && all_category_ids.is_empty() {
            // Backward compat: resolve string names to taxonomy IDs
            if let Ok(resolved) =
                taxonomy_helpers::resolve_category_names_to_ids(conn, &criteria.categories)
            {
                all_category_ids.extend(resolved);
            }
        }

        if !all_category_ids.is_empty() {
            // Expand to include all descendants
            if let Ok(expanded) = taxonomy_helpers::expand_taxonomy_ids(conn, &all_category_ids) {
                if !expanded.is_empty() {
                    joins.push(
                        "INNER JOIN recipe_taxonomies rtc ON rtc.recipe_id = r.id".to_string(),
                    );
                    let placeholders: Vec<String> =
                        expanded.iter().map(|_| "?".to_string()).collect();
                    condition_strings
                        .push(format!("rtc.taxonomy_id IN ({})", placeholders.join(",")));
                    for id in expanded {
                        params.push(Box::new(id));
                    }
                }
            }
        }

        // Difficulty filter
        if !criteria.difficulty_levels.is_empty() {
            let placeholders: Vec<&str> = criteria.difficulty_levels.iter().map(|_| "?").collect();
            condition_strings.push(format!("r.difficulty IN ({})", placeholders.join(",")));
            for difficulty in &criteria.difficulty_levels {
                params.push(Box::new(difficulty.clone()));
            }
        }

        // Tags filter — hierarchical via taxonomy IDs
        let mut all_tag_ids = criteria.tag_ids.clone();
        if !criteria.tags.is_empty() && all_tag_ids.is_empty() {
            // Backward compat: resolve string names to taxonomy IDs
            if let Ok(resolved) = taxonomy_helpers::resolve_tag_names_to_ids(conn, &criteria.tags) {
                all_tag_ids.extend(resolved);
            }
        }

        if !all_tag_ids.is_empty() {
            // Expand to include all descendants
            if let Ok(expanded) = taxonomy_helpers::expand_taxonomy_ids(conn, &all_tag_ids) {
                if !expanded.is_empty() {
                    joins.push(
                        "INNER JOIN recipe_taxonomies rtt ON rtt.recipe_id = r.id".to_string(),
                    );
                    let placeholders: Vec<String> =
                        expanded.iter().map(|_| "?".to_string()).collect();
                    condition_strings
                        .push(format!("rtt.taxonomy_id IN ({})", placeholders.join(",")));
                    for id in expanded {
                        params.push(Box::new(id));
                    }
                }
            }
        }

        // Ingredient filter
        if !criteria.ingredients.is_empty() {
            joins.push("INNER JOIN ingredient_sets iset ON iset.recipe_id = r.id".to_string());
            joins.push("INNER JOIN ingredients ing ON ing.set_id = iset.id".to_string());

            let mut ingredient_conditions = Vec::new();
            for ingredient_name in &criteria.ingredients {
                ingredient_conditions.push("ing.name LIKE ?");
                params.push(Box::new(format!("%{}%", ingredient_name)));
            }

            if !ingredient_conditions.is_empty() {
                condition_strings.push(format!("({})", ingredient_conditions.join(" OR ")));
            }
        }

        // Time filters
        if let Some(max_prep) = criteria.max_prep_time {
            condition_strings
                .push("(r.prep_time_minutes IS NULL OR r.prep_time_minutes <= ?)".to_string());
            params.push(Box::new(max_prep));
        }

        if let Some(max_bake) = criteria.max_bake_time {
            condition_strings
                .push("(r.bake_time_minutes IS NULL OR r.bake_time_minutes <= ?)".to_string());
            params.push(Box::new(max_bake));
        }

        // Servings filter
        if let Some(min_servings) = criteria.min_servings {
            condition_strings.push("(r.servings IS NULL OR r.servings >= ?)".to_string());
            params.push(Box::new(min_servings));
        }

        if let Some(max_servings) = criteria.max_servings {
            condition_strings.push("(r.servings IS NULL OR r.servings <= ?)".to_string());
            params.push(Box::new(max_servings));
        }

        // Add joins to query
        for join in joins {
            query.push_str(" ");
            query.push_str(&join);
        }

        // Add WHERE clause
        if !condition_strings.is_empty() {
            query.push_str(" WHERE ");
            query.push_str(&condition_strings.join(" AND "));
        }

        // Order by relevance (recipes with photos first, then by name)
        query.push_str(" ORDER BY (r.primary_photo_id IS NOT NULL) DESC, r.name ASC");

        // Execute query
        let mut stmt = conn.prepare(&query)?;

        // Convert params to references
        let param_refs: Vec<&dyn rusqlite::ToSql> = params.iter().map(|p| p.as_ref()).collect();

        let results = stmt.query_map(param_refs.as_slice(), |row| {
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

            Ok(SearchResult {
                recipe: Some(RecipeSummary {
                    id,
                    name,
                    category,
                    difficulty,
                    tags: vec![], // Will be populated separately
                    total_time_minutes: total_time,
                    servings,
                    primary_photo_id,
                    categories: vec![],
                    taxonomy_tags: vec![],
                }),
                match_score: 1.0,
                match_reasons: vec![],
            })
        })?;

        let mut search_results = Vec::new();
        for result in results {
            let mut search_result = result?;

            // Fetch taxonomy data for this recipe
            if let Some(ref mut recipe) = search_result.recipe {
                let recipe_id = recipe.id;

                // Populate taxonomy nodes
                recipe.categories =
                    taxonomy_helpers::get_recipe_taxonomy_nodes(conn, recipe_id, Some("category"))
                        .unwrap_or_default();
                recipe.taxonomy_tags =
                    taxonomy_helpers::get_recipe_taxonomy_nodes(conn, recipe_id, Some("tag"))
                        .unwrap_or_default();

                // Populate legacy tags from taxonomy
                recipe.tags =
                    taxonomy_helpers::get_recipe_tag_names(conn, recipe_id).unwrap_or_default();

                // Backward compat: populate category from taxonomy
                if recipe.category.is_none() || recipe.category.as_deref() == Some("") {
                    if let Some(first_cat) = recipe.categories.first() {
                        recipe.category = Some(first_cat.name.clone());
                    }
                }

                // Calculate match reasons
                search_result.match_reasons = self.calculate_match_reasons(criteria, recipe);
            }

            search_results.push(search_result);
        }

        Ok(search_results)
    }

    fn calculate_match_reasons(
        &self,
        criteria: &SearchRequest,
        recipe: &RecipeSummary,
    ) -> Vec<String> {
        let mut reasons = Vec::new();

        // Check text match
        if let Some(ref query) = criteria.text_query {
            if recipe.name.to_lowercase().contains(&query.to_lowercase()) {
                reasons.push("Name matches search".to_string());
            }
        }

        // Check category match (from taxonomy nodes)
        if !criteria.categories.is_empty() || !criteria.category_ids.is_empty() {
            for cat in &recipe.categories {
                reasons.push(format!(
                    "Category: {}",
                    cat.full_path.as_deref().unwrap_or(&cat.name)
                ));
            }
        }

        // Check difficulty match
        if !criteria.difficulty_levels.is_empty() {
            if let Some(ref difficulty) = recipe.difficulty {
                if criteria.difficulty_levels.contains(difficulty) {
                    reasons.push(format!("Difficulty: {}", difficulty));
                }
            }
        }

        // Check tags match (from taxonomy nodes)
        if !criteria.tags.is_empty() || !criteria.tag_ids.is_empty() {
            for tag in &recipe.taxonomy_tags {
                reasons.push(format!("Tag: {}", tag.name));
            }
        }

        if reasons.is_empty() {
            reasons.push("Matches search criteria".to_string());
        }

        reasons
    }

    /// Update the full-text search index for a recipe.
    /// Pulls taxonomy names from DB for the tags field.
    pub fn update_fts_index(
        &self,
        conn: &Connection,
        recipe_id: i64,
        name: &str,
        description: Option<&str>,
        tags: &[String],
    ) -> Result<()> {
        // Delete existing entry
        conn.execute(
            "DELETE FROM recipes_fts WHERE recipe_id = ?",
            params![recipe_id],
        )?;

        // Get all taxonomy names for this recipe (categories + tags) for FTS
        let taxonomy_names =
            taxonomy_helpers::get_recipe_taxonomy_names(conn, recipe_id).unwrap_or_default();

        // Combine legacy tags with taxonomy names
        let mut all_tags = tags.to_vec();
        for name in &taxonomy_names {
            if !all_tags.contains(name) {
                all_tags.push(name.clone());
            }
        }

        let tags_str = all_tags.join(" ");
        conn.execute(
            "INSERT INTO recipes_fts (recipe_id, name, description, tags) VALUES (?, ?, ?, ?)",
            params![recipe_id, name, description.unwrap_or(""), tags_str],
        )?;

        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::database::Database;

    #[test]
    fn test_empty_search() {
        let db = Database::new_in_memory().unwrap();
        let engine = SearchEngine::new();

        let criteria = SearchRequest {
            text_query: None,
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

        let results = engine.search(db.get_connection(), &criteria);
        assert!(results.is_ok());
    }

    #[test]
    fn text_search_uses_readable_recipe_ids_and_survives_reindexing() {
        let db = Database::new_in_memory().unwrap();
        let conn = db.get_connection();
        conn.execute(
            "INSERT INTO recipes (name, description, created_at, updated_at)
             VALUES ('Citrus Tart', 'A bright dessert', 'now', 'now')",
            [],
        )
        .unwrap();
        let recipe_id = conn.last_insert_rowid();
        let engine = SearchEngine::new();

        engine
            .update_fts_index(
                conn,
                recipe_id,
                "Citrus Tart",
                Some("A bright dessert"),
                &["seasonal".to_owned()],
            )
            .unwrap();
        // Updating the same recipe must replace rather than duplicate its FTS row.
        engine
            .update_fts_index(
                conn,
                recipe_id,
                "Citrus Tart",
                Some("A bright dessert"),
                &["summer".to_owned()],
            )
            .unwrap();

        let criteria = SearchRequest {
            text_query: Some("summer".to_owned()),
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
        let results = engine.search(conn, &criteria).unwrap();

        assert_eq!(results.len(), 1);
        assert_eq!(results[0].recipe.as_ref().unwrap().id, recipe_id);
        assert_eq!(
            conn.query_row(
                "SELECT COUNT(*) FROM recipes_fts WHERE recipe_id = ?",
                [recipe_id],
                |row| row.get::<_, i64>(0),
            )
            .unwrap(),
            1
        );
    }
}
