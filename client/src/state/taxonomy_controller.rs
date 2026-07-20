use std::{collections::HashSet, sync::Arc};

use shared::{DeleteTaxonomyStrategy, TaxonomyNode, TaxonomyType};
use slint::{ModelRc, VecModel};
use tokio::sync::RwLock;

use crate::{AppController, TaxonomyItemData};

struct TaxonomyData {
    taxonomy_type: TaxonomyType,
    nodes: Vec<TaxonomyNode>,
    selected_id: Option<i64>,
}

pub(super) struct TaxonomyState {
    data: RwLock<TaxonomyData>,
}

impl TaxonomyState {
    pub(super) fn new() -> Self {
        Self {
            data: RwLock::new(TaxonomyData {
                taxonomy_type: TaxonomyType::Category,
                nodes: Vec::new(),
                selected_id: None,
            }),
        }
    }
}

impl AppController {
    pub(super) fn load_taxonomy(self: &Arc<Self>, type_name: String) {
        let taxonomy_type = taxonomy_type(&type_name);
        self.post_taxonomy_status(true, false, "");
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            controller.reload_taxonomy(taxonomy_type, None, "").await;
        });
    }

    pub(super) fn select_taxonomy_node(self: &Arc<Self>, id: String) {
        let Ok(id) = id.parse::<i64>() else { return };
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            controller.taxonomy.data.write().await.selected_id = Some(id);
            controller.post_taxonomy("", false, false).await;
        });
    }

    pub(super) fn create_taxonomy_node(self: &Arc<Self>, name: String, parent: String) {
        let name = name.trim().to_owned();
        if name.is_empty() {
            return;
        }
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            controller.post_taxonomy_status(false, true, "Saving...");
            let data = controller.taxonomy.data.read().await;
            let taxonomy_type = data.taxonomy_type;
            let parent_id = parent_id_for_label(&data.nodes, &parent);
            drop(data);
            let node = TaxonomyNode {
                taxonomy_type: taxonomy_type as i32,
                name,
                parent_id,
                ..Default::default()
            };
            let result = match controller.connected_api().await {
                Ok(api) => api.create_taxonomy(node).await,
                Err(error) => Err(error),
            };
            match result {
                Ok(id) => {
                    controller
                        .reload_taxonomy(taxonomy_type, Some(id), "Node created.")
                        .await
                }
                Err(error) => controller.post_taxonomy_status(false, false, &error.to_string()),
            }
        });
    }

    pub(super) fn rename_taxonomy_node(self: &Arc<Self>, id: String, name: String) {
        let (Ok(id), name) = (id.parse::<i64>(), name.trim().to_owned()) else {
            return;
        };
        if name.is_empty() {
            return;
        }
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            controller.post_taxonomy_status(false, true, "Saving...");
            let data = controller.taxonomy.data.read().await;
            let taxonomy_type = data.taxonomy_type;
            let node = find_node(&data.nodes, id).cloned().map(|mut node| {
                node.name = name;
                node.children.clear();
                node
            });
            drop(data);
            let Some(node) = node else {
                controller.post_taxonomy_status(
                    false,
                    false,
                    "The selected node no longer exists.",
                );
                return;
            };
            let result = match controller.connected_api().await {
                Ok(api) => api.update_taxonomy(node).await,
                Err(error) => Err(error),
            };
            match result {
                Ok(()) => {
                    controller
                        .reload_taxonomy(taxonomy_type, Some(id), "Name updated.")
                        .await
                }
                Err(error) => controller.post_taxonomy_status(false, false, &error.to_string()),
            }
        });
    }

    pub(super) fn move_taxonomy_node(self: &Arc<Self>, id: String, parent: String) {
        let Ok(id) = id.parse::<i64>() else { return };
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            controller.post_taxonomy_status(false, true, "Moving...");
            let data = controller.taxonomy.data.read().await;
            let taxonomy_type = data.taxonomy_type;
            let parent_id = parent_id_for_label(&data.nodes, &parent);
            drop(data);
            let result = match controller.connected_api().await {
                Ok(api) => api.move_taxonomy(id, parent_id).await,
                Err(error) => Err(error),
            };
            match result {
                Ok(()) => {
                    controller
                        .reload_taxonomy(taxonomy_type, Some(id), "Node moved.")
                        .await
                }
                Err(error) => controller.post_taxonomy_status(false, false, &error.to_string()),
            }
        });
    }

    pub(super) fn delete_taxonomy_node(self: &Arc<Self>, id: String) {
        let Ok(id) = id.parse::<i64>() else { return };
        let controller = Arc::clone(self);
        self.runtime.spawn(async move {
            controller.post_taxonomy_status(false, true, "Deleting...");
            let taxonomy_type = controller.taxonomy.data.read().await.taxonomy_type;
            let result = match controller.connected_api().await {
                Ok(api) => {
                    api.delete_taxonomy(id, DeleteTaxonomyStrategy::Reparent)
                        .await
                }
                Err(error) => Err(error),
            };
            match result {
                Ok(()) => {
                    controller
                        .reload_taxonomy(taxonomy_type, None, "Node deleted; children were kept.")
                        .await
                }
                Err(error) => controller.post_taxonomy_status(false, false, &error.to_string()),
            }
        });
    }

    async fn reload_taxonomy(
        &self,
        taxonomy_type: TaxonomyType,
        selected_id: Option<i64>,
        message: &str,
    ) {
        let result = match self.connected_api().await {
            Ok(api) => api.taxonomies(taxonomy_type).await,
            Err(error) => Err(error),
        };
        match result {
            Ok(nodes) => {
                let mut data = self.taxonomy.data.write().await;
                data.taxonomy_type = taxonomy_type;
                data.nodes = nodes;
                data.selected_id = selected_id.filter(|id| find_node(&data.nodes, *id).is_some());
                drop(data);
                self.post_taxonomy(message, false, false).await;
            }
            Err(error) => self.post_taxonomy_status(false, false, &error.to_string()),
        }
    }

    async fn post_taxonomy(&self, message: &str, error: bool, mutating: bool) {
        let data = self.taxonomy.data.read().await;
        let mut flat = Vec::new();
        flatten_nodes(&data.nodes, 0, data.selected_id, &mut flat);
        let selected = data.selected_id.and_then(|id| find_node(&data.nodes, id));
        let selected_name = selected.map_or("", |node| node.name.as_str()).to_owned();
        let selected_id = selected
            .and_then(|node| node.id)
            .map_or_else(String::new, |id| id.to_string());
        let selected_path = selected
            .and_then(|node| node.full_path.clone())
            .unwrap_or_default();
        let excluded = selected.map(descendant_ids).unwrap_or_default();
        let mut parents = vec!["No parent".to_owned()];
        collect_parent_labels(&data.nodes, &excluded, &mut parents);
        let selected_parent = selected
            .and_then(|node| node.parent_id)
            .and_then(|id| find_node(&data.nodes, id))
            .and_then(|node| node.full_path.clone())
            .unwrap_or_else(|| "No parent".to_owned());
        let selected_type = taxonomy_type_name(data.taxonomy_type).to_owned();
        drop(data);
        let message = message.to_owned();
        let weak = self.ui.clone();
        let _ = slint::invoke_from_event_loop(move || {
            if let Some(ui) = weak.upgrade() {
                ui.set_taxonomy_items(ModelRc::new(VecModel::from(flat)));
                ui.set_taxonomy_parent_options(ModelRc::new(VecModel::from(
                    parents.into_iter().map(Into::into).collect::<Vec<_>>(),
                )));
                ui.set_taxonomy_selected_type(selected_type.into());
                ui.set_taxonomy_selected_id(selected_id.into());
                ui.set_taxonomy_selected_name(selected_name.into());
                ui.set_taxonomy_selected_path(selected_path.into());
                ui.set_taxonomy_selected_parent(selected_parent.into());
                ui.set_taxonomy_loading(false);
                ui.set_taxonomy_mutating(mutating);
                ui.set_taxonomy_error(error);
                ui.set_taxonomy_message(message.into());
            }
        });
    }

    fn post_taxonomy_status(&self, loading: bool, mutating: bool, message: &str) {
        let weak = self.ui.clone();
        let message = message.to_owned();
        let is_error = !message.is_empty() && !loading && !mutating;
        let _ = slint::invoke_from_event_loop(move || {
            if let Some(ui) = weak.upgrade() {
                ui.set_taxonomy_loading(loading);
                ui.set_taxonomy_mutating(mutating);
                ui.set_taxonomy_error(is_error);
                ui.set_taxonomy_message(message.into());
            }
        });
    }
}

fn flatten_nodes(
    nodes: &[TaxonomyNode],
    depth: i32,
    selected_id: Option<i64>,
    output: &mut Vec<TaxonomyItemData>,
) {
    for node in nodes {
        let id = node.id.unwrap_or_default();
        output.push(TaxonomyItemData {
            id: id.to_string().into(),
            name: node.name.clone().into(),
            path: node
                .full_path
                .clone()
                .unwrap_or_else(|| node.name.clone())
                .into(),
            count: node
                .total_recipe_count
                .or(node.direct_recipe_count)
                .map_or_else(String::new, |count| count.to_string())
                .into(),
            depth,
            selected: selected_id == node.id,
        });
        flatten_nodes(&node.children, depth + 1, selected_id, output);
    }
}

fn find_node(nodes: &[TaxonomyNode], id: i64) -> Option<&TaxonomyNode> {
    nodes.iter().find_map(|node| {
        if node.id == Some(id) {
            Some(node)
        } else {
            find_node(&node.children, id)
        }
    })
}

fn descendant_ids(node: &TaxonomyNode) -> HashSet<i64> {
    let mut ids = HashSet::new();
    collect_ids(node, &mut ids);
    ids
}

fn collect_ids(node: &TaxonomyNode, output: &mut HashSet<i64>) {
    if let Some(id) = node.id {
        output.insert(id);
    }
    for child in &node.children {
        collect_ids(child, output);
    }
}

fn collect_parent_labels(
    nodes: &[TaxonomyNode],
    excluded: &HashSet<i64>,
    output: &mut Vec<String>,
) {
    for node in nodes {
        if node.id.is_some_and(|id| !excluded.contains(&id)) {
            output.push(node.full_path.clone().unwrap_or_else(|| node.name.clone()));
        }
        collect_parent_labels(&node.children, excluded, output);
    }
}

fn parent_id_for_label(nodes: &[TaxonomyNode], label: &str) -> Option<i64> {
    if label == "No parent" {
        return None;
    }
    nodes.iter().find_map(|node| {
        let path = node.full_path.as_deref().unwrap_or(&node.name);
        if path == label {
            node.id
        } else {
            parent_id_for_label(&node.children, label)
        }
    })
}

fn taxonomy_type(value: &str) -> TaxonomyType {
    match value {
        "Ingredient" => TaxonomyType::Ingredient,
        "Tag" => TaxonomyType::Tag,
        _ => TaxonomyType::Category,
    }
}

fn taxonomy_type_name(value: TaxonomyType) -> &'static str {
    match value {
        TaxonomyType::Ingredient => "Ingredient",
        TaxonomyType::Tag => "Tag",
        _ => "Category",
    }
}

#[cfg(test)]
mod tests {
    use std::collections::HashSet;

    use super::{descendant_ids, parent_id_for_label};
    use shared::TaxonomyNode;

    #[test]
    fn parent_lookup_and_descendants_follow_tree_paths() {
        let tree = vec![TaxonomyNode {
            id: Some(1),
            name: "Parent".to_owned(),
            full_path: Some("Parent".to_owned()),
            children: vec![TaxonomyNode {
                id: Some(2),
                name: "Child".to_owned(),
                full_path: Some("Parent > Child".to_owned()),
                ..Default::default()
            }],
            ..Default::default()
        }];
        assert_eq!(parent_id_for_label(&tree, "Parent > Child"), Some(2));
        assert_eq!(descendant_ids(&tree[0]), HashSet::from([1, 2]));
    }
}
