#![allow(dead_code)]

use std::collections::{BTreeSet, HashMap, HashSet};

use shared::{MasterIngredient, MeasurementUnit, RecipeSummary, TaxonomyNode};

use super::{
    parser::{name_key, resolve_media_path, ImportRecipe},
    unit_mapping::{unit_key, UnitMapping},
};

#[derive(Clone, Debug, PartialEq, Eq)]
pub(crate) struct ImportConflict {
    pub conflict_id: String,
    pub incoming_name: String,
    pub existing_id: Option<i64>,
    pub existing_name: String,
    pub suggested_rename: String,
}

#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub(crate) struct ImportPreview {
    pub recipe_names: Vec<String>,
    pub ingredient_set_count: usize,
    pub ingredient_count: usize,
    pub instruction_count: usize,
    pub media_count: usize,
    pub categories_to_create: Vec<String>,
    pub tags_to_create: Vec<String>,
    pub ingredient_taxonomies_to_create: Vec<String>,
    pub master_ingredients_to_create: Vec<String>,
    pub normalized_units: Vec<String>,
    pub unresolved_units: Vec<String>,
    pub warnings: Vec<String>,
    pub conflicts: Vec<ImportConflict>,
    pub can_import: bool,
}

pub(crate) struct ImportReferences<'a> {
    pub recipes: &'a [RecipeSummary],
    pub units: &'a [MeasurementUnit],
    pub categories: &'a [TaxonomyNode],
    pub tags: &'a [TaxonomyNode],
    pub ingredient_taxonomies: &'a [TaxonomyNode],
    pub master_ingredients: &'a [MasterIngredient],
}

pub(crate) fn build_preview(
    recipes: &[ImportRecipe],
    references: ImportReferences<'_>,
    units: &UnitMapping,
) -> ImportPreview {
    let existing_recipes = references
        .recipes
        .iter()
        .map(|recipe| (name_key(&recipe.name), (recipe.id, recipe.name.clone())))
        .collect::<HashMap<_, _>>();
    let known_units = references
        .units
        .iter()
        .flat_map(|unit| [unit_key(&unit.name), unit_key(&unit.abbreviation)])
        .collect::<HashSet<_>>();
    let known_categories = taxonomy_names(references.categories);
    let known_tags = taxonomy_names(references.tags);
    let known_ingredient_taxonomies = taxonomy_names(references.ingredient_taxonomies);
    let known_master = references
        .master_ingredients
        .iter()
        .map(|ingredient| name_key(&ingredient.name))
        .collect::<HashSet<_>>();
    let imported_references = recipes
        .iter()
        .flat_map(ImportRecipe::reference_keys)
        .collect::<HashSet<_>>();

    let mut preview = ImportPreview {
        recipe_names: recipes.iter().map(|recipe| recipe.name.clone()).collect(),
        ingredient_set_count: recipes
            .iter()
            .map(|recipe| recipe.ingredient_sets.len())
            .sum(),
        ingredient_count: recipes
            .iter()
            .map(|recipe| recipe.ingredients().count())
            .sum(),
        instruction_count: recipes.iter().map(|recipe| recipe.instructions.len()).sum(),
        media_count: recipes.iter().map(|recipe| recipe.media.len()).sum(),
        can_import: !recipes.is_empty(),
        ..Default::default()
    };

    preview.categories_to_create = missing_names(
        recipes.iter().flat_map(|recipe| recipe.categories()),
        &known_categories,
    );
    preview.tags_to_create =
        missing_names(recipes.iter().flat_map(|recipe| recipe.tags()), &known_tags);
    preview.ingredient_taxonomies_to_create = missing_names(
        recipes
            .iter()
            .flat_map(|recipe| recipe.ingredients())
            .flat_map(|ingredient| {
                ingredient
                    .master_ingredient
                    .iter()
                    .flat_map(|master| master.taxonomy.iter().map(String::as_str))
            }),
        &known_ingredient_taxonomies,
    );
    preview.master_ingredients_to_create = missing_names(
        recipes
            .iter()
            .flat_map(|recipe| recipe.ingredients())
            .map(|ingredient| {
                ingredient
                    .master_ingredient
                    .as_ref()
                    .and_then(|master| master.name.as_deref())
                    .unwrap_or(&ingredient.name)
            }),
        &known_master,
    );

    collect_units_and_warnings(
        recipes,
        units,
        &known_units,
        &existing_recipes,
        &imported_references,
        &mut preview,
    );
    preview.conflicts = find_conflicts(recipes, &existing_recipes);
    preview.normalized_units.sort();
    preview.normalized_units.dedup();
    preview.unresolved_units.sort();
    preview.unresolved_units.dedup();
    if !preview.unresolved_units.is_empty() {
        preview.warnings.push(format!(
            "Unknown units will remain text-only: {}.",
            preview.unresolved_units.join(", ")
        ));
    }
    preview
}

fn collect_units_and_warnings(
    recipes: &[ImportRecipe],
    mapping: &UnitMapping,
    known_units: &HashSet<String>,
    existing_recipes: &HashMap<String, (i64, String)>,
    imported_references: &HashSet<String>,
    preview: &mut ImportPreview,
) {
    for recipe in recipes {
        if recipe.ingredients().next().is_none() {
            preview
                .warnings
                .push(format!("Recipe '{}' has no ingredients.", recipe.name));
        }
        if recipe.instructions.is_empty() {
            preview
                .warnings
                .push(format!("Recipe '{}' has no instructions.", recipe.name));
        }
        for ingredient in recipe.ingredients() {
            let original = ingredient
                .unit_abbreviation
                .as_deref()
                .unwrap_or(&ingredient.unit)
                .trim();
            let normalized = mapping.normalize(original);
            if unit_key(original) != unit_key(&normalized.abbreviation) {
                preview
                    .normalized_units
                    .push(format!("{original} -> {}", normalized.abbreviation));
            }
            if original.is_empty() || !known_units.contains(&unit_key(&normalized.abbreviation)) {
                preview.unresolved_units.push(if original.is_empty() {
                    "(empty unit)".to_owned()
                } else {
                    original.to_owned()
                });
            }
            if ingredient.is_sub_recipe {
                if let Some(reference) = ingredient.sub_recipe_ref.as_deref() {
                    let key = name_key(reference);
                    if !imported_references.contains(&key) && !existing_recipes.contains_key(&key) {
                        preview.warnings.push(format!(
                            "Sub-recipe reference '{reference}' is unresolved for ingredient '{}'.",
                            ingredient.name
                        ));
                    }
                }
            }
        }
        for media in &recipe.media {
            if !media.media_type.eq_ignore_ascii_case("image") {
                preview.warnings.push(format!(
                    "Recipe '{}' contains unsupported media type '{}'.",
                    recipe.name, media.media_type
                ));
                continue;
            }
            match resolve_media_path(recipe, &media.file) {
                Ok(path) if path.is_file() => {}
                _ => preview.warnings.push(format!(
                    "Media file not found: {} (recipe '{}').",
                    media.file, recipe.name
                )),
            }
        }
    }
}

fn find_conflicts(
    recipes: &[ImportRecipe],
    existing: &HashMap<String, (i64, String)>,
) -> Vec<ImportConflict> {
    let mut seen = HashMap::<String, String>::new();
    let mut reserved = existing.keys().cloned().collect::<HashSet<_>>();
    reserved.extend(recipes.iter().map(|recipe| name_key(&recipe.name)));
    recipes
        .iter()
        .filter_map(|recipe| {
            let key = name_key(&recipe.name);
            let current = existing.get(&key);
            let duplicate = seen.insert(key, recipe.name.clone());
            (current.is_some() || duplicate.is_some()).then(|| ImportConflict {
                conflict_id: format!("recipe:{}:{}", recipe.source_index, name_key(&recipe.name)),
                incoming_name: recipe.name.clone(),
                existing_id: current.map(|(id, _)| *id),
                existing_name: current.map(|(_, name)| name.clone()).or(duplicate).unwrap(),
                suggested_rename: suggest_rename(&recipe.name, &reserved),
            })
        })
        .collect()
}

fn suggest_rename(name: &str, reserved: &HashSet<String>) -> String {
    let base = format!("{name} (imported)");
    if !reserved.contains(&name_key(&base)) {
        return base;
    }
    (2..)
        .map(|index| format!("{name} (imported {index})"))
        .find(|candidate| !reserved.contains(&name_key(candidate)))
        .unwrap()
}

fn missing_names<'a>(names: impl Iterator<Item = &'a str>, known: &HashSet<String>) -> Vec<String> {
    names
        .filter_map(|name| {
            let name = name.trim();
            (!name.is_empty() && !known.contains(&name_key(name))).then(|| name.to_owned())
        })
        .collect::<BTreeSet<_>>()
        .into_iter()
        .collect()
}

fn taxonomy_names(nodes: &[TaxonomyNode]) -> HashSet<String> {
    fn collect(nodes: &[TaxonomyNode], names: &mut HashSet<String>) {
        for node in nodes {
            names.insert(name_key(&node.name));
            collect(&node.children, names);
        }
    }
    let mut names = HashSet::new();
    collect(nodes, &mut names);
    names
}

#[cfg(test)]
mod tests {
    use std::path::Path;

    use shared::{MasterIngredient, MeasurementUnit, RecipeSummary, TaxonomyNode};

    use super::{build_preview, ImportReferences};
    use crate::recipe_import::{parser::load_recipes, unit_mapping::UnitMapping};

    #[test]
    fn previews_checked_in_bundle_with_conflicts_and_normalized_units() {
        let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("../imports/recipes.jsonl");
        let recipes = load_recipes(&path).unwrap();
        let mapping = UnitMapping::load(&path).unwrap();
        let existing = vec![RecipeSummary {
            id: 7,
            name: "Gingerbread".to_owned(),
            ..Default::default()
        }];
        let units = ["pc", "g", "dl", "oz", "tsp", "tbsp", "cup"]
            .into_iter()
            .map(|abbreviation| MeasurementUnit {
                name: abbreviation.to_owned(),
                abbreviation: abbreviation.to_owned(),
                ..Default::default()
            })
            .collect::<Vec<_>>();
        let categories = vec![TaxonomyNode {
            name: "Bread".to_owned(),
            ..Default::default()
        }];
        let masters = vec![MasterIngredient {
            name: "Salt".to_owned(),
            ..Default::default()
        }];

        let preview = build_preview(
            &recipes,
            ImportReferences {
                recipes: &existing,
                units: &units,
                categories: &categories,
                tags: &[],
                ingredient_taxonomies: &[],
                master_ingredients: &masters,
            },
            &mapping,
        );

        assert_eq!(preview.recipe_names.len(), 3);
        assert_eq!(preview.media_count, 8);
        assert_eq!(preview.conflicts.len(), 1);
        assert!(preview.normalized_units.contains(&"stick -> pc".to_owned()));
        assert!(preview.unresolved_units.is_empty());
        assert!(preview
            .warnings
            .iter()
            .all(|warning| !warning.contains("Media file not found")));
        assert!(preview.can_import);
    }
}
