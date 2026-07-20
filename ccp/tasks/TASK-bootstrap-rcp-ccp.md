# Task: Bootstrap RCP CCP

## Goal

Create a repo-local Codex Context Pack for this project using the bootstrap recipe, adapted to the repo's `ccp/` naming.

## Status

Completed.

## Main Findings

- The canonical source tree is the repo root.
- The active UI is the Flutter client in `flutter_client`.
- The protobuf schema in `shared/proto/recipe.proto` is the main stable contract surface.
- The repo contains checked-in remote deployment assets for a `cookwsl` WSL target.
- The top-level `README.md` is stale relative to current code and design docs.

## Follow-Up Items

- Decide whether to formally deprecate or remove the legacy Rust/Slint client.
- Consider replacing or rewriting `README.md` so the repo overview matches current reality.
