//! Build script for Recipe Client
//!
//! Compiles Slint UI files into Rust code at build time.

fn main() {
    // Compile Slint UI files
    slint_build::compile("ui/app.slint").expect("Failed to compile Slint UI");

    // Tell Cargo to re-run this build script if the UI file changes
    println!("cargo:rerun-if-changed=ui/app.slint");

    // Also re-run if any of the UI dependencies change
    println!("cargo:rerun-if-changed=ui/");
}
