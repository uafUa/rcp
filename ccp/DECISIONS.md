# Decisions

## Naming

- This repo uses `ccp/` as the checked-in context-pack folder name. It serves the role that older recipes called `codex_memory/`.

## Canonical Source Boundary

- The canonical source tree is the repo root.
- `.claude/`, runtime artifacts, and debug captures are support/local material rather than source-of-truth.

## Active Client

- The active application client is the Flutter app in `flutter_client`.
- Flutter remains the active behavioral reference until the Qt replacement
  passes functional, platform, release, and distribution gates.
- The legacy Rust + Slint implementation in `client` was replaced in place after explicit Phase 0-2 approval.
- Full parity continuation was approved after the Phase 0-2 POC. Flutter removal
  remains a separate approval gate.

## Native Client Migration

- On 2026-07-19 further Slint investment was paused for this mobile client.
- Flutter remains the active product and mobile-effort benchmark.
- `client/` is frozen as the Rust/Slint evaluation record.
- The approved candidate is Qt 6.11 + QML + C++ in `qt_client/`.
- The Qt POC uses Qt Protobuf and Qt GRPC under GPLv3. Distribution compliance,
  especially iOS/App Store distribution, is a separate release gate.
- The representative recipe-list POC passed the Windows and physical Android
  gates in `doc/qt-client-poc.md`; iOS must pass before Flutter can be removed.
- On 2026-07-19 the Qt POC passed its Windows/MSVC and physical Android gates,
  and staged Windows/Android parity implementation was explicitly approved.
  Flutter removal remains a separate decision after all migration gates pass.
- Qt Stage 1 recipe detail/scaling is complete and device-validated. Its parent
  navigation history restores the exact displayed state, including scaling and
  full-photo data.
- Qt Stage 2 reference libraries are complete and device-validated. Ingredient,
  baking-form, and measurement-unit RPC data stays behind a typed shared C++
  controller; QML owns only adaptive presentation and interaction.
- Qt Stage 3 shopping and taxonomy are complete and device-validated. Shopping
  state is process-local while consolidation remains server-owned; taxonomy
  mutations use an explicit cross-platform Move operation and reload the
  authoritative server tree.
- Qt Stage 4 import keeps untrusted parsing and ZIP extraction off the GUI
  thread, exposes only typed preview/controller state to QML, and runs server
  mutations through an explicit asynchronous executor. Conflict and media
  choices cross the QML/C++ boundary as stable keys rather than translated text.
- Qt Stage 4 uses the private Qt 6.11 `QZipReader` API because that release has
  no public ZIP reader. The client must be rebuilt against the exact Qt patch
  version, and import tests are mandatory after a Qt upgrade.
- MSVC 2022 is the supported Qt Windows toolchain for this schema. MinGW debug
  generation exceeds PE/COFF limits in the generated protobuf registration
  unit.
- Slint may be reconsidered only after its stable renderer passes repeated-touch
  and lifecycle testing on the actual Android and iOS target devices.

- The previous target replacement used Rust + Slint and targeted Windows, Android, and iOS.
- `client/` remains the workspace location for the replacement; a third permanent client tree should not be introduced.
- gRPC is the only application transport, using the current unary and streaming RPC contract unless a separate API redesign is approved.
- The replacement has no offline recipe data; only connection preferences and bounded in-memory session state are allowed.
- The active Qt migration plan and approval gates are defined in
  `doc/qt-client-migration.md`. `doc/native-client-migration.md` records the
  earlier Slint migration.
- Phase 0-2 code uses split transport, controller/state, view-model, and Slint presentation layers rather than a monolithic UI.
- Taxonomy reparenting uses an explicit parent selector as the supported
  cross-platform interaction. Desktop drag/drop may be added later, but must
  not replace the accessible mouse/keyboard/touch Move operation.
- Shopping selections, generated lists, and checked state are process-local
  session data; the client does not introduce an offline shopping store.
- Native HTTPS uses operating-system trust roots plus an optional private CA PEM;
  certificate verification is not disabled for home-network convenience.
- Generated Xcode projects are build artifacts. `client/platform/ios/project.yml`
  is the checked-in iOS host-project source of truth.
- ZIP is the mobile import interchange container. It preserves sibling-media and
  unit-mapping access while requiring only one document-provider selection.
- Android application packaging uses a thin Gradle `RecipeActivity` host around
  the Rust `NativeActivity` library. Java owns document-provider URI copying only;
  Rust owns import parsing, preview, conflict handling, and server mutation.
- Android release signing credentials and keystore paths are supplied through
  environment variables and must never be checked into the repository.
- Slint 1.17.1 does not bridge its accessibility tree to Android. TalkBack parity
  would require an upstream backend capability or maintained custom bridge.
  The owner explicitly excludes accessibility parity from release acceptance;
  existing accessibility metadata remains best-effort and should not block cutover.
- Android uses Slint 1.17.1 with its WGPU 29 renderer. Physical-device testing
  showed reproducible frame loss with the stable Skia/OpenGL path after touch
  updates; this compatibility choice must be reassessed before release cutover.
- Flutter removal requires explicit approval after functional and platform parity is demonstrated.

## Contract Ownership

- `shared/proto/recipe.proto` owns the API/data contract.
- Generated protobuf code in Rust and Dart is downstream output and should be regenerated, not treated as the edit surface.

## Server Runtime Convention

- The server should be run with a working directory of `server` or an operational equivalent.
- Relative config/data/photo paths are treated as part of the runtime contract, not as incidental behavior.

## Maintainability

- The project is expected to be maintained by humans, not only by tools.
- Prefer straightforward, readable code over compact or clever code when there is a tradeoff.
- Add succinct comments when behavior, invariants, or edge-case handling would not be obvious to a future human maintainer.
- When durable behavior or operational expectations change, update the relevant checked-in documentation close to the code and in `ccp/` when the context is repo-wide.

## Documentation Priority

- When docs disagree, prefer:
  1. checked-in code
  2. `shared/proto/recipe.proto`
  3. current design/requirements docs in `doc/`
  4. the stale overview in `README.md`
