use shared::{BakingForm, MasterIngredient, MeasurementUnit, PhysicalEntity, TaxonomyNode};

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct IngredientLibraryItem {
    pub name: String,
    pub category: String,
    pub details: String,
    pub substitutions: String,
    pub taxonomies: String,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct FormLibraryItem {
    pub name: String,
    pub shape: String,
    pub dimensions: String,
    pub volume: String,
    pub standard: bool,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct UnitLibraryItem {
    pub name: String,
    pub abbreviation: String,
    pub entity: String,
    pub factor: String,
    pub base: bool,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TaxonomyLibraryItem {
    pub name: String,
    pub path: String,
    pub depth: i32,
    pub count: String,
}

pub fn map_ingredients(items: Vec<MasterIngredient>) -> Vec<IngredientLibraryItem> {
    items
        .into_iter()
        .map(|item| {
            let mut composition = Vec::new();
            if let Some(protein) = item.protein_content {
                composition.push(format!("Protein {protein:.1}%"));
            }
            if let Some(fat) = item.fat_content {
                composition.push(format!("Fat {fat:.1}%"));
            }
            if let Some(moisture) = item.moisture_content {
                composition.push(format!("Moisture {moisture:.1}%"));
            }
            if let Some(gluten) = item.gluten_level {
                composition.push(format!("Gluten {gluten}"));
            }
            IngredientLibraryItem {
                name: item.name,
                category: item.category.unwrap_or_else(|| "Uncategorized".to_owned()),
                details: composition.join(" / "),
                substitutions: item
                    .substitutions
                    .iter()
                    .map(|substitution| {
                        format!(
                            "{} ({:.2}x)",
                            substitution.ingredient_name, substitution.ratio
                        )
                    })
                    .collect::<Vec<_>>()
                    .join(" / "),
                taxonomies: item
                    .ingredient_taxonomies
                    .iter()
                    .map(|taxonomy| taxonomy.name.as_str())
                    .collect::<Vec<_>>()
                    .join(" / "),
            }
        })
        .collect()
}

pub fn map_forms(items: Vec<BakingForm>) -> Vec<FormLibraryItem> {
    items
        .into_iter()
        .map(|item| {
            let dimensions = match item.shape.to_ascii_lowercase().as_str() {
                "round" => item
                    .diameter_cm
                    .map(|value| format!("Diameter {value:.1} cm")),
                _ => match (item.length_cm, item.width_cm) {
                    (Some(length), Some(width)) => Some(format!("{length:.1} x {width:.1} cm")),
                    _ => None,
                },
            }
            .unwrap_or_else(|| "Dimensions not set".to_owned());
            FormLibraryItem {
                name: item.name,
                shape: item.shape,
                dimensions,
                volume: format!("{:.0} ml", item.volume_ml),
                standard: item.is_standard,
            }
        })
        .collect()
}

pub fn map_units(items: Vec<MeasurementUnit>) -> Vec<UnitLibraryItem> {
    items
        .into_iter()
        .map(|item| UnitLibraryItem {
            name: item.name,
            abbreviation: item.abbreviation,
            entity: entity_name(item.physical_entity),
            factor: format!("{:.6}", item.to_base_factor)
                .trim_end_matches('0')
                .trim_end_matches('.')
                .to_owned(),
            base: item.is_base_unit,
        })
        .collect()
}

pub fn flatten_taxonomies(nodes: &[TaxonomyNode]) -> Vec<TaxonomyLibraryItem> {
    let mut items = Vec::new();
    flatten_nodes(nodes, 0, &mut items);
    items
}

fn flatten_nodes(nodes: &[TaxonomyNode], depth: i32, output: &mut Vec<TaxonomyLibraryItem>) {
    for node in nodes {
        output.push(TaxonomyLibraryItem {
            name: node.name.clone(),
            path: node.full_path.clone().unwrap_or_else(|| node.name.clone()),
            depth,
            count: node
                .total_recipe_count
                .or(node.direct_recipe_count)
                .map(|count| count.to_string())
                .unwrap_or_default(),
        });
        flatten_nodes(&node.children, depth + 1, output);
    }
}

fn entity_name(value: i32) -> String {
    match PhysicalEntity::try_from(value).unwrap_or(PhysicalEntity::Unspecified) {
        PhysicalEntity::Weight => "Weight",
        PhysicalEntity::Volume => "Volume",
        PhysicalEntity::Count => "Count",
        PhysicalEntity::Length => "Length",
        PhysicalEntity::Temperature => "Temperature",
        PhysicalEntity::Unspecified => "Other",
    }
    .to_owned()
}

#[cfg(test)]
mod tests {
    use super::{flatten_taxonomies, map_units};
    use shared::{MeasurementUnit, PhysicalEntity, TaxonomyNode};

    #[test]
    fn taxonomy_tree_flattens_with_depth() {
        let items = flatten_taxonomies(&[TaxonomyNode {
            name: "Parent".to_owned(),
            children: vec![TaxonomyNode {
                name: "Child".to_owned(),
                ..Default::default()
            }],
            ..Default::default()
        }]);
        assert_eq!(items.len(), 2);
        assert_eq!(items[1].depth, 1);
    }

    #[test]
    fn unit_entity_has_human_label() {
        let items = map_units(vec![MeasurementUnit {
            name: "gram".to_owned(),
            physical_entity: PhysicalEntity::Weight as i32,
            ..Default::default()
        }]);
        assert_eq!(items[0].entity, "Weight");
    }
}
