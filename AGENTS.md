# Repo Guidance

Read `ccp/AGENTS.md` first.

This repo root is the canonical application source tree. It also contains local runtime/config artifacts, helper scripts, and Git metadata.

Key rules:
- Treat `shared/proto/recipe.proto` as the canonical API contract.
- Use the Rust workspace in `Cargo.toml` for shared/server/frozen Slint-client work.
- Treat `flutter_client` as the active product and behavioral benchmark.
  `qt_client` is the approved staged Qt replacement candidate, while `client`
  is frozen Slint evaluation code.
- Remember that server runtime paths are relative to the process working directory; use `server` or an equivalent service working directory.
- Write code for human maintainers first: keep it understandable, prefer clear structure over cleverness, and add brief comments where behavior is not obvious from the code alone.
- Update nearby documentation when durable behavior, contracts, architecture, or operational workflows change.
- Update `ccp/` when durable architecture, interface, build, or deployment context changes.
