//! Client-side cache manager
//!
//! Provides thread-safe caching with TTL-based expiration, LRU eviction,
//! and memory management for recipes, search results, ingredients, and forms.

use std::collections::{HashMap, VecDeque};
use std::sync::{Arc, RwLock};
use std::time::{Duration, Instant};
use thiserror::Error;

use shared::{BakingForm, MasterIngredient, RecipeSummary, RecipeWithDetails, SearchResults};

/// Cache-related errors
#[derive(Error, Debug)]
pub enum CacheError {
    #[error("Cache is disabled")]
    Disabled,

    #[error("Item not found in cache")]
    NotFound,

    #[error("Cache lock error: {0}")]
    LockError(String),

    #[error("Item expired")]
    Expired,
}

/// A cached item with timestamp and access tracking
#[derive(Debug, Clone)]
struct CachedItem<T> {
    /// The cached value
    value: T,
    /// When the item was cached
    cached_at: Instant,
    /// Last access time for LRU
    last_accessed: Instant,
    /// Time-to-live duration
    ttl: Duration,
    /// Number of times accessed
    access_count: u64,
}

impl<T: Clone> CachedItem<T> {
    /// Create a new cached item
    fn new(value: T, ttl: Duration) -> Self {
        let now = Instant::now();
        Self {
            value,
            cached_at: now,
            last_accessed: now,
            ttl,
            access_count: 0,
        }
    }

    /// Check if the item has expired
    fn is_expired(&self) -> bool {
        self.cached_at.elapsed() > self.ttl
    }

    /// Get the value and update access statistics
    fn get(&mut self) -> T {
        self.last_accessed = Instant::now();
        self.access_count += 1;
        self.value.clone()
    }

    /// Get age of the item
    fn age(&self) -> Duration {
        self.cached_at.elapsed()
    }

    /// Get time since last access
    fn idle_time(&self) -> Duration {
        self.last_accessed.elapsed()
    }
}

/// LRU tracker for cache eviction
#[derive(Debug)]
struct LruTracker {
    /// Access order queue (oldest to newest)
    access_order: VecDeque<i64>,
    /// Maximum size
    max_size: usize,
}

impl LruTracker {
    fn new(max_size: usize) -> Self {
        Self {
            access_order: VecDeque::with_capacity(max_size),
            max_size,
        }
    }

    /// Record an access
    fn access(&mut self, id: i64) {
        // Remove if already present
        if let Some(pos) = self.access_order.iter().position(|&x| x == id) {
            self.access_order.remove(pos);
        }
        // Add to the end (most recent)
        self.access_order.push_back(id);
    }

    /// Get the least recently used ID if over capacity
    fn get_lru_to_evict(&self) -> Option<i64> {
        if self.access_order.len() > self.max_size {
            self.access_order.front().copied()
        } else {
            None
        }
    }

    /// Remove an ID from tracking
    fn remove(&mut self, id: i64) {
        if let Some(pos) = self.access_order.iter().position(|&x| x == id) {
            self.access_order.remove(pos);
        }
    }

    /// Clear all tracking
    fn clear(&mut self) {
        self.access_order.clear();
    }

    /// Get current size
    fn len(&self) -> usize {
        self.access_order.len()
    }
}

/// Cache manager for all client-side caches
#[derive(Debug, Clone)]
pub struct CacheManager {
    /// Whether caching is enabled
    enabled: bool,

    /// Recipe cache
    recipes: Arc<RwLock<HashMap<i64, CachedItem<RecipeWithDetails>>>>,
    recipe_lru: Arc<RwLock<LruTracker>>,
    recipe_ttl: Duration,
    max_recipes: usize,

    /// Search results cache (keyed by query hash)
    searches: Arc<RwLock<HashMap<String, CachedItem<SearchResults>>>>,
    search_lru: Arc<RwLock<LruTracker>>,
    search_ttl: Duration,
    max_searches: usize,

    /// Recipe list cache
    recipe_list: Arc<RwLock<Option<CachedItem<Vec<RecipeSummary>>>>>,

    /// Master ingredient cache
    ingredients: Arc<RwLock<HashMap<i64, CachedItem<MasterIngredient>>>>,
    ingredient_lru: Arc<RwLock<LruTracker>>,
    ingredient_ttl: Duration,
    max_ingredients: usize,

    /// Ingredient list cache
    ingredient_list: Arc<RwLock<Option<CachedItem<Vec<MasterIngredient>>>>>,

    /// Baking form cache
    forms: Arc<RwLock<HashMap<i64, CachedItem<BakingForm>>>>,
    form_lru: Arc<RwLock<LruTracker>>,
    form_ttl: Duration,
    max_forms: usize,

    /// Form list cache
    form_list: Arc<RwLock<Option<CachedItem<Vec<BakingForm>>>>>,
}

impl CacheManager {
    /// Create a new cache manager
    pub fn new(
        enabled: bool,
        recipe_ttl: Duration,
        search_ttl: Duration,
        ingredient_ttl: Duration,
        form_ttl: Duration,
        max_recipes: usize,
        max_searches: usize,
        max_ingredients: usize,
        max_forms: usize,
    ) -> Self {
        Self {
            enabled,
            recipes: Arc::new(RwLock::new(HashMap::new())),
            recipe_lru: Arc::new(RwLock::new(LruTracker::new(max_recipes))),
            recipe_ttl,
            max_recipes,
            searches: Arc::new(RwLock::new(HashMap::new())),
            search_lru: Arc::new(RwLock::new(LruTracker::new(max_searches))),
            search_ttl,
            max_searches,
            recipe_list: Arc::new(RwLock::new(None)),
            ingredients: Arc::new(RwLock::new(HashMap::new())),
            ingredient_lru: Arc::new(RwLock::new(LruTracker::new(max_ingredients))),
            ingredient_ttl,
            max_ingredients,
            ingredient_list: Arc::new(RwLock::new(None)),
            forms: Arc::new(RwLock::new(HashMap::new())),
            form_lru: Arc::new(RwLock::new(LruTracker::new(max_forms))),
            form_ttl,
            max_forms,
            form_list: Arc::new(RwLock::new(None)),
        }
    }

    /// Check if caching is enabled
    pub fn is_enabled(&self) -> bool {
        self.enabled
    }

    // ==================== Recipe Cache ====================

    /// Get a recipe from cache
    pub fn get_recipe(&self, id: i64) -> Result<RecipeWithDetails, CacheError> {
        if !self.enabled {
            return Err(CacheError::Disabled);
        }

        let mut cache = self
            .recipes
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        if let Some(item) = cache.get_mut(&id) {
            if item.is_expired() {
                cache.remove(&id);
                return Err(CacheError::Expired);
            }

            let mut lru = self
                .recipe_lru
                .write()
                .map_err(|e| CacheError::LockError(e.to_string()))?;
            lru.access(id);

            Ok(item.get())
        } else {
            Err(CacheError::NotFound)
        }
    }

    /// Put a recipe in cache
    pub fn put_recipe(&self, id: i64, recipe: RecipeWithDetails) -> Result<(), CacheError> {
        if !self.enabled {
            return Ok(());
        }

        let mut cache = self
            .recipes
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        let mut lru = self
            .recipe_lru
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        // Check if we need to evict
        if let Some(lru_id) = lru.get_lru_to_evict() {
            cache.remove(&lru_id);
            lru.remove(lru_id);
        }

        cache.insert(id, CachedItem::new(recipe, self.recipe_ttl));
        lru.access(id);

        Ok(())
    }

    /// Invalidate a specific recipe
    pub fn invalidate_recipe(&self, id: i64) -> Result<(), CacheError> {
        let mut cache = self
            .recipes
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        cache.remove(&id);

        let mut lru = self
            .recipe_lru
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;
        lru.remove(id);

        Ok(())
    }

    /// Get cached recipe list
    pub fn get_recipe_list(&self) -> Result<Vec<RecipeSummary>, CacheError> {
        if !self.enabled {
            return Err(CacheError::Disabled);
        }

        let mut cache = self
            .recipe_list
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        if let Some(item) = cache.as_mut() {
            if item.is_expired() {
                *cache = None;
                return Err(CacheError::Expired);
            }
            Ok(item.get())
        } else {
            Err(CacheError::NotFound)
        }
    }

    /// Put recipe list in cache
    pub fn put_recipe_list(&self, recipes: Vec<RecipeSummary>) -> Result<(), CacheError> {
        if !self.enabled {
            return Ok(());
        }

        let mut cache = self
            .recipe_list
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        *cache = Some(CachedItem::new(recipes, self.recipe_ttl));
        Ok(())
    }

    /// Invalidate recipe list cache
    pub fn invalidate_recipe_list(&self) -> Result<(), CacheError> {
        let mut cache = self
            .recipe_list
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        *cache = None;
        Ok(())
    }

    // ==================== Search Cache ====================

    /// Generate a cache key for search parameters
    pub fn search_cache_key(query: &str, filters: &str) -> String {
        format!("{}::{}", query, filters)
    }

    /// Get search results from cache
    pub fn get_search_results(&self, key: &str) -> Result<SearchResults, CacheError> {
        if !self.enabled {
            return Err(CacheError::Disabled);
        }

        let mut cache = self
            .searches
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        if let Some(item) = cache.get_mut(key) {
            if item.is_expired() {
                cache.remove(key);
                return Err(CacheError::Expired);
            }
            Ok(item.get())
        } else {
            Err(CacheError::NotFound)
        }
    }

    /// Put search results in cache
    pub fn put_search_results(
        &self,
        key: String,
        results: SearchResults,
    ) -> Result<(), CacheError> {
        if !self.enabled {
            return Ok(());
        }

        let mut cache = self
            .searches
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        // Simple size check - remove oldest if over limit
        if cache.len() >= self.max_searches {
            if let Some(oldest_key) = cache
                .iter()
                .min_by_key(|(_, item)| item.cached_at)
                .map(|(k, _)| k.clone())
            {
                cache.remove(&oldest_key);
            }
        }

        cache.insert(key, CachedItem::new(results, self.search_ttl));
        Ok(())
    }

    /// Clear all search results
    pub fn invalidate_all_searches(&self) -> Result<(), CacheError> {
        let mut cache = self
            .searches
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        cache.clear();
        Ok(())
    }

    // ==================== Ingredient Cache ====================

    /// Get a master ingredient from cache
    pub fn get_ingredient(&self, id: i64) -> Result<MasterIngredient, CacheError> {
        if !self.enabled {
            return Err(CacheError::Disabled);
        }

        let mut cache = self
            .ingredients
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        if let Some(item) = cache.get_mut(&id) {
            if item.is_expired() {
                cache.remove(&id);
                return Err(CacheError::Expired);
            }

            let mut lru = self
                .ingredient_lru
                .write()
                .map_err(|e| CacheError::LockError(e.to_string()))?;
            lru.access(id);

            Ok(item.get())
        } else {
            Err(CacheError::NotFound)
        }
    }

    /// Put a master ingredient in cache
    pub fn put_ingredient(&self, id: i64, ingredient: MasterIngredient) -> Result<(), CacheError> {
        if !self.enabled {
            return Ok(());
        }

        let mut cache = self
            .ingredients
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        let mut lru = self
            .ingredient_lru
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        // Check if we need to evict
        if let Some(lru_id) = lru.get_lru_to_evict() {
            cache.remove(&lru_id);
            lru.remove(lru_id);
        }

        cache.insert(id, CachedItem::new(ingredient, self.ingredient_ttl));
        lru.access(id);

        Ok(())
    }

    /// Get cached ingredient list
    pub fn get_ingredient_list(&self) -> Result<Vec<MasterIngredient>, CacheError> {
        if !self.enabled {
            return Err(CacheError::Disabled);
        }

        let mut cache = self
            .ingredient_list
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        if let Some(item) = cache.as_mut() {
            if item.is_expired() {
                *cache = None;
                return Err(CacheError::Expired);
            }
            Ok(item.get())
        } else {
            Err(CacheError::NotFound)
        }
    }

    /// Put ingredient list in cache
    pub fn put_ingredient_list(
        &self,
        ingredients: Vec<MasterIngredient>,
    ) -> Result<(), CacheError> {
        if !self.enabled {
            return Ok(());
        }

        let mut cache = self
            .ingredient_list
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        *cache = Some(CachedItem::new(ingredients, self.ingredient_ttl));
        Ok(())
    }

    /// Invalidate ingredient cache
    pub fn invalidate_ingredient(&self, id: i64) -> Result<(), CacheError> {
        let mut cache = self
            .ingredients
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        cache.remove(&id);

        let mut lru = self
            .ingredient_lru
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;
        lru.remove(id);

        Ok(())
    }

    /// Invalidate ingredient list cache
    pub fn invalidate_ingredient_list(&self) -> Result<(), CacheError> {
        let mut cache = self
            .ingredient_list
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        *cache = None;
        Ok(())
    }

    // ==================== Form Cache ====================

    /// Get a baking form from cache
    pub fn get_form(&self, id: i64) -> Result<BakingForm, CacheError> {
        if !self.enabled {
            return Err(CacheError::Disabled);
        }

        let mut cache = self
            .forms
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        if let Some(item) = cache.get_mut(&id) {
            if item.is_expired() {
                cache.remove(&id);
                return Err(CacheError::Expired);
            }

            let mut lru = self
                .form_lru
                .write()
                .map_err(|e| CacheError::LockError(e.to_string()))?;
            lru.access(id);

            Ok(item.get())
        } else {
            Err(CacheError::NotFound)
        }
    }

    /// Put a baking form in cache
    pub fn put_form(&self, id: i64, form: BakingForm) -> Result<(), CacheError> {
        if !self.enabled {
            return Ok(());
        }

        let mut cache = self
            .forms
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        let mut lru = self
            .form_lru
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        // Check if we need to evict
        if let Some(lru_id) = lru.get_lru_to_evict() {
            cache.remove(&lru_id);
            lru.remove(lru_id);
        }

        cache.insert(id, CachedItem::new(form, self.form_ttl));
        lru.access(id);

        Ok(())
    }

    /// Get cached form list
    pub fn get_form_list(&self) -> Result<Vec<BakingForm>, CacheError> {
        if !self.enabled {
            return Err(CacheError::Disabled);
        }

        let mut cache = self
            .form_list
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        if let Some(item) = cache.as_mut() {
            if item.is_expired() {
                *cache = None;
                return Err(CacheError::Expired);
            }
            Ok(item.get())
        } else {
            Err(CacheError::NotFound)
        }
    }

    /// Put form list in cache
    pub fn put_form_list(&self, forms: Vec<BakingForm>) -> Result<(), CacheError> {
        if !self.enabled {
            return Ok(());
        }

        let mut cache = self
            .form_list
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        *cache = Some(CachedItem::new(forms, self.form_ttl));
        Ok(())
    }

    /// Invalidate form cache
    pub fn invalidate_form(&self, id: i64) -> Result<(), CacheError> {
        let mut cache = self
            .forms
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        cache.remove(&id);

        let mut lru = self
            .form_lru
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;
        lru.remove(id);

        Ok(())
    }

    /// Invalidate form list cache
    pub fn invalidate_form_list(&self) -> Result<(), CacheError> {
        let mut cache = self
            .form_list
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?;

        *cache = None;
        Ok(())
    }

    // ==================== Cache Management ====================

    /// Clear all caches
    pub fn clear_all(&self) -> Result<(), CacheError> {
        self.recipes
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?
            .clear();

        self.recipe_lru
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?
            .clear();

        self.searches
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?
            .clear();

        *self
            .recipe_list
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))? = None;

        self.ingredients
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?
            .clear();

        self.ingredient_lru
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?
            .clear();

        *self
            .ingredient_list
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))? = None;

        self.forms
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?
            .clear();

        self.form_lru
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))?
            .clear();

        *self
            .form_list
            .write()
            .map_err(|e| CacheError::LockError(e.to_string()))? = None;

        Ok(())
    }

    /// Clean up expired entries
    pub fn cleanup_expired(&self) -> Result<(), CacheError> {
        // Clean recipes
        {
            let mut cache = self
                .recipes
                .write()
                .map_err(|e| CacheError::LockError(e.to_string()))?;

            let expired_ids: Vec<i64> = cache
                .iter()
                .filter(|(_, item)| item.is_expired())
                .map(|(id, _)| *id)
                .collect();

            for id in expired_ids {
                cache.remove(&id);
            }
        }

        // Clean searches
        {
            let mut cache = self
                .searches
                .write()
                .map_err(|e| CacheError::LockError(e.to_string()))?;

            let expired_keys: Vec<String> = cache
                .iter()
                .filter(|(_, item)| item.is_expired())
                .map(|(key, _)| key.clone())
                .collect();

            for key in expired_keys {
                cache.remove(&key);
            }
        }

        // Clean ingredients
        {
            let mut cache = self
                .ingredients
                .write()
                .map_err(|e| CacheError::LockError(e.to_string()))?;

            let expired_ids: Vec<i64> = cache
                .iter()
                .filter(|(_, item)| item.is_expired())
                .map(|(id, _)| *id)
                .collect();

            for id in expired_ids {
                cache.remove(&id);
            }
        }

        // Clean forms
        {
            let mut cache = self
                .forms
                .write()
                .map_err(|e| CacheError::LockError(e.to_string()))?;

            let expired_ids: Vec<i64> = cache
                .iter()
                .filter(|(_, item)| item.is_expired())
                .map(|(id, _)| *id)
                .collect();

            for id in expired_ids {
                cache.remove(&id);
            }
        }

        Ok(())
    }

    /// Get cache statistics
    pub fn stats(&self) -> CacheStats {
        let recipes_count = self.recipes.read().map(|c| c.len()).unwrap_or(0);
        let searches_count = self.searches.read().map(|c| c.len()).unwrap_or(0);
        let ingredients_count = self.ingredients.read().map(|c| c.len()).unwrap_or(0);
        let forms_count = self.forms.read().map(|c| c.len()).unwrap_or(0);

        CacheStats {
            enabled: self.enabled,
            recipes_cached: recipes_count,
            searches_cached: searches_count,
            ingredients_cached: ingredients_count,
            forms_cached: forms_count,
            max_recipes: self.max_recipes,
            max_searches: self.max_searches,
            max_ingredients: self.max_ingredients,
            max_forms: self.max_forms,
        }
    }
}

/// Cache statistics
#[derive(Debug, Clone)]
pub struct CacheStats {
    pub enabled: bool,
    pub recipes_cached: usize,
    pub searches_cached: usize,
    pub ingredients_cached: usize,
    pub forms_cached: usize,
    pub max_recipes: usize,
    pub max_searches: usize,
    pub max_ingredients: usize,
    pub max_forms: usize,
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_cached_item_expiry() {
        let item = CachedItem::new("test".to_string(), Duration::from_millis(10));
        assert!(!item.is_expired());
        std::thread::sleep(Duration::from_millis(20));
        assert!(item.is_expired());
    }

    #[test]
    fn test_lru_tracker() {
        let mut lru = LruTracker::new(3);
        lru.access(1);
        lru.access(2);
        lru.access(3);
        assert_eq!(lru.len(), 3);

        lru.access(4);
        assert_eq!(lru.get_lru_to_evict(), Some(1));

        lru.remove(1);
        assert_eq!(lru.len(), 3);
    }
}
