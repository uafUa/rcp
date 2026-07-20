use shared::{BakingForm, IngredientSet, Recipe, RecipeWithDetails, ScaledRecipe};

#[derive(Clone, Debug, PartialEq)]
pub struct DetailIngredientViewModel {
    pub section: String,
    pub show_section: bool,
    pub name: String,
    pub quantity: String,
    pub original_quantity: String,
    pub unit: String,
    pub notes: String,
    pub is_scaled: bool,
    pub is_sub_recipe: bool,
    pub sub_recipe_id: Option<i64>,
    pub sub_recipe_name: String,
    pub sub_recipe_preview: String,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct DetailInstructionViewModel {
    pub step: i32,
    pub description: String,
    pub duration: String,
}

#[derive(Clone, Debug, PartialEq)]
pub struct RecipeDetailViewModel {
    pub id: i64,
    pub title: String,
    pub description: String,
    pub category: String,
    pub difficulty: String,
    pub tags: String,
    pub total_time: String,
    pub servings: String,
    pub yield_description: String,
    pub temperature: String,
    pub ingredients: Vec<DetailIngredientViewModel>,
    pub instructions: Vec<DetailInstructionViewModel>,
    pub primary_photo_id: Option<i64>,
    pub original_form_id: Option<i64>,
}

#[derive(Clone, Debug, PartialEq)]
pub struct ScaledDetailViewModel {
    pub ingredients: Vec<DetailIngredientViewModel>,
    pub factor: String,
    pub adjustment: String,
    pub warnings: String,
}

pub fn map_recipe_detail(details: RecipeWithDetails) -> anyhow::Result<RecipeDetailViewModel> {
    let recipe = details
        .recipe
        .ok_or_else(|| anyhow::anyhow!("recipe-detail response did not contain a recipe"))?;
    let primary_photo_id = recipe.primary_photo_id.or_else(|| {
        details
            .photos
            .iter()
            .find(|photo| photo.is_primary)
            .map(|photo| photo.id)
    });
    let original_form = details.original_form;

    Ok(map_recipe(recipe, primary_photo_id, original_form))
}

pub fn map_scaled_detail(scaled: ScaledRecipe) -> ScaledDetailViewModel {
    let original_ingredients = scaled
        .original_recipe
        .as_ref()
        .map(|recipe| flatten_ingredients(&recipe.ingredient_sets, false))
        .unwrap_or_default();
    let mut ingredients = flatten_ingredients(&scaled.scaled_ingredient_sets, true);
    for (ingredient, original) in ingredients.iter_mut().zip(original_ingredients) {
        ingredient.original_quantity = original.quantity;
    }
    let adjustment = scaled
        .baking_adjustments
        .map(|adjustments| {
            let mut values = Vec::new();
            if let Some(minutes) = adjustments.adjusted_bake_time_minutes {
                values.push(format!("Bake about {minutes} min"));
            }
            if let Some(temperature) = adjustments.adjusted_temperature {
                values.push(format!("{temperature} C"));
            }
            values.extend(adjustments.notes);
            values.join(" / ")
        })
        .unwrap_or_default();

    ScaledDetailViewModel {
        ingredients,
        factor: format!("{:.2}x", scaled.scaling_factor),
        adjustment,
        warnings: scaled.warnings.join("\n"),
    }
}

pub fn form_label(form: &BakingForm) -> String {
    format!("{} ({:.0} ml)", form.name, form.volume_ml)
}

fn map_recipe(
    recipe: Recipe,
    primary_photo_id: Option<i64>,
    original_form: Option<BakingForm>,
) -> RecipeDetailViewModel {
    let category = recipe
        .categories
        .first()
        .map(|category| {
            category
                .full_path
                .clone()
                .unwrap_or_else(|| category.name.clone())
        })
        .or(recipe.category.clone())
        .unwrap_or_else(|| "Uncategorized".to_owned());
    let tags = if recipe.taxonomy_tags.is_empty() {
        recipe.tags.join(" / ")
    } else {
        recipe
            .taxonomy_tags
            .iter()
            .map(|tag| tag.name.as_str())
            .collect::<Vec<_>>()
            .join(" / ")
    };
    let total_minutes =
        recipe.prep_time_minutes.unwrap_or(0) + recipe.bake_time_minutes.unwrap_or(0);
    let original_form_id = recipe
        .original_form_id
        .or_else(|| original_form.as_ref().and_then(|form| form.id));
    let mut instructions = recipe
        .instructions
        .into_iter()
        .map(|instruction| DetailInstructionViewModel {
            step: instruction.step_number,
            description: instruction.description,
            duration: instruction
                .duration_minutes
                .map(|minutes| format!("{minutes} min"))
                .unwrap_or_default(),
        })
        .collect::<Vec<_>>();
    instructions.sort_by_key(|instruction| instruction.step);

    RecipeDetailViewModel {
        id: recipe.id.unwrap_or_default(),
        title: recipe.name,
        description: recipe.description.unwrap_or_default(),
        category,
        difficulty: recipe.difficulty.unwrap_or_else(|| "Not rated".to_owned()),
        tags,
        total_time: if total_minutes > 0 {
            format!("{total_minutes} min")
        } else {
            "Time not set".to_owned()
        },
        servings: recipe
            .servings
            .map(|servings| format!("{servings} servings"))
            .unwrap_or_else(|| "Servings not set".to_owned()),
        yield_description: recipe.yield_description.unwrap_or_default(),
        temperature: recipe
            .bake_temperature
            .map(|temperature| format!("{temperature} C"))
            .unwrap_or_default(),
        ingredients: flatten_ingredients(&recipe.ingredient_sets, false),
        instructions,
        primary_photo_id,
        original_form_id,
    }
}

fn flatten_ingredients(
    ingredient_sets: &[IngredientSet],
    is_scaled: bool,
) -> Vec<DetailIngredientViewModel> {
    ingredient_sets
        .iter()
        .flat_map(|set| {
            let section = set.name.clone().unwrap_or_else(|| "Main".to_owned());
            set.ingredients
                .iter()
                .enumerate()
                .map(move |(index, ingredient)| DetailIngredientViewModel {
                    section: section.clone(),
                    show_section: index == 0,
                    name: ingredient.name.clone(),
                    quantity: format_quantity(ingredient.quantity),
                    original_quantity: format_quantity(ingredient.quantity),
                    unit: ingredient.unit.clone(),
                    notes: ingredient.notes.clone().unwrap_or_default(),
                    is_scaled,
                    is_sub_recipe: ingredient.is_sub_recipe.unwrap_or(false),
                    sub_recipe_id: ingredient.sub_recipe_id,
                    sub_recipe_name: ingredient
                        .sub_recipe_name
                        .clone()
                        .unwrap_or_else(|| ingredient.name.clone()),
                    sub_recipe_preview: String::new(),
                })
        })
        .collect()
}

fn format_quantity(quantity: f64) -> String {
    if (quantity - quantity.round()).abs() < 0.000_001 {
        format!("{quantity:.0}")
    } else if quantity.abs() < 10.0 {
        format!("{quantity:.2}")
            .trim_end_matches('0')
            .trim_end_matches('.')
            .to_owned()
    } else {
        format!("{quantity:.1}")
    }
}

#[cfg(test)]
mod tests {
    use super::{map_recipe_detail, map_scaled_detail};
    use shared::{
        BakingAdjustments, Ingredient, IngredientSet, Recipe, RecipeWithDetails, ScaledRecipe,
        TaxonomyNode,
    };

    #[test]
    fn detail_mapping_preserves_sections_and_sub_recipe_links() {
        let details = RecipeWithDetails {
            recipe: Some(Recipe {
                id: Some(10),
                name: "Fruit tart".to_owned(),
                categories: vec![TaxonomyNode {
                    name: "Tart".to_owned(),
                    full_path: Some("Pastry / Tart".to_owned()),
                    ..Default::default()
                }],
                ingredient_sets: vec![IngredientSet {
                    name: Some("Filling".to_owned()),
                    ingredients: vec![Ingredient {
                        name: "Pastry cream".to_owned(),
                        quantity: 1.0,
                        unit: "batch".to_owned(),
                        is_sub_recipe: Some(true),
                        sub_recipe_id: Some(3),
                        sub_recipe_name: Some("Pastry Cream".to_owned()),
                        ..Default::default()
                    }],
                    ..Default::default()
                }],
                ..Default::default()
            }),
            ..Default::default()
        };

        let mapped = map_recipe_detail(details).unwrap();

        assert_eq!(mapped.category, "Pastry / Tart");
        assert_eq!(mapped.ingredients[0].section, "Filling");
        assert!(mapped.ingredients[0].show_section);
        assert_eq!(mapped.ingredients[0].sub_recipe_id, Some(3));
    }

    #[test]
    fn scaled_mapping_includes_adjustments_and_warnings() {
        let scaled = ScaledRecipe {
            scaling_factor: 1.5,
            baking_adjustments: Some(BakingAdjustments {
                adjusted_bake_time_minutes: Some(42),
                adjusted_temperature: Some(180),
                notes: vec!["Check early".to_owned()],
            }),
            warnings: vec!["Large form".to_owned()],
            ..Default::default()
        };

        let mapped = map_scaled_detail(scaled);

        assert_eq!(mapped.factor, "1.50x");
        assert!(mapped.adjustment.contains("42 min"));
        assert_eq!(mapped.warnings, "Large form");
    }
}
