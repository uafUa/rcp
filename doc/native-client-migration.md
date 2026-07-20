# Native Rust + Slint Client Migration Plan

> Historical evaluation record: on 2026-07-19 further Slint investment was
> paused after Android renderer findings. The active replacement evaluation is
> the Qt proof of concept in `doc/qt-client-poc.md`. Flutter remains the product
> client, and `client/` is frozen rather than deleted.

## Status

Phase 0-2 proof-of-concept implementation completed on 2026-07-10. Continuation
was approved and Phase 3 recipe-detail/scaling, Phase 4 read-only libraries,
and the core Phase 5 interactive workflows were implemented on 2026-07-11.
Later parity phases remain in progress.

This document defines the migration from the active Flutter client to a new
Rust + Slint client. The legacy implementation in `client/` was replaced in
place after Phase 0-2 implementation was approved.

The Flutter client remains the behavioral reference and active client until
the replacement passes the parity and platform gates in this plan.

## Phase 0-2 Implementation Result

Implemented:

- replaced the legacy monolithic Slint client with a split Rust/Slint structure
- pinned Slint 1.17.1 and retained `client` as the Rust workspace member
- separated tonic transport, application controller/state, view-model mapping,
  runtime ownership, and Slint presentation
- added a `RecipeApi` trait so controller tests can use alternate implementations
- added editable server endpoint settings with Windows user-config persistence
- implemented visible connecting, retrying, disconnected, error, empty, and
  loading states
- implemented four-attempt exponential reconnect behavior with delays capped by
  the attempt policy
- implemented real `ListRecipes`, `SearchRecipes`, and streamed `GetPhoto` calls
- implemented off-UI-thread image decoding, four-way thumbnail concurrency, and
  a 64-entry memory-only LRU thumbnail cache
- implemented compact, medium, and expanded recipe-list compositions plus a
  minimal read-only detail navigation shell
- added Windows, Android NativeActivity, and iOS library entry points
- added ARM64 Android `cargo-apk` metadata and cleartext development-network
  permission

Verified on the local Windows development machine:

- `cargo test -p client`: 4 tests passed
- strict client clippy passed; generated `shared` enums require a command-line
  `large_enum_variant` lint exception
- real local Rust server returned 7 recipes and streamed primary thumbnails
- direct Windows-to-Mini1 validation returned 7 recipes in 3 ms and streamed
  all available primary thumbnails from the deployed server
- reconnect test recovered after an actual failed connection and loaded all 7
  recipes when the server became available during retry
- Windows release build succeeded; executable size was 16,097,792 bytes
- Windows release window appeared in approximately 3.3 seconds in one local
  measurement
- loaded Windows process working set was approximately 88.5 MB in one local
  measurement
- ARM64 Android debug and release APK builds succeeded
- optimized ARM64 APK size was 8,978,801 bytes; the POC artifact was signed with
  the local Android debug key, not a production release key

Validation status at the end of Phase 0-2:

- no Android device or emulator was attached during Phase 0-2; the core APK,
  network, safe-area, suspend/resume, rotation, and touch checks were subsequently
  completed during Phase 7 as documented below
- iOS compilation, host-project integration, signing, and runtime testing require
  macOS and Xcode
- TLS and the production certificate/trust policy remain a release-phase decision
- imports and media remain in later phases

## Phase 3 Implementation Result

Implemented:

- full recipe detail loading by ID rather than reusing recipe-list summaries
- complete metadata, primary full-resolution photo, ingredient sets, notes,
  instructions, durations, taxonomy paths, yield, time, servings, and temperature
- a dedicated Rust detail controller separate from recipe-list state
- explicit current/requested/parent-stack state so child navigation cannot erase
  the parent recipe
- inline expandable sub-recipe ingredient previews plus full child navigation
- Back restoration of parent ingredients and instructions without a parent refetch
- server-side form scaling with factor, adjusted baking guidance, warnings, and
  original-versus-scaled quantities
- scaling eligibility checks for recipes without an original baking form
- compact single-column, medium split, and expanded summary/ingredients/
  instructions compositions
- full-photo caching in a separate bounded 8-entry memory-only cache
- add-to-shopping-list parity with the current Flutter placeholder action

Verified:

- 6 default native-client tests pass; 1 live-server test remains ignored by default
- the explicit Mini1 contract test passes for detail, sub-recipe IDs, baking forms,
  scaling, and full-photo streaming
- live UI automation opened Fruit Tart, expanded Pastry Cream ingredients, opened
  the full Pastry Cream recipe, and restored Fruit Tart with its sub-recipe action
- strict client clippy passes with only the generated-protobuf enum exception
- Windows release build succeeds at 17,446,912 bytes
- ARM64 Android release APK builds at 9,339,249 bytes and remains signed with the
  local debug key for development validation

Remaining Phase 3 platform validation:

- compile and exercise the iOS host integration on macOS/Xcode

Android baking-form scaling is device-validated on the Galaxy Tab: selecting a
6-inch form for Classic Fruit Tart returned scaled ingredient quantities,
timing guidance, and the fractional-egg warning.

## Phase 4 Implementation Result

Implemented:

- real gRPC loading for master ingredients, baking forms, measurement units,
  and Category/Ingredient/Tag taxonomy trees
- one dedicated library controller and shared adaptive library surface rather
  than four duplicated state/UI implementations
- ingredient search with category, composition, taxonomy, and substitution data
- baking-form search and shape filtering with dimensions, volume, and standard status
- measurement-unit search and physical-entity filtering with conversion factors
- read-only taxonomy type switching, hierarchical indentation, full paths, and counts
- explicit desktop, rail, and compact navigation access to every Phase 4 library
- loading, empty, and actionable error states for all library destinations

Verified:

- 8 default native-client tests pass; 1 live-server test remains ignored by default
- the Mini1 contract test passes for all four library RPC groups in addition to
  recipe detail, scaling, and photos
- desktop UI automation loaded Ingredients, Forms, Units, and Taxonomy data
- strict client clippy passes with the generated-protobuf enum exception
- Windows release build succeeds at 18,283,520 bytes
- ARM64 Android release APK builds at 9,548,145 bytes with the development debug key

Remaining Phase 4 platform validation:

- compile and exercise the library screens on macOS/iOS

Android text search, category filtering, and compact bottom navigation are
device-validated. This validation also exposed and fixed the server's original
contentless FTS schema; existing databases now rebuild a readable, updateable
index during startup.

## Phase 5 Implementation Result

Implemented:

- a dedicated shopping controller with session-only recipe selections,
  quantities, generated ingredients, and checked state
- real `GenerateShoppingList` requests with consolidated amounts, categories,
  and source-recipe chains
- direct Add to shopping list integration from recipe detail
- an expanded two-pane shopping layout and a bounded, scrollable compact layout
- a dedicated editable taxonomy controller separate from read-only libraries
- Category, Ingredient, and Tag tree switching
- create-at-root and create-as-child actions
- inline rename for the selected tree row
- explicit parent selection and move that works with mouse, keyboard, and touch
- two-step delete confirmation using the reparent strategy so children are kept
- cycle prevention in the parent selector by excluding the selected subtree
- progress, success, validation, and server error states for mutations

Verified:

- 10 default native-client tests pass; 2 live-server tests remain ignored by default
- live Mini1 shopping generation returns consolidated ingredients
- a live disposable-node contract test passes create, rename, move, and delete,
  and cleans up its uniquely named test nodes
- strict client clippy passes with the generated-protobuf enum exception
- Windows release build succeeds at 20,519,936 bytes
- optimized ARM64 Android APK builds at 10,043,761 bytes and verifies with the
  local development signing key

Remaining Phase 5 validation and enhancement:

- compile and exercise the workflows on macOS/iOS
- desktop drag/drop reparenting is not implemented; explicit Move is the
  supported cross-platform operation and avoids a drag-only accessibility path

Android compact shopping selection/generation and compact taxonomy
selection/rename/move/delete controls are device-validated. Taxonomy mutations
also pass against an isolated disposable server and clean up their test nodes.

## Phase 6 Core Implementation Result

Implemented:

- typed Rust models for the existing unified recipe import schema
- JSON, JSONL, array, and `recipes` wrapper parsing outside UI code
- UTF-8 byte-order-mark handling for imported JSON and unit mappings
- safe media lookup relative to either a selected file or its bundle ancestors
- rejection of absolute and parent-traversal media references
- default unit aliases plus bundle-local `unit-mapping.json` overrides
- preview analysis for counts, missing taxonomies/master ingredients, normalized
  and unresolved units, existing/duplicate recipe conflicts, media files, and
  unresolved sub-recipe references
- a responsive Slint preview screen reachable from Recipes and desktop navigation
- per-conflict Update, Skip, and Rename decisions with editable rename targets
- Skip, Append, and Replace media policies
- recipe/taxonomy/master-ingredient create and recipe update transport methods
- two-pass execution so cross-file sub-recipe references resolve after IDs exist
- streamed photo upload, replacement cleanup, and primary-photo selection
- provenance JSON and original-media references separate from recipe description
- explicit progress, partial-failure, warning, and completion messages
- idempotent fresh-server startup when schema initialization already seeded units

Verified:

- all three checked-in JSONL recipes parse successfully
- the checked-in bundle preview resolves all eight images and all sample units
- a disposable-server import created a renamed Gingerbread recipe, uploaded both
  images, selected a primary photo, and preserved provenance plus two original-media references
- fresh disposable-server startup succeeds without duplicate unit insertion
- 15 default native-client tests and 14 server tests pass; 3 live tests remain opt-in
- strict client clippy passes with the generated-protobuf enum exception
- Windows release build succeeds at 22,140,416 bytes
- optimized ARM64 Android APK builds at 10,514,801 bytes and verifies with the
  local development signing key

Still required for the Phase 6 platform gate:

- add native bundle/container selection on iOS; Windows and Android now use native
  platform selection
- exercise selection plus import on iOS

The complete three-recipe Android import and the conflict/media matrix are now
validated against disposable servers. The matrix covers Skip, Update, and
Rename actions plus Skip, Append, and Replace media policies, including photo
counts and original-media provenance links.

## Phase 7 Implementation Progress

Implemented through 2026-07-12:

- native Windows JSON/JSONL selection through a platform adapter, with selection
  and parsing kept off the Slint event loop
- real tonic/rustls HTTPS support using operating-system trust roots and an
  optional persisted private CA PEM path
- Android app-private connection preference storage
- Android resume-event reconnect, with the initial launch resume ignored to
  avoid duplicate startup requests
- Slint safe-area layout bounds and virtual-keyboard-aware connection dialog
- touch drag-panning on every ScrollView and ListView
- accessibility role, label, state/description, and default-action metadata for
  custom navigation items, recipe cards, and taxonomy rows
- an iOS-specific Winit/Skia dependency set and checked-in Xcodegen/Cargo host
  project source with the local-network privacy declaration
- bounded ZIP bundle import with deterministic manifest selection, retained
  extraction lifetime, traversal/link/special-file/duplicate-path rejection,
  and per-entry/total expanded-size limits
- Slint 1.17.1 Android safe-area/rotation handling, explicit full-window
  background painting, stable ScrollView widths, and explicit touch-target
  heights for standard input rows
- Android WGPU 29 rendering because the stable Skia/OpenGL path reproducibly
  loses frame contents on the Galaxy Tab SM-X920 after repeated touch updates
- a thin Gradle `RecipeActivity` host that opens Android's document provider,
  copies a selected ZIP into bounded app-private cache storage, and returns its
  path through JNI while Rust retains all import parsing and execution logic
- replaceable Android activity-handle storage so `NativeActivity` recreation in
  a retained process does not reuse a stale handle or panic

Verified locally:

- 18 default client tests pass; 3 live tests remain opt-in
- strict client clippy passes with the generated-protobuf enum exception
- Windows release build succeeds at 23,918,080 bytes
- ARM64 Android target compilation succeeds with TLS and lifecycle integration
- ARM64 Android debug APK builds at 90,923,377 bytes and verifies with v1, v2,
  and v3 signatures from the local development key
- the current WGPU-enabled ARM64 Android debug APK builds at 113,811,825 bytes
  and installs successfully on a Galaxy Tab SM-X920 running Android 16/API 36
- the WGPU-enabled Gradle-hosted ARM64 debug APK builds at 138,407,402 bytes
- iOS Xcodegen YAML parses locally and its workspace-relative Cargo path resolves
- the checked-in three-recipe sample round-trips through ZIP with all eight media
  references available after extraction
- the physical Android client loaded seven recipes from Mini1 over gRPC through
  an ADB/SSH development tunnel; portrait detail, ingredients, instructions,
  repeated touch input, explicit portrait/landscape rotation, safe-area painting,
  return navigation, and background/resume reload were exercised successfully
- Android document-provider selection copied the sample ZIP into app-private
  storage and produced a non-mutating preview of 3 recipes, 31 ingredients,
  20 steps, 8 media files, and the 3 expected existing-recipe conflicts
- Android executed the full bundle against an isolated disposable server: all
  3 recipes and 8 photos were created, all 8 original-media records retained
  their uploaded-photo links, and the recipe list refreshed from 4 to 7 items
- finishing and relaunching the Android activity reused the same process and
  reloaded all seven recipes without a lifecycle panic
- Android release tasks now require environment-supplied keystore credentials,
  and the Gradle host strips staged Rust DWARF data before APK packaging
- Android UIAutomator inspection exposes only the root native canvas. Slint
  1.17.1's Android backend has no accessibility-node bridge, so TalkBack cannot
  reach the app's existing Slint accessibility metadata
- Android text search, category filtering, baking-form scaling, compact shopping,
  and compact taxonomy controls pass on the Galaxy Tab
- the server FTS migration was validated against a copy of Mini1 data, deployed
  with a pre-migration database backup, and verified through the full live gRPC
  contract and Android search
- the disposable import contract covers every conflict action and media policy,
  while the disposable taxonomy contract covers create, rename, move, and delete

Remaining Phase 7 gates and decisions:

- connect the iOS native document picker to the ZIP bundle input
- provision the production Android keystore and credentials outside the repo;
  release-signing configuration and fail-fast validation are implemented
- reassess the WGPU 29 dependency before Android release cutover because Slint
  exposes it under an unstable feature name and it increases debug APK size
- generate, compile, sign, and exercise the iOS project on macOS/Xcode, including
  lifecycle reconnect
- confirm the production home-core certificate issuer and provisioning workflow;
  the client trust mechanisms no longer block HTTPS implementation

TalkBack/VoiceOver parity is explicitly outside the owner's release acceptance
criteria. Existing Slint accessibility metadata remains in place as best-effort
structure, but the missing Android backend bridge is a known non-blocking limitation.

## Goals

- Provide one Rust + Slint client targeting Windows, Android, and iOS.
- Preserve the implemented Flutter functionality and overall usability.
- Keep core application logic, protobuf handling, and gRPC communication in
  Rust without a Dart-to-Rust FFI boundary.
- Use gRPC as the only application transport to the local home-core server.
- Support the current unary RPCs and streaming photo RPCs.
- Provide deliberate compact, medium, and expanded responsive layouts.
- Minimize runtime resource use without sacrificing maintainability.
- Keep code understandable to human maintainers and separate presentation,
  state management, transport, and platform integration.

## Non-Goals

- No offline recipe data or durable content cache.
- No simultaneous redesign of the server API during the initial UI migration.
- No requirement to preserve the current legacy Slint UI structure.
- No immediate removal of Flutter before parity is demonstrated.
- No automatic home-core discovery in the first proof of concept.
- No promise of iOS release validation without access to macOS and Xcode.

## Transport Interpretation

The current protobuf contract is mostly unary gRPC. Only photo upload and
download are streaming RPCs. For this migration, "streaming gRPC" means that
gRPC is the only transport and that the existing streaming RPCs remain
supported.

A persistent server-push state stream or converting all operations to streams
would require separate protobuf and server design work and is not part of the
initial migration.

## Current Baseline

### Flutter Client

The active Flutter client contains approximately 42 non-generated Dart files
and 12,380 lines. Its main architecture is:

- `go_router` for navigation
- Provider/ChangeNotifier state stores
- generated Dart protobuf/gRPC bindings
- handwritten domain models and protobuf mappers
- client-side import orchestration
- an in-memory photo cache
- a custom theme/component layer

Implemented screen functionality:

| Screen | Current behavior |
| --- | --- |
| Recipes | Search, category/difficulty filters, thumbnails, JSON/JSONL/ZIP import, conflict actions |
| Recipe detail | Photos, ingredients, sub-recipes, instructions, inline scaling, shopping-list action |
| Scaling | Recipe/form selection, scaled quantities, adjustments, warnings |
| Shopping list | Recipe selection, generation, grouping, checked state, source chains |
| Ingredients | Search, taxonomy filtering, substitutions, responsive cards |
| Baking forms | Search, shape filtering, dimensions and volume |
| Measurement units | Search/filter and responsive list/table; mutation controls are placeholders |
| Taxonomy | Category/ingredient/tag trees, CRUD, inline rename, drag/drop reparenting |

Known responsive shortcomings to avoid carrying forward:

- widths from 768 to 1023 logical pixels receive neither desktop nor mobile
  navigation
- taxonomy is not available through the mobile bottom navigation
- tablets receive stretched mobile layouts rather than deliberate tablet
  composition
- fixed three-column desktop grids become cramped near their breakpoint
- drag/drop is not sufficient as the only taxonomy move interaction on touch
  devices

### Legacy Rust + Slint Client

The current `client/` implementation may be discarded. It is not the target
architecture because it:

- uses an old Slint version
- is desktop-oriented
- concentrates about 2,000 lines in one `.slint` file
- lacks taxonomy, measurement-unit, and import parity
- contains caching and architecture not required by the no-offline product
  model

Reusable concepts are limited to generated protobuf usage, selected transport
error handling, timeouts, and photo streaming patterns.

## Durable Architecture Decisions

- `shared/proto/recipe.proto` remains the canonical contract.
- Generated protobuf types do not become UI view models.
- `.slint` files contain presentation and interaction declarations, not
  business rules or network operations.
- Rust controllers own navigation, validation, async commands, and state
  transitions.
- tonic operations run on a Tokio runtime away from the Slint UI thread.
- Results return to Slint through event-loop-safe updates and weak handles.
- Lists exposed to Slint use model types such as `VecModel`.
- Application state explicitly represents loading, ready, empty, disconnected,
  and error states.
- Only connection preferences and bounded in-memory session data are retained
  by the client.
- Flutter remains available until the replacement is accepted.

## Target Source Structure

```text
client/
  Cargo.toml
  build.rs

  src/
    main.rs
    lib.rs
    runtime.rs
    navigation.rs
    config.rs

    api/
      mod.rs
      grpc_client.rs
      connection.rs
      photos.rs

    state/
      mod.rs
      app_state.rs
      recipe_state.rs
      ingredient_state.rs
      shopping_state.rs
      taxonomy_state.rs

    view_model/
      mod.rs
      recipe.rs
      ingredient.rs
      taxonomy.rs
      measurement_unit.rs
      mapping.rs

    platform/
      mod.rs
      windows.rs
      android.rs
      ios.rs

    import/
      mod.rs
      parser.rs
      preview.rs
      execution.rs
      unit_mapping.rs

  ui/
    app-window.slint

    theme/
      tokens.slint
      typography.slint

    components/
      adaptive-shell.slint
      navigation.slint
      buttons.slint
      cards.slint
      tags.slint
      dialogs.slint
      status-view.slint

    screens/
      recipe-list.slint
      recipe-detail.slint
      scaling.slint
      shopping-list.slint
      ingredients.slint
      forms.slint
      measurement-units.slint
      taxonomy.slint
      import-preview.slint

  platform/
    android/
    ios/

  tests/
```

The exact file split may be adjusted when implementation shows a clearer
human-maintainable boundary. Large monolithic Rust or Slint files are not an
acceptable outcome.

## Runtime Model

```text
Slint callback
    -> Rust UI controller
    -> Tokio command channel
    -> tonic API client
    -> protobuf response
    -> Rust view-model mapping
    -> Slint event-loop update
```

Rules:

- Slint components are created and updated on the UI thread.
- Network, import parsing, and image decoding do not block the UI thread.
- UI callbacks send commands instead of directly performing network work.
- The tonic client is accessed through an application trait so state tests can
  use a fake API.
- UI handles captured by asynchronous work are weak handles.
- Connection and reconnect behavior is centralized.
- Shutdown closes active work and the gRPC channel cleanly.

## Responsive Layout Model

The initial layout modes are:

| Mode | Width | Navigation | Content model |
| --- | ---: | --- | --- |
| Compact | below 700px | Bottom navigation plus More menu | Single-column, touch-first |
| Medium | 700-1099px | Navigation rail | Two-column or master-detail |
| Expanded | 1100px and above | Full sidebar | Dynamic grids and split panes |
| Wide | 1500px and above | Full sidebar | Optional persistent detail pane |

These are starting values. Components should also use minimum content widths so
layout remains usable when window scaling or font scaling changes.

Screen-specific rules:

| Screen | Compact | Medium | Expanded/Wide |
| --- | --- | --- | --- |
| Recipes | Dense list cards | Two-column grid | Dynamic grid; optional detail pane |
| Recipe detail | One scrolling column | Summary/content split | Sticky summary plus ingredient/instruction columns |
| Scaling | Inline sheet or stacked comparison | Two-pane comparison | Side-by-side original/scaled workspace |
| Shopping list | Select then review flow | Selector and results split | Persistent selector beside grouped results |
| Ingredients/forms | Cards/list | Two-column cards | Grid or table according to content |
| Units | Cards | Compact table | Full table |
| Taxonomy | Tree plus explicit Move action | Tree with rail | Mouse drag/drop plus explicit Move action |
| Import | Step-based preview | Dialog/stepper | Detailed conflict table |

All mobile screens must respect safe-area insets, software keyboard geometry,
touch target sizes, and touch panning.

## Networking and Connection Behavior

### Development

- Manually configured home-core host and port
- Insecure gRPC allowed only as an explicit development setting
- Visible connecting, connected, disconnected, and retrying states
- Automatic reconnect with bounded exponential backoff
- No local recipe fallback when the server is unavailable

### Release

- TLS through tonic/rustls
- Home-core/private CA or pinned server certificate
- Persisted connection settings
- iOS local-network usage declaration
- Android network-security configuration
- Reconnect after mobile suspend/resume and network changes

Automatic mDNS/Bonjour discovery is optional follow-up work. Manual endpoint
configuration is the initial implementation because it reduces platform scope
and makes connection failures explicit.

## Import Strategy

Initial parity ports the existing importer into Rust without redesigning the
server at the same time. The Rust import module will own:

- JSON and JSONL parsing
- dry-run preview
- normalized conflict matching
- update, skip, and rename decisions
- unit aliases and configurable mappings
- taxonomy/master-ingredient reuse
- second-pass sub-recipe resolution
- source/provenance metadata
- original media references
- append/replace/skip media policies
- streamed image upload

Platform code is responsible only for selecting files and providing readable
paths or bytes. Mobile document selection will require platform integration.

A future server-side bundle-import RPC may simplify mobile operation, but it is
not part of this migration unless separately approved.

## Implementation Phases

### Phase 0: Repository Preparation (Implemented)

Work:

- ensure the flattened repository state is safely committed or otherwise
  recoverable
- record the Flutter parity baseline
- identify transport code worth retaining
- remove the old `client/` implementation
- preserve the `client` workspace member name

Exit criteria:

- Flutter is unchanged and runnable
- the old Slint architecture is absent
- the new client directory has a clean documented baseline

### Phase 1: Native Client Foundation (Implemented for POC)

Work:

- configure the current stable Slint toolchain
- add shared Windows/library entry points needed by mobile packaging
- add build-time Slint compilation
- establish design tokens and bundled fonts/icons
- implement navigation and the adaptive shell
- implement Tokio command processing and tonic connection management
- implement connection settings and connection-state UI

Exit criteria:

- Windows client starts and closes cleanly
- the client connects to the real server
- connection failures are visible and retryable
- no network work blocks the Slint event loop

### Phase 2: Recipe List Proof of Concept (Implemented; External Validation Pending)

Work:

- load recipes through real gRPC
- use server search for query/category/difficulty filtering
- stream and decode thumbnails with bounded concurrency
- retain thumbnails only in a bounded in-memory cache
- implement loading, empty, error, disconnected, and retry states
- implement compact, medium, and expanded layouts
- navigate to a minimal read-only detail shell
- produce Windows and Android builds

Exit criteria:

- Windows release build succeeds
- Android APK runs on a device or emulator
- both connect to the actual home-core server
- thumbnail streaming and reconnect after a server restart work
- scrolling remains responsive
- startup time, idle memory, package size, and list performance are recorded

This is the first implementation review gate. Full migration should not proceed
until the proof of concept is accepted.

### Phase 3: Recipe Detail and Scaling (Android Validated; iOS Pending)

Work:

- full recipe metadata and photos
- ingredient sets and instructions
- linked and expandable sub-recipes
- add-to-shopping-list action
- inline form scaling
- dedicated scaling comparison and warnings
- responsive detail compositions

Exit criteria:

- recipe list, detail, sub-recipe navigation, and scaling match Flutter behavior
- back navigation restores the parent recipe state correctly

### Phase 4: Read-Only Libraries (Android Validated; iOS Pending)

Work:

- ingredient list, taxonomy filtering, and substitutions
- baking-form list and shape filtering
- measurement-unit search/filter/list/table
- taxonomy tree browsing and counts

Exit criteria:

- all currently implemented read-only library behavior is represented
- tablet layouts are intentional and navigable

### Phase 5: Interactive Workflows (Android Validated; iOS Pending)

Work:

- shopping-list selection, generation, grouping, source chains, and checks
- taxonomy create/edit/delete
- inline taxonomy rename
- optional desktop drag/drop reparenting after explicit Move is fully validated
- explicit Move dialog for touch devices

Exit criteria:

- shopping-list and taxonomy workflows match or improve on Flutter
- all mutations report progress and actionable errors

Measurement-unit CRUD is not a parity requirement because the Flutter controls
are placeholders. It may be implemented as separate approved scope.

### Phase 6: Import and Media (Android Validated; iOS Device Gate Pending)

Work:

- port the import parser/orchestrator to Rust
- implement preview and per-conflict decisions
- implement media policies and photo upload
- add Windows document selection
- add Android and iOS document selection
- validate all checked-in example imports

Exit criteria:

- checked-in JSON/JSONL examples import equivalent data
- provenance and original media references are preserved
- update/skip/rename and media policies behave consistently

### Phase 7: Mobile Hardening

Work:

- Android packaging and release configuration
- iOS project generation and build integration
- local-network permissions
- TLS and certificate configuration
- safe areas and software keyboard behavior
- suspend/resume reconnect
- accessibility labels and navigation
- touch-device testing

Exit criteria:

- Android release candidate passes device testing
- iOS simulator and device builds pass on macOS
- platform accessibility remains best-effort and is not a release acceptance gate

### Phase 8: Cutover

Work:

- execute the feature-parity checklist
- run both clients against the same server/data
- resolve accepted differences
- update requirements, design, README, and CCP
- remove Flutter only after explicit approval

Exit criteria:

- Windows, Android, and iOS release candidates are accepted
- no required Flutter-only workflow remains
- the Slint client is documented as the active client

## Proof-of-Concept Scope

The recipe list is the selected proof-of-concept screen because it validates
the central technical risks without first taking on platform file picking.

Included:

- real home-core connection
- recipe list and server search
- category and difficulty filters
- streamed thumbnails
- loading/error/empty/disconnected states
- responsive navigation and list/grid composition
- minimal detail navigation
- bounded in-memory thumbnail cache

Excluded:

- JSON import
- taxonomy editing
- shopping-list generation
- iOS App Store submission
- Flutter modification or removal

## Testing Strategy

Every phase should add proportionate tests:

- Rust unit tests for view models, validation, filtering, import rules, and
  state transitions
- mapper tests for protobuf-to-view-model conversion
- controller tests through a fake API implementation
- integration tests against a temporary real server where practical
- Slint compilation checks
- responsive screenshot checks at representative widths
- Windows and Android smoke builds during normal development
- iOS simulator/device checks when a macOS build host is available

The current Flutter client is the behavioral acceptance reference, but the new
architecture should not copy Flutter implementation details when a clearer
Rust design is available.

## Platform and External Dependencies

Work implementable from the current Windows environment:

- all platform-independent Rust logic
- Slint UI and responsive layouts
- Windows build and testing
- Android setup, build, emulator/device testing when SDK/NDK are available
- iOS source/project preparation

External requirement:

- actual iOS compilation, signing, simulator testing, device testing, and App
  Store packaging require macOS and Xcode

If a reachable Mac build host is provided, the iOS validation work can be
performed remotely as part of this plan.

## Open Decisions Before Release

- home-core TLS certificate and trust model
- whether automatic home-core discovery is required
- availability of a Mac or macOS CI runner
- Android and iOS native host callbacks for selecting the ZIP import container
- whether a persistent server change stream should be added later
- whether measurement-unit mutation UI should be completed during migration

These do not block Phase 1 or the Windows/Android proof of concept unless they
change the stated initial assumptions.

## Approval Gates

- Writing this document does not authorize client replacement.
- Phase 0-2 implementation started after explicit approval.
- Full parity continuation started after proof-of-concept review and approval.
- Flutter removal requires separate explicit approval after all platform gates.
