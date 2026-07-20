use std::path::PathBuf;

pub(crate) fn can_pick_import_file() -> bool {
    #[cfg(target_os = "windows")]
    {
        true
    }
    #[cfg(target_os = "android")]
    {
        android::can_pick_import_file()
    }
    #[cfg(not(any(target_os = "windows", target_os = "android")))]
    {
        false
    }
}

#[cfg(target_os = "windows")]
pub(crate) fn pick_import_file() -> anyhow::Result<Option<PathBuf>> {
    Ok(rfd::FileDialog::new()
        .set_title("Choose recipe import")
        .add_filter("Recipe import", &["json", "jsonl", "zip"])
        .pick_file())
}

#[cfg(target_os = "android")]
pub(crate) fn pick_import_file() -> anyhow::Result<()> {
    android::pick_import_file()
}

#[cfg(not(any(target_os = "windows", target_os = "android")))]
pub(crate) fn pick_import_file() -> anyhow::Result<Option<PathBuf>> {
    anyhow::bail!(
        "A native import picker is not available on this platform yet. Enter an accessible JSON, JSONL, or ZIP path."
    )
}

#[cfg(target_os = "android")]
pub(crate) use android::{set_android_app, set_import_file_handler};

#[cfg(target_os = "android")]
mod android {
    use std::sync::{Arc, Mutex, OnceLock};

    use anyhow::Context;
    use jni::{
        errors::LogErrorAndDefault,
        jni_sig, jni_str,
        objects::{JObject, JString},
        Env, EnvUnowned, JavaVM,
    };
    use slint::android::AndroidApp;

    use super::PathBuf;

    type Selection = Result<Option<PathBuf>, String>;
    type SelectionHandler = Arc<dyn Fn(Selection) + Send + Sync>;

    static ANDROID_APP: OnceLock<Mutex<Option<AndroidApp>>> = OnceLock::new();
    static SELECTION_HANDLER: OnceLock<Mutex<Option<SelectionHandler>>> = OnceLock::new();

    pub(crate) fn set_android_app(app: AndroidApp) {
        let slot = ANDROID_APP.get_or_init(|| Mutex::new(None));
        *slot.lock().expect("Android app handle lock poisoned") = Some(app);
    }

    pub(crate) fn set_import_file_handler(handler: impl Fn(Selection) + Send + Sync + 'static) {
        let slot = SELECTION_HANDLER.get_or_init(|| Mutex::new(None));
        *slot.lock().expect("import selection handler lock poisoned") = Some(Arc::new(handler));
    }

    pub(super) fn can_pick_import_file() -> bool {
        with_activity(|env, activity| {
            let class = env.get_object_class(activity)?;
            match env.get_method_id(class, jni_str!("chooseRecipeImport"), jni_sig!("()V")) {
                Ok(_) => Ok(true),
                Err(_) => Ok(false),
            }
        })
        .unwrap_or(false)
    }

    pub(super) fn pick_import_file() -> anyhow::Result<()> {
        with_activity(|env, activity| {
            env.call_method(
                activity,
                jni_str!("chooseRecipeImport"),
                jni_sig!("()V"),
                &[],
            )?;
            Ok(())
        })
        .context("failed to open the Android document picker")
    }

    fn with_activity<T>(
        callback: impl FnOnce(&mut Env<'_>, &JObject<'_>) -> jni::errors::Result<T>,
    ) -> anyhow::Result<T> {
        // NativeActivity may be recreated while Android keeps the process alive.
        let app = ANDROID_APP
            .get()
            .and_then(|slot| {
                slot.lock()
                    .expect("Android app handle lock poisoned")
                    .clone()
            })
            .context("Android activity is not initialized")?;
        let vm = unsafe { JavaVM::from_raw(app.vm_as_ptr().cast()) };
        vm.attach_current_thread(|env| {
            let activity = unsafe { JObject::from_raw(env, app.activity_as_ptr().cast()) };
            callback(env, &activity)
        })
        .context("Android activity method failed")
    }

    fn notify_selection(selection: Selection) {
        let handler = SELECTION_HANDLER.get().and_then(|slot| {
            slot.lock()
                .expect("import selection handler lock poisoned")
                .clone()
        });
        if let Some(handler) = handler {
            handler(selection);
        }
    }

    #[unsafe(no_mangle)]
    pub extern "system" fn Java_net_reciperoom_client_RecipeActivity_nativeImportSelected(
        mut env: EnvUnowned<'_>,
        _activity: JObject<'_>,
        path: JString<'_>,
    ) {
        env.with_env(|env| -> jni::errors::Result<()> {
            let selection = path
                .mutf8_chars(env)
                .map(|path| Some(PathBuf::from(path.to_str().into_owned())))
                .map_err(|error| format!("Could not read selected import path: {error}"));
            notify_selection(selection);
            Ok(())
        })
        .resolve::<LogErrorAndDefault>();
    }

    #[unsafe(no_mangle)]
    pub extern "system" fn Java_net_reciperoom_client_RecipeActivity_nativeImportSelectionFailed(
        mut env: EnvUnowned<'_>,
        _activity: JObject<'_>,
        message: JString<'_>,
    ) {
        env.with_env(|env| -> jni::errors::Result<()> {
            let message = message
                .mutf8_chars(env)
                .map(|message| message.to_str().into_owned())
                .unwrap_or_else(|error| format!("Android document picker failed: {error}"));
            notify_selection(Err(message));
            Ok(())
        })
        .resolve::<LogErrorAndDefault>();
    }
}
