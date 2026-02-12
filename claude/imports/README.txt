Recipe import bundle

- recipes.jsonl : one JSON import object per line
- recipes/*.json : per-recipe JSON
- images/<recipe_slug>/*.jpeg : extracted images from the DOCX
- sources/*.docx : original documents
- unit-mapping.json : optional unit alias overrides for importer normalization

In each recipe JSON:
  recipe.media[].file points to a relative path inside this bundle.
