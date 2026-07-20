# Native recipe client

This directory contains the replacement Rust + Slint client. The Flutter
client remains the behavioral reference until migration parity is accepted.

## Run on Windows

```powershell
cargo run -p client -- --server http://127.0.0.1:50051
```

The endpoint can also be supplied with `RECIPE_SERVER_ADDRESS` or changed from
the Server dialog. HTTPS uses operating-system trust roots and can additionally
use a private PEM CA selected with `--tls-ca-certificate`,
`RECIPE_SERVER_CA_CERT`, or the Server dialog. User-selected connection settings
are stored under the platform user configuration directory. No recipe data is
retained for offline use; only a bounded in-memory thumbnail cache and
session-only shopping state exist for the current process.

Implemented client areas currently include recipe list/detail/scaling,
read-only ingredient/form/unit libraries, shopping-list generation, and
editable Category/Ingredient/Tag taxonomy trees. Import is now at its migration
platform gate: JSON/JSONL preview, conflict decisions, two-pass gRPC
execution, provenance, and media upload are implemented. The importer accepts
JSON, JSONL, or a ZIP bundle containing manifests, media, and unit mappings.
Windows has native document selection. Android and iOS retain the explicit-path
development flow until their native hosts can return a selected ZIP stream.

## Android development build

Run `cargo-apk` from this package directory and select the library target:

```powershell
$env:ANDROID_NDK_ROOT = "C:\Android\Sdk\ndk\28.2.13676358"
cargo apk build --lib
```

A production release build also requires the release-keystore settings expected
by `cargo-apk`; do not use the development debug key for distribution.

## iOS host

The Xcodegen source and macOS instructions live in `platform/ios/README.md`.
The generated Xcode project is build output and is not checked in.

The implementation roadmap and review gates are documented in
`../doc/native-client-migration.md`.
