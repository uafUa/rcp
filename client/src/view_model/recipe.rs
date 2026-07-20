use std::collections::BTreeSet;

use shared::RecipeSummary;

#[derive(Clone, Debug)]
pub struct RecipeViewModel {
    pub id: String,
    pub title: String,
    pub category_label: String,
    pub difficulty_label: String,
    pub total_time: String,
    pub servings: String,
    pub photo_id: Option<i64>,
    pub category: Option<String>,
    pub difficulty: Option<String>,
}

pub fn map_recipe(recipe: RecipeSummary) -> RecipeViewModel {
    let category = recipe
        .categories
        .first()
        .map(|item| item.name.clone())
        .or(recipe.category.clone());
    let difficulty = recipe.difficulty.clone();
    let total_time = recipe
        .total_time_minutes
        .map(|minutes| format!("{minutes} min"))
        .unwrap_or_else(|| "Time not set".to_owned());
    let servings = recipe
        .servings
        .map(|count| format!("{count} servings"))
        .unwrap_or_else(|| "Servings not set".to_owned());

    RecipeViewModel {
        id: recipe.id.to_string(),
        title: recipe.name,
        category_label: category
            .clone()
            .unwrap_or_else(|| "Uncategorized".to_owned()),
        difficulty_label: difficulty.clone().unwrap_or_else(|| "Not rated".to_owned()),
        total_time,
        servings,
        photo_id: recipe.primary_photo_id,
        category,
        difficulty,
    }
}

pub fn filter_options(recipes: &[RecipeViewModel]) -> (Vec<String>, Vec<String>) {
    let categories: BTreeSet<_> = recipes
        .iter()
        .filter_map(|item| item.category.clone())
        .collect();
    let difficulties: BTreeSet<_> = recipes
        .iter()
        .filter_map(|item| item.difficulty.clone())
        .collect();

    (
        std::iter::once("All categories".to_owned())
            .chain(categories)
            .collect(),
        std::iter::once("All difficulties".to_owned())
            .chain(difficulties)
            .collect(),
    )
}

#[cfg(test)]
mod tests {
    use super::{filter_options, map_recipe};
    use shared::{RecipeSummary, TaxonomyNode};

    #[test]
    fn taxonomy_category_takes_precedence_over_legacy_category() {
        let recipe = RecipeSummary {
            id: 42,
            name: "Test loaf".to_owned(),
            category: Some("Legacy".to_owned()),
            categories: vec![TaxonomyNode {
                name: "Bread".to_owned(),
                ..Default::default()
            }],
            total_time_minutes: Some(90),
            servings: Some(8),
            ..Default::default()
        };

        let mapped = map_recipe(recipe);

        assert_eq!(mapped.id, "42");
        assert_eq!(mapped.category_label, "Bread");
        assert_eq!(mapped.total_time, "90 min");
        assert_eq!(mapped.servings, "8 servings");
    }

    #[test]
    fn filter_options_are_unique_and_sorted() {
        let first = map_recipe(RecipeSummary {
            name: "A".to_owned(),
            category: Some("Cake".to_owned()),
            difficulty: Some("Intermediate".to_owned()),
            ..Default::default()
        });
        let second = map_recipe(RecipeSummary {
            name: "B".to_owned(),
            category: Some("Bread".to_owned()),
            difficulty: Some("Beginner".to_owned()),
            ..Default::default()
        });
        let duplicate = first.clone();

        let (categories, difficulties) = filter_options(&[first, second, duplicate]);

        assert_eq!(categories, ["All categories", "Bread", "Cake"]);
        assert_eq!(
            difficulties,
            ["All difficulties", "Beginner", "Intermediate"]
        );
    }
}
