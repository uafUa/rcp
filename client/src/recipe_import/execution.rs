use std::{collections::HashMap, sync::Arc};

use serde_json::json;
use shared::{
    Ingredient, IngredientSet, Instruction, MasterIngredient, MeasurementUnit,
    OriginalMediaReference, Recipe, RecipeImportData, TaxonomyNode, TaxonomyType,
};

use crate::api::{RecipeApi, RecipeFilters};

use super::{
    parser::{name_key, resolve_media_path, ImportIngredient, ImportRecipe},
    unit_mapping::{unit_key, UnitMapping},
};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum ConflictAction {
    Update,
    Skip,
    Rename,
}

impl ConflictAction {
    pub(crate) fn next(self) -> Self {
        match self {
            Self::Update => Self::Skip,
            Self::Skip => Self::Rename,
            Self::Rename => Self::Update,
        }
    }

    pub(crate) fn label(self) -> &'static str {
        match self {
            Self::Update => "Update",
            Self::Skip => "Skip",
            Self::Rename => "Rename",
        }
    }
}

#[derive(Clone, Debug)]
pub(crate) struct ConflictResolution {
    pub action: ConflictAction,
    pub rename_to: String,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum MediaPolicy {
    Skip,
    Append,
    Replace,
}

impl MediaPolicy {
    pub(crate) fn next(self) -> Self {
        match self {
            Self::Skip => Self::Append,
            Self::Append => Self::Replace,
            Self::Replace => Self::Skip,
        }
    }

    pub(crate) fn label(self) -> &'static str {
        match self {
            Self::Skip => "Skip existing media",
            Self::Append => "Append media",
            Self::Replace => "Replace media",
        }
    }
}

#[derive(Clone, Debug, Default)]
pub(crate) struct ImportExecutionResult {
    pub created: usize,
    pub updated: usize,
    pub skipped: usize,
    pub uploaded_photos: usize,
    pub recipe_ids: Vec<i64>,
    pub warnings: Vec<String>,
}

#[derive(Clone)]
struct ExecutionEntry {
    recipe: ImportRecipe,
    recipe_id: i64,
    final_name: String,
    updated: bool,
}

struct References {
    recipes: HashMap<String, (i64, String)>,
    units: HashMap<String, MeasurementUnit>,
    categories: HashMap<String, TaxonomyNode>,
    tags: HashMap<String, TaxonomyNode>,
    ingredient_taxonomies: HashMap<String, TaxonomyNode>,
    masters: HashMap<String, i64>,
}

pub(crate) async fn execute_import(
    api: Arc<dyn RecipeApi>,
    recipes: Vec<ImportRecipe>,
    mapping: UnitMapping,
    resolutions: HashMap<String, ConflictResolution>,
    media_policy: MediaPolicy,
) -> anyhow::Result<ImportExecutionResult> {
    let mut refs = load_references(&api).await?;
    let mut imported_ids = HashMap::<String, i64>::new();
    let mut entries = Vec::new();
    let mut result = ImportExecutionResult::default();

    for recipe in recipes {
        let conflict_id = format!("recipe:{}:{}", recipe.source_index, name_key(&recipe.name));
        let resolution = resolutions.get(&conflict_id);
        if resolution.is_some_and(|resolution| resolution.action == ConflictAction::Skip) {
            result.skipped += 1;
            continue;
        }
        let final_name = if let Some(resolution) =
            resolution.filter(|item| item.action == ConflictAction::Rename)
        {
            unique_name(&resolution.rename_to, &refs.recipes)
        } else {
            recipe.name.clone()
        };
        let target = if resolution.is_none_or(|item| item.action == ConflictAction::Update) {
            refs.recipes.get(&name_key(&recipe.name)).cloned()
        } else {
            None
        };
        let mut proto = build_recipe(
            &api,
            &recipe,
            &final_name,
            &mapping,
            &mut refs,
            &imported_ids,
            false,
        )
        .await?;
        let (recipe_id, updated) = if let Some((id, _)) = target {
            proto.id = Some(id);
            api.update_recipe(proto).await?;
            result.updated += 1;
            (id, true)
        } else {
            let id = api.create_recipe(proto).await?;
            result.created += 1;
            (id, false)
        };
        for key in recipe.reference_keys() {
            imported_ids.insert(key, recipe_id);
        }
        refs.recipes
            .insert(name_key(&final_name), (recipe_id, final_name.clone()));
        result.recipe_ids.push(recipe_id);
        entries.push(ExecutionEntry {
            recipe,
            recipe_id,
            final_name,
            updated,
        });
    }

    // Recipe IDs only exist after pass one, so linked ingredients are persisted in pass two.
    for entry in &entries {
        let mut proto = build_recipe(
            &api,
            &entry.recipe,
            &entry.final_name,
            &mapping,
            &mut refs,
            &imported_ids,
            true,
        )
        .await?;
        proto.id = Some(entry.recipe_id);
        api.update_recipe(proto).await?;
    }

    for entry in &entries {
        if entry.recipe.media.is_empty() || (entry.updated && media_policy == MediaPolicy::Skip) {
            continue;
        }
        if entry.updated && media_policy == MediaPolicy::Replace {
            match api.recipe(entry.recipe_id).await {
                Ok(detail) => {
                    for photo in detail.photos {
                        if let Err(error) = api.delete_photo(photo.id).await {
                            result.warnings.push(format!(
                                "Could not delete photo {} for '{}': {error}",
                                photo.id, entry.final_name
                            ));
                        }
                    }
                }
                Err(error) => result.warnings.push(format!(
                    "Could not load existing media for '{}': {error}",
                    entry.final_name
                )),
            }
        }
        let mut first_photo = None;
        let mut uploaded_media = Vec::new();
        for (media_index, media) in entry.recipe.media.iter().enumerate() {
            if !media.media_type.eq_ignore_ascii_case("image") {
                continue;
            }
            let path = resolve_media_path(&entry.recipe, &media.file)?;
            if !path.is_file() {
                result
                    .warnings
                    .push(format!("Media file not found: {}", path.display()));
                continue;
            }
            let bytes = tokio::fs::read(&path).await?;
            let filename = path
                .file_name()
                .and_then(|name| name.to_str())
                .unwrap_or("imported-image")
                .to_owned();
            match api
                .upload_photo(entry.recipe_id, filename, bytes, media.description.clone())
                .await
            {
                Ok(photo) => {
                    first_photo.get_or_insert(photo.id);
                    uploaded_media.push((media_index, photo.id));
                    result.uploaded_photos += 1;
                }
                Err(error) => result.warnings.push(format!(
                    "Could not upload '{}' for '{}': {error}",
                    media.file, entry.final_name
                )),
            }
        }
        if !entry.updated || media_policy == MediaPolicy::Replace {
            if let Some(first_photo) = first_photo {
                if let Err(error) = api.set_primary_photo(entry.recipe_id, first_photo).await {
                    result.warnings.push(format!(
                        "Could not set primary photo for '{}': {error}",
                        entry.final_name
                    ));
                }
            }
        }
        if !uploaded_media.is_empty() {
            link_uploaded_media(&api, entry, &uploaded_media, &mut result).await;
        }
    }
    Ok(result)
}

async fn link_uploaded_media(
    api: &Arc<dyn RecipeApi>,
    entry: &ExecutionEntry,
    uploaded_media: &[(usize, i64)],
    result: &mut ImportExecutionResult,
) {
    let updated = async {
        let detail = api.recipe(entry.recipe_id).await?;
        let mut recipe = detail
            .recipe
            .ok_or_else(|| anyhow::anyhow!("server returned recipe details without a recipe"))?;
        let import_data = recipe
            .import_data
            .as_mut()
            .ok_or_else(|| anyhow::anyhow!("server returned no import provenance"))?;

        for &(media_index, photo_id) in uploaded_media {
            let original_media = import_data
                .original_media
                .get_mut(media_index)
                .ok_or_else(|| anyhow::anyhow!("original-media index {media_index} is missing"))?;
            original_media.imported_photo_id = Some(photo_id);
        }
        api.update_recipe(recipe).await
    }
    .await;

    if let Err(error) = updated {
        result.warnings.push(format!(
            "Could not link uploaded photos to original media for '{}': {error}",
            entry.final_name
        ));
    }
}

async fn load_references(api: &Arc<dyn RecipeApi>) -> anyhow::Result<References> {
    let (recipes, units, categories, tags, ingredient_taxonomies, masters) = tokio::try_join!(
        api.recipes(RecipeFilters::default()),
        api.measurement_units(),
        api.taxonomies(TaxonomyType::Category),
        api.taxonomies(TaxonomyType::Tag),
        api.taxonomies(TaxonomyType::Ingredient),
        api.master_ingredients(),
    )?;
    Ok(References {
        recipes: recipes
            .into_iter()
            .map(|item| (name_key(&item.name), (item.id, item.name)))
            .collect(),
        units: units
            .into_iter()
            .flat_map(|unit| {
                [
                    (unit_key(&unit.name), unit.clone()),
                    (unit_key(&unit.abbreviation), unit),
                ]
            })
            .collect(),
        categories: taxonomy_map(categories),
        tags: taxonomy_map(tags),
        ingredient_taxonomies: taxonomy_map(ingredient_taxonomies),
        masters: masters
            .into_iter()
            .filter_map(|item| item.id.map(|id| (name_key(&item.name), id)))
            .collect(),
    })
}

async fn build_recipe(
    api: &Arc<dyn RecipeApi>,
    source: &ImportRecipe,
    final_name: &str,
    mapping: &UnitMapping,
    refs: &mut References,
    imported_ids: &HashMap<String, i64>,
    resolve_subrecipes: bool,
) -> anyhow::Result<Recipe> {
    let categories = ensure_taxonomies(
        api,
        source.categories(),
        TaxonomyType::Category,
        &mut refs.categories,
    )
    .await?;
    let tags = ensure_taxonomies(api, source.tags(), TaxonomyType::Tag, &mut refs.tags).await?;
    let mut ingredient_sets = Vec::new();
    for set in &source.ingredient_sets {
        let mut ingredients = Vec::new();
        for ingredient in &set.ingredients {
            let master_id = ensure_master(api, ingredient, refs).await?;
            let original_unit = ingredient
                .unit_abbreviation
                .as_deref()
                .unwrap_or(&ingredient.unit);
            let normalized = mapping.normalize(original_unit);
            let unit = refs.units.get(&unit_key(&normalized.abbreviation));
            let subrecipe = resolve_subrecipes
                .then(|| resolve_subrecipe(ingredient, refs, imported_ids))
                .flatten();
            ingredients.push(Ingredient {
                master_ingredient_id: master_id,
                name: ingredient.name.clone(),
                quantity: ingredient.quantity * normalized.multiplier,
                unit: unit
                    .map(|unit| unit.abbreviation.clone())
                    .unwrap_or(normalized.abbreviation),
                notes: ingredient.notes.clone(),
                is_sub_recipe: ingredient.is_sub_recipe.then_some(true),
                sub_recipe_id: subrecipe.as_ref().map(|(id, _)| *id),
                unit_id: unit.and_then(|unit| unit.id),
                sub_recipe_name: subrecipe
                    .map(|(_, name)| name)
                    .or_else(|| ingredient.sub_recipe_name.clone())
                    .or_else(|| ingredient.sub_recipe_ref.clone()),
                sub_recipe_servings: ingredient.sub_recipe_servings,
                ..Default::default()
            });
        }
        ingredient_sets.push(IngredientSet {
            name: set.name.clone(),
            ingredients,
            ..Default::default()
        });
    }
    let instructions = source
        .instructions
        .iter()
        .enumerate()
        .map(|(index, item)| Instruction {
            step_number: item.step_number.unwrap_or(index as i32 + 1),
            description: item.description.clone(),
            duration_minutes: item.duration_minutes,
            ..Default::default()
        })
        .collect();
    Ok(Recipe {
        name: final_name.to_owned(),
        description: source.description.clone(),
        prep_time_minutes: source.prep_time_minutes,
        bake_time_minutes: source.bake_time_minutes,
        bake_temperature: source.bake_temperature,
        servings: source.servings,
        category: source
            .category_legacy
            .clone()
            .or_else(|| source.categories().first().map(|value| (*value).to_owned())),
        difficulty: source.difficulty.clone(),
        tags: if source.tags_legacy.is_empty() {
            source.tags().into_iter().map(str::to_owned).collect()
        } else {
            source.tags_legacy.clone()
        },
        yield_description: source.yield_description.clone(),
        ingredient_sets,
        instructions,
        categories,
        taxonomy_tags: tags,
        import_data: Some(build_import_data(source)),
        ..Default::default()
    })
}

async fn ensure_taxonomies(
    api: &Arc<dyn RecipeApi>,
    names: Vec<&str>,
    taxonomy_type: TaxonomyType,
    cache: &mut HashMap<String, TaxonomyNode>,
) -> anyhow::Result<Vec<TaxonomyNode>> {
    let mut output = Vec::new();
    for name in names {
        let key = name_key(name);
        let node = if let Some(node) = cache.get(&key) {
            node.clone()
        } else {
            let trimmed = name.trim().to_owned();
            let id = api
                .create_taxonomy(TaxonomyNode {
                    taxonomy_type: taxonomy_type as i32,
                    name: trimmed.clone(),
                    ..Default::default()
                })
                .await?;
            let node = TaxonomyNode {
                id: Some(id),
                taxonomy_type: taxonomy_type as i32,
                name: trimmed,
                ..Default::default()
            };
            cache.insert(key, node.clone());
            node
        };
        output.push(TaxonomyNode {
            children: Vec::new(),
            ..node
        });
    }
    Ok(output)
}

async fn ensure_master(
    api: &Arc<dyn RecipeApi>,
    ingredient: &ImportIngredient,
    refs: &mut References,
) -> anyhow::Result<Option<i64>> {
    let master_name = ingredient
        .master_ingredient
        .as_ref()
        .and_then(|master| master.name.as_deref())
        .unwrap_or(&ingredient.name)
        .trim();
    if master_name.is_empty() {
        return Ok(None);
    }
    let key = name_key(master_name);
    if let Some(id) = refs.masters.get(&key) {
        return Ok(Some(*id));
    }
    let master = ingredient.master_ingredient.as_ref();
    let taxonomy_names = master
        .map(|master| master.taxonomy.iter().map(String::as_str).collect())
        .unwrap_or_default();
    let taxonomies = ensure_taxonomies(
        api,
        taxonomy_names,
        TaxonomyType::Ingredient,
        &mut refs.ingredient_taxonomies,
    )
    .await?;
    let category = master
        .and_then(|master| master.legacy_category.clone())
        .or_else(|| taxonomies.first().map(|item| item.name.clone()));
    let id = api
        .create_master_ingredient(MasterIngredient {
            name: master_name.to_owned(),
            category,
            ingredient_taxonomies: taxonomies,
            ..Default::default()
        })
        .await?;
    refs.masters.insert(key, id);
    Ok(Some(id))
}

fn resolve_subrecipe(
    ingredient: &ImportIngredient,
    refs: &References,
    imported: &HashMap<String, i64>,
) -> Option<(i64, String)> {
    [
        ingredient.sub_recipe_ref.as_deref(),
        ingredient.sub_recipe_name.as_deref(),
        Some(&ingredient.name),
    ]
    .into_iter()
    .flatten()
    .find_map(|candidate| {
        let key = name_key(candidate);
        imported
            .get(&key)
            .map(|id| {
                (
                    *id,
                    refs.recipes
                        .get(&key)
                        .map(|(_, name)| name.clone())
                        .unwrap_or_else(|| candidate.to_owned()),
                )
            })
            .or_else(|| refs.recipes.get(&key).cloned())
    })
}

fn build_import_data(source: &ImportRecipe) -> RecipeImportData {
    let sources = source
        .sources
        .iter()
        .map(|item| {
            json!({
                "type": item.source_type, "file": item.file, "url": item.url, "title": item.title
            })
        })
        .collect::<Vec<_>>();
    let media = source
        .media
        .iter()
        .map(|item| {
            json!({
                "type": item.media_type, "file": item.file, "description": item.description
            })
        })
        .collect::<Vec<_>>();
    RecipeImportData {
        metadata_json: Some(
            json!({
                "schema": "unified-json-import-v1", "import_file": source.source_label,
                "sources": sources, "media": media, "reference_keys": source.reference_keys(),
            })
            .to_string(),
        ),
        original_media: source
            .media
            .iter()
            .map(|item| OriginalMediaReference {
                media_type: item.media_type.clone(),
                source_path: Some(item.file.clone()),
                description: item.description.clone(),
                ..Default::default()
            })
            .collect(),
    }
}

fn taxonomy_map(nodes: Vec<TaxonomyNode>) -> HashMap<String, TaxonomyNode> {
    fn collect(node: TaxonomyNode, output: &mut HashMap<String, TaxonomyNode>) {
        for child in node.children.clone() {
            collect(child, output);
        }
        output.insert(name_key(&node.name), node);
    }
    let mut output = HashMap::new();
    for node in nodes {
        collect(node, &mut output);
    }
    output
}

fn unique_name(requested: &str, recipes: &HashMap<String, (i64, String)>) -> String {
    let base = if requested.trim().is_empty() {
        "Imported recipe"
    } else {
        requested.trim()
    };
    if !recipes.contains_key(&name_key(base)) {
        return base.to_owned();
    }
    (1..)
        .map(|index| format!("{base} ({index})"))
        .find(|name| !recipes.contains_key(&name_key(name)))
        .unwrap()
}

#[cfg(test)]
mod tests {
    use std::{collections::HashMap, path::Path, sync::Arc};

    use crate::{
        api::{GrpcRecipeApi, RecipeApi, RecipeFilters},
        config::ClientConfig,
    };

    use super::super::{parser::load_recipes, unit_mapping::UnitMapping};
    use super::{execute_import, unique_name, ConflictAction, ConflictResolution, MediaPolicy};

    #[test]
    fn rename_is_unique_against_existing_recipes() {
        let recipes = HashMap::from([("bread".to_owned(), (1, "Bread".to_owned()))]);
        assert_eq!(unique_name("Bread", &recipes), "Bread (1)");
        assert_eq!(unique_name("Cake", &recipes), "Cake");
    }

    #[tokio::test]
    #[ignore = "requires a disposable RECIPE_IMPORT_TEST_SERVER"]
    async fn live_disposable_import_covers_conflicts_media_and_provenance() {
        let endpoint = std::env::var("RECIPE_IMPORT_TEST_SERVER")
            .expect("RECIPE_IMPORT_TEST_SERVER must point to a disposable server");
        let api: Arc<dyn RecipeApi> = Arc::new(
            GrpcRecipeApi::connect(&ClientConfig::for_server(endpoint).unwrap())
                .await
                .unwrap(),
        );
        let path =
            Path::new(env!("CARGO_MANIFEST_DIR")).join("../imports/recipes/gingerbread.json");
        let recipes = load_recipes(&path).unwrap();
        let mapping = UnitMapping::load(&path).unwrap();
        let conflict_id = format!("recipe:0:{}", super::name_key("Gingerbread"));
        let existing = api
            .recipes(RecipeFilters::default())
            .await
            .unwrap()
            .into_iter()
            .find(|recipe| recipe.name == "Gingerbread");
        let gingerbread_id = if let Some(existing) = existing {
            existing.id
        } else {
            let result = execute_import(
                Arc::clone(&api),
                recipes.clone(),
                mapping.clone(),
                HashMap::new(),
                MediaPolicy::Append,
            )
            .await
            .unwrap();
            assert_eq!(result.created, 1);
            result.recipe_ids[0]
        };
        let initial_photo_count = api.recipe(gingerbread_id).await.unwrap().photos.len();

        let skipped = execute_import(
            Arc::clone(&api),
            recipes.clone(),
            mapping.clone(),
            HashMap::from([(
                conflict_id.clone(),
                ConflictResolution {
                    action: ConflictAction::Skip,
                    rename_to: String::new(),
                },
            )]),
            MediaPolicy::Append,
        )
        .await
        .unwrap();
        assert_eq!(skipped.skipped, 1);
        assert_eq!(skipped.uploaded_photos, 0);
        assert_eq!(
            api.recipe(gingerbread_id).await.unwrap().photos.len(),
            initial_photo_count
        );

        let updated_without_media = execute_import(
            Arc::clone(&api),
            recipes.clone(),
            mapping.clone(),
            HashMap::from([(
                conflict_id.clone(),
                ConflictResolution {
                    action: ConflictAction::Update,
                    rename_to: String::new(),
                },
            )]),
            MediaPolicy::Skip,
        )
        .await
        .unwrap();
        assert_eq!(updated_without_media.updated, 1);
        assert_eq!(updated_without_media.uploaded_photos, 0);
        assert_eq!(
            api.recipe(gingerbread_id).await.unwrap().photos.len(),
            initial_photo_count
        );

        let replaced = execute_import(
            Arc::clone(&api),
            recipes.clone(),
            mapping.clone(),
            HashMap::from([(
                conflict_id.clone(),
                ConflictResolution {
                    action: ConflictAction::Update,
                    rename_to: String::new(),
                },
            )]),
            MediaPolicy::Replace,
        )
        .await
        .unwrap();
        assert_eq!(replaced.updated, 1);
        assert_eq!(replaced.uploaded_photos, 2);
        assert_eq!(api.recipe(gingerbread_id).await.unwrap().photos.len(), 2);

        let appended = execute_import(
            Arc::clone(&api),
            recipes.clone(),
            mapping.clone(),
            HashMap::from([(
                conflict_id.clone(),
                ConflictResolution {
                    action: ConflictAction::Update,
                    rename_to: String::new(),
                },
            )]),
            MediaPolicy::Append,
        )
        .await
        .unwrap();
        assert_eq!(appended.updated, 1);
        assert_eq!(appended.uploaded_photos, 2);
        assert_eq!(api.recipe(gingerbread_id).await.unwrap().photos.len(), 4);

        // Leave the existing recipe in a normalized state for deterministic
        // provenance assertions and for repeated disposable-server test runs.
        let normalized = execute_import(
            Arc::clone(&api),
            recipes.clone(),
            mapping.clone(),
            HashMap::from([(
                conflict_id.clone(),
                ConflictResolution {
                    action: ConflictAction::Update,
                    rename_to: String::new(),
                },
            )]),
            MediaPolicy::Replace,
        )
        .await
        .unwrap();
        assert_eq!(normalized.uploaded_photos, 2);
        assert_recipe_media_is_linked(&api, gingerbread_id).await;

        let rename_to = format!(
            "_native_import_test_gingerbread_{}_{}",
            std::process::id(),
            std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .unwrap()
                .as_millis()
        );
        let renamed = execute_import(
            Arc::clone(&api),
            recipes,
            mapping,
            HashMap::from([(
                conflict_id,
                ConflictResolution {
                    action: ConflictAction::Rename,
                    rename_to,
                },
            )]),
            MediaPolicy::Append,
        )
        .await
        .unwrap();

        assert_eq!(renamed.created, 1);
        assert_eq!(renamed.uploaded_photos, 2);
        assert_recipe_media_is_linked(&api, renamed.recipe_ids[0]).await;
    }

    async fn assert_recipe_media_is_linked(api: &Arc<dyn RecipeApi>, recipe_id: i64) {
        let detail = api.recipe(recipe_id).await.unwrap();
        assert_eq!(detail.photos.len(), 2);
        let photo_ids = detail
            .photos
            .iter()
            .map(|photo| photo.id)
            .collect::<std::collections::HashSet<_>>();
        let import_data = detail.recipe.unwrap().import_data.unwrap();
        assert!(import_data.metadata_json.unwrap().contains("sources"));
        assert_eq!(import_data.original_media.len(), 2);
        assert!(
            import_data.original_media.iter().all(|media| media
                .imported_photo_id
                .is_some_and(|id| photo_ids.contains(&id))),
            "each imported image should link to one of its recipe's uploaded photos"
        );
    }
}
