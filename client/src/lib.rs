mod api;
mod config;
mod platform;
mod recipe_import;
mod runtime;
mod state;
mod view_model;

slint::include_modules!();

use anyhow::Context;
use config::ClientConfig;
use platform::set_resume_handler;
use runtime::ClientRuntime;
use state::AppController;
use std::sync::Arc;
use tracing_subscriber::EnvFilter;

pub fn run() -> anyhow::Result<()> {
    init_logging();

    let config = ClientConfig::from_environment_and_args()?;
    let ui = AppWindow::new().context("failed to create the application window")?;
    let runtime = ClientRuntime::new()?;
    let controller = AppController::new(ui.as_weak(), runtime.handle(), config);

    #[cfg(target_os = "android")]
    {
        let controller = Arc::downgrade(&controller);
        platform::set_import_file_handler(move |selection| {
            if let Some(controller) = controller.upgrade() {
                controller.handle_import_file_selection(selection);
            }
        });
    }

    controller.bind_callbacks(&ui);
    controller.start();
    let controller = Arc::downgrade(&controller);
    set_resume_handler(move || {
        if let Some(controller) = controller.upgrade() {
            controller.refresh();
        }
    });
    ui.run().context("Slint event loop failed")
}

fn init_logging() {
    let filter = EnvFilter::try_from_default_env().unwrap_or_else(|_| EnvFilter::new("info"));
    let _ = tracing_subscriber::fmt().with_env_filter(filter).try_init();
}

#[cfg(target_os = "android")]
#[unsafe(no_mangle)]
fn android_main(app: slint::android::AndroidApp) {
    use std::cell::Cell;

    platform::set_android_app(app.clone());
    if std::env::var_os("RECIPE_CLIENT_CONFIG").is_none() {
        if let Some(data_path) = app.internal_data_path() {
            std::env::set_var("RECIPE_CLIENT_CONFIG", data_path.join("client.toml"));
        }
    }
    let has_resumed = Cell::new(false);
    slint::android::init_with_event_listener(app, move |event| {
        if matches!(
            event,
            slint::android::android_activity::PollEvent::Main(
                slint::android::android_activity::MainEvent::Resume { .. }
            )
        ) && has_resumed.replace(true)
        {
            platform::notify_resumed();
        }
    })
    .expect("failed to initialize Android Slint backend");
    run().expect("native recipe client failed");
}

/// Entry point for the thin Xcode host that will package the Rust library.
#[cfg(target_os = "ios")]
#[unsafe(no_mangle)]
pub extern "C" fn recipe_client_main() {
    run().expect("native recipe client failed");
}
