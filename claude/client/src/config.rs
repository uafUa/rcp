//! Client configuration management
//!
//! Provides configuration loading from files with sensible defaults.
//! Configuration includes server connection settings and cache parameters.

use serde::{Deserialize, Serialize};
use std::path::Path;
use std::time::Duration;
use thiserror::Error;

/// Client configuration errors
#[derive(Error, Debug)]
pub enum ConfigError {
    #[error("Failed to read config file: {0}")]
    ReadError(#[from] std::io::Error),

    #[error("Failed to parse config file: {0}")]
    ParseError(#[from] toml::de::Error),

    #[error("Failed to serialize config: {0}")]
    SerializeError(#[from] toml::ser::Error),
}

/// Main client configuration
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ClientConfig {
    /// Server connection settings
    pub server: ServerConfig,

    /// Cache configuration
    pub cache: CacheConfig,

    /// Connection retry settings
    pub retry: RetryConfig,

    /// Request timeout settings
    pub timeout: TimeoutConfig,
}

/// Server connection configuration
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ServerConfig {
    /// Server address (e.g., "http://127.0.0.1:50051")
    pub address: String,

    /// Enable TLS for secure connections
    #[serde(default)]
    pub use_tls: bool,

    /// TLS certificate path (if use_tls is true)
    pub tls_cert_path: Option<String>,

    /// Maximum message size in bytes (default: 4MB)
    #[serde(default = "default_max_message_size")]
    pub max_message_size: usize,
}

/// Cache configuration
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct CacheConfig {
    /// Enable client-side caching
    #[serde(default = "default_true")]
    pub enabled: bool,

    /// Recipe cache TTL in seconds
    #[serde(default = "default_recipe_ttl")]
    pub recipe_ttl_secs: u64,

    /// Search results cache TTL in seconds
    #[serde(default = "default_search_ttl")]
    pub search_ttl_secs: u64,

    /// Master ingredient cache TTL in seconds
    #[serde(default = "default_ingredient_ttl")]
    pub ingredient_ttl_secs: u64,

    /// Baking form cache TTL in seconds
    #[serde(default = "default_form_ttl")]
    pub form_ttl_secs: u64,

    /// Maximum number of cached recipes
    #[serde(default = "default_max_recipes")]
    pub max_cached_recipes: usize,

    /// Maximum number of cached search results
    #[serde(default = "default_max_searches")]
    pub max_cached_searches: usize,

    /// Maximum number of cached ingredients
    #[serde(default = "default_max_ingredients")]
    pub max_cached_ingredients: usize,

    /// Maximum number of cached forms
    #[serde(default = "default_max_forms")]
    pub max_cached_forms: usize,
}

/// Connection retry configuration
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct RetryConfig {
    /// Enable automatic retries on connection failure
    #[serde(default = "default_true")]
    pub enabled: bool,

    /// Maximum number of retry attempts
    #[serde(default = "default_max_retries")]
    pub max_attempts: u32,

    /// Initial retry delay in milliseconds
    #[serde(default = "default_initial_delay")]
    pub initial_delay_ms: u64,

    /// Maximum retry delay in milliseconds
    #[serde(default = "default_max_delay")]
    pub max_delay_ms: u64,

    /// Backoff multiplier for exponential backoff
    #[serde(default = "default_backoff_multiplier")]
    pub backoff_multiplier: f64,
}

/// Request timeout configuration
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct TimeoutConfig {
    /// Default request timeout in seconds
    #[serde(default = "default_request_timeout")]
    pub request_timeout_secs: u64,

    /// Upload timeout in seconds (for photo uploads)
    #[serde(default = "default_upload_timeout")]
    pub upload_timeout_secs: u64,

    /// Download timeout in seconds (for photo downloads)
    #[serde(default = "default_download_timeout")]
    pub download_timeout_secs: u64,
}

// Default value functions
fn default_true() -> bool {
    true
}

fn default_max_message_size() -> usize {
    4 * 1024 * 1024 // 4MB
}

fn default_recipe_ttl() -> u64 {
    300 // 5 minutes
}

fn default_search_ttl() -> u64 {
    120 // 2 minutes
}

fn default_ingredient_ttl() -> u64 {
    600 // 10 minutes
}

fn default_form_ttl() -> u64 {
    3600 // 1 hour
}

fn default_max_recipes() -> usize {
    100
}

fn default_max_searches() -> usize {
    50
}

fn default_max_ingredients() -> usize {
    500
}

fn default_max_forms() -> usize {
    100
}

fn default_max_retries() -> u32 {
    3
}

fn default_initial_delay() -> u64 {
    100
}

fn default_max_delay() -> u64 {
    5000
}

fn default_backoff_multiplier() -> f64 {
    2.0
}

fn default_request_timeout() -> u64 {
    30
}

fn default_upload_timeout() -> u64 {
    120
}

fn default_download_timeout() -> u64 {
    60
}

impl Default for ClientConfig {
    fn default() -> Self {
        Self {
            server: ServerConfig::default(),
            cache: CacheConfig::default(),
            retry: RetryConfig::default(),
            timeout: TimeoutConfig::default(),
        }
    }
}

impl Default for ServerConfig {
    fn default() -> Self {
        Self {
            address: "http://127.0.0.1:50051".to_string(),
            use_tls: false,
            tls_cert_path: None,
            max_message_size: default_max_message_size(),
        }
    }
}

impl Default for CacheConfig {
    fn default() -> Self {
        Self {
            enabled: true,
            recipe_ttl_secs: default_recipe_ttl(),
            search_ttl_secs: default_search_ttl(),
            ingredient_ttl_secs: default_ingredient_ttl(),
            form_ttl_secs: default_form_ttl(),
            max_cached_recipes: default_max_recipes(),
            max_cached_searches: default_max_searches(),
            max_cached_ingredients: default_max_ingredients(),
            max_cached_forms: default_max_forms(),
        }
    }
}

impl Default for RetryConfig {
    fn default() -> Self {
        Self {
            enabled: true,
            max_attempts: default_max_retries(),
            initial_delay_ms: default_initial_delay(),
            max_delay_ms: default_max_delay(),
            backoff_multiplier: default_backoff_multiplier(),
        }
    }
}

impl Default for TimeoutConfig {
    fn default() -> Self {
        Self {
            request_timeout_secs: default_request_timeout(),
            upload_timeout_secs: default_upload_timeout(),
            download_timeout_secs: default_download_timeout(),
        }
    }
}

impl ClientConfig {
    /// Load configuration from a TOML file
    ///
    /// # Arguments
    /// * `path` - Path to the configuration file
    ///
    /// # Returns
    /// Loaded configuration or an error
    pub fn load_from_file<P: AsRef<Path>>(path: P) -> Result<Self, ConfigError> {
        let content = std::fs::read_to_string(path)?;
        let config: ClientConfig = toml::from_str(&content)?;
        Ok(config)
    }

    /// Save configuration to a TOML file
    ///
    /// # Arguments
    /// * `path` - Path where to save the configuration
    ///
    /// # Returns
    /// Success or an error
    pub fn save_to_file<P: AsRef<Path>>(&self, path: P) -> Result<(), ConfigError> {
        let content = toml::to_string_pretty(self)?;
        std::fs::write(path, content)?;
        Ok(())
    }

    /// Load configuration from file, or use defaults if file doesn't exist
    ///
    /// # Arguments
    /// * `path` - Path to the configuration file
    ///
    /// # Returns
    /// Loaded or default configuration
    pub fn load_or_default<P: AsRef<Path>>(path: P) -> Self {
        Self::load_from_file(path).unwrap_or_default()
    }

    /// Get recipe cache TTL as Duration
    pub fn recipe_cache_ttl(&self) -> Duration {
        Duration::from_secs(self.cache.recipe_ttl_secs)
    }

    /// Get search cache TTL as Duration
    pub fn search_cache_ttl(&self) -> Duration {
        Duration::from_secs(self.cache.search_ttl_secs)
    }

    /// Get ingredient cache TTL as Duration
    pub fn ingredient_cache_ttl(&self) -> Duration {
        Duration::from_secs(self.cache.ingredient_ttl_secs)
    }

    /// Get form cache TTL as Duration
    pub fn form_cache_ttl(&self) -> Duration {
        Duration::from_secs(self.cache.form_ttl_secs)
    }

    /// Get request timeout as Duration
    pub fn request_timeout(&self) -> Duration {
        Duration::from_secs(self.timeout.request_timeout_secs)
    }

    /// Get upload timeout as Duration
    pub fn upload_timeout(&self) -> Duration {
        Duration::from_secs(self.timeout.upload_timeout_secs)
    }

    /// Get download timeout as Duration
    pub fn download_timeout(&self) -> Duration {
        Duration::from_secs(self.timeout.download_timeout_secs)
    }

    /// Get initial retry delay as Duration
    pub fn initial_retry_delay(&self) -> Duration {
        Duration::from_millis(self.retry.initial_delay_ms)
    }

    /// Get max retry delay as Duration
    pub fn max_retry_delay(&self) -> Duration {
        Duration::from_millis(self.retry.max_delay_ms)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_default_config() {
        let config = ClientConfig::default();
        assert_eq!(config.server.address, "http://127.0.0.1:50051");
        assert!(config.cache.enabled);
        assert!(config.retry.enabled);
    }

    #[test]
    fn test_config_serialization() {
        let config = ClientConfig::default();
        let toml_str = toml::to_string_pretty(&config).unwrap();
        assert!(toml_str.contains("address"));
        assert!(toml_str.contains("127.0.0.1:50051"));
    }

    #[test]
    fn test_config_deserialization() {
        let toml_str = r#"
            [server]
            address = "http://localhost:8080"
            use_tls = false
            max_message_size = 8388608

            [cache]
            enabled = true
            recipe_ttl_secs = 300
            search_ttl_secs = 120
            ingredient_ttl_secs = 600
            form_ttl_secs = 3600
            max_cached_recipes = 100
            max_cached_searches = 50
            max_cached_ingredients = 500
            max_cached_forms = 100

            [retry]
            enabled = true
            max_attempts = 3
            initial_delay_ms = 100
            max_delay_ms = 5000
            backoff_multiplier = 2.0

            [timeout]
            request_timeout_secs = 30
            upload_timeout_secs = 120
            download_timeout_secs = 60
        "#;

        let config: ClientConfig = toml::from_str(toml_str).unwrap();
        assert_eq!(config.server.address, "http://localhost:8080");
        assert_eq!(config.cache.recipe_ttl_secs, 300);
        assert_eq!(config.retry.max_attempts, 3);
    }
}
