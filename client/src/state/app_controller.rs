use std::{
    sync::{
        atomic::{AtomicBool, AtomicU64, Ordering},
        Arc, Mutex as SyncMutex,
    },
    time::{Duration, Instant},
};

use slint::{Model, ModelRc, SharedPixelBuffer, VecModel, Weak};
use tokio::sync::{Mutex as AsyncMutex, RwLock, Semaphore};
use tracing::{debug, warn};

use crate::{
    api::{
        decode_image, DecodedThumbnail, GrpcRecipeApi, RecipeApi, RecipeFilters, ThumbnailCache,
    },
    config::ClientConfig,
    platform::can_pick_import_file,
    state::detail_controller::DetailState,
    state::import_controller::ImportState,
    state::library_controller::LibraryState,
    state::shopping_controller::ShoppingState,
    state::taxonomy_controller::TaxonomyState,
    view_model::{filter_options, map_recipe, RecipeViewModel},
    AppWindow, RecipeCardData,
};

pub struct AppController {
    pub(super) ui: Weak<AppWindow>,
    pub(super) runtime: tokio::runtime::Handle,
    config: SyncMutex<ClientConfig>,
    pub(super) api: RwLock<Option<Arc<dyn RecipeApi>>>,
    cache: AsyncMutex<ThumbnailCache>,
    thumbnail_limit: Semaphore,
    request_generation: AtomicU64,
    current_filters: SyncMutex<RecipeFilters>,
    filter_options_initialized: AtomicBool,
    pub(super) detail: DetailState,
    pub(super) import: ImportState,
    pub(super) library: LibraryState,
    pub(super) shopping: ShoppingState,
    pub(super) taxonomy: TaxonomyState,
}

impl AppController {
    pub fn new(
        ui: Weak<AppWindow>,
        runtime: tokio::runtime::Handle,
        config: ClientConfig,
    ) -> Arc<Self> {
        Arc::new(Self {
            ui,
            runtime,
            config: SyncMutex::new(config),
            api: RwLock::new(None),
            cache: AsyncMutex::new(ThumbnailCache::new(64)),
            thumbnail_limit: Semaphore::new(4),
            request_generation: AtomicU64::new(0),
            current_filters: SyncMutex::new(RecipeFilters::default()),
            filter_options_initialized: AtomicBool::new(false),
            detail: DetailState::new(),
            import: ImportState::new(),
            library: LibraryState::new(),
            shopping: ShoppingState::new(),
            taxonomy: TaxonomyState::new(),
        })
    }

    pub fn bind_callbacks(self: &Arc<Self>, ui: &AppWindow) {
        let server_address = self
            .config
            .lock()
            .expect("client config lock poisoned")
            .server_address
            .clone();
        ui.set_server_address(server_address.into());
        let tls_ca_certificate = self
            .config
            .lock()
            .expect("client config lock poisoned")
            .tls_ca_certificate
            .as_ref()
            .map(|path| path.to_string_lossy().into_owned())
            .unwrap_or_default();
        ui.set_server_ca_certificate(tls_ca_certificate.into());
        ui.set_import_can_pick_file(can_pick_import_file());

        let controller = Arc::clone(self);
        ui.on_retry(move || controller.refresh());

        let controller = Arc::clone(self);
        ui.on_filters_changed(move |query, category, difficulty| {
            controller.search(RecipeFilters {
                query: query.to_string(),
                category: selected_filter(category.as_str(), "All categories"),
                difficulty: selected_filter(difficulty.as_str(), "All difficulties"),
            });
        });

        let controller = Arc::clone(self);
        ui.on_open_recipe(move |recipe_id| {
            controller.open_detail(recipe_id.to_string(), false);
        });

        let controller = Arc::clone(self);
        ui.on_close_detail(move || controller.close_detail());

        let controller = Arc::clone(self);
        ui.on_retry_detail(move || controller.retry_detail());

        let controller = Arc::clone(self);
        ui.on_open_sub_recipe(move |recipe_id| {
            controller.open_detail(recipe_id.to_string(), true);
        });

        let controller = Arc::clone(self);
        ui.on_scale_detail(move |form| controller.scale_detail(form.to_string()));

        let controller = Arc::clone(self);
        ui.on_add_detail_to_shopping_list(move || {
            controller.add_current_detail_to_shopping();
        });

        let controller = Arc::clone(self);
        ui.on_save_server_connection(move |address, ca_certificate| {
            controller.change_server_connection(address.to_string(), ca_certificate.to_string());
        });

        let controller = Arc::clone(self);
        ui.on_navigate(move |page| controller.navigate_library(page.to_string()));

        let controller = Arc::clone(self);
        ui.on_filter_library(move |page, query, secondary| {
            controller.filter_library(page.to_string(), query.to_string(), secondary.to_string());
        });

        let controller = Arc::clone(self);
        ui.on_toggle_shopping_recipe(move |id| controller.toggle_shopping_recipe(id.to_string()));

        let controller = Arc::clone(self);
        ui.on_change_shopping_quantity(move |id, delta| {
            controller.change_shopping_quantity(id.to_string(), delta)
        });

        let controller = Arc::clone(self);
        ui.on_generate_shopping_list(move || controller.generate_shopping_list());

        let controller = Arc::clone(self);
        ui.on_toggle_shopping_item(move |index| controller.toggle_shopping_item(index));

        let controller = Arc::clone(self);
        ui.on_change_taxonomy_type(move |value| controller.load_taxonomy(value.to_string()));

        let controller = Arc::clone(self);
        ui.on_select_taxonomy_node(move |id| controller.select_taxonomy_node(id.to_string()));

        let controller = Arc::clone(self);
        ui.on_create_taxonomy_node(move |name, parent| {
            controller.create_taxonomy_node(name.to_string(), parent.to_string())
        });

        let controller = Arc::clone(self);
        ui.on_rename_taxonomy_node(move |id, name| {
            controller.rename_taxonomy_node(id.to_string(), name.to_string())
        });

        let controller = Arc::clone(self);
        ui.on_move_taxonomy_node(move |id, parent| {
            controller.move_taxonomy_node(id.to_string(), parent.to_string())
        });

        let controller = Arc::clone(self);
        ui.on_delete_taxonomy_node(move |id| controller.delete_taxonomy_node(id.to_string()));

        let controller = Arc::clone(self);
        ui.on_choose_import_file(move || controller.choose_import_file());

        let controller = Arc::clone(self);
        ui.on_preview_import(move |path| controller.preview_import(path.to_string()));

        let controller = Arc::clone(self);
        ui.on_cycle_import_conflict(move |id| controller.cycle_import_conflict(id.to_string()));

        let controller = Arc::clone(self);
        ui.on_rename_import_conflict(move |id, name| {
            controller.rename_import_conflict(id.to_string(), name.to_string())
        });

        let controller = Arc::clone(self);
        ui.on_cycle_import_media_policy(move || controller.cycle_import_media_policy());

        let controller = Arc::clone(self);
        ui.on_execute_import(move || controller.execute_loaded_import());
    }

    pub fn start(self: &Arc<Self>) {
        self.start_request(RecipeFilters::default(), false);
    }

    pub fn refresh(self: &Arc<Self>) {
        let filters = self
            .current_filters
            .lock()
            .expect("filter state lock poisoned")
            .clone();
        self.start_request(filters, true);
    }

    fn search(self: &Arc<Self>, filters: RecipeFilters) {
        *self
            .current_filters
            .lock()
            .expect("filter state lock poisoned") = filters.clone();
        let generation = self.request_generation.fetch_add(1, Ordering::SeqCst) + 1;
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            tokio::time::sleep(Duration::from_millis(300)).await;
            if controller.request_generation.load(Ordering::SeqCst) == generation {
                controller.load(filters, true, generation).await;
            }
        });
    }

    fn start_request(self: &Arc<Self>, filters: RecipeFilters, preserve_filters: bool) {
        let generation = self.request_generation.fetch_add(1, Ordering::SeqCst) + 1;
        let controller = Arc::clone(self);
        self.set_loading();
        self.runtime.spawn(async move {
            controller.load(filters, preserve_filters, generation).await;
        });
    }

    async fn load(
        self: &Arc<Self>,
        filters: RecipeFilters,
        preserve_filters: bool,
        generation: u64,
    ) {
        const MAX_ATTEMPTS: u32 = 4;
        let mut last_error = None;

        for attempt in 0..MAX_ATTEMPTS {
            if generation != self.request_generation.load(Ordering::SeqCst) {
                return;
            }

            let status = if attempt == 0 {
                "Connecting"
            } else {
                "Retrying"
            };
            let message = if attempt == 0 {
                "Connecting to home-core server...".to_owned()
            } else {
                format!(
                    "Connection lost. Retrying ({}/{MAX_ATTEMPTS})...",
                    attempt + 1
                )
            };
            self.post_connection_state(status, &message, false);

            let request_started = Instant::now();
            match self.connected_api().await {
                Ok(api) => match api.recipes(filters.clone()).await {
                    Ok(recipes) => {
                        tracing::info!(
                            recipe_count = recipes.len(),
                            elapsed_ms = request_started.elapsed().as_millis(),
                            "recipe list loaded"
                        );
                        let view_models: Vec<_> = recipes.into_iter().map(map_recipe).collect();
                        self.post_recipes(&view_models, preserve_filters);
                        self.load_thumbnails(api, view_models, generation);
                        return;
                    }
                    Err(error) => {
                        warn!(attempt, %error, "failed to load recipes");
                        *self.api.write().await = None;
                        last_error = Some(error);
                    }
                },
                Err(error) => {
                    warn!(attempt, %error, "failed to connect to recipe server");
                    last_error = Some(error);
                }
            }

            if attempt + 1 < MAX_ATTEMPTS {
                let delay_seconds = 1_u64 << attempt.min(3);
                tokio::time::sleep(Duration::from_secs(delay_seconds)).await;
            }
        }

        let error = last_error.expect("connection attempts always set an error");
        self.post_error("Server unavailable", &friendly_error(&error), true);
    }

    pub(super) async fn connected_api(&self) -> anyhow::Result<Arc<dyn RecipeApi>> {
        if let Some(api) = self.api.read().await.clone() {
            return Ok(api);
        }
        let config = self
            .config
            .lock()
            .expect("client config lock poisoned")
            .clone();
        let api: Arc<dyn RecipeApi> = Arc::new(GrpcRecipeApi::connect(&config).await?);
        *self.api.write().await = Some(Arc::clone(&api));
        Ok(api)
    }

    fn change_server_connection(self: &Arc<Self>, address: String, ca_certificate: String) {
        let update = self
            .config
            .lock()
            .expect("client config lock poisoned")
            .update_connection(address, ca_certificate);
        if let Err(error) = update {
            let address = self
                .config
                .lock()
                .expect("client config lock poisoned")
                .server_address
                .clone();
            let ca_certificate = self
                .config
                .lock()
                .expect("client config lock poisoned")
                .tls_ca_certificate
                .as_ref()
                .map(|path| path.to_string_lossy().into_owned())
                .unwrap_or_default();
            let weak = self.ui.clone();
            let _ = slint::invoke_from_event_loop(move || {
                if let Some(ui) = weak.upgrade() {
                    ui.set_server_address(address.into());
                    ui.set_server_ca_certificate(ca_certificate.into());
                }
            });
            self.post_error("Invalid server address", &error.to_string(), false);
            return;
        }

        let generation = self.request_generation.fetch_add(1, Ordering::SeqCst) + 1;
        let filters = self
            .current_filters
            .lock()
            .expect("filter state lock poisoned")
            .clone();
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            *controller.api.write().await = None;
            controller.load(filters, true, generation).await;
        });
    }

    fn load_thumbnails(
        self: &Arc<Self>,
        api: Arc<dyn RecipeApi>,
        recipes: Vec<RecipeViewModel>,
        generation: u64,
    ) {
        for recipe in recipes {
            let Some(photo_id) = recipe.photo_id else {
                continue;
            };
            let controller = Arc::clone(self);
            let api = Arc::clone(&api);
            let recipe_id = recipe.id;
            self.runtime.spawn(async move {
                let Ok(_permit) = controller.thumbnail_limit.acquire().await else {
                    return;
                };
                // Drop the cache guard before network/decode work and before a later insert.
                let cached = { controller.cache.lock().await.get(photo_id) };
                let thumbnail = if let Some(cached) = cached {
                    cached
                } else {
                    let bytes = match api.photo(photo_id, true).await {
                        Ok(bytes) => bytes,
                        Err(error) => {
                            debug!(photo_id, %error, "thumbnail unavailable");
                            return;
                        }
                    };
                    let decoded =
                        match tokio::task::spawn_blocking(move || decode_image(&bytes)).await {
                            Ok(Ok(decoded)) => Arc::new(decoded),
                            Ok(Err(error)) => {
                                debug!(photo_id, %error, "thumbnail decode failed");
                                return;
                            }
                            Err(error) => {
                                debug!(photo_id, %error, "thumbnail decoder task failed");
                                return;
                            }
                        };
                    controller
                        .cache
                        .lock()
                        .await
                        .insert(photo_id, Arc::clone(&decoded));
                    decoded
                };

                if generation == controller.request_generation.load(Ordering::SeqCst) {
                    controller.post_thumbnail(recipe_id, thumbnail);
                }
            });
        }
    }

    fn set_loading(&self) {
        self.post_connection_state("Connecting", "Loading recipes...", false);
    }

    fn post_connection_state(&self, state: &str, message: &str, can_retry: bool) {
        let weak = self.ui.clone();
        let state = state.to_owned();
        let message = message.to_owned();
        let _ = slint::invoke_from_event_loop(move || {
            if let Some(ui) = weak.upgrade() {
                ui.set_connection_state(state.into());
                ui.set_status_message(message.into());
                ui.set_can_retry(can_retry);
                ui.set_is_loading(true);
                ui.set_has_error(false);
            }
        });
    }

    fn post_error(&self, title: &str, message: &str, can_retry: bool) {
        let weak = self.ui.clone();
        let title = title.to_owned();
        let message = message.to_owned();
        let _ = slint::invoke_from_event_loop(move || {
            if let Some(ui) = weak.upgrade() {
                ui.set_connection_state("Disconnected".into());
                ui.set_error_title(title.into());
                ui.set_status_message(message.into());
                ui.set_can_retry(can_retry);
                ui.set_is_loading(false);
                ui.set_has_error(true);
            }
        });
    }

    fn post_recipes(&self, recipes: &[RecipeViewModel], preserve_filters: bool) {
        let weak = self.ui.clone();
        let recipes = recipes.to_vec();
        let update_filter_options =
            !preserve_filters || !self.filter_options_initialized.swap(true, Ordering::SeqCst);
        let (categories, difficulties) = filter_options(&recipes);
        let _ = slint::invoke_from_event_loop(move || {
            if let Some(ui) = weak.upgrade() {
                let cards = recipes
                    .into_iter()
                    .map(|item| RecipeCardData {
                        id: item.id.into(),
                        title: item.title.into(),
                        category: item.category_label.into(),
                        difficulty: item.difficulty_label.into(),
                        total_time: item.total_time.into(),
                        servings: item.servings.into(),
                        thumbnail: Default::default(),
                        has_thumbnail: false,
                    })
                    .collect::<Vec<_>>();
                ui.set_recipes(ModelRc::new(VecModel::from(cards)));
                if update_filter_options {
                    let categories = categories.into_iter().map(Into::into).collect::<Vec<_>>();
                    let difficulties = difficulties.into_iter().map(Into::into).collect::<Vec<_>>();
                    ui.set_category_options(ModelRc::new(VecModel::from(categories)));
                    ui.set_difficulty_options(ModelRc::new(VecModel::from(difficulties)));
                }
                ui.set_connection_state("Connected".into());
                ui.set_status_message("Connected to home-core".into());
                ui.set_is_loading(false);
                ui.set_has_error(false);
            }
        });
    }

    fn post_thumbnail(&self, recipe_id: String, thumbnail: Arc<DecodedThumbnail>) {
        let weak = self.ui.clone();
        let _ = slint::invoke_from_event_loop(move || {
            let Some(ui) = weak.upgrade() else { return };
            let recipes = ui.get_recipes();
            let Some(index) = recipes
                .iter()
                .position(|item| item.id.as_str() == recipe_id)
            else {
                return;
            };
            let Some(mut recipe) = recipes.row_data(index) else {
                return;
            };
            let buffer = SharedPixelBuffer::<slint::Rgba8Pixel>::clone_from_slice(
                &thumbnail.rgba,
                thumbnail.width,
                thumbnail.height,
            );
            recipe.thumbnail = slint::Image::from_rgba8(buffer);
            recipe.has_thumbnail = true;
            recipes.set_row_data(index, recipe);
        });
    }
}

fn selected_filter(value: &str, all_label: &str) -> String {
    if value == all_label {
        String::new()
    } else {
        value.to_owned()
    }
}

fn friendly_error(error: &anyhow::Error) -> String {
    let detail = error.root_cause().to_string();
    format!("Check the server address and network, then retry. ({detail})")
}
