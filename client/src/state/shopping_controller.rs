use std::sync::Arc;

use shared::{ConsolidatedIngredient, ShoppingListRecipeItem};
use slint::{ModelRc, VecModel};
use tokio::sync::RwLock;

use crate::{
    api::RecipeFilters, view_model::map_recipe, AppController, ShoppingItemData, ShoppingRecipeData,
};

#[derive(Clone)]
struct ShoppingRecipe {
    id: i64,
    title: String,
    category: String,
    selected: bool,
    quantity: i32,
}

#[derive(Default)]
struct ShoppingData {
    recipes: Vec<ShoppingRecipe>,
    ingredients: Vec<ConsolidatedIngredient>,
}

pub(super) struct ShoppingState {
    data: RwLock<ShoppingData>,
}

impl ShoppingState {
    pub(super) fn new() -> Self {
        Self {
            data: RwLock::new(ShoppingData::default()),
        }
    }
}

impl AppController {
    pub(super) fn load_shopping(self: &Arc<Self>) {
        self.post_shopping_loading();
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            let result = match controller.connected_api().await {
                Ok(api) => api.recipes(RecipeFilters::default()).await,
                Err(error) => Err(error),
            };
            match result {
                Ok(recipes) => {
                    let mut data = controller.shopping.data.write().await;
                    let previous = std::mem::take(&mut data.recipes);
                    data.recipes = recipes
                        .into_iter()
                        .map(map_recipe)
                        .filter_map(|recipe| {
                            let id = recipe.id.parse::<i64>().ok()?;
                            let saved = previous.iter().find(|item| item.id == id);
                            Some(ShoppingRecipe {
                                id,
                                title: recipe.title,
                                category: recipe.category_label,
                                selected: saved.is_some_and(|item| item.selected),
                                quantity: saved.map_or(1, |item| item.quantity),
                            })
                        })
                        .collect();
                    drop(data);
                    controller.post_shopping().await;
                }
                Err(error) => controller.post_shopping_error(&error.to_string()),
            }
        });
    }

    pub(super) fn toggle_shopping_recipe(self: &Arc<Self>, id: String) {
        let Ok(id) = id.parse::<i64>() else { return };
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            if let Some(recipe) = controller
                .shopping
                .data
                .write()
                .await
                .recipes
                .iter_mut()
                .find(|recipe| recipe.id == id)
            {
                recipe.selected = !recipe.selected;
                recipe.quantity = recipe.quantity.max(1);
            }
            controller.post_shopping().await;
        });
    }

    pub(super) fn change_shopping_quantity(self: &Arc<Self>, id: String, delta: i32) {
        let Ok(id) = id.parse::<i64>() else { return };
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            if let Some(recipe) = controller
                .shopping
                .data
                .write()
                .await
                .recipes
                .iter_mut()
                .find(|recipe| recipe.id == id)
            {
                recipe.quantity = (recipe.quantity + delta).max(1);
            }
            controller.post_shopping().await;
        });
    }

    pub(super) fn add_current_detail_to_shopping(self: &Arc<Self>) {
        let Some(ui) = self.ui.upgrade() else { return };
        let detail = ui.get_detail_recipe();
        let Ok(id) = detail.id.as_str().parse::<i64>() else {
            return;
        };
        let title = detail.title.to_string();
        let category = detail.category.to_string();
        ui.set_detail_notice("Added to shopping list".into());

        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            let mut data = controller.shopping.data.write().await;
            if let Some(recipe) = data.recipes.iter_mut().find(|recipe| recipe.id == id) {
                recipe.selected = true;
            } else {
                data.recipes.push(ShoppingRecipe {
                    id,
                    title,
                    category,
                    selected: true,
                    quantity: 1,
                });
            }
        });
    }

    pub(super) fn generate_shopping_list(self: &Arc<Self>) {
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            let recipes = controller
                .shopping
                .data
                .read()
                .await
                .recipes
                .iter()
                .filter(|recipe| recipe.selected)
                .map(|recipe| ShoppingListRecipeItem {
                    recipe_id: recipe.id,
                    target_form_id: None,
                    quantity: recipe.quantity,
                })
                .collect::<Vec<_>>();
            if recipes.is_empty() {
                controller.post_shopping_message("Select at least one recipe.", false, false);
                return;
            }
            controller.post_shopping_message("", false, true);
            let result = match controller.connected_api().await {
                Ok(api) => api.generate_shopping_list(recipes).await,
                Err(error) => Err(error),
            };
            match result {
                Ok(list) => {
                    controller.shopping.data.write().await.ingredients =
                        list.consolidated_ingredients;
                    controller.post_shopping().await;
                }
                Err(error) => controller.post_shopping_message(&error.to_string(), false, false),
            }
        });
    }

    pub(super) fn toggle_shopping_item(self: &Arc<Self>, index: i32) {
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            if let Some(item) = controller
                .shopping
                .data
                .write()
                .await
                .ingredients
                .get_mut(index.max(0) as usize)
            {
                item.is_checked = !item.is_checked;
            }
            controller.post_shopping().await;
        });
    }

    async fn post_shopping(&self) {
        let data = self.shopping.data.read().await;
        let recipes = data
            .recipes
            .iter()
            .map(|item| ShoppingRecipeData {
                id: item.id.to_string().into(),
                title: item.title.clone().into(),
                category: item.category.clone().into(),
                selected: item.selected,
                quantity: item.quantity,
            })
            .collect::<Vec<_>>();
        let items = data
            .ingredients
            .iter()
            .map(|item| ShoppingItemData {
                name: item.name.clone().into(),
                amount: format_amount(item.total_quantity, &item.unit).into(),
                category: item.category.clone().into(),
                sources: item.source_recipes.join(", ").into(),
                checked: item.is_checked,
            })
            .collect::<Vec<_>>();
        drop(data);
        let weak = self.ui.clone();
        let _ = slint::invoke_from_event_loop(move || {
            if let Some(ui) = weak.upgrade() {
                ui.set_shopping_recipes(ModelRc::new(VecModel::from(recipes)));
                ui.set_shopping_items(ModelRc::new(VecModel::from(items)));
                ui.set_shopping_loading(false);
                ui.set_shopping_generating(false);
                ui.set_shopping_error(false);
                ui.set_shopping_message("".into());
            }
        });
    }

    fn post_shopping_loading(&self) {
        if let Some(ui) = self.ui.upgrade() {
            ui.set_shopping_loading(true);
            ui.set_shopping_error(false);
            ui.set_shopping_message("".into());
        }
    }

    fn post_shopping_error(&self, message: &str) {
        self.post_shopping_message(message, true, false);
        if let Some(ui) = self.ui.upgrade() {
            ui.set_shopping_loading(false);
        }
    }

    fn post_shopping_message(&self, message: &str, error: bool, generating: bool) {
        let weak = self.ui.clone();
        let message = message.to_owned();
        let _ = slint::invoke_from_event_loop(move || {
            if let Some(ui) = weak.upgrade() {
                ui.set_shopping_message(message.into());
                ui.set_shopping_error(error);
                ui.set_shopping_generating(generating);
            }
        });
    }
}

fn format_amount(quantity: f64, unit: &str) -> String {
    let quantity = if (quantity.fract()).abs() < 0.001 {
        format!("{quantity:.0}")
    } else {
        format!("{quantity:.2}").trim_end_matches('0').to_owned()
    };
    format!("{quantity} {unit}").trim().to_owned()
}

#[cfg(test)]
mod tests {
    use super::format_amount;

    #[test]
    fn shopping_amounts_do_not_show_unnecessary_zeroes() {
        assert_eq!(format_amount(2.0, "g"), "2 g");
        assert_eq!(format_amount(1.25, "cup"), "1.25 cup");
    }
}
