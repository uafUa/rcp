use anyhow::Context;
use tokio::runtime::{Handle, Runtime};

/// Owns the async runtime for the full lifetime of the Slint event loop.
pub struct ClientRuntime {
    runtime: Runtime,
}

impl ClientRuntime {
    pub fn new() -> anyhow::Result<Self> {
        let runtime = tokio::runtime::Builder::new_multi_thread()
            .enable_all()
            .thread_name("recipe-client-worker")
            .build()
            .context("failed to create Tokio runtime")?;
        Ok(Self { runtime })
    }

    pub fn handle(&self) -> Handle {
        self.runtime.handle().clone()
    }
}
