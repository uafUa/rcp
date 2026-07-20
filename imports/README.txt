Recipe import bundle

The native client accepts either a JSON/JSONL manifest path or one ZIP file
containing the complete bundle. ZIP is the preferred mobile interchange format
because it keeps recipe manifests, mappings, and referenced images together.

- recipes.jsonl : one JSON import object per line
- recipes/*.json : per-recipe JSON
- images/<recipe_slug>/*.jpeg : extracted images from the DOCX
- sources/*.docx : original documents
- unit-mapping.json : optional unit alias overrides for importer normalization

In each recipe JSON:
  recipe.media[].file points to a relative path inside this bundle.

ZIP manifest selection:
  1. recipes.jsonl
  2. recipes.json
  3. all JSON files under a recipes directory
  4. one unambiguous JSON file other than unit-mapping.json

The ZIP may contain one wrapper directory. Paths must be relative; links,
special files, duplicate case-insensitive paths, and parent traversal are
rejected. Limits are 2,048 entries, 128 MiB per file, and 512 MiB expanded.

Run create-bundle.ps1 from this directory to produce recipe-import-bundle.zip.
