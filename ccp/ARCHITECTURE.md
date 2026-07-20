# Architecture

## Overview

This repository hosts a recipe-management application centered on a Rust gRPC server and a shared protobuf contract. The accepted end-user client and behavioral benchmark remains the Flutter app in `flutter_client`. The Rust/Slint evaluation in `client` is frozen after Android renderer findings. The approved staged replacement candidate is the Qt 6.11/QML/C++ client in `qt_client`.

## Canonical Source Tree

- Canonical source root: repo root
- Repo-root support files:
  - `gen_proto.bat` for local Dart protobuf generation
  - ignored runtime/config artifacts such as `data/`, `config.toml`, and log captures
  - `.claude/` local session metadata, ignored by Git

Future work should usually start from the repo root.

## Main Areas

- `shared`
  - canonical protobuf schema in `proto/recipe.proto`
  - Rust generated bindings compiled at build time via `build.rs`
- `server`
  - tonic-based gRPC server
  - SQLite-backed persistence
  - taxonomy, ingredient, form-scaling, photo, shopping-list, and import logic
  - remote deployment assets in `deploy/`
- `flutter_client`
  - active cross-platform client
  - checked-in Dart gRPC/protobuf stubs under `lib/generated/`
  - Provider + go_router based app structure
- `client`
  - frozen Rust/Slint client evaluation
  - tonic transport and Tokio work isolated from the Slint event loop
  - split controller, view-model, transport, and presentation layers
  - Windows binary plus Android/iOS library entry points
  - no offline recipe store; bounded memory-only thumbnail cache
- `qt_client`
  - staged Qt 6.11/QML/C++ replacement candidate
  - Qt Protobuf and Qt GRPC client generated from the canonical schema
  - validated recipe library plus Stage 1 detail, full-photo, sub-recipe, and
    server-scaling flows
  - Stage 2 shared reference-library controller and adaptive ingredient,
    baking-form, and measurement-unit screens
  - Stage 3 session-only shopping controller and editable taxonomy controller,
    with adaptive Windows/Android QML workspaces
  - Stage 4 background JSON/JSONL/ZIP loader, typed preview/controller state,
    and explicit asynchronous import executor
  - Android `content://` picker handles copied through `ContentResolver` into a
    bounded app-private temporary workspace
  - GPLv3 client; Stages 1-4 pass on Windows and physical Android, but it is not
    yet the accepted product client
- `doc`
  - requirements, design, and import-mapping documentation
- `imports`
  - sample unified-import bundle, source docs, and optional unit alias overrides

## Build Structure

### Rust workspace

`Cargo.toml` is the Rust workspace entrypoint for:
- `shared`
- `server`
- `client`

Important details:
- `shared/build.rs` vendors `protoc` via `protoc-bin-vendored`, so Rust builds do not depend on a separately installed `protoc`.
- The server binary is `recipe-server`.
- The native POC Windows binary is `recipe-client`; Android packages the
  `recipe_client_lib` cdylib through `cargo-apk`.

### Flutter client

`flutter_client/pubspec.yaml` is separate from the Rust workspace and must be built/run with Flutter tooling.

The checked-in Dart protobuf outputs live in:
- `flutter_client/lib/generated/recipe.pb.dart`
- `flutter_client/lib/generated/recipe.pbenum.dart`
- `flutter_client/lib/generated/recipe.pbgrpc.dart`
- `flutter_client/lib/generated/recipe.pbjson.dart`

`gen_proto.bat` regenerates those Dart files from `shared/proto/recipe.proto`.

### Qt replacement candidate

`qt_client/CMakeLists.txt` is the Qt client entrypoint. It uses the installed Qt
6.11 kits and generates Qt Protobuf/Qt GRPC sources from
`shared/proto/recipe.proto`. The completed POC is recorded in
`doc/qt-client-poc.md`; continued implementation and acceptance gates are in
`doc/qt-client-migration.md`. Use MSVC 2022 on Windows; the generated
registration unit exceeds MinGW's debug PE/COFF limits for this complete
schema.

`ShoppingListController` owns process-local recipe selection, batch quantities,
the generated result, and checked state. `TaxonomyController` owns typed tree
caches, flatten/collapse state, valid parent choices, and mutation/reload state.
`ImportBundleLoader`, import preview analysis, `ImportController`, and
`ImportGrpcExecutor` separate untrusted input parsing, UI state, and the ordered
server mutation sequence. ZIP extraction uses the private Qt 6.11 `QZipReader`
API and therefore requires an exact Qt runtime/build match.
`QtGrpcRecipeGateway` is the only layer that maps those requests and responses
to the generated Qt Protobuf/Qt GRPC API.

### Frozen Slint client evaluation

`client/src/state/app_controller.rs` owns UI commands, connection state,
retries, async result delivery, and the bounded thumbnail pipeline.
`client/src/state/detail_controller.rs` independently owns detail loading,
sub-recipe parent-stack navigation, full-photo caching, and scaling commands.
`client/src/state/library_controller.rs` owns read-only ingredient, form, and
unit loading/filtering and maps them into one shared adaptive UI surface.
`client/src/state/shopping_controller.rs` owns session-only recipe selections,
quantities, generated ingredients, and checked state.
`client/src/state/taxonomy_controller.rs` owns editable taxonomy trees,
selection, validation, and mutation commands.
`client/src/recipe_import/` owns platform-independent unified-schema parsing,
unit normalization, media-path validation, preview analysis, two-pass import
orchestration, bounded ZIP extraction, provenance, and media policy execution.
Slint presentation and
async command state remain in `client/ui/screens/import-screen.slint` and
`client/src/state/import_controller.rs`.
`client/src/platform/` owns native document selection and lifecycle hooks.
`client/platform/ios/` owns the Xcodegen/Cargo iOS host-project source.
`client/src/api/` owns tonic transport and the API abstraction.
`client/src/view_model/` maps generated protobuf values into presentation data.
`client/ui/` contains split Slint theme, component, and screen declarations.

The server endpoint can be passed with `--server`, supplied through
`RECIPE_SERVER_ADDRESS`, or changed in the UI. HTTPS uses tonic/rustls with
native trust roots and an optional CA PEM from `--tls-ca-certificate`,
`RECIPE_SERVER_CA_CERT`, or the UI. Windows and Android persist UI-selected
connection preferences in their platform configuration storage.

## Runtime Structure

### Server

`server/src/main.rs`:
- loads `config.toml` relative to the current working directory
- creates database/photo directories from that config
- seeds sample data when the database is empty
- starts the tonic gRPC server
- avoids re-inserting default measurement units when schema initialization has
  already seeded a fresh database

This relative-path behavior matters. The canonical local run shape is from `server`, or via a service whose working directory is set to `server`.

### Deployment

Checked-in remote deployment support currently targets `cookwsl`:
- `server/deploy/config.cookwsl.toml`
- `server/deploy/recipe-server.service`
- `server/deploy/build-remote.sh`
- `server/deploy/zig-cc`
- `server/deploy/zig-cxx`

The documented remote layout is:
- workspace: `~/apps/recipe-server/current`
- service working directory: `~/apps/recipe-server/current/server`
- binary path: `~/apps/recipe-server/current/target/release/recipe-server`

## Data/Domain Model Notes

The current product model includes:
- recipes with ingredient sets, instructions, photos, and import provenance
- measurement units with conversion factors and physical-entity grouping
- baking forms for volume-based scaling
- hierarchical taxonomies for categories, tags, and ingredient classification
- sub-recipes via ingredient-level recipe references
- import provenance and original-media traceability

Detailed schema/design references:
- `doc/design.md`
- `doc/requirements.md`
- `doc/import-db-model.md`

## Current Caveats

- `README.md` still contains stale overview material and encoding corruption; do not treat it as the authoritative current-state overview.
- Some design docs are large and partly aspirational. Prefer checked-in code and the protobuf schema when resolving conflicts.
- Runtime artifacts at repo root can mislead path assumptions because the server reads config and data paths relative to its launch directory.
- Qt runtime validation passes from Windows and a physical Android tablet for
  the POC and Stages 1-4. Stage 4 covers native ZIP selection, preview/conflict
  state, rotation, disposable-server execution, provenance/media review, and
  background/resume. macOS compilation and focused tests pass. The iOS
  simulator foundation also passes under Rosetta with Xcode's universal
  runtime; physical-device interaction and signing remain external gates.
- Photo reads and deletes derive paths from configured storage plus the database
  filename. Persisted path strings are not trusted because copied databases may
  contain separators from another operating system.
