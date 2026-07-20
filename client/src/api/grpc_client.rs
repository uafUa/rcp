use async_trait::async_trait;
use shared::{
    create_master_ingredient_response, create_recipe_response, create_taxonomy_response,
    delete_photo_response, delete_taxonomy_response, get_recipe_response,
    list_baking_forms_response, list_master_ingredients_response, list_measurement_units_response,
    list_recipes_response, list_taxonomies_response, move_taxonomy_response, scale_recipe_response,
    search_response, set_primary_photo_response, shopping_list_response, update_recipe_response,
    update_taxonomy_response, BakingForm, CreateTaxonomyRequest, DeletePhotoRequest,
    DeleteTaxonomyRequest, DeleteTaxonomyStrategy, GetPhotoRequest, GetRecipeRequest,
    ListBakingFormsRequest, ListMasterIngredientsRequest, ListMeasurementUnitsRequest,
    ListRecipesRequest, ListTaxonomiesRequest, MasterIngredient, MeasurementUnit,
    MoveTaxonomyRequest, PhotoUploadChunk, Recipe, RecipePhoto, RecipeServiceClient, RecipeSummary,
    RecipeWithDetails, ScaleRecipeRequest, ScaledRecipe, SearchRequest, SetPrimaryPhotoRequest,
    ShoppingList, ShoppingListRecipeItem, ShoppingListRequest, TaxonomyNode, TaxonomyType,
    UpdateTaxonomyRequest,
};
use tonic::transport::{Certificate, Channel, ClientTlsConfig, Endpoint};

use crate::config::ClientConfig;

#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct RecipeFilters {
    pub query: String,
    pub category: String,
    pub difficulty: String,
}

impl RecipeFilters {
    fn requires_search(&self) -> bool {
        !self.query.trim().is_empty()
            || !self.category.trim().is_empty()
            || !self.difficulty.trim().is_empty()
    }
}

#[async_trait]
pub trait RecipeApi: Send + Sync {
    async fn recipes(&self, filters: RecipeFilters) -> anyhow::Result<Vec<RecipeSummary>>;
    async fn recipe(&self, recipe_id: i64) -> anyhow::Result<RecipeWithDetails>;
    async fn create_recipe(&self, recipe: Recipe) -> anyhow::Result<i64>;
    async fn update_recipe(&self, recipe: Recipe) -> anyhow::Result<()>;
    async fn baking_forms(&self) -> anyhow::Result<Vec<BakingForm>>;
    async fn master_ingredients(&self) -> anyhow::Result<Vec<MasterIngredient>>;
    async fn create_master_ingredient(&self, ingredient: MasterIngredient) -> anyhow::Result<i64>;
    async fn measurement_units(&self) -> anyhow::Result<Vec<MeasurementUnit>>;
    async fn taxonomies(&self, taxonomy_type: TaxonomyType) -> anyhow::Result<Vec<TaxonomyNode>>;
    async fn generate_shopping_list(
        &self,
        recipes: Vec<ShoppingListRecipeItem>,
    ) -> anyhow::Result<ShoppingList>;
    async fn create_taxonomy(&self, taxonomy: TaxonomyNode) -> anyhow::Result<i64>;
    async fn update_taxonomy(&self, taxonomy: TaxonomyNode) -> anyhow::Result<()>;
    async fn delete_taxonomy(
        &self,
        id: i64,
        strategy: DeleteTaxonomyStrategy,
    ) -> anyhow::Result<()>;
    async fn move_taxonomy(&self, id: i64, new_parent_id: Option<i64>) -> anyhow::Result<()>;
    async fn scale_recipe(
        &self,
        recipe_id: i64,
        target_form_id: i64,
    ) -> anyhow::Result<ScaledRecipe>;
    async fn photo(&self, photo_id: i64, thumbnail: bool) -> anyhow::Result<Vec<u8>>;
    async fn upload_photo(
        &self,
        recipe_id: i64,
        original_filename: String,
        bytes: Vec<u8>,
        description: Option<String>,
    ) -> anyhow::Result<RecipePhoto>;
    async fn delete_photo(&self, photo_id: i64) -> anyhow::Result<()>;
    async fn set_primary_photo(&self, recipe_id: i64, photo_id: i64) -> anyhow::Result<()>;
}

#[derive(Clone)]
pub struct GrpcRecipeApi {
    channel: Channel,
    request_timeout: std::time::Duration,
}

impl GrpcRecipeApi {
    pub async fn connect(config: &ClientConfig) -> anyhow::Result<Self> {
        let mut endpoint = Endpoint::from_shared(config.server_address.clone())?
            .connect_timeout(config.connect_timeout)
            .timeout(config.request_timeout);
        if config.server_address.starts_with("https://") {
            let mut tls = ClientTlsConfig::new().with_native_roots();
            if let Some(path) = &config.tls_ca_certificate {
                let pem = std::fs::read(path).map_err(|error| {
                    anyhow::anyhow!(
                        "failed to read TLS CA certificate {}: {error}",
                        path.display()
                    )
                })?;
                tls = tls.ca_certificate(Certificate::from_pem(pem));
            }
            endpoint = endpoint.tls_config(tls)?;
        }
        let channel = endpoint.connect().await?;
        Ok(Self {
            channel,
            request_timeout: config.request_timeout,
        })
    }

    fn client(&self) -> RecipeServiceClient<Channel> {
        RecipeServiceClient::new(self.channel.clone())
    }
}

#[async_trait]
impl RecipeApi for GrpcRecipeApi {
    async fn recipes(&self, filters: RecipeFilters) -> anyhow::Result<Vec<RecipeSummary>> {
        let mut client = self.client();

        if filters.requires_search() {
            let response = client
                .search_recipes(SearchRequest {
                    text_query: non_empty(filters.query),
                    categories: non_empty_vec(filters.category),
                    difficulty_levels: non_empty_vec(filters.difficulty),
                    ..Default::default()
                })
                .await?
                .into_inner();

            return match response.result {
                Some(search_response::Result::Results(results)) => Ok(results
                    .recipes
                    .into_iter()
                    .filter_map(|result| result.recipe)
                    .collect()),
                Some(search_response::Result::Error(message)) => anyhow::bail!(message),
                None => anyhow::bail!("server returned an empty search response"),
            };
        }

        let response = client
            .list_recipes(ListRecipesRequest {
                limit: Some(500),
                offset: Some(0),
            })
            .await?
            .into_inner();

        match response.result {
            Some(list_recipes_response::Result::Recipes(recipes)) => Ok(recipes.recipes),
            Some(list_recipes_response::Result::Error(message)) => anyhow::bail!(message),
            None => anyhow::bail!("server returned an empty recipe-list response"),
        }
    }

    async fn recipe(&self, recipe_id: i64) -> anyhow::Result<RecipeWithDetails> {
        let response = self
            .client()
            .get_recipe(GetRecipeRequest { id: recipe_id })
            .await?
            .into_inner();
        match response.result {
            Some(get_recipe_response::Result::Recipe(recipe)) => Ok(recipe),
            Some(get_recipe_response::Result::Error(message)) => anyhow::bail!(message),
            None => anyhow::bail!("server returned an empty recipe-detail response"),
        }
    }

    async fn create_recipe(&self, recipe: Recipe) -> anyhow::Result<i64> {
        let response = self.client().create_recipe(recipe).await?.into_inner();
        match response.result {
            Some(create_recipe_response::Result::Id(id)) => Ok(id),
            Some(create_recipe_response::Result::Error(message)) => anyhow::bail!(message),
            None => anyhow::bail!("server returned an empty create-recipe response"),
        }
    }

    async fn update_recipe(&self, recipe: Recipe) -> anyhow::Result<()> {
        let response = self.client().update_recipe(recipe).await?.into_inner();
        match response.result {
            Some(update_recipe_response::Result::Success(true)) => Ok(()),
            Some(update_recipe_response::Result::Success(false)) => {
                anyhow::bail!("server rejected the recipe update")
            }
            Some(update_recipe_response::Result::Error(message)) => anyhow::bail!(message),
            None => anyhow::bail!("server returned an empty update-recipe response"),
        }
    }

    async fn baking_forms(&self) -> anyhow::Result<Vec<BakingForm>> {
        let response = self
            .client()
            .list_baking_forms(ListBakingFormsRequest {
                standard_only: None,
            })
            .await?
            .into_inner();
        match response.result {
            Some(list_baking_forms_response::Result::Forms(forms)) => Ok(forms.forms),
            Some(list_baking_forms_response::Result::Error(message)) => anyhow::bail!(message),
            None => anyhow::bail!("server returned an empty baking-form response"),
        }
    }

    async fn master_ingredients(&self) -> anyhow::Result<Vec<MasterIngredient>> {
        let response = self
            .client()
            .list_master_ingredients(ListMasterIngredientsRequest::default())
            .await?
            .into_inner();
        match response.result {
            Some(list_master_ingredients_response::Result::Ingredients(items)) => {
                Ok(items.ingredients)
            }
            Some(list_master_ingredients_response::Result::Error(message)) => {
                anyhow::bail!(message)
            }
            None => anyhow::bail!("server returned an empty ingredient response"),
        }
    }

    async fn create_master_ingredient(&self, ingredient: MasterIngredient) -> anyhow::Result<i64> {
        let response = self
            .client()
            .create_master_ingredient(ingredient)
            .await?
            .into_inner();
        match response.result {
            Some(create_master_ingredient_response::Result::Id(id)) => Ok(id),
            Some(create_master_ingredient_response::Result::Error(message)) => {
                anyhow::bail!(message)
            }
            None => anyhow::bail!("server returned an empty create-master-ingredient response"),
        }
    }

    async fn measurement_units(&self) -> anyhow::Result<Vec<MeasurementUnit>> {
        let response = self
            .client()
            .list_measurement_units(ListMeasurementUnitsRequest::default())
            .await?
            .into_inner();
        match response.result {
            Some(list_measurement_units_response::Result::Units(items)) => Ok(items.units),
            Some(list_measurement_units_response::Result::Error(message)) => anyhow::bail!(message),
            None => anyhow::bail!("server returned an empty measurement-unit response"),
        }
    }

    async fn taxonomies(&self, taxonomy_type: TaxonomyType) -> anyhow::Result<Vec<TaxonomyNode>> {
        let response = self
            .client()
            .list_taxonomies(ListTaxonomiesRequest {
                taxonomy_type: taxonomy_type as i32,
                parent_id: None,
                include_tree: true,
                include_counts: true,
            })
            .await?
            .into_inner();
        match response.result {
            Some(list_taxonomies_response::Result::Taxonomies(items)) => Ok(items.nodes),
            Some(list_taxonomies_response::Result::Error(message)) => anyhow::bail!(message),
            None => anyhow::bail!("server returned an empty taxonomy response"),
        }
    }

    async fn generate_shopping_list(
        &self,
        recipes: Vec<ShoppingListRecipeItem>,
    ) -> anyhow::Result<ShoppingList> {
        let response = self
            .client()
            .generate_shopping_list(ShoppingListRequest {
                recipes,
                list_name: None,
            })
            .await?
            .into_inner();
        match response.result {
            Some(shopping_list_response::Result::ShoppingList(list)) => Ok(list),
            Some(shopping_list_response::Result::Error(message)) => anyhow::bail!(message),
            None => anyhow::bail!("server returned an empty shopping-list response"),
        }
    }

    async fn create_taxonomy(&self, taxonomy: TaxonomyNode) -> anyhow::Result<i64> {
        let response = self
            .client()
            .create_taxonomy(CreateTaxonomyRequest {
                taxonomy: Some(taxonomy),
            })
            .await?
            .into_inner();
        match response.result {
            Some(create_taxonomy_response::Result::Id(id)) => Ok(id),
            Some(create_taxonomy_response::Result::Error(message)) => anyhow::bail!(message),
            None => anyhow::bail!("server returned an empty create-taxonomy response"),
        }
    }

    async fn update_taxonomy(&self, taxonomy: TaxonomyNode) -> anyhow::Result<()> {
        let response = self
            .client()
            .update_taxonomy(UpdateTaxonomyRequest {
                taxonomy: Some(taxonomy),
            })
            .await?
            .into_inner();
        match response.result {
            Some(update_taxonomy_response::Result::Success(true)) => Ok(()),
            Some(update_taxonomy_response::Result::Success(false)) => {
                anyhow::bail!("server rejected the taxonomy update")
            }
            Some(update_taxonomy_response::Result::Error(message)) => anyhow::bail!(message),
            None => anyhow::bail!("server returned an empty update-taxonomy response"),
        }
    }

    async fn delete_taxonomy(
        &self,
        id: i64,
        strategy: DeleteTaxonomyStrategy,
    ) -> anyhow::Result<()> {
        let response = self
            .client()
            .delete_taxonomy(DeleteTaxonomyRequest {
                id,
                strategy: strategy as i32,
            })
            .await?
            .into_inner();
        match response.result {
            Some(delete_taxonomy_response::Result::Success(true)) => Ok(()),
            Some(delete_taxonomy_response::Result::Success(false)) => {
                anyhow::bail!("server rejected the taxonomy deletion")
            }
            Some(delete_taxonomy_response::Result::Error(message)) => anyhow::bail!(message),
            None => anyhow::bail!("server returned an empty delete-taxonomy response"),
        }
    }

    async fn move_taxonomy(&self, id: i64, new_parent_id: Option<i64>) -> anyhow::Result<()> {
        let response = self
            .client()
            .move_taxonomy(MoveTaxonomyRequest {
                id,
                new_parent_id,
                new_sort_order: None,
            })
            .await?
            .into_inner();
        match response.result {
            Some(move_taxonomy_response::Result::Success(true)) => Ok(()),
            Some(move_taxonomy_response::Result::Success(false)) => {
                anyhow::bail!("server rejected the taxonomy move")
            }
            Some(move_taxonomy_response::Result::Error(message)) => anyhow::bail!(message),
            None => anyhow::bail!("server returned an empty move-taxonomy response"),
        }
    }

    async fn scale_recipe(
        &self,
        recipe_id: i64,
        target_form_id: i64,
    ) -> anyhow::Result<ScaledRecipe> {
        let response = self
            .client()
            .scale_recipe(ScaleRecipeRequest {
                recipe_id,
                target_form_id,
                custom_scaling_factor: None,
            })
            .await?
            .into_inner();
        match response.result {
            Some(scale_recipe_response::Result::ScaledRecipe(recipe)) => Ok(recipe),
            Some(scale_recipe_response::Result::Error(message)) => anyhow::bail!(message),
            None => anyhow::bail!("server returned an empty scaling response"),
        }
    }

    async fn photo(&self, photo_id: i64, thumbnail: bool) -> anyhow::Result<Vec<u8>> {
        let mut stream = self
            .client()
            .get_photo(GetPhotoRequest {
                photo_id,
                thumbnail,
            })
            .await?
            .into_inner();
        let mut bytes = Vec::new();

        while let Some(chunk) =
            tokio::time::timeout(self.request_timeout, stream.message()).await??
        {
            bytes.extend_from_slice(&chunk.chunk_data);
            if chunk.is_final_chunk {
                break;
            }
        }

        if bytes.is_empty() {
            anyhow::bail!("server returned an empty photo for photo {photo_id}");
        }
        Ok(bytes)
    }

    async fn upload_photo(
        &self,
        recipe_id: i64,
        original_filename: String,
        bytes: Vec<u8>,
        description: Option<String>,
    ) -> anyhow::Result<RecipePhoto> {
        const CHUNK_SIZE: usize = 256 * 1024;
        let chunk_count = bytes.len().div_ceil(CHUNK_SIZE);
        let chunks = bytes
            .chunks(CHUNK_SIZE)
            .enumerate()
            .map(|(index, chunk)| PhotoUploadChunk {
                recipe_id,
                original_filename: original_filename.clone(),
                chunk_data: chunk.to_vec(),
                chunk_index: index as i32,
                is_final_chunk: index + 1 == chunk_count,
                description: (index == 0).then(|| description.clone()).flatten(),
            })
            .collect::<Vec<_>>();
        let response = self
            .client()
            .upload_photo(tokio_stream::iter(chunks))
            .await?
            .into_inner();
        match response.result {
            Some(shared::photo_upload_response::Result::Photo(photo)) => Ok(photo),
            Some(shared::photo_upload_response::Result::Error(message)) => anyhow::bail!(message),
            None => anyhow::bail!("server returned an empty photo-upload response"),
        }
    }

    async fn delete_photo(&self, photo_id: i64) -> anyhow::Result<()> {
        let response = self
            .client()
            .delete_photo(DeletePhotoRequest { photo_id })
            .await?
            .into_inner();
        match response.result {
            Some(delete_photo_response::Result::Success(true)) => Ok(()),
            Some(delete_photo_response::Result::Success(false)) => {
                anyhow::bail!("server rejected photo deletion")
            }
            Some(delete_photo_response::Result::Error(message)) => anyhow::bail!(message),
            None => anyhow::bail!("server returned an empty delete-photo response"),
        }
    }

    async fn set_primary_photo(&self, recipe_id: i64, photo_id: i64) -> anyhow::Result<()> {
        let response = self
            .client()
            .set_primary_photo(SetPrimaryPhotoRequest {
                recipe_id,
                photo_id,
            })
            .await?
            .into_inner();
        match response.result {
            Some(set_primary_photo_response::Result::Success(true)) => Ok(()),
            Some(set_primary_photo_response::Result::Success(false)) => {
                anyhow::bail!("server rejected primary-photo update")
            }
            Some(set_primary_photo_response::Result::Error(message)) => anyhow::bail!(message),
            None => anyhow::bail!("server returned an empty set-primary-photo response"),
        }
    }
}

fn non_empty(value: String) -> Option<String> {
    let value = value.trim().to_owned();
    (!value.is_empty()).then_some(value)
}

fn non_empty_vec(value: String) -> Vec<String> {
    non_empty(value).into_iter().collect()
}

#[cfg(test)]
mod tests {
    use super::{GrpcRecipeApi, RecipeApi, RecipeFilters};
    use crate::config::ClientConfig;
    use shared::{DeleteTaxonomyStrategy, ShoppingListRecipeItem, TaxonomyNode, TaxonomyType};

    #[tokio::test]
    #[ignore = "requires RECIPE_TEST_SERVER and its seeded recipe data"]
    async fn live_detail_scaling_and_photo_contract() {
        let endpoint = std::env::var("RECIPE_TEST_SERVER")
            .expect("RECIPE_TEST_SERVER must contain a URL such as http://home-core:50051");
        let api = GrpcRecipeApi::connect(&ClientConfig::for_server(endpoint).unwrap())
            .await
            .unwrap();

        let detail = api.recipe(4).await.unwrap();
        let recipe = detail.recipe.unwrap();
        assert_eq!(recipe.name, "Classic Fruit Tart");
        assert!(recipe
            .ingredient_sets
            .iter()
            .flat_map(|set| &set.ingredients)
            .any(|ingredient| ingredient.sub_recipe_id == Some(3)));

        let search = api
            .recipes(RecipeFilters {
                query: "fruit".to_owned(),
                ..Default::default()
            })
            .await
            .unwrap();
        assert!(search.iter().any(|recipe| recipe.id == 4));

        let forms = api.baking_forms().await.unwrap();
        let target = forms
            .iter()
            .find(|form| form.name == "8\" Round Pan")
            .unwrap();
        let scaled = api.scale_recipe(4, target.id.unwrap()).await.unwrap();
        assert!(scaled.scaling_factor > 0.7 && scaled.scaling_factor < 0.9);
        assert!(!scaled.scaled_ingredient_sets.is_empty());

        let photo = api.photo(9, false).await.unwrap();
        assert!(photo.len() > 10_000);

        assert!(!api.master_ingredients().await.unwrap().is_empty());
        assert_eq!(api.baking_forms().await.unwrap().len(), 12);
        assert!(!api.measurement_units().await.unwrap().is_empty());
        assert!(!api
            .taxonomies(TaxonomyType::Category)
            .await
            .unwrap()
            .is_empty());

        let shopping = api
            .generate_shopping_list(vec![ShoppingListRecipeItem {
                recipe_id: 4,
                target_form_id: None,
                quantity: 2,
            }])
            .await
            .unwrap();
        assert!(!shopping.consolidated_ingredients.is_empty());
    }

    #[tokio::test]
    #[ignore = "requires RECIPE_TEST_SERVER and temporarily mutates its taxonomy data"]
    async fn live_taxonomy_mutation_contract_cleans_up_disposable_nodes() {
        let endpoint = std::env::var("RECIPE_TEST_SERVER")
            .expect("RECIPE_TEST_SERVER must contain a URL such as http://home-core:50051");
        let api = GrpcRecipeApi::connect(&ClientConfig::for_server(endpoint).unwrap())
            .await
            .unwrap();
        let suffix = format!(
            "{}_{}",
            std::process::id(),
            std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .unwrap()
                .as_millis()
        );
        let root_id = api
            .create_taxonomy(TaxonomyNode {
                taxonomy_type: TaxonomyType::Tag as i32,
                name: format!("_native_test_root_{suffix}"),
                ..Default::default()
            })
            .await
            .unwrap();
        let mut child_id = None;

        let exercise = async {
            let id = api
                .create_taxonomy(TaxonomyNode {
                    taxonomy_type: TaxonomyType::Tag as i32,
                    name: format!("_native_test_child_{suffix}"),
                    parent_id: Some(root_id),
                    ..Default::default()
                })
                .await?;
            child_id = Some(id);
            api.update_taxonomy(TaxonomyNode {
                id: Some(id),
                taxonomy_type: TaxonomyType::Tag as i32,
                name: format!("_native_test_renamed_{suffix}"),
                ..Default::default()
            })
            .await?;
            api.move_taxonomy(id, None).await?;
            anyhow::Ok(())
        }
        .await;

        if let Some(id) = child_id {
            let _ = api
                .delete_taxonomy(id, DeleteTaxonomyStrategy::Cascade)
                .await;
        }
        let _ = api
            .delete_taxonomy(root_id, DeleteTaxonomyStrategy::Cascade)
            .await;
        exercise.unwrap();
    }
}
