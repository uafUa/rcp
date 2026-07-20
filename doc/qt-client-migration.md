# Qt Client Migration Plan

## Status

Approved for staged implementation on 2026-07-19 after the representative
Qt POC passed its Windows and physical-Android gates. The Qt client may now be
extended toward functional parity on Windows and Android.

This approval does not remove the Flutter client. Flutter remains the product
behavior and mobile-effort benchmark until Qt passes the functional, release,
iOS, and distribution gates described below.

## Target

Build the replacement client in `qt_client/` with Qt 6.11, QML, C++, Qt
Protobuf, and Qt GRPC. The client targets Windows, Android, and eventually iOS,
connects only to the home-core server through gRPC, and stores no offline recipe
database.

The canonical API remains `shared/proto/recipe.proto`. Generated Qt sources are
build output. QML must consume stable C++ view models rather than generated
protobuf objects or live gRPC operation objects.

## Implementation Stages

### Stage 1: Recipe Detail and Scaling - Complete (2026-07-19)

- open a complete recipe from the responsive recipe library
- stream and display the full primary photo
- show metadata, grouped ingredients, instructions, and durations
- open ingredient-linked sub-recipes and restore the parent detail on Back
- list baking forms and apply server-side recipe scaling
- expose scaling factor, baking adjustments, warnings, and original quantities
- preserve current detail state through resize, rotation, and background/resume

Validation completed with Qt 6.11.1/MSVC 2022 on Windows and an ARM64 debug
APK on the Galaxy Tab SM-X920. Live Mini1 checks covered full-photo streaming,
grouped ingredients and instructions, server scaling with original quantities,
sub-recipe navigation with exact parent-state restoration, rotation, and
background/resume reconnection. The Windows build, QML lint, and focused C++
view-model test pass.

### Stage 2: Reference Libraries - Complete (2026-07-19)

- add adaptive ingredient, baking-form, and measurement-unit screens
- support the existing ingredient and unit filtering behavior
- show ingredient taxonomy, common units, nutrition, and substitutions
- show form shape, dimensions, volume, surface area, capacity, and standard state
- show unit abbreviation, physical entity, inferred measurement system, base
  factor, description, and base-unit state
- keep all server operations behind typed gateway/controller boundaries

The three libraries use one typed C++ controller with section-specific source
data and presentation rows. Ingredient taxonomy filters support multiple
selections with OR semantics; forms filter by shape; units filter by physical
entity and measurement system. Search is combined with active filters.

Validation completed with Qt 6.11.1/MSVC 2022 on Windows and the ARM64 debug
APK on the Galaxy Tab SM-X920 against Mini1. Live checks covered 40 ingredients,
12 baking forms, and 18 units; search and touch menus; expanded tablet and
compact phone layouts; rotation; and background/resume with section and filter
state preserved. The Windows build, QML lint, and both focused C++ tests pass.

### Stage 3: Shopping and Taxonomy - Complete (2026-07-19)

- implement session-only recipe selection and server-generated shopping lists
- preserve source attribution, quantities, and checked state
- implement category, tag, and ingredient taxonomy trees
- implement create, inline rename, explicit Move/reparent, and delete behavior
- keep explicit Move as the touch-safe operation; desktop drag/drop is optional

Shopping selections, batch counts, generated ingredients, and checked state are
owned by a session-only C++ controller. Consolidation remains server-owned and
preserves category grouping plus nested recipe source chains. A separate typed
taxonomy controller caches and flattens the Category, Ingredient, and Tag trees;
all mutations reload the authoritative server tree.

Validation completed with Qt 6.11.1/MSVC 2022 on Windows and the ARM64 debug
APK on the Galaxy Tab SM-X920 against Mini1. Live checks covered two-recipe
batch consolidation into 19 source-attributed ingredients, checked state, all
three taxonomy trees (16/26/20 nodes), inline-edit cancellation on focus loss
and Escape, touch action menus, move-parent exclusion of the current subtree,
expanded and compact layouts, rotation, background/resume, and recovery after
the development SSH tunnel was restored. The Windows build, QML lint, and all
four focused C++ tests pass. Live validation did not perform destructive
taxonomy mutations against Mini1; controller tests cover create, rename, move,
delete, and authoritative reload behavior.

### Stage 4: Import and Media - Complete on Windows and Android (2026-07-19)

- turn the validated native document picker into JSON/JSONL/ZIP preview
- expose skip/update/rename conflict decisions before execution
- preserve unit mappings, taxonomy reuse, sub-recipe links, provenance, and
  original-media references
- upload bundled images and expose recipe-media review behavior

The Qt implementation now accepts standalone JSON/JSONL and bounded ZIP
bundles, parses them away from the GUI thread, refreshes live server references,
and presents recipe counts, warnings, records to create, and per-conflict
Update/Skip/Rename choices. Execution reuses or creates taxonomy and master
ingredient records, applies unit mappings, writes recipes in two passes so
cross-file sub-recipes resolve, stores provenance separately from descriptions,
persists original-media references, and streams photos with Skip/Append/Replace
update policies. Android `content://` documents are copied into a temporary
app-private workspace with a 512 MiB input limit before parsing.

Windows validation passes the MSVC build, QML lint, eight focused/default tests,
and an opt-in live contract against an isolated copy of the Mini1 database. The
live contract imported three recipes with eight photos; database verification
found one primary photo per recipe, eight linked original-media records, the
`unified-json-import-v1` provenance schema, and no metadata appended to recipe
descriptions.

Physical Android validation passes on a Galaxy Tab SM-X920 running Android 16.
The Qt document picker selected the ZIP from Downloads, preview reported three
recipes, 31 ingredients, 20 steps, and eight media files, and conflict choices
were changed and restored before execution. The preview and Replace-media choice
survived portrait/landscape rotation. Import into a disposable Mini1 database
updated all three recipes and uploaded all eight photos. Recipe detail displayed
the stored provenance and linked original-media records, and remained connected
with its state intact after background/resume. Post-run database inspection
matched the Windows contract, and Android logs contained no fatal, QML, gRPC, or
connection errors. The tested ARM64 APK uses Qt 6.11.1, NDK 28.2, SDK 36, and
JDK 17.

ZIP extraction currently uses Qt's private `QZipReader` API. This deliberately
pins import builds to the matching Qt 6.11 patch release and must be reassessed
if Qt adds a public ZIP API or the client upgrades Qt.

### Stage 5: Product and Release Gates

- add focused C++ tests for mappings, state transitions, and failure handling
- validate every implemented stage against Mini1 on Windows and physical Android
- measure signed release startup, memory, and package size against Flutter
- validate local-network permissions, lifecycle, picker, keyboard, and gRPC on
  an iPhone or iPad using a macOS/Xcode host
- complete GPLv3 dependency notices and distribution review
- request explicit approval before deleting Flutter or declaring Qt the product
  client

## Architecture Rules

```text
QML screens and reusable controls
    -> QObject controllers and QAbstractListModel view data
    -> feature-oriented gateway interface
    -> QtGrpcRecipeGateway
    -> generated Qt GRPC/Protobuf client
    -> Rust/tonic home-core server
```

- Keep domain mapping and request state in C++, not QML.
- Keep screen layout, interaction, and presentation in QML.
- Make request generations explicit so stale asynchronous responses cannot
  replace newer navigation or filter state.
- Do not block the Qt GUI thread with RPC, image decoding, document, or archive
  work.
- Prefer small typed structures and named helpers over compact protobuf-to-QML
  conversion code.
- Document platform-specific behavior where Windows, Android, and iOS differ.

## Acceptance Per Stage

A stage is complete only when it:

- builds with Qt 6.11/MSVC 2022 on Windows
- builds as an Android ARM64 APK with the supported Qt/NDK/JDK toolchain
- passes QML lint without warnings
- works against the live Mini1 service on Windows and the Galaxy Tab
- has no fatal Qt/QML errors during resize/rotation and background/resume
- updates nearby project documentation and `ccp/` when durable context changes

## Deferred Gates

- iOS compilation and the simulator foundation checks pass on the available
  macOS/Xcode host. Physical-device validation still requires signing assets
  plus a connected iPhone or iPad, including touch-driven picker, keyboard,
  rotation, and permission-prompt checks.
- Flutter removal remains a separate decision after full parity and release
  comparison.
- Accessibility parity is not a release requirement by owner decision, but
  semantic Qt controls should still be used where they do not distort the UI.
