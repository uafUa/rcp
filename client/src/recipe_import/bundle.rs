use std::{
    collections::HashSet,
    fs::{self, File},
    io::{self, Read},
    path::{Component, Path, PathBuf},
    sync::Arc,
};

use anyhow::{bail, Context};
use tempfile::TempDir;
use zip::ZipArchive;

use super::{parser::load_recipes, unit_mapping::UnitMapping, ImportRecipe};

const MAX_ARCHIVE_ENTRIES: usize = 2_048;
const MAX_ENTRY_BYTES: u64 = 128 * 1024 * 1024;
const MAX_TOTAL_BYTES: u64 = 512 * 1024 * 1024;

#[derive(Clone, Debug)]
pub(crate) struct PreparedImport {
    pub(crate) recipes: Vec<ImportRecipe>,
    pub(crate) mapping: UnitMapping,
    // The Arc keeps extracted media available through preview and async execution.
    pub(crate) workspace: Option<Arc<TempDir>>,
}

pub(crate) fn load_import(path: &Path) -> anyhow::Result<PreparedImport> {
    if path
        .extension()
        .is_some_and(|extension| extension.eq_ignore_ascii_case("zip"))
    {
        load_zip_import(path)
    } else {
        Ok(PreparedImport {
            recipes: load_recipes(path)?,
            mapping: UnitMapping::load(path)?,
            workspace: None,
        })
    }
}

fn load_zip_import(path: &Path) -> anyhow::Result<PreparedImport> {
    let archive_file = File::open(path)
        .with_context(|| format!("could not read import archive {}", path.display()))?;
    let mut archive = ZipArchive::new(archive_file)
        .with_context(|| format!("invalid ZIP import archive {}", path.display()))?;
    if archive.len() > MAX_ARCHIVE_ENTRIES {
        bail!(
            "ZIP import contains {} entries; the limit is {MAX_ARCHIVE_ENTRIES}",
            archive.len()
        );
    }

    let workspace = Arc::new(tempfile::tempdir().context("could not create import workspace")?);
    extract_archive(&mut archive, workspace.path())?;
    let manifests = select_manifests(workspace.path())?;
    let mut recipes = Vec::new();
    for manifest in &manifests {
        let mut loaded = load_recipes(manifest)?;
        let relative = manifest.strip_prefix(workspace.path()).unwrap_or(manifest);
        let archive_path = relative.to_string_lossy().replace('\\', "/");
        let source_label = format!("{}!/{archive_path}", path.display());
        for recipe in &mut loaded {
            recipe.source_label = source_label.clone();
        }
        recipes.extend(loaded);
    }
    if recipes.is_empty() {
        bail!("ZIP import does not contain any recipes");
    }

    Ok(PreparedImport {
        mapping: UnitMapping::load(&manifests[0])?,
        recipes,
        workspace: Some(workspace),
    })
}

fn extract_archive(archive: &mut ZipArchive<File>, destination: &Path) -> anyhow::Result<()> {
    let mut total_bytes = 0_u64;
    let mut extracted_paths = HashSet::new();

    for index in 0..archive.len() {
        let mut entry = archive.by_index(index)?;
        let name = entry.name().to_owned();
        let relative = entry
            .enclosed_name()
            .ok_or_else(|| anyhow::anyhow!("unsafe ZIP path: {name}"))?;
        if relative.as_os_str().is_empty() {
            continue;
        }
        validate_relative_path(&relative, &name)?;
        reject_special_file(&entry, &name)?;
        let expected_size = entry.size();
        if expected_size > MAX_ENTRY_BYTES {
            bail!("ZIP entry is larger than 128 MiB: {name}");
        }
        total_bytes = total_bytes
            .checked_add(expected_size)
            .context("ZIP expanded size overflow")?;
        if total_bytes > MAX_TOTAL_BYTES {
            bail!("ZIP expanded content exceeds the 512 MiB limit");
        }

        let path_key = relative.to_string_lossy().replace('\\', "/").to_lowercase();
        if !extracted_paths.insert(path_key) {
            bail!("ZIP contains a duplicate path: {}", relative.display());
        }

        let output_path = destination.join(&relative);
        if entry.is_dir() {
            if expected_size != 0 {
                bail!("ZIP directory unexpectedly contains data: {name}");
            }
            fs::create_dir_all(&output_path)?;
            continue;
        }
        if let Some(parent) = output_path.parent() {
            fs::create_dir_all(parent)?;
        }
        let mut output = File::create(&output_path)?;
        let copied = io::copy(&mut (&mut entry).take(expected_size + 1), &mut output)?;
        if copied != expected_size {
            bail!("ZIP entry size changed while extracting: {name}");
        }
    }
    Ok(())
}

fn validate_relative_path(path: &Path, name: &str) -> anyhow::Result<()> {
    for component in path.components() {
        let Component::Normal(value) = component else {
            bail!("unsafe ZIP path: {name}");
        };
        // Colons can address NTFS alternate data streams even in a relative path.
        if value.to_string_lossy().contains(':') {
            bail!("unsafe ZIP path: {name}");
        }
    }
    Ok(())
}

fn reject_special_file(entry: &zip::read::ZipFile<'_, File>, name: &str) -> anyhow::Result<()> {
    let Some(mode) = entry.unix_mode() else {
        return Ok(());
    };
    let file_type = mode & 0o170000;
    if !matches!(file_type, 0 | 0o040000 | 0o100000) {
        bail!("ZIP links and special files are not supported: {name}");
    }
    Ok(())
}

fn select_manifests(root: &Path) -> anyhow::Result<Vec<PathBuf>> {
    let mut files = Vec::new();
    collect_files(root, &mut files)?;
    files.sort();

    for aggregate_name in ["recipes.jsonl", "recipes.json"] {
        let candidates = files
            .iter()
            .filter(|path| {
                path.file_name()
                    .and_then(|name| name.to_str())
                    .is_some_and(|name| name.eq_ignore_ascii_case(aggregate_name))
            })
            .cloned()
            .collect::<Vec<_>>();
        match candidates.as_slice() {
            [manifest] => return Ok(vec![manifest.clone()]),
            [] => {}
            _ => bail!("ZIP import contains multiple {aggregate_name} manifests"),
        }
    }

    let recipe_files = files
        .iter()
        .filter(|path| {
            path.extension()
                .and_then(|extension| extension.to_str())
                .is_some_and(|extension| extension.eq_ignore_ascii_case("json"))
                && path.components().any(|component| {
                    component
                        .as_os_str()
                        .to_str()
                        .is_some_and(|value| value.eq_ignore_ascii_case("recipes"))
                })
        })
        .cloned()
        .collect::<Vec<_>>();
    if !recipe_files.is_empty() {
        return Ok(recipe_files);
    }

    let json_files = files
        .into_iter()
        .filter(|path| {
            path.extension()
                .and_then(|extension| extension.to_str())
                .is_some_and(|extension| extension.eq_ignore_ascii_case("json"))
                && !path
                    .file_name()
                    .and_then(|name| name.to_str())
                    .is_some_and(|name| name.eq_ignore_ascii_case("unit-mapping.json"))
        })
        .collect::<Vec<_>>();
    match json_files.as_slice() {
        [manifest] => Ok(vec![manifest.clone()]),
        [] => bail!("ZIP import contains no recipe JSON or JSONL manifest"),
        _ => bail!("ZIP import has multiple JSON files but no recipes manifest or recipes folder"),
    }
}

fn collect_files(directory: &Path, files: &mut Vec<PathBuf>) -> anyhow::Result<()> {
    for entry in fs::read_dir(directory)? {
        let entry = entry?;
        let path = entry.path();
        if path.is_dir() {
            collect_files(&path, files)?;
        } else if path.is_file() {
            files.push(path);
        }
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use std::{fs::File, io::Write};

    use zip::{write::SimpleFileOptions, CompressionMethod, ZipWriter};

    use super::{collect_files, load_import};
    use crate::recipe_import::parser::resolve_media_path;

    #[test]
    fn zip_bundle_keeps_media_and_mapping_available() {
        let directory = tempfile::tempdir().unwrap();
        let archive_path = directory.path().join("recipes.zip");
        let file = File::create(&archive_path).unwrap();
        let mut zip = ZipWriter::new(file);
        let options = SimpleFileOptions::default().compression_method(CompressionMethod::Deflated);
        zip.start_file("bundle\\recipes.jsonl", options).unwrap();
        zip.write_all(
            br#"{"name":"ZIP recipe","media":[{"type":"image","file":"images/photo.jpg"}]}
"#,
        )
        .unwrap();
        zip.start_file("bundle\\unit-mapping.json", options)
            .unwrap();
        zip.write_all(br#"{"aliases":{"scoop":{"to":"cup"}}}"#)
            .unwrap();
        zip.start_file("bundle\\images\\photo.jpg", options)
            .unwrap();
        zip.write_all(b"test image").unwrap();
        zip.finish().unwrap();

        let prepared = load_import(&archive_path).unwrap();
        assert_eq!(prepared.recipes.len(), 1);
        assert!(prepared.recipes[0].source_path.exists());
        assert!(prepared.recipes[0]
            .source_label
            .contains("recipes.zip!/bundle/recipes.jsonl"));
        assert_eq!(prepared.mapping.normalize("scoop").abbreviation, "cup");
        assert!(prepared.workspace.is_some());
        let workspace_path = prepared.workspace.as_ref().unwrap().path().to_owned();
        let execution_copy = prepared.clone();
        drop(prepared);
        assert!(workspace_path.exists());
        drop(execution_copy);
        assert!(!workspace_path.exists());
    }

    #[test]
    fn zip_bundle_rejects_parent_traversal() {
        let directory = tempfile::tempdir().unwrap();
        let archive_path = directory.path().join("unsafe.zip");
        let file = File::create(&archive_path).unwrap();
        let mut zip = ZipWriter::new(file);
        zip.start_file("../recipes.json", SimpleFileOptions::default())
            .unwrap();
        zip.write_all(br#"{"name":"Unsafe"}"#).unwrap();
        zip.finish().unwrap();

        assert!(load_import(&archive_path)
            .unwrap_err()
            .to_string()
            .contains("unsafe ZIP path"));
    }

    #[test]
    fn checked_in_sample_round_trips_as_zip() {
        let imports = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../imports");
        let directory = tempfile::tempdir().unwrap();
        let archive_path = directory.path().join("sample.zip");
        let file = File::create(&archive_path).unwrap();
        let mut zip = ZipWriter::new(file);
        let options = SimpleFileOptions::default().compression_method(CompressionMethod::Deflated);

        let mut files = vec![
            imports.join("recipes.jsonl"),
            imports.join("unit-mapping.json"),
        ];
        collect_files(&imports.join("images"), &mut files).unwrap();
        files.sort();
        for source in files {
            let relative = source
                .strip_prefix(&imports)
                .unwrap()
                .to_string_lossy()
                .replace('\\', "/");
            zip.start_file(relative, options).unwrap();
            zip.write_all(&std::fs::read(source).unwrap()).unwrap();
        }
        zip.finish().unwrap();

        let prepared = load_import(&archive_path).unwrap();
        assert_eq!(prepared.recipes.len(), 3);
        assert_eq!(
            prepared
                .recipes
                .iter()
                .map(|recipe| recipe.media.len())
                .sum::<usize>(),
            8
        );
        assert!(prepared.recipes.iter().all(|recipe| {
            recipe.media.iter().all(|media| {
                resolve_media_path(recipe, &media.file).is_ok_and(|path| path.is_file())
            })
        }));
    }
}
