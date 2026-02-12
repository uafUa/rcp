//! Recipe Client - Main Entry Point
//!
//! A modern desktop application for managing recipes, ingredients, and baking forms.
//! Built with Slint UI framework and gRPC for server communication.

use slint::ComponentHandle;
use std::sync::Arc;
use tokio::sync::RwLock;

use client::{config::ClientConfig, RecipeClient};

mod logic;
use logic::{setup_callbacks, AppState, AppWindow};

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    // Initialize logging
    tracing_subscriber::fmt()
        .with_max_level(tracing::Level::INFO)
        .with_target(false)
        .with_thread_ids(false)
        .with_file(false)
        .with_line_number(false)
        .init();

    tracing::info!("Starting Recipe Client Application...");

    // Load configuration
    let config_path = std::env::args()
        .nth(1)
        .unwrap_or_else(|| "config.toml".to_string());

    let config = ClientConfig::load_or_default(&config_path);
    tracing::info!("Loaded configuration from: {}", config_path);
    tracing::info!("Server: {}", config.server.address);
    tracing::info!("Cache enabled: {}", config.cache.enabled);

    // Create gRPC client with retry logic
    tracing::info!("Connecting to server...");
    let client = match RecipeClient::new(config.clone()).await {
        Ok(client) => {
            tracing::info!("✓ Connected to server successfully");
            client
        }
        Err(e) => {
            tracing::error!("✗ Failed to connect to server: {}", e);
            eprintln!("\n=== Connection Error ===");
            eprintln!(
                "Could not connect to Recipe Server at: {}",
                config.server.address
            );
            eprintln!("Error: {}", e);
            eprintln!("\nPlease ensure:");
            eprintln!("  1. The server is running");
            eprintln!("  2. The server address in config.toml is correct");
            eprintln!("  3. No firewall is blocking the connection");
            eprintln!("\nTo start the server, run:");
            eprintln!("  cargo run --bin recipe-server");
            return Err(e.into());
        }
    };

    // Verify connection
    let mut client_check = client.clone();
    match client_check.check_connection().await {
        Ok(true) => tracing::info!("✓ Server connection verified"),
        Ok(false) => tracing::warn!("⚠ Server connection may be unstable"),
        Err(e) => tracing::warn!("⚠ Connection check failed: {}", e),
    }

    // Display cache statistics
    let cache_stats = client.cache_stats();
    tracing::info!("Cache configuration:");
    tracing::info!("  Recipes: {} max", cache_stats.max_recipes);
    tracing::info!("  Searches: {} max", cache_stats.max_searches);
    tracing::info!("  Ingredients: {} max", cache_stats.max_ingredients);
    tracing::info!("  Forms: {} max", cache_stats.max_forms);

    // Create Slint UI
    tracing::info!("Initializing UI...");
    let ui = AppWindow::new()?;
    tracing::info!("✓ UI initialized");

    // Create application state
    let state = Arc::new(RwLock::new(AppState::new(client.clone(), ui.as_weak())));

    // Set up UI callbacks
    setup_callbacks(&ui, state.clone());
    tracing::info!("✓ UI callbacks configured");

    // Start background cache cleanup task
    let cleanup_client = client.clone();
    tokio::spawn(async move {
        let mut interval = tokio::time::interval(tokio::time::Duration::from_secs(300)); // 5 minutes
        loop {
            interval.tick().await;
            match cleanup_client.cleanup_cache() {
                Ok(()) => {
                    tracing::debug!("Cache cleanup completed");
                }
                Err(e) => tracing::warn!("Cache cleanup error: {}", e),
            }
        }
    });

    // Initial data load
    tracing::info!("Loading initial data...");
    {
        let mut state = state.write().await;
        if let Err(e) = state.refresh_recipes().await {
            tracing::warn!("Initial recipe load failed: {}", e);
        }
    }

    // Run the UI event loop
    tracing::info!("✓ Application ready");
    tracing::info!("==========================================");
    tracing::info!("Recipe Manager is now running!");
    tracing::info!("Use the navigation bar to browse:");
    tracing::info!("  - Recipes: View and manage your recipes");
    tracing::info!("  - Ingredients: Browse master ingredients");
    tracing::info!("  - Forms: Manage baking forms");
    tracing::info!("  - Shopping List: Generate shopping lists");
    tracing::info!("==========================================");

    ui.run()?;

    tracing::info!("Application shutting down...");
    Ok(())
}
