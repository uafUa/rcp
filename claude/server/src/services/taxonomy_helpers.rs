use crate::database::current_timestamp;
use rusqlite::{params, Connection, Result};
use shared::*;

/// Create a new taxonomy node, returns the new ID.
pub fn create_taxonomy_node(conn: &Connection, node: &TaxonomyNode) -> Result<i64> {
    let taxonomy_type = taxonomy_type_to_string(node.taxonomy_type);

    conn.execute(
        "INSERT INTO taxonomies (taxonomy_type, name, parent_id, description, icon, color, sort_order, created_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
        params![
            taxonomy_type,
            node.name,
            node.parent_id,
            node.description,
            node.icon,
            node.color,
            node.sort_order,
            current_timestamp(),
        ],
    )?;

    Ok(conn.last_insert_rowid())
}

/// Update an existing taxonomy node.
pub fn update_taxonomy_node(conn: &Connection, node: &TaxonomyNode) -> Result<bool> {
    let id = match node.id {
        Some(id) => id,
        None => return Ok(false),
    };

    let rows = conn.execute(
        "UPDATE taxonomies SET name = ?, description = ?, icon = ?, color = ?, sort_order = ?
         WHERE id = ?",
        params![
            node.name,
            node.description,
            node.icon,
            node.color,
            node.sort_order,
            id,
        ],
    )?;

    Ok(rows > 0)
}

/// Delete a taxonomy node with the specified strategy.
pub fn delete_taxonomy_node(conn: &Connection, id: i64, strategy: i32) -> Result<()> {
    // Get the node's parent_id for REPARENT strategy
    let parent_id: Option<i64> = conn.query_row(
        "SELECT parent_id FROM taxonomies WHERE id = ?",
        params![id],
        |row| row.get(0),
    )?;

    if strategy == DELETE_TAXONOMY_STRATEGY_REPARENT {
        // Move children to the deleted node's parent
        conn.execute(
            "UPDATE taxonomies SET parent_id = ? WHERE parent_id = ?",
            params![parent_id, id],
        )?;
    } else {
        // CASCADE: delete entire subtree using recursive CTE
        conn.execute(
            "DELETE FROM recipe_taxonomies WHERE taxonomy_id IN (
                WITH RECURSIVE subtree(id) AS (
                    SELECT id FROM taxonomies WHERE parent_id = ?
                    UNION ALL
                    SELECT t.id FROM taxonomies t INNER JOIN subtree s ON t.parent_id = s.id
                )
                SELECT id FROM subtree
            )",
            params![id],
        )?;
        conn.execute(
            "DELETE FROM ingredient_taxonomies WHERE taxonomy_id IN (
                WITH RECURSIVE subtree(id) AS (
                    SELECT id FROM taxonomies WHERE parent_id = ?
                    UNION ALL
                    SELECT t.id FROM taxonomies t INNER JOIN subtree s ON t.parent_id = s.id
                )
                SELECT id FROM subtree
            )",
            params![id],
        )?;

        conn.execute(
            "DELETE FROM taxonomies WHERE id IN (
                WITH RECURSIVE subtree(id) AS (
                    SELECT id FROM taxonomies WHERE parent_id = ?
                    UNION ALL
                    SELECT t.id FROM taxonomies t INNER JOIN subtree s ON t.parent_id = s.id
                )
                SELECT id FROM subtree
            )",
            params![id],
        )?;
    }

    // Remove associations for this specific node
    conn.execute(
        "DELETE FROM recipe_taxonomies WHERE taxonomy_id = ?",
        params![id],
    )?;
    conn.execute(
        "DELETE FROM ingredient_taxonomies WHERE taxonomy_id = ?",
        params![id],
    )?;

    // Delete the node itself
    conn.execute("DELETE FROM taxonomies WHERE id = ?", params![id])?;

    Ok(())
}

/// Move a taxonomy node to a new parent and/or sort order.
/// Returns error if the move would create a circular reference.
pub fn move_taxonomy_node(
    conn: &Connection,
    id: i64,
    new_parent_id: Option<i64>,
    new_sort_order: Option<i32>,
) -> Result<()> {
    // Check for circular reference: new_parent_id must not be a descendant of id
    if let Some(parent_id) = new_parent_id {
        let descendants = expand_taxonomy_ids(conn, &[id])?;
        if descendants.contains(&parent_id) {
            return Err(rusqlite::Error::QueryReturnedNoRows); // signal error
        }
    }

    if let Some(parent_id) = new_parent_id {
        conn.execute(
            "UPDATE taxonomies SET parent_id = ? WHERE id = ?",
            params![parent_id, id],
        )?;
    } else {
        // Move to root
        conn.execute(
            "UPDATE taxonomies SET parent_id = NULL WHERE id = ?",
            params![id],
        )?;
    }

    if let Some(sort_order) = new_sort_order {
        conn.execute(
            "UPDATE taxonomies SET sort_order = ? WHERE id = ?",
            params![sort_order, id],
        )?;
    }

    Ok(())
}

/// List taxonomy nodes (flat) for a given type and optional parent.
pub fn list_taxonomy_nodes(
    conn: &Connection,
    taxonomy_type: i32,
    parent_id: Option<i64>,
) -> Result<Vec<TaxonomyNode>> {
    let type_str = taxonomy_type_to_string(taxonomy_type);

    let mut nodes = if let Some(pid) = parent_id {
        let mut stmt = conn.prepare(
            "SELECT id, taxonomy_type, name, parent_id, description, icon, color, sort_order
             FROM taxonomies WHERE taxonomy_type = ? AND parent_id = ?
             ORDER BY sort_order, name",
        )?;
        let result: Vec<TaxonomyNode> = stmt
            .query_map(params![type_str, pid], row_to_taxonomy_node)?
            .filter_map(|r| r.ok())
            .collect();
        result
    } else {
        let mut stmt = conn.prepare(
            "SELECT id, taxonomy_type, name, parent_id, description, icon, color, sort_order
             FROM taxonomies WHERE taxonomy_type = ? AND parent_id IS NULL
             ORDER BY sort_order, name",
        )?;
        let result: Vec<TaxonomyNode> = stmt
            .query_map(params![type_str], row_to_taxonomy_node)?
            .filter_map(|r| r.ok())
            .collect();
        result
    };

    // Populate full_path for each node
    for node in &mut nodes {
        if let Some(id) = node.id {
            node.full_path = build_full_path(conn, id).ok();
        }
    }

    Ok(nodes)
}

/// Build a full tree of taxonomy nodes for a given type, optionally with recipe counts.
pub fn build_taxonomy_tree(
    conn: &Connection,
    taxonomy_type: i32,
    include_counts: bool,
) -> Result<Vec<TaxonomyNode>> {
    let type_str = taxonomy_type_to_string(taxonomy_type);
    let count_table = taxonomy_count_table(taxonomy_type);

    // Fetch all nodes of this type
    let mut stmt = conn.prepare(
        "SELECT id, taxonomy_type, name, parent_id, description, icon, color, sort_order
         FROM taxonomies WHERE taxonomy_type = ?
         ORDER BY sort_order, name",
    )?;

    let all_nodes: Vec<TaxonomyNode> = stmt
        .query_map(params![type_str], row_to_taxonomy_node)?
        .filter_map(|r| r.ok())
        .collect();

    // Build tree structure: find roots, then recursively attach children
    let mut roots = Vec::new();
    for node in &all_nodes {
        if node.parent_id.is_none() {
            let mut root = node.clone();
            populate_children(&mut root, &all_nodes);
            if include_counts {
                let _ = populate_counts(conn, &mut root, count_table);
            }
            let root_name = root.name.clone();
            root.full_path = Some(root_name.clone());
            populate_full_paths(&mut root, &root_name);
            roots.push(root);
        }
    }

    Ok(roots)
}

/// Recursively populate children for a node from a flat list.
fn populate_children(parent: &mut TaxonomyNode, all_nodes: &[TaxonomyNode]) {
    let parent_id = parent.id;
    for node in all_nodes {
        if node.parent_id == parent_id {
            let mut child = node.clone();
            populate_children(&mut child, all_nodes);
            parent.children.push(child);
        }
    }
}

/// Recursively set full_path on children.
fn populate_full_paths(parent: &mut TaxonomyNode, parent_path: &str) {
    for child in &mut parent.children {
        let path = format!("{} > {}", parent_path, child.name);
        child.full_path = Some(path.clone());
        populate_full_paths(child, &path);
    }
}

/// Populate direct_recipe_count and total_recipe_count recursively.
fn populate_counts(conn: &Connection, node: &mut TaxonomyNode, count_table: &str) -> Result<()> {
    if let Some(id) = node.id {
        let query = format!("SELECT COUNT(*) FROM {} WHERE taxonomy_id = ?", count_table);
        let direct: i32 = conn.query_row(&query, params![id], |row| row.get(0))?;
        node.direct_recipe_count = Some(direct);

        let mut total = direct;
        for child in &mut node.children {
            populate_counts(conn, child, count_table)?;
            total += child.total_recipe_count.unwrap_or(0);
        }
        node.total_recipe_count = Some(total);
    }
    Ok(())
}

/// Get taxonomy nodes assigned to a recipe, optionally filtered by type.
pub fn get_recipe_taxonomy_nodes(
    conn: &Connection,
    recipe_id: i64,
    type_filter: Option<&str>,
) -> Result<Vec<TaxonomyNode>> {
    let mut nodes = if let Some(ttype) = type_filter {
        let mut stmt = conn.prepare(
            "SELECT t.id, t.taxonomy_type, t.name, t.parent_id, t.description, t.icon, t.color, t.sort_order
             FROM taxonomies t
             INNER JOIN recipe_taxonomies rt ON rt.taxonomy_id = t.id
             WHERE rt.recipe_id = ? AND t.taxonomy_type = ?
             ORDER BY t.sort_order, t.name",
        )?;
        let result: Vec<TaxonomyNode> = stmt
            .query_map(params![recipe_id, ttype], row_to_taxonomy_node)?
            .filter_map(|r| r.ok())
            .collect();
        result
    } else {
        let mut stmt = conn.prepare(
            "SELECT t.id, t.taxonomy_type, t.name, t.parent_id, t.description, t.icon, t.color, t.sort_order
             FROM taxonomies t
             INNER JOIN recipe_taxonomies rt ON rt.taxonomy_id = t.id
             WHERE rt.recipe_id = ?
             ORDER BY t.sort_order, t.name",
        )?;
        let result: Vec<TaxonomyNode> = stmt
            .query_map(params![recipe_id], row_to_taxonomy_node)?
            .filter_map(|r| r.ok())
            .collect();
        result
    };

    for node in &mut nodes {
        if let Some(id) = node.id {
            node.full_path = build_full_path(conn, id).ok();
        }
    }

    Ok(nodes)
}

/// Get taxonomy nodes assigned to a master ingredient, optionally filtered by type.
pub fn get_master_ingredient_taxonomy_nodes(
    conn: &Connection,
    ingredient_id: i64,
    type_filter: Option<&str>,
) -> Result<Vec<TaxonomyNode>> {
    let mut nodes = if let Some(ttype) = type_filter {
        let mut stmt = conn.prepare(
            "SELECT t.id, t.taxonomy_type, t.name, t.parent_id, t.description, t.icon, t.color, t.sort_order
             FROM taxonomies t
             INNER JOIN ingredient_taxonomies it ON it.taxonomy_id = t.id
             WHERE it.master_ingredient_id = ? AND t.taxonomy_type = ?
             ORDER BY t.sort_order, t.name",
        )?;
        let result: Vec<TaxonomyNode> = stmt
            .query_map(params![ingredient_id, ttype], row_to_taxonomy_node)?
            .filter_map(|r| r.ok())
            .collect();
        result
    } else {
        let mut stmt = conn.prepare(
            "SELECT t.id, t.taxonomy_type, t.name, t.parent_id, t.description, t.icon, t.color, t.sort_order
             FROM taxonomies t
             INNER JOIN ingredient_taxonomies it ON it.taxonomy_id = t.id
             WHERE it.master_ingredient_id = ?
             ORDER BY t.sort_order, t.name",
        )?;
        let result: Vec<TaxonomyNode> = stmt
            .query_map(params![ingredient_id], row_to_taxonomy_node)?
            .filter_map(|r| r.ok())
            .collect();
        result
    };

    for node in &mut nodes {
        if let Some(id) = node.id {
            node.full_path = build_full_path(conn, id).ok();
        }
    }

    Ok(nodes)
}

/// Expand a list of taxonomy IDs to include all descendant IDs (recursive).
pub fn expand_taxonomy_ids(conn: &Connection, ids: &[i64]) -> Result<Vec<i64>> {
    if ids.is_empty() {
        return Ok(Vec::new());
    }

    let placeholders: Vec<String> = ids.iter().map(|_| "?".to_string()).collect();
    let query = format!(
        "WITH RECURSIVE descendants(id) AS (
            SELECT id FROM taxonomies WHERE id IN ({placeholders})
            UNION ALL
            SELECT t.id FROM taxonomies t INNER JOIN descendants d ON t.parent_id = d.id
        )
        SELECT id FROM descendants",
        placeholders = placeholders.join(",")
    );

    let mut stmt = conn.prepare(&query)?;
    let params: Vec<Box<dyn rusqlite::ToSql>> = ids
        .iter()
        .map(|id| Box::new(*id) as Box<dyn rusqlite::ToSql>)
        .collect();
    let param_refs: Vec<&dyn rusqlite::ToSql> = params.iter().map(|p| p.as_ref()).collect();

    let result: Vec<i64> = stmt
        .query_map(param_refs.as_slice(), |row| row.get(0))?
        .filter_map(|r| r.ok())
        .collect();

    Ok(result)
}

/// Build the full path string for a taxonomy node (e.g., "Bread > White Bread").
pub fn build_full_path(conn: &Connection, taxonomy_id: i64) -> Result<String> {
    let mut path_parts = Vec::new();
    let mut current_id = Some(taxonomy_id);

    while let Some(id) = current_id {
        let (name, parent_id): (String, Option<i64>) = conn.query_row(
            "SELECT name, parent_id FROM taxonomies WHERE id = ?",
            params![id],
            |row| Ok((row.get(0)?, row.get(1)?)),
        )?;
        path_parts.push(name);
        current_id = parent_id;
    }

    path_parts.reverse();
    Ok(path_parts.join(" > "))
}

/// Find or create a taxonomy node by type and name (for backward compatibility).
pub fn find_or_create_taxonomy(conn: &Connection, taxonomy_type: &str, name: &str) -> Result<i64> {
    // Try to find existing
    let existing: Option<i64> = conn
        .query_row(
            "SELECT id FROM taxonomies WHERE taxonomy_type = ? AND name = ? AND parent_id IS NULL",
            params![taxonomy_type, name],
            |row| row.get(0),
        )
        .ok();

    if let Some(id) = existing {
        return Ok(id);
    }

    // Create new
    conn.execute(
        "INSERT INTO taxonomies (taxonomy_type, name, sort_order, created_at) VALUES (?, ?, 0, ?)",
        params![taxonomy_type, name, current_timestamp()],
    )?;

    Ok(conn.last_insert_rowid())
}

/// Get a single taxonomy node by ID.
pub fn get_taxonomy_node(conn: &Connection, id: i64) -> Result<TaxonomyNode> {
    let mut stmt = conn.prepare(
        "SELECT id, taxonomy_type, name, parent_id, description, icon, color, sort_order
         FROM taxonomies WHERE id = ?",
    )?;

    let mut node = stmt.query_row(params![id], row_to_taxonomy_node)?;
    node.full_path = build_full_path(conn, id).ok();
    Ok(node)
}

/// Get tag names for a recipe from the taxonomy system.
pub fn get_recipe_tag_names(conn: &Connection, recipe_id: i64) -> Result<Vec<String>> {
    let mut stmt = conn.prepare(
        "SELECT t.name FROM taxonomies t
         INNER JOIN recipe_taxonomies rt ON rt.taxonomy_id = t.id
         WHERE rt.recipe_id = ? AND t.taxonomy_type = 'tag'
         ORDER BY t.sort_order, t.name",
    )?;

    let tags: Vec<String> = stmt
        .query_map(params![recipe_id], |row| row.get(0))?
        .filter_map(|r| r.ok())
        .collect();

    Ok(tags)
}

/// Get category name for a recipe from the taxonomy system (first category for backward compat).
#[allow(dead_code)]
pub fn get_recipe_category_name(conn: &Connection, recipe_id: i64) -> Result<Option<String>> {
    let result: Option<String> = conn
        .query_row(
            "SELECT t.name FROM taxonomies t
             INNER JOIN recipe_taxonomies rt ON rt.taxonomy_id = t.id
             WHERE rt.recipe_id = ? AND t.taxonomy_type = 'category'
             ORDER BY t.sort_order, t.name
             LIMIT 1",
            params![recipe_id],
            |row| row.get(0),
        )
        .ok();

    Ok(result)
}

/// Get all taxonomy names for a recipe (for FTS indexing).
pub fn get_recipe_taxonomy_names(conn: &Connection, recipe_id: i64) -> Result<Vec<String>> {
    let mut stmt = conn.prepare(
        "SELECT t.name FROM taxonomies t
         INNER JOIN recipe_taxonomies rt ON rt.taxonomy_id = t.id
         WHERE rt.recipe_id = ?",
    )?;

    let names: Vec<String> = stmt
        .query_map(params![recipe_id], |row| row.get(0))?
        .filter_map(|r| r.ok())
        .collect();

    Ok(names)
}

/// Resolve string-based category names to taxonomy IDs (backward compat for search).
pub fn resolve_category_names_to_ids(conn: &Connection, names: &[String]) -> Result<Vec<i64>> {
    if names.is_empty() {
        return Ok(Vec::new());
    }

    let placeholders: Vec<String> = names.iter().map(|_| "?".to_string()).collect();
    let query = format!(
        "SELECT id FROM taxonomies WHERE taxonomy_type = 'category' AND name IN ({})",
        placeholders.join(",")
    );

    let mut stmt = conn.prepare(&query)?;
    let params: Vec<Box<dyn rusqlite::ToSql>> = names
        .iter()
        .map(|n| Box::new(n.clone()) as Box<dyn rusqlite::ToSql>)
        .collect();
    let param_refs: Vec<&dyn rusqlite::ToSql> = params.iter().map(|p| p.as_ref()).collect();

    let ids: Vec<i64> = stmt
        .query_map(param_refs.as_slice(), |row| row.get(0))?
        .filter_map(|r| r.ok())
        .collect();

    Ok(ids)
}

/// Resolve string-based tag names to taxonomy IDs (backward compat for search).
pub fn resolve_tag_names_to_ids(conn: &Connection, names: &[String]) -> Result<Vec<i64>> {
    if names.is_empty() {
        return Ok(Vec::new());
    }

    let placeholders: Vec<String> = names.iter().map(|_| "?".to_string()).collect();
    let query = format!(
        "SELECT id FROM taxonomies WHERE taxonomy_type = 'tag' AND name IN ({})",
        placeholders.join(",")
    );

    let mut stmt = conn.prepare(&query)?;
    let params: Vec<Box<dyn rusqlite::ToSql>> = names
        .iter()
        .map(|n| Box::new(n.clone()) as Box<dyn rusqlite::ToSql>)
        .collect();
    let param_refs: Vec<&dyn rusqlite::ToSql> = params.iter().map(|p| p.as_ref()).collect();

    let ids: Vec<i64> = stmt
        .query_map(param_refs.as_slice(), |row| row.get(0))?
        .filter_map(|r| r.ok())
        .collect();

    Ok(ids)
}

// ==================== Internal Helpers ====================

fn row_to_taxonomy_node(row: &rusqlite::Row) -> Result<TaxonomyNode> {
    let type_str: String = row.get(1)?;
    let taxonomy_type = string_to_taxonomy_type(&type_str);

    Ok(TaxonomyNode {
        id: Some(row.get(0)?),
        taxonomy_type,
        name: row.get(2)?,
        parent_id: row.get(3)?,
        description: row.get(4)?,
        icon: row.get(5)?,
        color: row.get(6)?,
        sort_order: row.get(7)?,
        children: Vec::new(),
        full_path: None,
        direct_recipe_count: None,
        total_recipe_count: None,
    })
}

fn taxonomy_type_to_string(t: i32) -> String {
    match t {
        1 => "category".to_string(),
        2 => "tag".to_string(),
        3 => "ingredient".to_string(),
        _ => "category".to_string(),
    }
}

fn string_to_taxonomy_type(s: &str) -> i32 {
    match s {
        "category" => 1,
        "tag" => 2,
        "ingredient" => 3,
        _ => 0,
    }
}

fn taxonomy_count_table(taxonomy_type: i32) -> &'static str {
    match taxonomy_type {
        3 => "ingredient_taxonomies",
        _ => "recipe_taxonomies",
    }
}

// Module-level constants for delete strategy matching
#[allow(dead_code)]
const DELETE_TAXONOMY_STRATEGY_REPARENT: i32 = 1;
