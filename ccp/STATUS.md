# Status

## Repo State

Active repository.

## Durable Current Context

- The active accepted product stack remains `Flutter client -> gRPC/protobuf -> Rust server -> SQLite`.
- The Rust + Slint client in `client/` has implemented Phase 0-6 core flows and Phase 7 source hardening, but is now frozen after Android renderer findings.
- A Qt 6.11/QML/C++ staged replacement candidate is implemented under
  `qt_client/`. Its POC and Stages 1-4 pass on Windows and physical Android.
  Flutter remains the active product and benchmark until iOS, release,
  licensing, and parity gates pass.
- The Qt client is licensed as GPLv3 so it can use Qt Protobuf and Qt GRPC.
- Qt scope and validation are documented in `doc/qt-client-poc.md` and
  `doc/qt-client-migration.md`. The older `doc/native-client-migration.md`
  describes the frozen Slint effort.
- Staged Qt parity continuation is approved, but Flutter removal is not.
- The protobuf schema has already been extended beyond the older README to include:
  - taxonomy management for category, tag, and ingredient types
  - measurement-unit APIs
  - sub-recipe composition
  - import provenance and original-media references
- The server includes checked-in support for remote deployment to `cookwsl`.
- The unified import workflow is a real implemented area, with sample bundle material stored in `imports`.
- The Qt POC builds with Qt 6.11.1/MSVC 2022 on Windows and with Qt
  6.11.1/NDK 28.2 as an ARM64 Android APK. It has been tested against Mini1 and
  passed live gRPC, streamed-thumbnail, 420-row, search, rotation, modal/
  keyboard, Android document-provider, background/resume, retry, and recovery
  checks on a Galaxy Tab SM-X920 running Android 16/API 36.
- The complete Qt client also builds with the Qt 6.11.1 macOS and iOS kits on
  an Apple Silicon Mac running Xcode 26.6. All seven focused macOS tests pass.
  The x86_64 iOS simulator bundle links and launches under Rosetta with Xcode's
  universal iOS 26.5 runtime. The iPad Pro simulator loads all seven Mini1
  recipes over direct LAN gRPC, streams the available image, and survives a
  background/foreground transition.
- Qt Stage 1 also passes live full-photo, grouped detail, server scaling,
  original-quantity, sub-recipe parent restoration, rotation, and
  background/resume checks on the same devices.
- Qt Stage 2 adds typed adaptive ingredient, baking-form, and measurement-unit
  libraries. Live Mini1 checks pass for search, taxonomy/shape/entity/system
  filters, touch menus, compact and expanded layouts, rotation, and
  background/resume state preservation.
- Qt Stage 3 adds session-only shopping selection/result state and editable
  Category, Ingredient, and Tag trees behind typed C++ controllers. Windows and
  Galaxy Tab checks pass for Mini1 consolidation/source chains, checked state,
  all three tree types, inline-edit cancellation, touch-safe Move selection,
  compact layout, rotation, background/resume, and tunnel-restoration recovery.
- Qt detail state retains a parent stack, supports inline sub-recipe previews,
  and uses server-side baking-form scaling.
- Qt read-only libraries cover ingredients, baking forms, measurement units,
  and all three taxonomy trees through a shared adaptive library controller.
- Qt shopping state is session-only and uses the server to consolidate
  selected recipes and quantities into source-attributed ingredients.
- Qt taxonomy editing supports create, inline rename, explicit reparenting,
  and reparent-on-delete for Category, Ingredient, and Tag trees.
- Qt import supports JSON/JSONL/ZIP preview, conflict decisions, unit mappings,
  taxonomy/master-ingredient reuse or creation, two-pass sub-recipe linking,
  provenance, media policies, and streamed image upload.
- Qt Android ZIP selection uses `ContentResolver` from C++/JNI to copy a
  document-provider URI into a temporary app-private workspace with a 512 MiB
  selected-document limit. The Qt bundle loader owns parsing and preview state.
- Qt full-bundle execution is validated from Windows and a Galaxy Tab against
  disposable servers: three recipes, eight photos, and eight linked
  original-media references persisted and readable through recipe detail, with
  no provenance text added to descriptions.
- Qt Android text search, category filtering, baking-form scaling, compact shopping,
  and compact taxonomy controls are validated on the Galaxy Tab. Disposable
  controller contracts cover taxonomy mutations. Stage 4 also passes native ZIP
  selection, preview/conflict interaction, portrait/landscape state retention,
  Replace-media execution, provenance/original-media review, and
  background/resume on the same device.
- Mini1 runs the corrected contentful FTS5 index migration. Deployment used a
  timestamped database backup and passed the full live gRPC search/detail/scaling/
  photo/library/shopping contract after restart.

## Caveats

- `README.md` is stale relative to current code and docs.
- `doc/design.md` and `doc/requirements.md` are useful but mix implemented behavior with broader design intent; verify against code when making contract changes.
- Server runtime paths depend on launch directory, which can create accidental alternate databases/config files if commands are run from the wrong place.
- Mini1 runtime validation now passes for recipe listing and streamed thumbnails.
- iOS physical-device validation remains outstanding for the native POC. The
  simulator foundation passes, but device validation needs an Apple Development
  identity, provisioning profile, and connected iPhone or iPad. Touch-driven
  picker, keyboard, rotation, and permission-prompt checks remain. Debug
  Android resource measurements are not a release comparison and still need a
  matching Flutter benchmark.
- Qt/MinGW is not suitable for this full schema's debug build because the
  generated protobuf registration unit exceeds PE/COFF limits; use MSVC 2022.
- Desktop taxonomy drag/drop remains optional follow-up work; explicit Move is
  the supported accessible cross-platform reparenting operation.
- Stage 3 did not execute destructive taxonomy mutations against Mini1. Focused
  controller tests cover create, rename, move, delete, exclusion validation,
  and authoritative reload behavior.
- Qt Windows and Android import selection, bounded ZIP parsing, preview,
  conflict handling, execution, and provenance/media review are validated. iOS
  host picker integration remains outstanding.
- The frozen Slint client validates HTTPS against platform roots and an optional
  private CA; equivalent Qt release configuration remains a Stage 5 audit item.
- Qt Android lifecycle reconnect, safe-area bounds, touch input,
  portrait/landscape layout, detail navigation, live gRPC loading,
  document-provider selection in the original POC, search/filter, scaling,
  shopping, taxonomy controls, and the complete Qt import flow are
  device-validated.
- Slint 1.17.1's Android backend exposes no Android accessibility-node bridge.
  UIAutomator sees only the root canvas. The owner has explicitly excluded
  TalkBack/VoiceOver parity from release acceptance; existing metadata remains
  best-effort structure rather than a release gate.
- Android is pinned to Slint 1.17.1 with WGPU 29 because the stable Skia/OpenGL
  renderer loses frame contents on the validated Galaxy Tab. The unstable
  renderer feature and APK-size cost require review before release cutover.
- Frozen Slint Android release signing is configured through required environment
  variables. Qt production signing and keystore provisioning remain Stage 5
  operational tasks.

## Next Useful Reads

- `doc/qt-client-migration.md`
- `doc/qt-client-poc.md`
- `doc/native-client-migration.md` for the frozen Slint history
- `shared/proto/recipe.proto`
- `server/src/main.rs`
- `server/src/database.rs`
- `server/src/services/recipe_service.rs`
- `flutter_client/lib/main.dart`
- `doc/import-db-model.md`
