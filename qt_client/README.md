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

## License

SPDX license identifier: `GPL-3.0-only`. See `LICENSE`.

The Qt module/dependency inventory and distribution notices remain a release
gate. Do not distribute a build until that gate is completed.
