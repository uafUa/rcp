use std::sync::{
    atomic::{AtomicU64, Ordering},
    Arc, Mutex as SyncMutex,
};

use shared::BakingForm;
use slint::{ModelRc, SharedPixelBuffer, VecModel};
use tokio::sync::{Mutex as AsyncMutex, RwLock};
use tracing::{debug, warn};

use crate::{
    api::{decode_image, ThumbnailCache},
    view_model::{
        form_label, map_recipe_detail, map_scaled_detail, DetailIngredientViewModel,
        DetailInstructionViewModel, RecipeDetailViewModel, ScaledDetailViewModel,
    },
    AppController, DetailIngredientData, DetailInstructionData, RecipeDetailData,
};

pub(super) struct DetailState {
    generation: AtomicU64,
    scale_generation: AtomicU64,
    requested: SyncMutex<Option<(i64, bool)>>,
    current: SyncMutex<Option<RecipeDetailViewModel>>,
    stack: SyncMutex<Vec<RecipeDetailViewModel>>,
    forms: RwLock<Vec<BakingForm>>,
    image_cache: AsyncMutex<ThumbnailCache>,
}

impl DetailState {
    pub(super) fn new() -> Self {
        Self {
            generation: AtomicU64::new(0),
            scale_generation: AtomicU64::new(0),
            requested: SyncMutex::new(None),
            current: SyncMutex::new(None),
            stack: SyncMutex::new(Vec::new()),
            forms: RwLock::new(Vec::new()),
            image_cache: AsyncMutex::new(ThumbnailCache::new(8)),
        }
    }
}

impl AppController {
    pub(super) fn open_detail(self: &Arc<Self>, recipe_id: String, push_parent: bool) {
        let Ok(recipe_id) = recipe_id.parse::<i64>() else {
            self.post_detail_error("Recipe ID is invalid.");
            return;
        };
        tracing::info!(recipe_id, push_parent, "opening recipe detail");
        if !push_parent {
            self.detail
                .stack
                .lock()
                .expect("detail stack lock poisoned")
                .clear();
        }
        *self
            .detail
            .requested
            .lock()
            .expect("detail request lock poisoned") = Some((recipe_id, push_parent));
        let generation = self.detail.generation.fetch_add(1, Ordering::SeqCst) + 1;
        let weak = self.ui.clone();
        let _ = slint::invoke_from_event_loop(move || {
            if let Some(ui) = weak.upgrade() {
                ui.set_show_detail(true);
                ui.set_detail_is_loading(true);
                ui.set_detail_has_error(false);
                ui.set_detail_notice("".into());
            }
        });

        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            controller
                .load_detail(recipe_id, push_parent, generation)
                .await;
        });
    }

    pub(super) fn retry_detail(self: &Arc<Self>) {
        let request = *self
            .detail
            .requested
            .lock()
            .expect("detail request lock poisoned");
        if let Some((recipe_id, push_parent)) = request {
            self.open_detail(recipe_id.to_string(), push_parent);
        }
    }

    pub(super) fn close_detail(self: &Arc<Self>) {
        self.detail.generation.fetch_add(1, Ordering::SeqCst);
        self.detail.scale_generation.fetch_add(1, Ordering::SeqCst);

        let current_id = self
            .detail
            .current
            .lock()
            .expect("current detail lock poisoned")
            .as_ref()
            .map(|detail| detail.id);
        let requested = *self
            .detail
            .requested
            .lock()
            .expect("detail request lock poisoned");

        // A child request may still be loading. In that case the current parent
        // never left memory and Back should restore it rather than close detail.
        if matches!(requested, Some((requested_id, true)) if Some(requested_id) != current_id) {
            if let Some(detail) = self
                .detail
                .current
                .lock()
                .expect("current detail lock poisoned")
                .clone()
            {
                *self
                    .detail
                    .requested
                    .lock()
                    .expect("detail request lock poisoned") = Some((detail.id, false));
                self.post_detail(detail);
                return;
            }
        }

        if let Some(parent) = self
            .detail
            .stack
            .lock()
            .expect("detail stack lock poisoned")
            .pop()
        {
            *self
                .detail
                .current
                .lock()
                .expect("current detail lock poisoned") = Some(parent.clone());
            *self
                .detail
                .requested
                .lock()
                .expect("detail request lock poisoned") = Some((parent.id, false));
            self.post_detail(parent.clone());
            self.load_detail_image(parent);
            return;
        }

        *self
            .detail
            .current
            .lock()
            .expect("current detail lock poisoned") = None;
        *self
            .detail
            .requested
            .lock()
            .expect("detail request lock poisoned") = None;
        if let Some(ui) = self.ui.upgrade() {
            ui.set_show_detail(false);
        }
    }

    async fn load_detail(self: &Arc<Self>, recipe_id: i64, push_parent: bool, generation: u64) {
        let api = match self.connected_api().await {
            Ok(api) => api,
            Err(error) => {
                self.post_detail_error(&format!("Could not connect: {}", error.root_cause()));
                return;
            }
        };
        let forms = if self.detail.forms.read().await.is_empty() {
            match api.baking_forms().await {
                Ok(forms) => {
                    *self.detail.forms.write().await = forms.clone();
                    forms
                }
                Err(error) => {
                    debug!(%error, "baking forms unavailable for recipe detail");
                    Vec::new()
                }
            }
        } else {
            self.detail.forms.read().await.clone()
        };
        let mut details = match api.recipe(recipe_id).await.and_then(map_recipe_detail) {
            Ok(details) => details,
            Err(error) => {
                warn!(recipe_id, %error, "failed to load recipe detail");
                self.post_detail_error(&error.to_string());
                return;
            }
        };
        if generation != self.detail.generation.load(Ordering::SeqCst) {
            return;
        }
        self.hydrate_sub_recipe_previews(Arc::clone(&api), &mut details)
            .await;
        if generation != self.detail.generation.load(Ordering::SeqCst) {
            return;
        }

        if push_parent {
            if let Some(parent) = self
                .detail
                .current
                .lock()
                .expect("current detail lock poisoned")
                .take()
            {
                self.detail
                    .stack
                    .lock()
                    .expect("detail stack lock poisoned")
                    .push(parent);
            }
        }
        *self
            .detail
            .current
            .lock()
            .expect("current detail lock poisoned") = Some(details.clone());
        *self
            .detail
            .requested
            .lock()
            .expect("detail request lock poisoned") = Some((recipe_id, false));
        self.post_detail_with_forms(details.clone(), forms);
        self.load_detail_image(details);
    }

    async fn hydrate_sub_recipe_previews(
        &self,
        api: Arc<dyn crate::api::RecipeApi>,
        detail: &mut RecipeDetailViewModel,
    ) {
        let mut previews = std::collections::HashMap::new();
        for ingredient in &detail.ingredients {
            let Some(sub_recipe_id) = ingredient.sub_recipe_id else {
                continue;
            };
            if previews.contains_key(&sub_recipe_id) {
                continue;
            }
            let preview = match api.recipe(sub_recipe_id).await.and_then(map_recipe_detail) {
                Ok(sub_recipe) => sub_recipe
                    .ingredients
                    .iter()
                    .take(8)
                    .map(|ingredient| {
                        format!(
                            "{} {} {}",
                            ingredient.quantity, ingredient.unit, ingredient.name
                        )
                    })
                    .collect::<Vec<_>>()
                    .join("\n"),
                Err(error) => {
                    debug!(sub_recipe_id, %error, "sub-recipe preview unavailable");
                    String::new()
                }
            };
            previews.insert(sub_recipe_id, preview);
        }
        for ingredient in &mut detail.ingredients {
            if let Some(sub_recipe_id) = ingredient.sub_recipe_id {
                ingredient.sub_recipe_preview =
                    previews.get(&sub_recipe_id).cloned().unwrap_or_default();
            }
        }
    }

    fn post_detail(&self, detail: RecipeDetailViewModel) {
        let forms = self
            .detail
            .forms
            .try_read()
            .map(|forms| forms.clone())
            .unwrap_or_default();
        self.post_detail_with_forms(detail, forms);
    }

    fn post_detail_with_forms(&self, detail: RecipeDetailViewModel, forms: Vec<BakingForm>) {
        let weak = self.ui.clone();
        let form_options = std::iter::once("Original quantities".to_owned())
            .chain(forms.iter().map(form_label))
            .collect::<Vec<_>>();
        let _ = slint::invoke_from_event_loop(move || {
            let Some(ui) = weak.upgrade() else { return };
            ui.set_detail_recipe(to_slint_detail(&detail));
            ui.set_detail_ingredients(ModelRc::new(VecModel::from(
                detail
                    .ingredients
                    .into_iter()
                    .map(to_slint_ingredient)
                    .collect::<Vec<_>>(),
            )));
            ui.set_detail_instructions(ModelRc::new(VecModel::from(
                detail
                    .instructions
                    .into_iter()
                    .map(to_slint_instruction)
                    .collect::<Vec<_>>(),
            )));
            ui.set_detail_form_options(ModelRc::new(VecModel::from(
                form_options.into_iter().map(Into::into).collect::<Vec<_>>(),
            )));
            ui.set_detail_selected_form("Original quantities".into());
            ui.set_detail_image(Default::default());
            ui.set_detail_has_image(false);
            ui.set_detail_is_loading(false);
            ui.set_detail_has_error(false);
            ui.set_detail_is_scaling(false);
            ui.set_detail_scaling_factor("".into());
            ui.set_detail_scaling_adjustment("".into());
            ui.set_detail_scaling_warnings("".into());
            ui.set_detail_notice("".into());
        });
    }

    fn load_detail_image(self: &Arc<Self>, detail: RecipeDetailViewModel) {
        let Some(photo_id) = detail.primary_photo_id else {
            return;
        };
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            let cached = { controller.detail.image_cache.lock().await.get(photo_id) };
            let image = if let Some(cached) = cached {
                cached
            } else {
                let api = match controller.connected_api().await {
                    Ok(api) => api,
                    Err(_) => return,
                };
                let bytes = match api.photo(photo_id, false).await {
                    Ok(bytes) => bytes,
                    Err(error) => {
                        debug!(photo_id, %error, "full recipe photo unavailable");
                        return;
                    }
                };
                let decoded = match tokio::task::spawn_blocking(move || decode_image(&bytes)).await
                {
                    Ok(Ok(decoded)) => Arc::new(decoded),
                    _ => return,
                };
                controller
                    .detail
                    .image_cache
                    .lock()
                    .await
                    .insert(photo_id, Arc::clone(&decoded));
                decoded
            };
            let current_id = controller
                .detail
                .current
                .lock()
                .expect("current detail lock poisoned")
                .as_ref()
                .map(|detail| detail.id);
            if current_id == Some(detail.id) {
                controller.post_detail_image(image);
            }
        });
    }

    fn post_detail_image(&self, image: Arc<crate::api::DecodedThumbnail>) {
        let weak = self.ui.clone();
        let _ = slint::invoke_from_event_loop(move || {
            let Some(ui) = weak.upgrade() else { return };
            let buffer = SharedPixelBuffer::<slint::Rgba8Pixel>::clone_from_slice(
                &image.rgba,
                image.width,
                image.height,
            );
            ui.set_detail_image(slint::Image::from_rgba8(buffer));
            ui.set_detail_has_image(true);
        });
    }

    pub(super) fn scale_detail(self: &Arc<Self>, form: String) {
        if form == "Original quantities" {
            if let Some(detail) = self
                .detail
                .current
                .lock()
                .expect("current detail lock poisoned")
                .clone()
            {
                self.post_original_ingredients(detail.ingredients);
            }
            return;
        }
        let Some(target_form) = self.detail.forms.try_read().ok().and_then(|forms| {
            forms
                .iter()
                .find(|candidate| form_label(candidate) == form)
                .cloned()
        }) else {
            self.post_scaling_error("Selected baking form is unavailable.");
            return;
        };
        let Some(recipe_id) = self
            .detail
            .current
            .lock()
            .expect("current detail lock poisoned")
            .as_ref()
            .map(|detail| detail.id)
        else {
            return;
        };
        let can_scale = self
            .detail
            .current
            .lock()
            .expect("current detail lock poisoned")
            .as_ref()
            .is_some_and(|detail| detail.original_form_id.is_some());
        if !can_scale {
            self.post_scaling_error("Scaling requires an original baking form.");
            return;
        }
        let Some(target_form_id) = target_form.id else {
            self.post_scaling_error("Selected baking form has no server ID.");
            return;
        };
        let generation = self.detail.scale_generation.fetch_add(1, Ordering::SeqCst) + 1;
        if let Some(ui) = self.ui.upgrade() {
            ui.set_detail_is_scaling(true);
            ui.set_detail_scaling_warnings("".into());
        }
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            let result = match controller.connected_api().await {
                Ok(api) => api.scale_recipe(recipe_id, target_form_id).await,
                Err(error) => Err(error),
            };
            if generation != controller.detail.scale_generation.load(Ordering::SeqCst) {
                return;
            }
            match result {
                Ok(scaled) => controller.post_scaled_detail(map_scaled_detail(scaled)),
                Err(error) => controller.post_scaling_error(&error.to_string()),
            }
        });
    }

    fn post_original_ingredients(&self, ingredients: Vec<DetailIngredientViewModel>) {
        let weak = self.ui.clone();
        let _ = slint::invoke_from_event_loop(move || {
            if let Some(ui) = weak.upgrade() {
                ui.set_detail_ingredients(ModelRc::new(VecModel::from(
                    ingredients
                        .into_iter()
                        .map(to_slint_ingredient)
                        .collect::<Vec<_>>(),
                )));
                ui.set_detail_is_scaling(false);
                ui.set_detail_scaling_factor("".into());
                ui.set_detail_scaling_adjustment("".into());
                ui.set_detail_scaling_warnings("".into());
            }
        });
    }

    fn post_scaled_detail(&self, scaled: ScaledDetailViewModel) {
        let weak = self.ui.clone();
        let _ = slint::invoke_from_event_loop(move || {
            if let Some(ui) = weak.upgrade() {
                ui.set_detail_ingredients(ModelRc::new(VecModel::from(
                    scaled
                        .ingredients
                        .into_iter()
                        .map(to_slint_ingredient)
                        .collect::<Vec<_>>(),
                )));
                ui.set_detail_is_scaling(false);
                ui.set_detail_scaling_factor(scaled.factor.into());
                ui.set_detail_scaling_adjustment(scaled.adjustment.into());
                ui.set_detail_scaling_warnings(scaled.warnings.into());
            }
        });
    }

    fn post_detail_error(&self, message: &str) {
        let weak = self.ui.clone();
        let message = message.to_owned();
        let _ = slint::invoke_from_event_loop(move || {
            if let Some(ui) = weak.upgrade() {
                ui.set_show_detail(true);
                ui.set_detail_is_loading(false);
                ui.set_detail_has_error(true);
                ui.set_detail_error_message(message.into());
            }
        });
    }

    fn post_scaling_error(&self, message: &str) {
        if let Some(ui) = self.ui.upgrade() {
            ui.set_detail_is_scaling(false);
            ui.set_detail_scaling_warnings(message.into());
        }
    }
}

fn to_slint_detail(detail: &RecipeDetailViewModel) -> RecipeDetailData {
    RecipeDetailData {
        id: detail.id.to_string().into(),
        title: detail.title.clone().into(),
        description: detail.description.clone().into(),
        category: detail.category.clone().into(),
        difficulty: detail.difficulty.clone().into(),
        tags: detail.tags.clone().into(),
        total_time: detail.total_time.clone().into(),
        servings: detail.servings.clone().into(),
        yield_description: detail.yield_description.clone().into(),
        temperature: detail.temperature.clone().into(),
        can_scale: detail.original_form_id.is_some(),
    }
}

fn to_slint_ingredient(ingredient: DetailIngredientViewModel) -> DetailIngredientData {
    DetailIngredientData {
        section: ingredient.section.into(),
        show_section: ingredient.show_section,
        name: ingredient.name.into(),
        quantity: ingredient.quantity.into(),
        original_quantity: ingredient.original_quantity.into(),
        unit: ingredient.unit.into(),
        notes: ingredient.notes.into(),
        scaled: ingredient.is_scaled,
        sub_recipe: ingredient.is_sub_recipe,
        sub_recipe_id: ingredient
            .sub_recipe_id
            .map(|id| id.to_string())
            .unwrap_or_default()
            .into(),
        sub_recipe_name: ingredient.sub_recipe_name.into(),
        sub_recipe_preview: ingredient.sub_recipe_preview.into(),
    }
}

fn to_slint_instruction(instruction: DetailInstructionViewModel) -> DetailInstructionData {
    DetailInstructionData {
        step: instruction.step,
        description: instruction.description.into(),
        duration: instruction.duration.into(),
    }
}
