//! Unified recipe-import input handling.
//!
//! Import parsing intentionally lives outside UI and gRPC code. Preview and
//! execution can therefore use the same validated input on every platform.

mod bundle;
mod execution;
mod parser;
mod preview;
mod unit_mapping;

pub(crate) use bundle::{load_import, PreparedImport};
pub(crate) use execution::{execute_import, ConflictAction, ConflictResolution, MediaPolicy};
pub(crate) use parser::ImportRecipe;
pub(crate) use preview::{build_preview, ImportPreview, ImportReferences};
