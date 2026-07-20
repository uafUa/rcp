use std::sync::{Mutex, OnceLock};

type ResumeHandler = Box<dyn Fn() + Send + Sync>;

static RESUME_HANDLER: OnceLock<Mutex<Option<ResumeHandler>>> = OnceLock::new();

pub(crate) fn set_resume_handler(handler: impl Fn() + Send + Sync + 'static) {
    let slot = RESUME_HANDLER.get_or_init(|| Mutex::new(None));
    *slot.lock().expect("resume handler lock poisoned") = Some(Box::new(handler));
}

#[cfg(target_os = "android")]
pub(crate) fn notify_resumed() {
    let Some(slot) = RESUME_HANDLER.get() else {
        return;
    };
    if let Some(handler) = slot.lock().expect("resume handler lock poisoned").as_ref() {
        handler();
    }
}
