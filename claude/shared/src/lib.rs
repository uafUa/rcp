// Re-export generated proto code from standard OUT_DIR location
tonic::include_proto!("recipe");

// Re-export commonly used types for convenience
pub use recipe_service_client::RecipeServiceClient;
pub use recipe_service_server::{RecipeService, RecipeServiceServer};
