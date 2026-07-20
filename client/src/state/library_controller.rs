use std::sync::Arc;

use shared::{BakingForm, MasterIngredient, MeasurementUnit, TaxonomyNode, TaxonomyType};
use slint::{ModelRc, VecModel};
use tokio::sync::RwLock;

use crate::{
    view_model::{flatten_taxonomies, map_forms, map_ingredients, map_units},
    AppController, LibraryItemData,
};

#[derive(Default)]
struct LibraryData {
    ingredients: Vec<MasterIngredient>,
    forms: Vec<BakingForm>,
    units: Vec<MeasurementUnit>,
    taxonomies: Vec<TaxonomyNode>,
}

pub(super) struct LibraryState {
    data: RwLock<LibraryData>,
}

impl LibraryState {
    pub(super) fn new() -> Self {
        Self {
            data: RwLock::new(LibraryData::default()),
        }
    }
}

impl AppController {
    pub(super) fn navigate_library(self: &Arc<Self>, page: String) {
        if page == "recipes" {
            return;
        }
        if page == "import" {
            return;
        }
        if page == "shopping" {
            self.load_shopping();
            return;
        }
        if page == "taxonomy" {
            self.load_taxonomy("Category".to_owned());
            return;
        }
        self.post_library_loading(&page);
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            let api = match controller.connected_api().await {
                Ok(api) => api,
                Err(error) => {
                    controller.post_library_error(&error.to_string());
                    return;
                }
            };
            let result = match page.as_str() {
                "ingredients" => api
                    .master_ingredients()
                    .await
                    .map(|items| (items, Vec::new(), Vec::new(), Vec::new())),
                "forms" => api
                    .baking_forms()
                    .await
                    .map(|items| (Vec::new(), items, Vec::new(), Vec::new())),
                "units" => api
                    .measurement_units()
                    .await
                    .map(|items| (Vec::new(), Vec::new(), items, Vec::new())),
                _ => return,
            };
            match result {
                Ok((ingredients, forms, units, taxonomies)) => {
                    let mut data = controller.library.data.write().await;
                    if !ingredients.is_empty() {
                        data.ingredients = ingredients;
                    }
                    if !forms.is_empty() {
                        data.forms = forms;
                    }
                    if !units.is_empty() {
                        data.units = units;
                    }
                    if page == "taxonomy" {
                        data.taxonomies = taxonomies;
                    }
                    drop(data);
                    controller
                        .post_filtered_library(&page, "", default_secondary(&page))
                        .await;
                }
                Err(error) => controller.post_library_error(&error.to_string()),
            }
        });
    }

    pub(super) fn filter_library(self: &Arc<Self>, page: String, query: String, secondary: String) {
        if page == "taxonomy" {
            let controller = Arc::clone(self);
            self.runtime.spawn(async move {
                let taxonomy_type = taxonomy_type(&secondary);
                match controller.connected_api().await {
                    Ok(api) => match api.taxonomies(taxonomy_type).await {
                        Ok(items) => {
                            controller.library.data.write().await.taxonomies = items;
                            controller
                                .post_filtered_library(&page, "", &secondary)
                                .await;
                        }
                        Err(error) => controller.post_library_error(&error.to_string()),
                    },
                    Err(error) => controller.post_library_error(&error.to_string()),
                }
            });
            return;
        }
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            controller
                .post_filtered_library(&page, &query, &secondary)
                .await;
        });
    }

    async fn post_filtered_library(&self, page: &str, query: &str, secondary: &str) {
        let data = self.library.data.read().await;
        let query = query.to_ascii_lowercase();
        let items = match page {
            "ingredients" => map_ingredients(data.ingredients.clone())
                .into_iter()
                .filter(|item| {
                    matches_text(&query, &[&item.name, &item.category, &item.taxonomies])
                })
                .map(|item| LibraryItemData {
                    title: item.name.into(),
                    subtitle: item.category.into(),
                    detail: item.details.into(),
                    extra: item.substitutions.into(),
                    badge: item.taxonomies.into(),
                    depth: 0,
                })
                .collect(),
            "forms" => map_forms(data.forms.clone())
                .into_iter()
                .filter(|item| {
                    matches_text(&query, &[&item.name, &item.shape])
                        && (secondary == "All shapes" || item.shape.eq_ignore_ascii_case(secondary))
                })
                .map(|item| LibraryItemData {
                    title: item.name.into(),
                    subtitle: item.shape.into(),
                    detail: item.dimensions.into(),
                    extra: item.volume.into(),
                    badge: if item.standard {
                        "Standard".into()
                    } else {
                        "".into()
                    },
                    depth: 0,
                })
                .collect(),
            "units" => map_units(data.units.clone())
                .into_iter()
                .filter(|item| {
                    matches_text(&query, &[&item.name, &item.abbreviation])
                        && (secondary == "All entities" || item.entity == secondary)
                })
                .map(|item| LibraryItemData {
                    title: item.name.into(),
                    subtitle: item.entity.into(),
                    detail: format!("1 {} = {} base units", item.abbreviation, item.factor).into(),
                    extra: "".into(),
                    badge: if item.base {
                        "Base".into()
                    } else {
                        item.abbreviation.into()
                    },
                    depth: 0,
                })
                .collect(),
            "taxonomy" => flatten_taxonomies(&data.taxonomies)
                .into_iter()
                .map(|item| LibraryItemData {
                    title: item.name.into(),
                    subtitle: item.path.into(),
                    detail: "".into(),
                    extra: "".into(),
                    badge: item.count.into(),
                    depth: item.depth,
                })
                .collect(),
            _ => Vec::new(),
        };
        drop(data);
        let weak = self.ui.clone();
        let page = page.to_owned();
        let secondary = secondary.to_owned();
        let _ = slint::invoke_from_event_loop(move || {
            if let Some(ui) = weak.upgrade() {
                ui.set_library_items(ModelRc::new(VecModel::from(items)));
                ui.set_library_heading(heading(&page).into());
                ui.set_library_secondary_options(ModelRc::new(VecModel::from(
                    options(&page)
                        .into_iter()
                        .map(Into::into)
                        .collect::<Vec<_>>(),
                )));
                ui.set_library_secondary_value(secondary.into());
                ui.set_library_is_loading(false);
                ui.set_library_has_error(false);
            }
        });
    }

    fn post_library_loading(&self, page: &str) {
        if let Some(ui) = self.ui.upgrade() {
            ui.set_library_heading(heading(page).into());
            ui.set_library_is_loading(true);
            ui.set_library_has_error(false);
        }
    }

    fn post_library_error(&self, message: &str) {
        if let Some(ui) = self.ui.upgrade() {
            ui.set_library_is_loading(false);
            ui.set_library_has_error(true);
            ui.set_library_error_message(message.into());
        }
    }
}

fn matches_text(query: &str, values: &[&str]) -> bool {
    query.is_empty()
        || values
            .iter()
            .any(|value| value.to_ascii_lowercase().contains(query))
}

fn heading(page: &str) -> &'static str {
    match page {
        "ingredients" => "Ingredients",
        "forms" => "Baking Forms",
        "units" => "Measurement Units",
        "taxonomy" => "Taxonomy",
        _ => "Library",
    }
}

fn options(page: &str) -> Vec<String> {
    match page {
        "forms" => vec![
            "All shapes",
            "Round",
            "Rectangular",
            "Square",
            "Bundt",
            "Loaf",
        ],
        "units" => vec![
            "All entities",
            "Weight",
            "Volume",
            "Count",
            "Length",
            "Temperature",
        ],
        "taxonomy" => vec!["Category", "Ingredient", "Tag"],
        _ => vec!["All"],
    }
    .into_iter()
    .map(str::to_owned)
    .collect()
}

fn default_secondary(page: &str) -> &'static str {
    match page {
        "forms" => "All shapes",
        "units" => "All entities",
        "taxonomy" => "Category",
        _ => "All",
    }
}

fn taxonomy_type(value: &str) -> TaxonomyType {
    match value {
        "Ingredient" => TaxonomyType::Ingredient,
        "Tag" => TaxonomyType::Tag,
        _ => TaxonomyType::Category,
    }
}
