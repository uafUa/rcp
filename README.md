# Recipe Management System

A pastry recipe management system with a Rust gRPC backend, shared Protocol Buffers schema, SQLite persistence, and a Flutter client.

## Current Stack

- `server/`: tonic-based gRPC server
- `shared/`: canonical protobuf schema and shared Rust bindings
- `flutter_client/`: active cross-platform client
- `client/`: legacy Rust/Slint desktop client
- `doc/`: requirements, design, and import-model documentation
- `imports/`: sample unified-import bundles and unit alias mappings

## Repository Structure

```text
shared/
server/
client/
flutter_client/
doc/
imports/
```

## Build

### Rust workspace

Build the Rust workspace from the repo root:

```bash
cargo build --release
```

Build an individual Rust component:

```bash
cd server
cargo build --release

cd ../client
cargo build --release
```

### Flutter client

```bash
cd flutter_client
flutter pub get
flutter build windows
```

## Run

### Server

Run the server from `server/` so its relative `config.toml` and `data/` paths resolve correctly:

```bash
cd server
cargo run --release
```

The server will:
- listen on `127.0.0.1:50051` by default unless configured otherwise
- create `./data/recipes.db` and `./data/photos/` if needed
- seed sample data when the database is empty

### Flutter client

```bash
cd flutter_client
flutter run -d Windows
```

### Legacy Rust client

```bash
cd client
cargo run --release
```

## Configuration

### Server

`server/config.toml`

```toml
[server]
host = "127.0.0.1"
port = 50051

[database]
path = "./data/recipes.db"

[photos]
storage_path = "./data/photos"
```

### Legacy Rust client

`client/config.toml`

```toml
[server]
address = "http://127.0.0.1:50051"
```

The Flutter client uses its own app configuration and gRPC connection setup under `flutter_client/lib/services/`.

## Stable Interfaces

Treat these paths carefully:
- `shared/proto/recipe.proto`: canonical API and data contract
- `server/src/database.rs`: primary schema implementation
- `doc/import-db-model.md`: import-to-database mapping

Generated Dart protobuf outputs are checked in under `flutter_client/lib/generated/` and can be regenerated with `gen_proto.bat`.

## Imports

Sample import material lives under `imports/`:
- `imports/recipes.jsonl`
- `imports/recipes/*.json`
- `imports/images/...`
- `imports/sources/...`
- `imports/unit-mapping.json`

## Development Notes

- Prefer the Flutter client for active UI work.
- The Rust/Slint client remains in the workspace but is not the primary UI surface.
- Prefer checked-in code and `doc/*.md` over older generated summaries in legacy client docs.

## Testing

```bash
cargo test

cd flutter_client
flutter analyze
```
