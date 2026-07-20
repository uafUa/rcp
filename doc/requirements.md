# Recipe Management Enhancement - Requirements Document

## Introduction

This feature enhances the existing pastry recipe application with advanced management capabilities including search and filtering, categorization, ingredient management, form-based recipe scaling, and shopping list generation. These features work together to provide a comprehensive pastry recipe management experience that helps bakers organize, find, and adapt their recipes for different baking forms and serving requirements.

The currently active product and behavioral-reference client uses Flutter/Dart.
The completed Rust + Slint evaluation is frozen after renderer problems on the
target Android device. The current replacement candidate is a GPLv3 Qt
6.11/QML/C++ client for Windows, Android, and iOS. Flutter remains in place
until the Qt client reaches functional parity and passes all three platform
gates. Every client uses the Rust gRPC server and the canonical Protocol
Buffers contract. A replacement client has no offline recipe mode: gRPC is its
only application transport, while connection preferences and bounded in-memory
session data may be retained.

## Requirements

### Requirement 1: Recipe Search and Filtering

**User Story:** As a recipe enthusiast, I want to search and filter my recipes by various criteria, so that I can quickly find the recipe I'm looking for without scrolling through all recipes.

#### Acceptance Criteria

1. WHEN I enter text in a search box THEN the system SHALL filter recipes by name containing the search text
2. WHEN I search for an ingredient name THEN the system SHALL show recipes that contain that ingredient
3. WHEN I filter by cooking time THEN the system SHALL show recipes within the specified time range
4. WHEN I filter by serving size THEN the system SHALL show recipes that match the serving criteria
5. WHEN I apply multiple filters THEN the system SHALL show recipes that match ALL criteria
6. WHEN I clear filters THEN the system SHALL show all recipes again
7. WHEN no recipes match the search criteria THEN the system SHALL display a "No recipes found" message

### Requirement 2: Hierarchical Taxonomy System (Category, Tag, Ingredient)

**User Story:** As a pastry chef, I want to organize both recipes and ingredients with hierarchical taxonomy trees, so that I can classify data consistently and filter by parent nodes that include all descendants.

The system SHALL support 3 taxonomy types using one shared structure:

- **Category**: recipe classification (Bread, Cake, Tart, etc.)
- **Tag**: user-defined recipe grouping (Holiday, Favorites, etc.)
- **Ingredient**: ingredient classification (Flours, Sugars, Fats, Leavening, etc.)

#### Acceptance Criteria - Taxonomy Structure

1. WHEN I view a taxonomy tree THEN the system SHALL display nodes with name, optional description/icon/color, optional parent, and children.
2. WHEN I create a taxonomy node THEN the system SHALL allow root-level or child placement under an existing node of the same taxonomy type.
3. WHEN I delete a taxonomy node with children THEN the system SHALL support re-parent strategy for children.
4. WHEN I delete a taxonomy node assigned to entities THEN the system SHALL remove only associations, not the entities themselves.
5. WHEN the system starts with an empty database THEN it SHALL seed default **recipe categories** and SHALL allow user-defined tags and ingredient taxonomies.

#### Acceptance Criteria - Associations

6. WHEN I create or edit a recipe THEN the system SHALL allow assigning many categories and many tags (many-to-many).
7. WHEN I create or edit a master ingredient THEN the system SHALL allow assigning one or more ingredient taxonomies (many-to-many).
8. WHEN I assign a child taxonomy node THEN the system SHALL not auto-assign parent nodes; hierarchy SHALL be used at filter time.
9. WHEN I view recipe cards/details THEN the system SHALL display assigned category/tag taxonomy values.
10. WHEN I view ingredient library items THEN the system SHALL display ingredient taxonomy-derived grouping (with legacy category fallback for compatibility).

#### Acceptance Criteria - Hierarchical Filtering

11. WHEN I filter recipes by a category THEN the system SHALL include recipes assigned to selected category nodes and their descendants.
12. WHEN I filter recipes by a tag THEN the system SHALL include recipes assigned to selected tag nodes and their descendants.
13. WHEN I filter ingredients by ingredient taxonomy THEN the system SHALL include ingredients assigned to selected ingredient taxonomy nodes and their descendants.
14. WHEN I select multiple nodes of the same taxonomy type THEN matching SHALL be OR logic within that type.
15. WHEN I combine different taxonomy types in one query THEN matching SHALL apply type-level AND logic where supported by the search surface.
16. WHEN I filter by recipe difficulty THEN difficulty SHALL remain a flat field, separate from taxonomy.

#### Acceptance Criteria - Taxonomy Management UI

17. WHEN I open taxonomy management THEN the system SHALL provide separate views for Categories, Ingredients, and Tags.
18. WHEN I click a taxonomy name THEN inline rename mode SHALL open.
19. WHEN inline rename loses focus without changes THEN edit mode SHALL close (cancel).
20. WHEN hovering the taxonomy name THEN hover/tap highlight SHALL be limited to the name text area, not full row width.
21. WHEN usage counts are enabled THEN recipe taxonomies SHALL show recipe counts and ingredient taxonomies SHALL show ingredient counts (direct and aggregated).
22. WHEN I choose Move on a taxonomy node THEN the client SHALL provide an explicit parent selector that works with mouse, keyboard, and touch.
23. WHEN selecting a new taxonomy parent THEN the node itself and all of its descendants SHALL be excluded from the destination list.
24. WHEN I delete a taxonomy node THEN the client SHALL confirm that child nodes will be reparented before executing the deletion.
25. WHEN a taxonomy mutation succeeds THEN the client SHALL reload and display the authoritative server tree instead of assuming a local result.

### Requirement 3: Pastry Ingredient Management System

**User Story:** As a pastry chef, I want to maintain a master list of baking ingredients with their specific properties, so that I can ensure consistency across recipes and understand ingredient behavior in different applications.

#### Acceptance Criteria

1. WHEN I add an ingredient to a recipe THEN the system SHALL suggest ingredients from the pastry-focused master list.
2. WHEN I create a new ingredient THEN the system SHALL add it with pastry-specific properties (protein content for flour, fat content for dairy, etc.).
3. WHEN I view an ingredient THEN the system SHALL show baking-relevant information (gluten content, melting point, substitution ratios).
4. WHEN I edit an ingredient in the master list THEN the system SHALL update it across all recipes that use it.
5. WHEN I categorize ingredients THEN the system SHALL classify them with hierarchical ingredient taxonomy nodes.
6. WHEN I filter/search ingredients THEN the system SHALL support name query plus ingredient taxonomy filters.
7. WHEN I view ingredient substitutions THEN the system SHALL show common pastry substitutions and conversion ratios.
8. WHEN I specify an ingredient amount THEN the system SHALL reference a measurement unit entity from the MU library (see Requirement 10) rather than a free-text unit string.
9. WHEN I add a sub-recipe as an ingredient THEN the system SHALL link to the referenced recipe (see Requirement 11).
10. WHEN a legacy ingredient category string exists THEN the system SHALL remain backward compatible while preferring ingredient taxonomy associations.

### Requirement 4: Form-Based Recipe Scaling for Pastries

**User Story:** As a pastry chef, I want to scale recipes based on different baking forms directly within the recipe detail view, so that I can adapt recipes for different pan shapes and sizes without leaving the recipe page or doing manual calculations.

#### Acceptance Criteria

1. WHEN I view a recipe that has an original baking form THEN the system SHALL display a form dropdown above the ingredients list labeled "Scale to form"
2. WHEN I select a different baking form from the dropdown THEN the system SHALL automatically recalculate all ingredient quantities based on volume ratios and update the ingredient list live
3. WHEN the ingredient list is scaled THEN the system SHALL show scaled quantities in a distinct color (green) with the original quantity appended as "[was X]" on each line
4. WHEN a non-original form is selected THEN the system SHALL display "Original form: <name>" text and a scaling factor badge (e.g. "1.44x") below the dropdown
5. WHEN I select the original form from the dropdown THEN the system SHALL show original quantities and display "Showing original quantities"
6. WHEN I view the form dropdown THEN the system SHALL mark the recipe's original form with "(original form)" text in bold/blue styling
7. WHEN I switch between pan shapes (round to rectangular, square to loaf) THEN the system SHALL maintain equivalent volume calculations
8. WHEN the scaling factor is very small or large THEN the system SHALL warn about potential baking issues
9. WHEN a recipe has no original form assigned THEN the system SHALL NOT display the scaling dropdown

### Requirement 4.1: Baking Form Database

**User Story:** As a baker, I want to select from common baking forms with predefined dimensions, so that I can quickly scale recipes without measuring pans manually.

#### Acceptance Criteria

1. WHEN I create a recipe THEN the system SHALL allow me to assign an original baking form via `original_form_id` linking to the form database
2. WHEN I view the recipe detail THEN the system SHALL populate the scaling dropdown with all available forms, showing name and volume (e.g. "Round 20cm (2200ml)")
3. WHEN I browse the Forms library THEN the system SHALL show common sizes (round 18-26cm, rectangular, loaf, bundt, sheet pan) with their dimensions and volumes
4. WHEN I add a custom form THEN the system SHALL save it for future use with dimensions and volume
5. WHEN I select a form in the scaling dropdown THEN the system SHALL display its volume in the dropdown label
6. WHEN I compare forms THEN the system SHALL calculate the scaling factor as target_volume / original_volume

### Requirement 5: Pastry Shopping List Generation

**User Story:** As a pastry chef planning multiple baking projects, I want to generate shopping lists from selected recipes with proper scaling, so that I can efficiently purchase ingredients for different pan sizes and batch quantities.

#### Acceptance Criteria

1. WHEN I select multiple pastry recipes THEN the system SHALL allow me to generate a consolidated shopping list
2. WHEN generating a shopping list THEN the system SHALL combine duplicate ingredients and sum their quantities using proper baking measurements
3. WHEN ingredients have different units THEN the system SHALL convert to baker-friendly units (grams, ounces, cups as appropriate)
4. WHEN I view a shopping list THEN the system SHALL organize ingredients by baking category (flours, fats, sweeteners, dairy, etc.)
5. WHEN I include scaled recipes THEN the system SHALL use the form-adjusted quantities in the shopping list
6. WHEN I check off items on the shopping list THEN the system SHALL mark them as completed with quantity verification
7. WHEN I save a shopping list THEN the system SHALL include the original recipes and scaling information for reference
8. WHEN I export a shopping list THEN the system SHALL provide baker-friendly formats with clear quantity specifications
9. WHEN combining similar ingredients THEN the system SHALL handle baker's percentages and weight-based measurements appropriately
10. WHEN a recipe contains sub-recipe ingredients (see Requirement 11) THEN the system SHALL automatically expand them into their constituent ingredients, scale by the requested portions, and consolidate with the parent recipe's ingredients
11. WHEN consolidating ingredients with different measurement units of the same physical entity THEN the system SHALL convert to the base unit before summing (e.g., g and kg both converted to grams)
12. WHEN displaying rolled-up sub-recipe ingredients THEN the system SHALL show the source chain (e.g., "Fruit Tart > Pastry Cream")
13. WHEN I change a selected recipe's batch count THEN the generated shopping list SHALL be invalidated until I generate it again.
14. WHEN I generate a shopping list THEN recipe selections, batch counts, the result, and checked state SHALL remain session-only and SHALL NOT create an offline recipe store.
15. WHEN the generated list contains several ingredient groups THEN each group SHALL display its item count and each ingredient SHALL retain its server-provided source chain.
16. WHEN I clear a shopping list THEN the client SHALL clear the process-local selection and result without deleting recipe or ingredient data on the server.

## Cross-Feature Integration Requirements

### Requirement 6: Unified Search Experience

**User Story:** As a user, I want all search and filtering features to work together seamlessly, so that I can find exactly what I'm looking for using any combination of criteria including hierarchical categories and tags.

#### Acceptance Criteria

1. WHEN I use the search/filter interfaces THEN the system SHALL provide options to search by name/ingredients and filter by recipe taxonomies (category/tag), and ingredient taxonomy where applicable
2. WHEN I apply filters THEN the system SHALL show the active filter criteria clearly, including the hierarchy path for category/tag selections (e.g., "Bread > White Bread")
3. WHEN I save search criteria THEN the system SHALL allow me to reuse common searches
4. WHEN search results are displayed THEN the system SHALL highlight matching terms and show why each recipe matched
5. WHEN I select a category or tag filter THEN the system SHALL use hierarchical expansion as defined in Requirement 2 (selecting a parent includes all descendants)
6. WHEN I combine text search with category/tag filters THEN the system SHALL apply text search WITHIN the filtered set (AND logic)

### Requirement 7: Recipe Photo Management

**User Story:** As a pastry chef, I want to attach and preview photos of my recipes, so that I can visually document the final results and reference them when baking.

#### Acceptance Criteria

1. WHEN I create or edit a recipe THEN the system SHALL allow me to attach multiple photos
2. WHEN I view a recipe THEN the system SHALL display the main photo prominently
3. WHEN I browse recipes THEN the system SHALL show thumbnail photos in the recipe list
4. WHEN I attach photos THEN the system SHALL support common image formats (JPEG, PNG, WebP)
5. WHEN I view recipe photos THEN the system SHALL provide a full-screen photo viewer with navigation
6. WHEN I organize photos THEN the system SHALL allow me to set a primary photo and reorder others
7. WHEN I search recipes THEN the system SHALL prioritize recipes with photos in results
8. WHEN I scale a recipe THEN the system SHALL preserve all associated photos
9. WHEN I export or share recipes THEN the system SHALL include photos in the export
10. WHEN I manage storage THEN the system SHALL optimize photo sizes for performance while maintaining quality

### Requirement 8: Data Consistency and Performance

**User Story:** As a system user, I want the enhanced features to work efficiently with large recipe collections, so that the application remains responsive as my recipe database grows.

#### Acceptance Criteria

1. WHEN I have hundreds of recipes THEN the system SHALL maintain fast search and filtering performance
2. WHEN I modify ingredient data THEN the system SHALL maintain consistency across all related recipes
3. WHEN I perform bulk operations THEN the system SHALL provide progress feedback
4. WHEN data conflicts occur THEN the system SHALL provide clear resolution options
5. WHEN I backup my data THEN the system SHALL include all taxonomy trees (categories, tags, and ingredient taxonomies with hierarchy), ingredient information, and photos

### Requirement 9: gRPC Communication and Architecture

**User Story:** As a system administrator, I want the application to use modern, efficient communication protocols, so that the system can handle concurrent users and provide fast response times.

#### Acceptance Criteria

1. WHEN the client communicates with the server THEN the system SHALL use gRPC protocol for all API calls
2. WHEN data is transmitted THEN the system SHALL use Protocol Buffers for efficient serialization
3. WHEN multiple clients connect THEN the system SHALL handle concurrent gRPC connections efficiently
4. WHEN network errors occur THEN the system SHALL provide appropriate error handling and retry mechanisms
5. WHEN the server starts THEN the system SHALL bind to the configured gRPC port and accept connections
6. WHEN API calls are made THEN the system SHALL validate request/response message formats according to protobuf schema
7. WHEN extending the API THEN the system SHALL maintain backward compatibility through protobuf versioning
8. WHEN monitoring the system THEN the system SHALL provide gRPC-specific metrics and health checks

### Requirement 10: Measurement Units System

**User Story:** As a pastry chef, I want to manage a library of measurement units with conversion relationships, so that ingredient amounts are unambiguous, convertible between systems (metric/imperial), and consistently referenced across all recipes.

#### Acceptance Criteria

1. WHEN I view the Measurement Units library THEN the system SHALL display all units grouped by physical entity (Weight, Volume, Count, Length, Temperature)
2. WHEN I create a measurement unit THEN the system SHALL require a name, abbreviation (unique), physical entity, and a base conversion factor (`to_base_factor`) where 1 unit = factor base-units (e.g., 1 kg = 1000 g)
3. WHEN I convert between units of the same physical entity THEN the system SHALL compute `result = amount * from.to_base_factor / to.to_base_factor`
4. WHEN I attempt to convert between units of different physical entities THEN the system SHALL reject the conversion with an error message
5. WHEN I delete a measurement unit THEN the system SHALL block deletion if any ingredient currently references that unit
6. WHEN I update a measurement unit abbreviation THEN the system SHALL update the text `unit` field on all affected ingredient rows for backward compatibility
7. WHEN the system starts with an empty database THEN it SHALL seed standard measurement units: g, kg, mg, oz, lb (weight); ml, L, tsp, tbsp, cup, fl oz, dl (volume); pc, dozen, pinch, sprig, whole, batch (count)

### Requirement 11: Sub-Recipes (Recipe Composition)

**User Story:** As a pastry chef, I want to include other recipes as ingredients within a recipe, so that I can compose complex pastries (e.g., a fruit tart = crust + pastry cream + topping) from reusable building blocks without duplicating ingredient lists.

#### Acceptance Criteria

1. WHEN I add an ingredient to a recipe THEN the system SHALL allow me to toggle "This is a sub-recipe" and select an existing recipe as the ingredient
2. WHEN I view a recipe that contains sub-recipe ingredients THEN the system SHALL display the sub-recipe name, servings, and a link to view the full sub-recipe
3. WHEN I expand a sub-recipe ingredient in the recipe detail THEN the system SHALL show the sub-recipe's own ingredient list, scaled by the requested portions
4. WHEN a sub-recipe is used in multiple parent recipes THEN the system SHALL reuse the same recipe definition without duplication
5. WHEN I scale a parent recipe (via form scaling) THEN the system SHALL proportionally scale sub-recipe ingredient quantities
6. WHEN generating a shopping list for a recipe with sub-recipes THEN the system SHALL recursively expand all sub-recipe ingredients, apply scaling, and consolidate with the parent recipe's ingredients
7. WHEN a circular reference is detected (recipe A contains B, B contains A) THEN the system SHALL prevent the loop and display an error, enforcing a maximum nesting depth of 10 levels

### Requirement 12: Unified JSON Recipe Import (Phase 2)

**User Story:** As a user importing existing recipes, I want to import one or many recipes from unified JSON/JSONL or a ZIP bundle with a dry-run preview and conflict actions, so that I can safely upsert data without creating duplicates.

#### Acceptance Criteria

1. WHEN I select a unified recipe import file THEN the client SHALL support `.json`, `.jsonl`, and bounded `.zip` bundle inputs.
2. WHEN I run preview (dry-run) THEN the system SHALL show:
   - recipe names and aggregate counts (recipes, ingredient sets, ingredients, instructions, media)
   - taxonomy nodes to create (category, tag, ingredient taxonomy)
   - master ingredients to create
   - unit normalization and unresolved units
   - warnings that may affect import quality
3. WHEN preview detects recipe name conflicts with existing data THEN the system SHALL show per-recipe conflict actions: `Update`, `Skip`, or `Rename`.
4. WHEN I choose `Rename` for a conflict THEN the system SHALL allow editing the target recipe name before import execution.
5. WHEN I confirm import after dry-run THEN the system SHALL:
   - create missing taxonomies
   - create missing master ingredients
   - upsert recipes according to selected conflict actions
6. WHEN a taxonomy or master ingredient already exists by normalized name THEN the importer SHALL reuse it instead of creating duplicates.
7. WHEN a recipe already exists and action is `Update` THEN the importer SHALL update that recipe instead of creating a new row.
8. WHEN a recipe conflict action is `Skip` THEN the importer SHALL skip that recipe and continue processing others.
9. WHEN a unit is unknown to the Measurement Units library THEN the system SHALL keep the text unit and continue import with `unit_id = null`.
10. WHEN unit aliases are present (including locale variants such as `count/pieces`, and `stick`) THEN the importer SHALL normalize using built-in rules plus optional configurable alias mappings from `unit-mapping.json`.
11. WHEN import JSON defines `is_sub_recipe` and `sub_recipe_ref` THEN the importer SHALL resolve `sub_recipe_id` in a second pass, including references between recipes in the same batch.
12. WHEN a sub-recipe reference cannot be resolved THEN the importer SHALL keep import successful, preserve `is_sub_recipe`, and report unresolved-reference warnings.
13. WHEN source metadata is present in `recipe.sources[]` THEN the importer SHALL persist provenance in a dedicated recipe import metadata field, separate from human-facing recipe description text.
14. WHEN the import JSON contains `recipe.media[]` image items with valid file paths and recipe action is `Create` THEN the system SHALL upload those images after recipe creation and attach them to the recipe.
15. WHEN one or more images are uploaded for a newly created recipe or a `Replace` update THEN the system SHALL set the first uploaded image as primary photo.
16. WHEN recipe action is `Update` THEN import preview SHALL allow selecting update-media policy: `Skip`, `Append`, or `Replace`.
17. WHEN update-media policy is `Skip` THEN media upload SHALL be skipped for updated recipes and reported as media warnings.
18. WHEN update-media policy is `Append` THEN new media SHALL be uploaded without deleting existing media or changing the existing primary photo.
19. WHEN update-media policy is `Replace` THEN existing media for the updated recipe SHALL be deleted before uploading new media.
20. WHEN import succeeds THEN the client SHALL refresh the recipe list and show a summary message with created/updated/skipped counts.
21. WHEN import fails THEN the client SHALL show a clear error message and SHALL NOT report success.
22. WHEN import JSON contains `recipe.media[]` THEN the system SHALL persist the original media references (type/path/url/description and optional linked uploaded photo id) in a dedicated storage structure for later review.

### Requirement 13: Native Cross-Platform Client Evaluation

**User Story:** As a user, I want a native-compiled client with consistent access to my home-core recipe server on Windows, Android, and iOS, while retaining Flutter until a replacement demonstrates lower platform risk and acceptable implementation effort.

#### Acceptance Criteria

1. WHEN the replacement client accesses application data THEN it SHALL use the canonical gRPC API and SHALL NOT maintain an offline recipe database.
2. WHEN network or server availability changes THEN the client SHALL show connecting, connected, retrying, disconnected, and actionable error states.
3. WHEN a photo is downloaded THEN the client SHALL use the streaming photo RPC, decode outside the UI thread, and retain only a bounded in-memory cache.
4. WHEN the available width is compact, medium, or expanded THEN navigation and screen composition SHALL adapt without leaving a width range inaccessible.
5. WHEN a server endpoint is configured THEN the client SHALL allow the user to review and change it without rebuilding the application.
6. WHEN running network, image, or import work THEN the client SHALL keep that work off the UI event loop.
7. WHEN the replacement is evaluated for cutover THEN Windows, Android, and iOS release candidates SHALL pass their platform gates before Flutter is removed.
8. WHEN iOS release validation is performed THEN it SHALL use macOS and Xcode for compilation, signing, simulator, and device testing.
9. WHEN migration code is maintained THEN presentation, state, transport, and platform integration SHALL remain separated and understandable to human maintainers.
10. WHEN an HTTPS server endpoint is configured THEN the client SHALL perform certificate validation using operating-system trust roots and SHALL allow an optional private CA certificate.
11. WHEN the app is displayed around mobile system bars, notches, or a software keyboard THEN interactive content SHALL remain inside the platform-reported usable area.
12. WHEN the Android app returns from suspension THEN it SHALL re-establish server state without requiring a manual restart.
13. WHEN a custom interactive component is used THEN it SHALL provide reliable touch behavior, keyboard behavior where applicable, and visible interaction state.
14. WHEN a scrollable view is used on a touch device THEN content SHALL support drag-panning rather than requiring a scrollbar or mouse wheel.
15. WHEN recipes and media are exchanged as a mobile import container THEN the client SHALL accept a ZIP bundle and SHALL keep its extracted JSON/JSONL recipes, unit mappings, and referenced media readable for the full preview and execution operation.
16. WHEN a ZIP import is processed THEN the client SHALL reject parent traversal, absolute paths, links, special files, duplicate paths, and archives that exceed configured entry or expanded-size limits.
17. WHEN a mobile user chooses an import bundle THEN the client SHALL use the platform document provider rather than requiring a manually entered filesystem path.
18. WHEN a document provider returns a URI that application code cannot read directly THEN platform integration SHALL copy it into bounded app-private storage and pass only the resulting local path to the import workflow.
19. WHEN a replacement framework is evaluated THEN the existing Flutter implementation SHALL remain available as the functional and mobile-effort benchmark.
20. WHEN the Qt replacement candidate is evaluated THEN one vertical-slice POC SHALL demonstrate a sizeable recipe list, asynchronous streamed thumbnails, a keyboard-visible modal, rotation, native document selection, and background/resume reconnection before a full rewrite begins.
21. WHEN the Qt POC uses Qt GRPC under its open-source license THEN the client SHALL be treated as GPLv3 software and SHALL include a distribution-compliance review before release.
22. WHEN Slint is reconsidered for this mobile client THEN its stable renderer SHALL first pass repeated-touch and lifecycle validation on the actual Android and iOS target devices.
23. WHEN a Qt recipe opens a linked sub-recipe and returns THEN the client SHALL restore the exact displayed parent state, including selected baking form, scaled quantities, guidance, original quantities, and loaded photo.
24. WHEN baking forms are selected on a touch device THEN the Qt client SHALL expose a semantic touch-capable control rather than relying on a desktop-only interaction path.
25. WHEN the Qt client displays ingredient, baking-form, or measurement-unit reference data THEN it SHALL use adaptive shared navigation and layouts suitable for desktop, tablet, and mobile widths.
26. WHEN multiple ingredient taxonomy filters are selected THEN the Qt client SHALL include an ingredient that matches any selected taxonomy and SHALL combine that result with text search.
27. WHEN the Qt client displays baking forms THEN it SHALL expose shape filtering and the available dimensions, volume, surface area, capacity, and standard-form state.
28. WHEN the Qt client displays measurement units THEN it SHALL expose physical-entity and measurement-system filters together with abbreviation and base conversion information.
29. WHEN the server endpoint changes THEN the Qt client SHALL invalidate stale reference data and immediately reload the currently selected reference library from the new endpoint.
30. WHEN the Qt client generates a shopping list THEN C++ SHALL own recipe selection, batch quantities, generated result, and checked state while the server SHALL own ingredient consolidation.
31. WHEN the Qt client displays taxonomy management THEN it SHALL load Category, Ingredient, and Tag trees through typed C++ state rather than exposing generated protobuf objects to QML.
32. WHEN a taxonomy name editor loses focus or receives Escape without a committed change THEN it SHALL close without sending an update RPC.
33. WHEN the Qt client offers taxonomy reparenting THEN explicit Move SHALL remain available on desktop, tablet, and mobile even if desktop drag/drop is added later.
34. WHEN Stage 3 is accepted THEN shopping and taxonomy flows SHALL be validated against Mini1 on Windows and physical Android, including expanded and compact layouts, rotation, and background/resume.
35. WHEN Stage 4 is accepted THEN import preview and execution SHALL pass focused tests plus an isolated live-server contract, and the complete picker/preview/rotation/execution flow SHALL be validated on physical Android before the stage is marked device-complete.
36. WHEN the iOS client connects directly to a home-core server THEN its bundle SHALL declare why local-network access is needed and SHALL permit local IP endpoints without enabling unrestricted network loads.
