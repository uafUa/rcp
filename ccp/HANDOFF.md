# Handoff

## Completed

- Established a repo-local CCP using `ccp/` instead of `codex_memory/`.
- Added a thin repo-root `AGENTS.md` that points future sessions to the CCP.
- Recorded the canonical source-tree boundary, current build/runtime entrypoints, interface contracts, and deployment path.
- Implemented and device-validated the bounded Qt recipe-library POC on Windows
  and Galaxy Tab, including Qt GRPC, streamed photos, Android document URIs,
  rotation, keyboard/modal behavior, stress data, and lifecycle reconnect.
- Completed Qt migration Stage 1: full recipe detail, streamed primary photo,
  grouped ingredients/instructions, server-side baking-form scaling with
  original quantities, and sub-recipe navigation that restores exact parent
  state. Windows/MSVC and Galaxy Tab validation pass.
- Completed Qt migration Stage 2: adaptive ingredient, baking-form, and
  measurement-unit libraries with typed C++ data, search, section-specific
  filters, and responsive desktop/tablet/mobile navigation. Windows/MSVC tests
  and live Mini1 validation on the Galaxy Tab pass.
- Completed Qt migration Stage 3: session-only shopping selection and checked
  state, server-generated source-attributed consolidation, and editable
  Category, Ingredient, and Tag trees with inline rename, explicit Move, and
  reparent-on-delete behavior. Windows/MSVC tests and non-destructive live Mini1
  validation on the Galaxy Tab pass.
- Completed Qt migration Stage 4: background JSON/JSONL/ZIP loading, bounded
  archive and Android document handling, preview/conflict state, idempotent
  reference reuse, two-pass sub-recipe linking, dedicated provenance and
  original-media records, and streamed Skip/Append/Replace photo handling.
  Windows build, QML lint, focused tests, and the disposable-server live contract
  pass. Galaxy Tab SM-X920 validation also passes native ZIP selection,
  preview/conflict interaction, rotation state retention, disposable-server
  Replace-media execution, provenance/media review, and background/resume.
- Established the Apple build host at SSH alias `macbook-ios`. The complete Qt
  client builds with both macOS and iOS Qt 6.11.1 kits under Xcode 26.6, and all
  seven focused macOS tests pass. The x86_64 iOS simulator bundle launches
  under Rosetta with Xcode's universal runtime, loads all seven Mini1 recipes
  over direct LAN gRPC, streams an image, and resumes from the background.

## Key Decisions

- The repo root is the canonical source tree.
- `flutter_client` is the active UI client.
- `shared/proto/recipe.proto` is the canonical interface contract.
- `README.md` is not authoritative for current-state architecture.
- Flutter remains active; the Slint client is frozen and the approved staged
  replacement candidate is the GPLv3 Qt 6.11/QML/C++ client.

## Remaining Questions

- Whether Qt passes its remaining Stage 5 iOS interaction, release-resource,
  and GPLv3/App Store gates and should then replace Flutter as the product
  client.
- Whether the repo should eventually replace the stale top-level README with a Flutter-first overview.

## Risks

- Future work that follows the stale README can target the wrong client or miss newer taxonomy/import interfaces.
- Running the server from inconsistent working directories can create path-related confusion around config, data, and photos.
