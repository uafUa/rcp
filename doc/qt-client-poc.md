# Qt Client Proof-of-Concept Plan

## Status

Approved and implemented on 2026-07-19. This proof of concept evaluates Qt
6.11, QML, C++, Qt Protobuf, and Qt GRPC as the candidate mobile-client stack.
The Windows, physical Android, and iOS simulator foundation gates pass. macOS
host compilation and focused tests also pass; physical-device interaction
checks remain.

This document is now the historical POC record. Continued Windows/Android
implementation was approved after those gates passed and is tracked in
`qt-client-migration.md`.

The Flutter client remains the active product and behavioral benchmark. The
Rust/Slint client in `client/` is frozen as completed evaluation work. It must
not be deleted or extended while this POC is in progress.

The POC remains isolated in `qt_client/`, which is now the staged replacement
candidate tree. It can still be removed without disturbing Flutter if later
platform or release gates reject Qt.

## Licensing Decision

The client is intended to be distributed under GPLv3, allowing use of the
GPLv3 edition of Qt GRPC. The POC must include GPLv3 notices and a dependency
inventory before it can become distributable product code.

This project decision does not constitute legal advice. Distribution through
Apple's App Store and static Qt linking remain separate licensing gates.

## Purpose

The POC answers one question: does Qt provide a reliable and maintainable
mobile foundation with less platform-specific effort than the Slint path?

It is not a full Flutter rewrite and does not attempt feature parity.

## Representative Vertical Slice

Implement one recipe-library screen with:

- the canonical `shared/proto/recipe.proto` generated through Qt Protobuf and
  Qt GRPC
- connection to the existing Rust/tonic server
- connecting, connected, retrying, disconnected, and error states
- a sizeable recipe list backed by `QAbstractListModel`
- incremental thumbnail delivery through the server-streaming `GetPhoto` RPC
- text search and category/difficulty filters
- an endpoint-settings modal while the software keyboard is visible
- adaptive compact and expanded layouts across rotation and resize
- native document selection for a ZIP import container
- reconnect and list refresh after application background/resume
- no offline recipe database

The document picker only needs to prove native selection and return a readable
local URL/path during this POC. Full import execution remains outside scope.

## Architecture

```text
QML presentation
    -> QObject view model and QAbstractListModel
    -> RecipeGateway interface
    -> QtGrpcRecipeGateway
    -> generated Qt GRPC client
    -> Rust/tonic home-core server
```

Rules:

- QML does not own generated protobuf or RPC operation objects.
- RPC and image work must not block the Qt GUI thread.
- Generated Qt protobuf/gRPC code is build output from the canonical schema.
- Gateway, view-model, presentation, and platform integration remain separate.
- Operation lifetime, cancellation, retry policy, and UI-thread delivery are
  explicit and covered by focused tests where practical.

## POC Gates

### Windows

- configure and build with the installed Qt 6.11 MSVC kit
- connect to the local server and Mini1
- load real recipes and streamed thumbnails
- exercise resize, modal, search, failure, and reconnect states

### Android

- build an ARM64 APK with the installed Qt 6.11 Android kit
- install and run it on the Galaxy Tab SM-X920
- verify repeated scrolling and touch updates without missing frame contents
- verify portrait/landscape rotation and state preservation
- verify the settings modal with the software keyboard open
- verify native ZIP selection
- verify reconnect after background/resume

### iOS

- generate and build the iOS application on macOS with Xcode
- repeat the Android interaction checks on an iPhone or iPad
- verify native document selection and local-network permissions

The macOS/Xcode host is available and simulator foundation checks pass.
Physical-device checks remain gates, and Qt cannot replace Flutter until they
pass.

## Measurements

Record for each available platform:

- build and deployment procedure
- package size and included Qt modules
- startup time and loaded memory
- list and thumbnail responsiveness
- renderer correctness after repeated touch, modal, keyboard, and rotation use
- reconnect behavior
- platform-specific source required
- implementation effort compared with the equivalent Flutter behavior

## Decision Rule

Accept Qt as the replacement foundation only when:

- Windows and physical Android gates pass cleanly
- no renderer or lifecycle defect comparable to the Slint Android failure is
  present
- Qt GRPC interoperates with the current tonic contract, including streamed
  photo reads
- the native document picker and keyboard behavior are reliable
- dependency size and platform-host complexity are acceptable
- an explicit path to the iOS and GPLv3 distribution gates exists

Until that decision, Flutter remains the product client.

## Validation Results

### Windows

- The complete canonical proto, including optional fields, oneofs, unary RPCs,
  and server streams, generates and builds with Qt 6.11.1 and MSVC 2022.
- The debug executable loaded all 7 recipes from Mini1 through an SSH tunnel,
  streamed recipe thumbnails, and rendered desktop and compact layouts.
- The 420-row stress model, endpoint modal, focused text field, background/
  foreground refresh, deliberate disconnect, retry exhaustion, and recovery
  all behaved as designed.
- QML lint completes without warnings.
- MinGW is not a supported POC toolchain: its debug build overflows PE/COFF
  section/string-table limits in the large generated protobuf registration
  unit, including with big-object assembler mode. MSVC does not have this
  problem.

### Android

- The ARM64 debug APK builds with Qt 6.11.1, NDK 28.2, SDK/API 36, and JDK 17.
- The APK was installed and exercised on a Galaxy Tab S10 Ultra SM-X920 running
  Android 16/API 36.
- The device loaded the 7 Mini1 recipes and streamed three available
  thumbnails without the missing-frame behavior seen in the Slint renderer.
- Portrait/landscape changes, the 420-row list, live search, the endpoint modal
  with Samsung Keyboard visible, Home/resume, disconnect/retry, and reconnect
  passed without a fatal or QML runtime error.
- Android's picker returns a `content://` document URI. The POC uses
  `ContentResolver.openFileDescriptor()` and a Qt-owned file handle rather than
  treating that URI as a filesystem path. A selected 696-byte ZIP was read and
  its 64-byte prefix was confirmed in the UI.

Measured debug artifacts and process values:

- Windows executable: 6,689,792 bytes before Qt runtime deployment.
- Android APK: 33,779,218 bytes.
- Android cold activity start: 287 ms reported by `am start -W`.
- Android loaded process: 297,861 KiB total PSS and 429,208 KiB total RSS as
  reported by `dumpsys meminfo`.

The size and memory values are debug-build measurements and are not suitable
for a Flutter-versus-Qt product comparison. A signed release build and an
equivalent Flutter measurement are required before cutover.

### Apple host and iOS build

- The full client and all seven focused non-live tests build and pass with the
  Qt 6.11.1 macOS kit, Xcode 26.6, and AppleClang on Apple Silicon.
- The Qt 6.11.1 iOS kit compiles and links the complete unsigned x86_64
  simulator bundle, including generated Qt Protobuf and Qt GRPC code.
- Qt's prebuilt iOS simulator libraries are x86_64. Xcode 26 on Apple Silicon
  needs the universal iOS simulator runtime to execute this bundle under
  Rosetta; the default arm64-only runtime rejects it before launch. With the
  universal runtime installed, the iPad Pro simulator launches successfully.
- The simulator loaded all seven Mini1 recipes over direct LAN gRPC, streamed
  the available photo, rendered the expanded iPad layout, and retained the
  running client across background and foreground transitions.
- The installed bundle contains the local-network purpose string and local ATS
  exception. Direct LAN access works in the simulator; the physical-device
  permission alert still needs hands-on validation.
- Physical-device execution remains pending an Apple Development identity,
  provisioning profile, and connected iPhone or iPad.

## Current Decision

Qt is technically viable and staged Windows/Android parity work is approved.
Stage 1 recipe detail/scaling, Stage 2 reference libraries, and Stage 3
shopping/taxonomy are complete; later stages are tracked in
`qt-client-migration.md`. Flutter removal remains
blocked on full parity, iOS validation, GPLv3/App Store distribution review,
release packaging, and a representative Flutter benchmark.
