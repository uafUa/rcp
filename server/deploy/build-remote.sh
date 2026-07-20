#!/usr/bin/env bash
set -euo pipefail

. "$HOME/.cargo/env"

export PATH="$HOME/.local/bin:$PATH"
export CC=cc
export CXX=c++
export CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_LINKER=cc

cd "$HOME/apps/recipe-server/current"
cargo build --release -p server
