//! Recipe Client Library
//!
//! Provides a comprehensive client for the Recipe gRPC service with:
//! - Connection management and retry logic
//! - Client-side caching with TTL and LRU eviction
//! - Configuration management
//! - Error handling and type conversions
//!
//! # Example
//!
//! ```no_run
//! use client::{RecipeClient, config::ClientConfig};
//!
//! #[tokio::main]
//! async fn main() -> Result<(), Box<dyn std::error::Error>> {
//!     // Load configuration
//!     let config = ClientConfig::load_or_default("config.toml");
//!
//!     // Create client
//!     let mut client = RecipeClient::new(config).await?;
//!
//!     // List recipes
//!     let (recipes, total) = client.list_recipes(None, None).await?;
//!     println!("Found {} recipes", total);
//!
//!     Ok(())
//! }
//! ```

pub mod cache;
pub mod config;
pub mod grpc_client;

// Re-export commonly used types
pub use cache::{CacheError, CacheManager, CacheStats};
pub use config::{ClientConfig, ConfigError};
pub use grpc_client::{ClientError, ClientResult, RecipeClient};

// Re-export shared types for convenience
pub use shared::*;

// Note: The logic module is only used by main.rs and is not part of the library
