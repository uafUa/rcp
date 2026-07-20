#![allow(dead_code)]

use std::{
    collections::HashMap,
    fs,
    path::{Path, PathBuf},
};

use anyhow::Context;
use serde::Deserialize;

#[derive(Clone, Debug, PartialEq)]
pub(crate) struct UnitRule {
    pub abbreviation: String,
    pub multiplier: f64,
}

#[derive(Clone, Debug)]
pub(crate) struct UnitMapping {
    aliases: HashMap<String, UnitRule>,
    pub source_path: Option<PathBuf>,
}

#[derive(Deserialize)]
struct MappingFile {
    #[serde(default)]
    aliases: HashMap<String, AliasValue>,
}

#[derive(Deserialize)]
#[serde(untagged)]
enum AliasValue {
    Abbreviation(String),
    Rule {
        to: String,
        #[serde(default = "default_multiplier")]
        multiplier: f64,
    },
}

impl UnitMapping {
    pub(crate) fn load(import_path: &Path) -> anyhow::Result<Self> {
        let mut mapping = Self {
            aliases: default_aliases(),
            source_path: None,
        };
        let Some(path) = mapping_candidates(import_path)
            .into_iter()
            .find(|path| path.is_file())
        else {
            return Ok(mapping);
        };
        let text = fs::read_to_string(&path)
            .with_context(|| format!("could not read unit mapping {}", path.display()))?;
        let file: MappingFile = serde_json::from_str(text.trim_start_matches('\u{feff}'))
            .with_context(|| format!("invalid unit mapping {}", path.display()))?;
        for (alias, value) in file.aliases {
            let rule = match value {
                AliasValue::Abbreviation(abbreviation) => UnitRule {
                    abbreviation,
                    multiplier: 1.0,
                },
                AliasValue::Rule { to, multiplier } => UnitRule {
                    abbreviation: to,
                    multiplier,
                },
            };
            mapping.aliases.insert(unit_key(&alias), rule);
        }
        mapping.source_path = Some(path);
        Ok(mapping)
    }

    pub(crate) fn normalize(&self, value: &str) -> UnitRule {
        self.aliases
            .get(&unit_key(value))
            .cloned()
            .unwrap_or_else(|| UnitRule {
                abbreviation: value.trim().to_owned(),
                multiplier: 1.0,
            })
    }
}

pub(crate) fn unit_key(value: &str) -> String {
    value
        .trim()
        .to_lowercase()
        .chars()
        .filter(|character| character.is_ascii_alphanumeric())
        .collect()
}

fn mapping_candidates(import_path: &Path) -> Vec<PathBuf> {
    let mut candidates = Vec::new();
    let mut directory = import_path.parent();
    for _ in 0..3 {
        let Some(current) = directory else { break };
        candidates.push(current.join("unit-mapping.json"));
        directory = current.parent();
    }
    candidates
}

fn default_multiplier() -> f64 {
    1.0
}

fn default_aliases() -> HashMap<String, UnitRule> {
    [
        ("count", "pc"),
        ("piece", "pc"),
        ("pieces", "pc"),
        ("pcs", "pc"),
        ("item", "pc"),
        ("items", "pc"),
        ("stick", "pc"),
        ("sticks", "pc"),
        ("gram", "g"),
        ("grams", "g"),
        ("kilogram", "kg"),
        ("kilograms", "kg"),
        ("milligram", "mg"),
        ("milligrams", "mg"),
        ("ounce", "oz"),
        ("ounces", "oz"),
        ("pound", "lb"),
        ("pounds", "lb"),
        ("liter", "l"),
        ("litre", "l"),
        ("liters", "l"),
        ("litres", "l"),
        ("tablespoon", "tbsp"),
        ("tablespoons", "tbsp"),
        ("tbl", "tbsp"),
        ("teaspoon", "tsp"),
        ("teaspoons", "tsp"),
        ("deciliter", "dl"),
        ("decilitre", "dl"),
        ("floz", "fl oz"),
        ("fluidounce", "fl oz"),
        ("fluidounces", "fl oz"),
        ("cups", "cup"),
    ]
    .into_iter()
    .map(|(alias, abbreviation)| {
        (
            unit_key(alias),
            UnitRule {
                abbreviation: abbreviation.to_owned(),
                multiplier: 1.0,
            },
        )
    })
    .collect()
}

#[cfg(test)]
mod tests {
    use std::path::Path;

    use super::UnitMapping;

    #[test]
    fn loads_bundle_overrides_and_normalizes_sticks() {
        let path =
            Path::new(env!("CARGO_MANIFEST_DIR")).join("../imports/recipes/gingerbread.json");
        let mapping = UnitMapping::load(&path).unwrap();

        assert!(mapping.source_path.is_some());
        assert_eq!(mapping.normalize("sticks").abbreviation, "pc");
        assert_eq!(mapping.normalize("TABLESPOONS").abbreviation, "tbsp");
    }
}
