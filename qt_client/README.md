# Qt client migration

This GPLv3 replacement candidate uses Qt 6.11, QML, C++, Qt Protobuf, and Qt
GRPC against the existing Rust/tonic recipe server. Its initial proof of
concept passed on Windows and physical Android; implementation now follows the
staged plan in `../doc/qt-client-migration.md`.

Flutter remains the active product and behavioral benchmark until the Qt client
passes functional parity, release, iOS, and distribution gates.

Implemented Qt scope currently includes:

- responsive recipe library with search, filters, streamed thumbnails, and
  connection/retry state
- complete recipe detail with streamed full photo, grouped ingredients, and
  instructions
- server-side baking-form scaling with adjustments, warnings, and original
  quantities
- linked sub-recipe navigation with exact parent-state restoration
- adaptive ingredient, baking-form, and measurement-unit libraries with typed
  search and section-specific filters
- session-only multi-recipe shopping selection with batch quantities,
  server-side consolidation, nested source attribution, and checked state
- editable Category, Ingredient, and Tag taxonomy trees with inline rename,
  explicit touch-safe reparenting, and reparent-on-delete confirmation
- JSON, JSONL, and ZIP import preview with per-recipe update, skip, and rename
  conflict decisions
- bounded ZIP extraction, configurable unit aliases, taxonomy and ingredient
  reuse, two-pass sub-recipe linking, dedicated provenance, and original-media
  records
- streamed image upload with skip, append, and replace policies for existing
  recipe media
- recipe-detail review of stored provenance and original-media references,
  including whether each reference links to an uploaded photo
- Windows and Android lifecycle, rotation, endpoint-modal, and native document
  selection, including physical Android validation of the complete ZIP import
  and provenance-review flow

The ZIP reader is Qt's private `QZipReader` API because Qt 6.11 has no public
ZIP reader. Builds must use the same Qt patch version used at compile time; a Qt
upgrade requires rebuilding and rerunning the import tests before release.

## Windows configure and build

Use a Visual Studio 2022 Developer PowerShell so `cl.exe` and the Windows SDK
are configured, then run:

```powershell
$env:PATH = "C:\Qt\Tools\Ninja;C:\Qt\6.11.1\msvc2022_64\bin;$env:PATH"
& C:\Qt\6.11.1\msvc2022_64\bin\qt-cmake.bat `
    -S qt_client -B build\qt-client-msvc -G Ninja -DCMAKE_BUILD_TYPE=Debug
cmake --build build\qt-client-msvc --parallel
cmake --build build\qt-client-msvc --target recipe-qt-client_qmllint
ctest --test-dir build\qt-client-msvc --output-on-failure
```

The default test run skips external mutation in `live-import-test`. To validate
the complete import RPC sequence against a disposable server and database:

```powershell
$env:RECIPE_IMPORT_TEST_SERVER = "http://127.0.0.1:50061"
$env:RECIPE_IMPORT_TEST_BUNDLE = (Resolve-Path "build\qt-import-stage4.zip").Path
ctest --test-dir build\qt-client-msvc -R "^live-import-test$" --output-on-failure
```

Never point this opt-in test at a production database: it deliberately updates
recipes and replaces their photos.

MSVC 2022 is the supported Windows toolchain. MinGW debug builds cannot
represent the complete generated schema because the generated registration
unit exceeds PE/COFF section/string-table limits.

## Android ARM64 build

```powershell
$env:ANDROID_SDK_ROOT = "C:\Android\Sdk"
$env:ANDROID_NDK_ROOT = "C:\Android\Sdk\ndk\28.2.13676358"
$env:JAVA_HOME = "C:\Program Files\Eclipse Adoptium\jdk-17.0.17.10-hotspot"
$env:PATH = "C:\Qt\Tools\Ninja;C:\Qt\Tools\CMake_64\bin;$env:PATH"

& C:\Qt\6.11.1\android_arm64_v8a\bin\qt-cmake.bat `
    -S qt_client -B build\qt-client-android-arm64 -G Ninja `
    -DCMAKE_BUILD_TYPE=Debug `
    -DANDROID_SDK_ROOT="$env:ANDROID_SDK_ROOT" `
    -DANDROID_NDK_ROOT="$env:ANDROID_NDK_ROOT" `
    -DQT_HOST_PATH=C:\Qt\6.11.1\msvc2022_64
cmake --build build\qt-client-android-arm64 --parallel
cmake --build build\qt-client-android-arm64 --target apk
```

For the current Mini1 development route, expose the remote loopback service on
the PC and then forward the Android device's loopback port:

```powershell
ssh -N -L 50051:127.0.0.1:50051 cookwsl
adb -s R52XA0C6N2M reverse tcp:50051 tcp:50051
```

The POC defaults to `http://127.0.0.1:50051`. The endpoint can be changed in
the connection dialog or with `RECIPE_SERVER_ADDRESS`.

The complete import flow was validated on a Galaxy Tab SM-X920 running Android
16 against a disposable Mini1 database. Validation covered native ZIP selection,
preview and conflict controls, rotation, Replace-media execution, provenance and
original-media review, and background/resume. Do not perform destructive import
validation against the normal Mini1 database.

## macOS host validation

The macOS kit exercises the same QML, C++, generated protobuf, and Qt GRPC code
as iOS while retaining runnable host-side tests. Install a host `protoc` (for
example, Homebrew `protobuf`) before configuring:

```bash
export PATH="/opt/homebrew/bin:$HOME/Qt/Tools/CMake/CMake.app/Contents/bin:$HOME/Qt/Tools/Ninja:$PATH"

"$HOME/Qt/6.11.1/macos/bin/qt-cmake" \
    -S qt_client -B build/qt-client-macos -G Ninja \
    -DCMAKE_BUILD_TYPE=Debug
cmake --build build/qt-client-macos --parallel
ctest --test-dir build/qt-client-macos --output-on-failure -E live
```

## iOS build

Qt 6.11's prebuilt simulator libraries are x86_64. On an Apple Silicon Mac,
Rosetta and Xcode 26's universal iOS simulator runtime are therefore required.
Replace the default arm64-only runtime in Xcode's Components settings, or
download and install the universal runtime explicitly:

```bash
mkdir -p "$HOME/Downloads/XcodePlatforms"
xcodebuild -downloadPlatform iOS \
    -exportPath "$HOME/Downloads/XcodePlatforms" \
    -buildVersion 26.5 -architectureVariant universal
```

The command installs the runtime locally and also writes an
`iphonesimulator_*.exportedBundle` under the export directory. That exported
copy is only needed to install the same runtime on another Mac and may be
removed after the local runtime reports both `x86_64` and `arm64` in
`xcrun simctl runtime list -j`.

Keep at least 20 GB free before installing the universal runtime and building
the client. CoreSimulator also creates runtime caches and per-device data; low
disk space can surface as an unrelated app-installation or signing error.

Configure and build the simulator application with the x86_64 architecture:

```bash
export PATH="/opt/homebrew/bin:$HOME/Qt/Tools/CMake/CMake.app/Contents/bin:$HOME/Qt/Tools/Ninja:$PATH"

"$HOME/Qt/6.11.1/ios/bin/qt-cmake" \
    -S qt_client -B build/qt-client-ios-simulator -G Xcode \
    -DBUILD_TESTING=OFF \
    -DCMAKE_OSX_SYSROOT=iphonesimulator \
    -DCMAKE_OSX_ARCHITECTURES=x86_64 \
    -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED=NO \
    -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_REQUIRED=NO
cmake --build build/qt-client-ios-simulator \
    --config Debug --target recipe-qt-client --parallel

APP="build/qt-client-ios-simulator/Debug-iphonesimulator/recipe-qt-client.app"
codesign --force --deep --sign - "$APP"
xcrun simctl install booted "$APP"
xcrun simctl launch booted org.reciperoom.client
```

The CMake example disables development signing so it can build without an
Apple account. Apply the ad-hoc signature before simulator installation; the
simulator may otherwise install the bundle but hang before creating the app
process.

A physical-device build uses `iphoneos` and `arm64`, and requires an Apple
Development signing identity, development team, provisioning, and a connected
device. Set the endpoint to the home-core server's LAN address; an iOS device
cannot use the development PC's loopback tunnel through `127.0.0.1`.

The x86_64 simulator build was validated on an Apple Silicon Mac with Xcode
26.6's universal iOS 26.5 runtime. An iPad Pro simulator launched the client,
loaded all seven Mini1 recipes over direct local-network gRPC, streamed the
available recipe image, and retained the running client across background and
foreground transitions. Physical-device permission prompts and touch-driven
picker, keyboard, and rotation checks remain release gates.

## License

SPDX license identifier: `GPL-3.0-only`. See `LICENSE`.

The Qt module/dependency inventory and distribution notices remain a release
gate. Do not distribute a build until that gate is completed.
