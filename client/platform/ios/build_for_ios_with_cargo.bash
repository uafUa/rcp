#!/usr/bin/env bash

set -euo pipefail

# Xcode's script environment may omit Cargo even when rustup is installed.
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH:$HOME/.cargo/bin"

if [[ "$CONFIGURATION" == "Debug" ]]; then
    cargo_profile=debug
    cargo_release=()
else
    cargo_profile=release
    cargo_release=(--release)
fi

export CARGO_PROFILE_RELEASE_DEBUG="${CARGO_PROFILE_RELEASE_DEBUG:-1}"
export CARGO_TARGET_DIR="$DERIVED_FILE_DIR/cargo"

is_simulator=0
if [[ "${LLVM_TARGET_TRIPLE_SUFFIX:-}" == "-simulator" ]]; then
    is_simulator=1
fi

executables=()
for arch in $ARCHS; do
    case "$arch" in
        arm64)
            if [[ $is_simulator -eq 0 ]]; then
                cargo_target=aarch64-apple-ios
            else
                cargo_target=aarch64-apple-ios-sim
            fi
            ;;
        x86_64)
            export CFLAGS_x86_64_apple_ios="-target x86_64-apple-ios"
            cargo_target=x86_64-apple-ios
            ;;
        *)
            echo "Unsupported iOS architecture: $arch" >&2
            exit 1
            ;;
    esac

    (
        cd "$SRCROOT/../../.."
        cargo build "${cargo_release[@]}" --target "$cargo_target" -p client --bin recipe-client
    )
    executables+=("$CARGO_TARGET_DIR/$cargo_target/$cargo_profile/recipe-client")
done

lipo -create -output "$TARGET_BUILD_DIR/$EXECUTABLE_PATH" "${executables[@]}"

if [[ -n "${DWARF_DSYM_FOLDER_PATH:-}" && -n "${DWARF_DSYM_FILE_NAME:-}" ]]; then
    mkdir -p "$DWARF_DSYM_FOLDER_PATH"
    dsymutil "$TARGET_BUILD_DIR/$EXECUTABLE_PATH" \
        -o "$DWARF_DSYM_FOLDER_PATH/$DWARF_DSYM_FILE_NAME"
fi

if [[ $is_simulator -eq 0 && "${CODE_SIGNING_ALLOWED:-YES}" != "NO" && -n "${EXPANDED_CODE_SIGN_IDENTITY:-}" ]]; then
    entitlements_file="${TARGET_TEMP_DIR}/${PRODUCT_NAME}.app.xcent"
    if [[ -s "$entitlements_file" ]]; then
        codesign --force --sign "$EXPANDED_CODE_SIGN_IDENTITY" \
            --entitlements "$entitlements_file" "$TARGET_BUILD_DIR/$EXECUTABLE_PATH"
    else
        codesign --force --sign "$EXPANDED_CODE_SIGN_IDENTITY" \
            "$TARGET_BUILD_DIR/$EXECUTABLE_PATH"
    fi
fi
