use std::{collections::HashMap, path::PathBuf, sync::Arc};

use shared::TaxonomyType;
use slint::{ModelRc, VecModel};
use tokio::sync::RwLock;

use crate::{
    api::RecipeFilters,
    platform::pick_import_file,
    recipe_import::{
        build_preview, execute_import, load_import, ConflictAction, ConflictResolution,
        ImportPreview, ImportReferences, MediaPolicy, PreparedImport,
    },
    AppController, ImportConflictData,
};

struct LoadedImport {
    prepared: PreparedImport,
    preview: ImportPreview,
    decisions: HashMap<String, ConflictResolution>,
    media_policy: MediaPolicy,
}

pub(super) struct ImportState {
    loaded: RwLock<Option<LoadedImport>>,
}

impl ImportState {
    pub(super) fn new() -> Self {
        Self {
            loaded: RwLock::new(None),
        }
    }
}

impl AppController {
    pub(super) fn choose_import_file(self: &Arc<Self>) {
        #[cfg(target_os = "android")]
        {
            if let Err(error) = pick_import_file() {
                self.post_import_error(&error.to_string());
            }
            return;
        }

        #[cfg(not(target_os = "android"))]
        {
            let controller = Arc::clone(self);
            self.runtime.spawn(async move {
                match tokio::task::spawn_blocking(pick_import_file).await {
                    Ok(selection) => controller
                        .handle_import_file_selection(selection.map_err(|error| error.to_string())),
                    Err(error) => {
                        controller.post_import_error(&format!("Import file picker failed: {error}"))
                    }
                }
            });
        }
    }

    pub(crate) fn handle_import_file_selection(
        self: &Arc<Self>,
        selection: Result<Option<PathBuf>, String>,
    ) {
        match selection {
            Ok(Some(path)) => {
                let display_path = path.to_string_lossy().into_owned();
                let weak = self.ui.clone();
                let preview_path = display_path.clone();
                let _ = slint::invoke_from_event_loop(move || {
                    if let Some(ui) = weak.upgrade() {
                        ui.set_import_file_path(display_path.into());
                    }
                });
                self.preview_import(preview_path);
            }
            Ok(None) => {}
            Err(error) => self.post_import_error(&error),
        }
    }

    pub(super) fn preview_import(self: &Arc<Self>, path: String) {
        let path = PathBuf::from(path.trim());
        if path.as_os_str().is_empty() {
            self.post_import_error("Choose a JSON, JSONL, or ZIP import first.");
            return;
        }
        self.post_import_loading();
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            let parse_path = path.clone();
            let parsed = tokio::task::spawn_blocking(move || load_import(&parse_path)).await;
            let prepared = match parsed {
                Ok(Ok(result)) => result,
                Ok(Err(error)) => {
                    controller.post_import_error(&error.to_string());
                    return;
                }
                Err(error) => {
                    controller.post_import_error(&format!("Import parser failed: {error}"));
                    return;
                }
            };

            let api = match controller.connected_api().await {
                Ok(api) => api,
                Err(error) => {
                    controller.post_import_error(&error.to_string());
                    return;
                }
            };
            let references = tokio::try_join!(
                api.recipes(RecipeFilters::default()),
                api.measurement_units(),
                api.taxonomies(TaxonomyType::Category),
                api.taxonomies(TaxonomyType::Tag),
                api.taxonomies(TaxonomyType::Ingredient),
                api.master_ingredients(),
            );
            let (existing, units, categories, tags, ingredient_taxonomies, masters) =
                match references {
                    Ok(references) => references,
                    Err(error) => {
                        controller.post_import_error(&error.to_string());
                        return;
                    }
                };
            let preview = build_preview(
                &prepared.recipes,
                ImportReferences {
                    recipes: &existing,
                    units: &units,
                    categories: &categories,
                    tags: &tags,
                    ingredient_taxonomies: &ingredient_taxonomies,
                    master_ingredients: &masters,
                },
                &prepared.mapping,
            );
            let decisions = preview
                .conflicts
                .iter()
                .map(|conflict| {
                    (
                        conflict.conflict_id.clone(),
                        ConflictResolution {
                            action: ConflictAction::Update,
                            rename_to: conflict.suggested_rename.clone(),
                        },
                    )
                })
                .collect();
            *controller.import.loaded.write().await = Some(LoadedImport {
                prepared,
                preview,
                decisions,
                media_policy: MediaPolicy::Skip,
            });
            controller.post_import_preview().await;
        });
    }

    pub(super) fn cycle_import_conflict(self: &Arc<Self>, id: String) {
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            if let Some(decision) = controller
                .import
                .loaded
                .write()
                .await
                .as_mut()
                .and_then(|loaded| loaded.decisions.get_mut(&id))
            {
                decision.action = decision.action.next();
            }
            controller.post_import_preview().await;
        });
    }

    pub(super) fn rename_import_conflict(self: &Arc<Self>, id: String, name: String) {
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            if let Some(decision) = controller
                .import
                .loaded
                .write()
                .await
                .as_mut()
                .and_then(|loaded| loaded.decisions.get_mut(&id))
            {
                decision.rename_to = name;
            }
            controller.post_import_preview().await;
        });
    }

    pub(super) fn cycle_import_media_policy(self: &Arc<Self>) {
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            if let Some(loaded) = controller.import.loaded.write().await.as_mut() {
                loaded.media_policy = loaded.media_policy.next();
            }
            controller.post_import_preview().await;
        });
    }

    pub(super) fn execute_loaded_import(self: &Arc<Self>) {
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            let Some((prepared, decisions, media_policy)) = ({
                controller.import.loaded.read().await.as_ref().map(|loaded| (
                    loaded.prepared.clone(), loaded.decisions.clone(), loaded.media_policy,
                ))
            }) else {
                controller.post_import_error("Preview an import file before executing it.");
                return;
            };
            controller.post_import_executing();
            let api = match controller.connected_api().await {
                Ok(api) => api,
                Err(error) => {
                    controller.post_import_error(&error.to_string());
                    return;
                }
            };
            let PreparedImport { recipes, mapping, workspace } = prepared;
            let _workspace_guard = workspace;
            match execute_import(api, recipes, mapping, decisions, media_policy).await {
                Ok(result) => {
                    let mut message = format!(
                        "Import complete: {} created, {} updated, {} skipped, {} photos uploaded.",
                        result.created, result.updated, result.skipped, result.uploaded_photos
                    );
                    if !result.warnings.is_empty() {
                        message.push_str(&format!(" Warnings: {}", result.warnings.join(" / ")));
                    }
                    controller.post_import_result(&message);
                    controller.refresh();
                }
                Err(error) => controller.post_import_error(&format!(
                    "Import stopped after a server error. Some earlier items may have been saved: {error}"
                )),
            }
        });
    }

    async fn post_import_preview(&self) {
        let loaded = self.import.loaded.read().await;
        let Some(loaded) = loaded.as_ref() else {
            return;
        };
        let preview = &loaded.preview;
        let conflicts = preview
            .conflicts
            .iter()
            .map(|conflict| {
                let decision = loaded
                    .decisions
                    .get(&conflict.conflict_id)
                    .expect("every conflict has a decision");
                ImportConflictData {
                    id: conflict.conflict_id.clone().into(),
                    incoming: conflict.incoming_name.clone().into(),
                    existing: conflict.existing_name.clone().into(),
                    action: decision.action.label().into(),
                    rename_to: decision.rename_to.clone().into(),
                    show_rename: matches!(decision.action, ConflictAction::Rename),
                }
            })
            .collect::<Vec<_>>();
        let summary = format!(
            "{} recipes / {} ingredient sets / {} ingredients / {} steps / {} media files",
            preview.recipe_names.len(),
            preview.ingredient_set_count,
            preview.ingredient_count,
            preview.instruction_count,
            preview.media_count
        );
        let creates = format_creation_summary(preview);
        let units = if preview.normalized_units.is_empty() {
            "No unit aliases required.".to_owned()
        } else {
            format!("Normalized units: {}", preview.normalized_units.join(", "))
        };
        let warnings = preview.warnings.join("\n");
        let media_policy = loaded.media_policy.label().to_owned();
        let weak = self.ui.clone();
        let can_import = preview.can_import;
        let _ = slint::invoke_from_event_loop(move || {
            if let Some(ui) = weak.upgrade() {
                ui.set_import_summary(summary.into());
                ui.set_import_creates(creates.into());
                ui.set_import_units(units.into());
                ui.set_import_warnings(warnings.into());
                ui.set_import_conflicts(ModelRc::new(VecModel::from(conflicts)));
                ui.set_import_has_preview(true);
                ui.set_import_can_execute(can_import);
                ui.set_import_executing(false);
                ui.set_import_media_policy(media_policy.into());
                ui.set_import_loading(false);
                ui.set_import_error(false);
                ui.set_import_message("Preview ready. Review conflicts before importing.".into());
            }
        });
    }

    fn post_import_loading(&self) {
        if let Some(ui) = self.ui.upgrade() {
            ui.set_import_loading(true);
            ui.set_import_error(false);
            ui.set_import_message("Reading bundle and loading server references...".into());
            ui.set_import_has_preview(false);
        }
    }

    fn post_import_error(&self, message: &str) {
        let weak = self.ui.clone();
        let message = message.to_owned();
        let _ = slint::invoke_from_event_loop(move || {
            if let Some(ui) = weak.upgrade() {
                ui.set_import_loading(false);
                ui.set_import_executing(false);
                ui.set_import_error(true);
                ui.set_import_message(message.into());
            }
        });
    }

    fn post_import_executing(&self) {
        if let Some(ui) = self.ui.upgrade() {
            ui.set_import_executing(true);
            ui.set_import_error(false);
            ui.set_import_message("Importing recipes and media...".into());
        }
    }

    fn post_import_result(&self, message: &str) {
        let weak = self.ui.clone();
        let message = message.to_owned();
        let _ = slint::invoke_from_event_loop(move || {
            if let Some(ui) = weak.upgrade() {
                ui.set_import_executing(false);
                ui.set_import_error(false);
                ui.set_import_message(message.into());
            }
        });
    }
}

fn format_creation_summary(preview: &ImportPreview) -> String {
    format!(
        "Create: {} categories, {} tags, {} ingredient taxonomies, {} master ingredients",
        preview.categories_to_create.len(),
        preview.tags_to_create.len(),
        preview.ingredient_taxonomies_to_create.len(),
        preview.master_ingredients_to_create.len()
    )
}
