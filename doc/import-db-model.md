# Recipe App DB Model for AI-Designed Import Pipelines

## Purpose
This document describes the **current SQLite data model** used by the server, so another AI can design robust import flows from multiple source formats (JSON, HTML, Markdown, CSV, OCR text, etc.).

Source of truth in code:
- `server/src/database.rs`
- `server/src/main.rs` (sample data + seed behavior)

## Database Engine
- Engine: SQLite
- Foreign keys: `PRAGMA foreign_keys = ON`
- IDs: `INTEGER PRIMARY KEY AUTOINCREMENT`
- Timestamps: RFC3339 text strings
- Booleans: stored as `INTEGER` (`0/1`)

## High-Level Entity Groups
- Recipe core: `recipes`, `ingredient_sets`, `ingredients`, `instructions`
- Ingredient catalog: `master_ingredients`, `master_ingredient_units`, `ingredient_substitutions`
- Taxonomy: `taxonomies`, `recipe_taxonomies`, `ingredient_taxonomies`
- Units/forms/media: `measurement_units`, `baking_forms`, `recipe_photos`, `recipe_original_media`
- Shopping: `shopping_lists`, `shopping_list_recipes`
- Search index: `recipes_fts` (FTS5 virtual table)

## ER Overview
```mermaid
erDiagram
  recipes ||--o{ ingredient_sets : has
  ingredient_sets ||--o{ ingredients : has
  recipes ||--o{ instructions : has
  recipes ||--o{ recipe_tags : has_legacy_tags
  recipes ||--o{ recipe_photos : has_photos

  master_ingredients ||--o{ ingredients : referenced_by
  master_ingredients ||--o{ master_ingredient_units : has_units
  master_ingredients ||--o{ ingredient_substitutions : has_substitutions

  recipes ||--o{ recipe_taxonomies : categorized_by
  taxonomies ||--o{ recipe_taxonomies : used_by_recipe

  master_ingredients ||--o{ ingredient_taxonomies : categorized_by
  taxonomies ||--o{ ingredient_taxonomies : used_by_ingredient

  baking_forms ||--o{ recipes : original_form
  baking_forms ||--o{ shopping_list_recipes : target_form
  measurement_units ||--o{ ingredients : unit_id

  shopping_lists ||--o{ shopping_list_recipes : contains
  recipes ||--o{ shopping_list_recipes : selected_recipe
```

## Core Tables

### `recipes`
| column | type | null | notes |
|---|---|---|---|
| id | INTEGER PK | no | autoincrement |
| name | TEXT | no | recipe title |
| description | TEXT | yes | long text |
| prep_time_minutes | INTEGER | yes | |
| bake_time_minutes | INTEGER | yes | |
| bake_temperature | INTEGER | yes | |
| servings | INTEGER | yes | |
| category | TEXT | yes | legacy single category |
| difficulty | TEXT | yes | free-form |
| original_form_id | INTEGER FK | yes | -> `baking_forms.id`, `ON DELETE SET NULL` |
| yield_description | TEXT | yes | |
| primary_photo_id | INTEGER | yes | note: no FK constraint |
| import_metadata_json | TEXT | yes | JSON provenance blob for import metadata |
| created_at | TEXT | no | RFC3339 |
| updated_at | TEXT | no | RFC3339 |

### `recipe_tags` (legacy)
| column | type | null | notes |
|---|---|---|---|
| recipe_id | INTEGER FK | no | -> `recipes.id`, `ON DELETE CASCADE` |
| tag | TEXT | no | legacy tag string |
Primary key: `(recipe_id, tag)`

### `ingredient_sets`
| column | type | null | notes |
|---|---|---|---|
| id | INTEGER PK | no | |
| recipe_id | INTEGER FK | no | -> `recipes.id`, `ON DELETE CASCADE` |
| name | TEXT | yes | section header (e.g., "Dough") |
| set_order | INTEGER | no | display/import order |

### `ingredients`
| column | type | null | notes |
|---|---|---|---|
| id | INTEGER PK | no | |
| set_id | INTEGER FK | no | -> `ingredient_sets.id`, `ON DELETE CASCADE` |
| master_ingredient_id | INTEGER FK | yes | -> `master_ingredients.id`, `ON DELETE SET NULL` |
| name | TEXT | no | display/source ingredient name |
| quantity | REAL | no | numeric amount |
| unit | TEXT | no | raw/legacy unit abbreviation |
| unit_id | INTEGER FK | yes | -> `measurement_units.id`, `ON DELETE SET NULL` |
| notes | TEXT | yes | |
| is_sub_recipe | INTEGER | no | `0/1` |
| sub_recipe_id | INTEGER FK | yes | -> `recipes.id`, `ON DELETE SET NULL` |
| ingredient_order | INTEGER | no | display/import order |

### `instructions`
| column | type | null | notes |
|---|---|---|---|
| id | INTEGER PK | no | |
| recipe_id | INTEGER FK | no | -> `recipes.id`, `ON DELETE CASCADE` |
| step_number | INTEGER | no | unique within recipe |
| description | TEXT | no | instruction text |
| duration_minutes | INTEGER | yes | |
Unique: `(recipe_id, step_number)`

## Ingredient Catalog

### `master_ingredients`
| column | type | null | notes |
|---|---|---|---|
| id | INTEGER PK | no | |
| name | TEXT | no | unique |
| category | TEXT | yes | legacy category string |
| density_g_ml | REAL | yes | |
| protein_content | REAL | yes | |
| fat_content | REAL | yes | |
| moisture_content | REAL | yes | |
| gluten_level | TEXT | yes | |
Unique: `name`

### `master_ingredient_units`
| column | type | null | notes |
|---|---|---|---|
| master_ingredient_id | INTEGER FK | no | -> `master_ingredients.id`, `ON DELETE CASCADE` |
| unit | TEXT | no | unit abbreviation |
Primary key: `(master_ingredient_id, unit)`

### `ingredient_substitutions`
| column | type | null | notes |
|---|---|---|---|
| master_ingredient_id | INTEGER FK | no | -> `master_ingredients.id`, `ON DELETE CASCADE` |
| substitute_name | TEXT | no | |
| ratio | REAL | no | substitute/original ratio |
| notes | TEXT | yes | |
Primary key: `(master_ingredient_id, substitute_name)`

## Taxonomy System

### `taxonomies`
| column | type | null | notes |
|---|---|---|---|
| id | INTEGER PK | no | |
| taxonomy_type | TEXT | no | check: `'category'`, `'tag'`, `'ingredient'` |
| name | TEXT | no | node name |
| parent_id | INTEGER FK | yes | -> `taxonomies.id`, `ON DELETE SET NULL` |
| description | TEXT | yes | |
| icon | TEXT | yes | |
| color | TEXT | yes | |
| sort_order | INTEGER | no | default `0` |
| created_at | TEXT | no | RFC3339 |

### `recipe_taxonomies`
| column | type | null | notes |
|---|---|---|---|
| recipe_id | INTEGER FK | no | -> `recipes.id`, `ON DELETE CASCADE` |
| taxonomy_id | INTEGER FK | no | -> `taxonomies.id`, `ON DELETE CASCADE` |
Primary key: `(recipe_id, taxonomy_id)`

### `ingredient_taxonomies`
| column | type | null | notes |
|---|---|---|---|
| master_ingredient_id | INTEGER FK | no | -> `master_ingredients.id`, `ON DELETE CASCADE` |
| taxonomy_id | INTEGER FK | no | -> `taxonomies.id`, `ON DELETE CASCADE` |
Primary key: `(master_ingredient_id, taxonomy_id)`

## Units / Forms / Photos

### `measurement_units`
| column | type | null | notes |
|---|---|---|---|
| id | INTEGER PK | no | |
| name | TEXT | no | unique |
| abbreviation | TEXT | no | unique |
| physical_entity | TEXT | no | check: `'weight'`, `'volume'`, `'count'`, `'length'`, `'temperature'` |
| to_base_factor | REAL | no | conversion factor |
| description | TEXT | yes | |
| is_base_unit | INTEGER | no | `0/1` |

### `baking_forms`
| column | type | null | notes |
|---|---|---|---|
| id | INTEGER PK | no | |
| name | TEXT | no | |
| shape | TEXT | no | |
| volume_ml | REAL | no | |
| surface_area_cm2 | REAL | no | |
| diameter_cm | REAL | yes | |
| length_cm | REAL | yes | |
| width_cm | REAL | yes | |
| height_cm | REAL | yes | |
| is_standard | INTEGER | no | `0/1` |

### `recipe_photos`
| column | type | null | notes |
|---|---|---|---|
| id | INTEGER PK | no | |
| recipe_id | INTEGER FK | no | -> `recipes.id`, `ON DELETE CASCADE` |
| filename | TEXT | no | unique internal filename |
| original_filename | TEXT | no | |
| file_path | TEXT | no | absolute/relative path |
| thumbnail_path | TEXT | no | |
| file_size_bytes | INTEGER | no | |
| width | INTEGER | no | |
| height | INTEGER | no | |
| mime_type | TEXT | no | |
| description | TEXT | yes | |
| order_index | INTEGER | no | |
| is_primary | INTEGER | no | `0/1` |
| created_at | TEXT | no | RFC3339 |

### `recipe_original_media`
| column | type | null | notes |
|---|---|---|---|
| id | INTEGER PK | no | |
| recipe_id | INTEGER FK | no | -> `recipes.id`, `ON DELETE CASCADE` |
| media_type | TEXT | no | e.g. `image` |
| source_path | TEXT | yes | original import file-relative/absolute path |
| source_url | TEXT | yes | original URL if provided by source |
| source_title | TEXT | yes | source caption/title |
| description | TEXT | yes | original media description |
| imported_photo_id | INTEGER FK | yes | -> `recipe_photos.id`, `ON DELETE SET NULL` |
| created_at | TEXT | no | RFC3339 |

## Shopping Tables
These are usually not needed during recipe import, but are part of the schema.

### `shopping_lists`
| column | type | null | notes |
|---|---|---|---|
| id | INTEGER PK | no | |
| name | TEXT | no | |
| created_at | TEXT | no | |
| notes | TEXT | yes | |

### `shopping_list_recipes`
| column | type | null | notes |
|---|---|---|---|
| shopping_list_id | INTEGER FK | no | -> `shopping_lists.id`, `ON DELETE CASCADE` |
| recipe_id | INTEGER FK | no | -> `recipes.id`, `ON DELETE CASCADE` |
| target_form_id | INTEGER FK | yes | -> `baking_forms.id`, `ON DELETE SET NULL` |
| scaling_factor | REAL | no | |
| quantity | INTEGER | no | default `1` |
Primary key: `(shopping_list_id, recipe_id)`

## Search Index Table
### `recipes_fts` (FTS5 virtual table)
Columns:
- `recipe_id` (unindexed)
- `name`
- `description`
- `tags`

The table stores its own row content rather than using FTS5 `content=''`. This
keeps `recipe_id` readable and allows the server's delete-and-reinsert update
strategy. Startup automatically replaces and rebuilds the legacy contentless
form from recipes, legacy tags, and taxonomy links.

Importer should not rely on direct writes to `recipes_fts` unless intentionally bypassing server logic.

## Important Indexes
- `idx_recipes_category`, `idx_recipes_difficulty`
- `idx_recipe_tags_tag`
- `idx_ingredients_name`, `idx_ingredients_unit_id`
- `idx_master_ingredients_category`
- `idx_measurement_units_entity`
- `idx_recipe_original_media_recipe`
- `idx_taxonomies_type_parent`, `idx_taxonomies_parent`
- `idx_recipe_taxonomies_taxonomy`
- `idx_ingredient_taxonomies_taxonomy`, `idx_ingredient_taxonomies_ingredient`

## Legacy + New Taxonomy Compatibility Notes
- Legacy recipe fields: `recipes.category`, `recipe_tags.tag`
- Legacy ingredient field: `master_ingredients.category`
- New model: taxonomy tables with hierarchical nodes.
- Migrations backfill taxonomy links from legacy fields.
- Importers should prefer taxonomy associations while still optionally populating legacy category/tag strings for backward compatibility.

## Canonical Import Object (Recommended Intermediate Structure)
Use this internal structure before DB/API writes:

```json
{
  "recipe": {
    "name": "string",
    "description": "string|null",
    "prep_time_minutes": 0,
    "bake_time_minutes": 0,
    "bake_temperature": 0,
    "servings": 0,
    "difficulty": "string|null",
    "yield_description": "string|null",
    "category_legacy": "string|null",
    "tags_legacy": ["string"],
    "taxonomy": {
      "categories": ["Bread", "Sourdough"],
      "tags": ["fermented", "artisan"]
    },
    "ingredient_sets": [
      {
        "name": "Dough",
        "ingredients": [
          {
            "name": "Bread Flour",
            "quantity": 500.0,
            "unit": "g",
            "notes": "optional",
            "unit_abbreviation": "g",
            "is_sub_recipe": false,
            "sub_recipe_ref": null,
            "master_ingredient": {
              "name": "Bread Flour",
              "taxonomy": ["Flours"],
              "legacy_category": "Flours"
            }
          }
        ]
      }
    ],
    "instructions": [
      { "step_number": 1, "description": "Mix...", "duration_minutes": 10 }
    ]
  }
}
```

## Recommended Insert Order for Importers
1. Resolve/create measurement units (if importer manages units).
2. Resolve/create taxonomy nodes (`category`, `tag`, `ingredient`).
3. Resolve/create master ingredients.
4. Insert recipe row.
5. Insert recipe taxonomy links and optional legacy tag/category fields.
6. Insert ingredient sets.
7. Insert ingredients in each set with stable `ingredient_order`.
8. Insert instructions with deterministic `step_number`.
9. Insert photos/media metadata if available.
10. Refresh/trigger search index update if bypassing service APIs.

## Deduplication / Matching Guidance
- Recipe identity:
  - Prefer external source ID + source system fingerprint if available.
  - Otherwise hash normalized title + ingredient list + step text.
- Master ingredient identity:
  - Match by normalized `name` (schema enforces unique name).
  - Use alias dictionary outside DB for cross-source synonyms.
- Taxonomy identity:
  - Match by `(taxonomy_type, name, parent_id)` where possible.
  - Normalize case/spacing before lookup.
- Unit identity:
  - Match by `abbreviation` first, fallback `name`.

## Transaction + Error Strategy
- Use one DB transaction per recipe import unit.
- On recoverable parse issues:
  - store partial recipe with warning log,
  - keep ordering fields valid,
  - avoid broken FK references.
- On FK/unique conflicts:
  - upsert reference entities (`measurement_units`, `taxonomies`, `master_ingredients`) first,
  - retry recipe insert.

## What to Prefer: API vs Direct DB
- Prefer gRPC service when possible for compatibility and side effects (taxonomy fallback behavior, FTS updates, etc.).
- Use direct DB writes only for controlled bulk/offline migration tools where you also implement consistency steps.

## Current Known Import-Relevant Constraints
- `instructions` enforces unique `(recipe_id, step_number)`.
- `master_ingredients.name` is unique.
- `measurement_units.name` and `.abbreviation` are unique.
- Taxonomy type constrained to: `category`, `tag`, `ingredient`.
- Several join tables enforce composite PK uniqueness.

---
This document is intentionally designed to be machine-readable and implementation-oriented for AI import pipeline design.
