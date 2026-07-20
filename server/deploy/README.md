# Remote deployment assets

These files are used for the `cookwsl` deployment target:

- `config.cookwsl.toml`: runtime server config for the remote WSL instance
- `recipe-server.service`: user-level `systemd` service unit
- `zig-cc`, `zig-cxx`: wrapper scripts for using a user-local Zig toolchain as `cc`/`c++`
- `build-remote.sh`: release build entrypoint for the remote WSL instance

The intended remote layout is:

- workspace: `~/apps/recipe-server/current`
- service working directory: `~/apps/recipe-server/current/server`
- binary path: `~/apps/recipe-server/current/target/release/recipe-server`
