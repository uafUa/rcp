#![allow(dead_code)]
// The parser deliberately models the full import schema. Preview and execution
// consume different subsets, so some fields are not read until those layers load.

use std::{
    fs,
    path::{Component, Path, PathBuf},
};

use anyhow::{bail, Context};
use serde::Deserialize;
use serde_json::Value;

#[derive(Clone, Debug, Deserialize)]
pub(crate) struct ImportRecipe {
    pub name: String,
    #[serde(default)]
    pub id: Option<Value>,
    #[serde(default)]
    pub external_id: Option<Value>,
    #[serde(default)]
    pub source_id: Option<Value>,
    #[serde(default)]
    pub slug: Option<Value>,
    #[serde(default, rename = "ref")]
    pub recipe_ref: Option<Value>,
    #[serde(default)]
    pub import_ref: Option<Value>,
    #[serde(default)]
    pub description: Option<String>,
    #[serde(default)]
    pub prep_time_minutes: Option<i32>,
    #[serde(default)]
    pub bake_time_minutes: Option<i32>,
    #[serde(default)]
    pub bake_temperature: Option<i32>,
    #[serde(default)]
    pub servings: Option<i32>,
    #[serde(default)]
    pub difficulty: Option<String>,
    #[serde(default)]
    pub yield_description: Option<String>,
    #[serde(default)]
    pub category_legacy: Option<String>,
    #[serde(default)]
    pub tags_legacy: Vec<String>,
    #[serde(default)]
    pub taxonomy: ImportTaxonomy,
    #[serde(default)]
    pub sources: Vec<ImportSource>,
    #[serde(default)]
    pub media: Vec<ImportMedia>,
    #[serde(default)]
    pub ingredient_sets: Vec<ImportIngredientSet>,
    #[serde(default)]
    pub instructions: Vec<ImportInstruction>,
    #[serde(skip)]
    pub source_path: PathBuf,
    #[serde(skip)]
    pub source_label: String,
    #[serde(skip)]
    pub source_index: usize,
}

#[derive(Clone, Debug, Default, Deserialize)]
pub(crate) struct ImportTaxonomy {
    #[serde(default)]
    pub categories: Vec<String>,
    #[serde(default)]
    pub tags: Vec<String>,
}

#[derive(Clone, Debug, Deserialize)]
pub(crate) struct ImportSource {
    #[serde(rename = "type")]
    pub source_type: String,
    #[serde(default)]
    pub file: Option<String>,
    #[serde(default)]
    pub url: Option<String>,
    #[serde(default)]
    pub title: Option<String>,
}

#[derive(Clone, Debug, Deserialize)]
pub(crate) struct ImportMedia {
    #[serde(rename = "type")]
    pub media_type: String,
    pub file: String,
    #[serde(default)]
    pub description: Option<String>,
}

#[derive(Clone, Debug, Deserialize)]
pub(crate) struct ImportIngredientSet {
    #[serde(default)]
    pub name: Option<String>,
    #[serde(default)]
    pub ingredients: Vec<ImportIngredient>,
}

#[derive(Clone, Debug, Deserialize)]
pub(crate) struct ImportIngredient {
    pub name: String,
    #[serde(default)]
    pub quantity: f64,
    #[serde(default)]
    pub unit: String,
    #[serde(default)]
    pub unit_abbreviation: Option<String>,
    #[serde(default)]
    pub notes: Option<String>,
    #[serde(default)]
    pub is_sub_recipe: bool,
    #[serde(default)]
    pub sub_recipe_ref: Option<String>,
    #[serde(default)]
    pub sub_recipe_name: Option<String>,
    #[serde(default)]
    pub sub_recipe_servings: Option<i32>,
    #[serde(default)]
    pub master_ingredient: Option<ImportMasterIngredient>,
}

#[derive(Clone, Debug, Deserialize)]
pub(crate) struct ImportMasterIngredient {
    #[serde(default)]
    pub name: Option<String>,
    #[serde(default)]
    pub taxonomy: Vec<String>,
    #[serde(default)]
    pub legacy_category: Option<String>,
}

#[derive(Clone, Debug, Deserialize)]
pub(crate) struct ImportInstruction {
    #[serde(default)]
    pub step_number: Option<i32>,
    pub description: String,
    #[serde(default)]
    pub duration_minutes: Option<i32>,
}

impl ImportRecipe {
    pub(crate) fn categories(&self) -> Vec<&str> {
        if self.taxonomy.categories.is_empty() {
            self.category_legacy.iter().map(String::as_str).collect()
        } else {
            self.taxonomy
                .categories
                .iter()
                .map(String::as_str)
                .collect()
        }
    }

    pub(crate) fn tags(&self) -> Vec<&str> {
        if self.taxonomy.tags.is_empty() {
            self.tags_legacy.iter().map(String::as_str).collect()
        } else {
            self.taxonomy.tags.iter().map(String::as_str).collect()
        }
    }

    pub(crate) fn ingredients(&self) -> impl Iterator<Item = &ImportIngredient> {
        self.ingredient_sets.iter().flat_map(|set| &set.ingredients)
    }

    pub(crate) fn reference_keys(&self) -> Vec<String> {
        std::iter::once(name_key(&self.name))
            .chain(
                [
                    &self.id,
                    &self.external_id,
                    &self.source_id,
                    &self.slug,
                    &self.recipe_ref,
                    &self.import_ref,
                ]
                .into_iter()
                .filter_map(|value| value.as_ref())
                .filter_map(value_text)
                .map(|value| name_key(&value)),
            )
            .collect()
    }
}

pub(crate) fn name_key(value: &str) -> String {
    value
        .split_whitespace()
        .collect::<Vec<_>>()
        .join(" ")
        .to_lowercase()
}

fn value_text(value: &Value) -> Option<String> {
    match value {
        Value::String(value) => Some(value.trim().to_owned()).filter(|value| !value.is_empty()),
        Value::Number(value) => Some(value.to_string()),
        _ => None,
    }
}

/// Loads one recipe object, a `recipes` wrapper, an array, or JSON Lines.
pub(crate) fn load_recipes(path: &Path) -> anyhow::Result<Vec<ImportRecipe>> {
    let text = fs::read_to_string(path)
        .with_context(|| format!("could not read import file {}", path.display()))?;
    let text = text.trim_start_matches('\u{feff}');
    let values = if path
        .extension()
        .is_some_and(|extension| extension.eq_ignore_ascii_case("jsonl"))
    {
        text.lines()
            .enumerate()
            .filter_map(|(line, value)| (!value.trim().is_empty()).then_some((line + 1, value)))
            .map(|(line, value)| {
                serde_json::from_str(value).with_context(|| format!("invalid JSON on line {line}"))
            })
            .collect::<anyhow::Result<Vec<Value>>>()?
    } else {
        let root: Value = serde_json::from_str(text)
            .with_context(|| format!("invalid JSON in {}", path.display()))?;
        split_json_root(root)?
    };

    values
        .into_iter()
        .enumerate()
        .map(|(index, value)| parse_recipe(value, path, index))
        .collect()
}

/// Resolves an image reference only when it remains inside the import bundle.
pub(crate) fn resolve_media_path(
    recipe: &ImportRecipe,
    reference: &str,
) -> anyhow::Result<PathBuf> {
    let relative = Path::new(reference);
    if relative.is_absolute()
        || relative
            .components()
            .any(|component| matches!(component, Component::ParentDir))
    {
        bail!("media path must be relative to the import bundle: {reference}");
    }
    let mut base = recipe
        .source_path
        .parent()
        .unwrap_or_else(|| Path::new("."));
    let fallback = base.join(relative);
    for _ in 0..=2 {
        let candidate = base.join(relative);
        if candidate.is_file() {
            return Ok(candidate);
        }
        let Some(parent) = base.parent() else { break };
        base = parent;
    }
    Ok(fallback)
}

fn split_json_root(root: Value) -> anyhow::Result<Vec<Value>> {
    match root {
        Value::Array(items) => Ok(items),
        Value::Object(mut object) if object.contains_key("recipes") => {
            match object.remove("recipes") {
                Some(Value::Array(items)) => Ok(items),
                _ => bail!("the import 'recipes' value must be an array"),
            }
        }
        value @ Value::Object(_) => Ok(vec![value]),
        _ => bail!("import JSON root must be an object or array"),
    }
}

fn parse_recipe(
    value: Value,
    source_path: &Path,
    source_index: usize,
) -> anyhow::Result<ImportRecipe> {
    let recipe_value = match value {
        Value::Object(mut object) if object.contains_key("recipe") => {
            object.remove("recipe").unwrap()
        }
        value => value,
    };
    let mut recipe: ImportRecipe = serde_json::from_value(recipe_value)
        .with_context(|| format!("invalid recipe at item {}", source_index + 1))?;
    if recipe.name.trim().is_empty() {
        bail!("recipe at item {} has an empty name", source_index + 1);
    }
    recipe.source_path = source_path.to_owned();
    recipe.source_label = source_path.to_string_lossy().into_owned();
    recipe.source_index = source_index;
    Ok(recipe)
}

#[cfg(test)]
mod tests {
    use std::path::Path;

    use super::{load_recipes, resolve_media_path};

    #[test]
    fn parses_single_recipe_and_taxonomy() {
        let path =
            Path::new(env!("CARGO_MANIFEST_DIR")).join("../imports/recipes/gingerbread.json");
        let recipes = load_recipes(&path).unwrap();
        let recipe = recipes.first().unwrap();

        assert_eq!(recipe.name, "Gingerbread");
        assert_eq!(recipe.ingredients().count(), 13);
        assert_eq!(recipe.categories(), ["Baking", "Cake"]);
        assert_eq!(recipe.tags(), ["Gingerbread", "Loaf"]);
        assert!(resolve_media_path(recipe, &recipe.media[0].file)
            .unwrap()
            .is_file());
    }

    #[test]
    fn parses_jsonl_and_blocks_path_traversal() {
        let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("../imports/recipes.jsonl");
        let recipes = load_recipes(&path).unwrap();

        assert_eq!(recipes.len(), 3);
        assert!(resolve_media_path(&recipes[0], "../secret.jpg").is_err());
        assert!(resolve_media_path(&recipes[0], "images/example.jpg").is_ok());
    }
}
