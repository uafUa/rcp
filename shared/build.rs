fn main() -> Result<(), Box<dyn std::error::Error>> {
    let protoc_path = protoc_bin_vendored::protoc_bin_path()?;
    std::env::set_var("PROTOC", protoc_path);

    // Use default OUT_DIR for generated files (standard Rust practice)
    tonic_build::configure()
        .build_server(true)
        .build_client(true)
        .compile_protos(&["proto/recipe.proto"], &["proto"])?;

    println!("cargo:rerun-if-changed=proto/recipe.proto");
    println!("cargo:rerun-if-changed=proto");
    Ok(())
}
