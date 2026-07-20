# CCP Entry

This repo is a recipe-management system with a Rust gRPC backend, shared protobuf schema, an active Flutter benchmark/product client, a frozen Rust/Slint evaluation, and an approved staged Qt 6.11/QML/C++ replacement candidate.

Read in this order:
- `ccp/ARCHITECTURE.md`
- `ccp/INTERFACES.md`
- `ccp/STATUS.md`
- `ccp/DECISIONS.md`

Primary checked-in sources:
- `Cargo.toml`
- `shared/proto/recipe.proto`
- `server/src/main.rs`
- `server/src/database.rs`
- `flutter_client/pubspec.yaml`
- `qt_client/CMakeLists.txt` for Qt client work
- `doc/qt-client-poc.md`
- `doc/qt-client-migration.md`
- `doc/design.md`
- `doc/requirements.md`

Main local rules:
- Use the repo root as the canonical source tree; do not treat local runtime files as source-of-truth.
- Prefer current code and `doc/*.md` over the stale high-level overview in `README.md`.
- This codebase is expected to be maintained by humans. Keep code readable, avoid unnecessary cleverness, and add concise comments for non-obvious logic, invariants, or path-sensitive behavior.
- Keep human-facing documentation in sync when durable behavior, interfaces, architecture, or operational workflows change.
- Regenerate protobuf outputs instead of hand-editing generated files.
- Keep CCP content factual and durable; do not turn it into a changelog.
