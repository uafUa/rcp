use std::{collections::HashMap, collections::VecDeque, sync::Arc};

#[derive(Debug)]
pub struct DecodedThumbnail {
    pub width: u32,
    pub height: u32,
    pub rgba: Vec<u8>,
}

pub fn decode_image(bytes: &[u8]) -> anyhow::Result<DecodedThumbnail> {
    let image = image::load_from_memory(bytes)?.to_rgba8();
    let (width, height) = image.dimensions();
    Ok(DecodedThumbnail {
        width,
        height,
        rgba: image.into_raw(),
    })
}

/// Small process-local LRU. It is intentionally not persisted: the server is
/// the only source of recipe data in the no-offline product model.
pub struct ThumbnailCache {
    capacity: usize,
    values: HashMap<i64, Arc<DecodedThumbnail>>,
    usage: VecDeque<i64>,
}

impl ThumbnailCache {
    pub fn new(capacity: usize) -> Self {
        Self {
            capacity,
            values: HashMap::new(),
            usage: VecDeque::new(),
        }
    }

    pub fn get(&mut self, photo_id: i64) -> Option<Arc<DecodedThumbnail>> {
        let value = self.values.get(&photo_id).cloned()?;
        self.touch(photo_id);
        Some(value)
    }

    pub fn insert(&mut self, photo_id: i64, value: Arc<DecodedThumbnail>) {
        self.values.insert(photo_id, value);
        self.touch(photo_id);
        while self.values.len() > self.capacity {
            if let Some(evicted) = self.usage.pop_front() {
                self.values.remove(&evicted);
            }
        }
    }

    fn touch(&mut self, photo_id: i64) {
        self.usage.retain(|candidate| *candidate != photo_id);
        self.usage.push_back(photo_id);
    }
}

#[cfg(test)]
mod tests {
    use super::{DecodedThumbnail, ThumbnailCache};
    use std::sync::Arc;

    fn thumbnail(marker: u8) -> Arc<DecodedThumbnail> {
        Arc::new(DecodedThumbnail {
            width: 1,
            height: 1,
            rgba: vec![marker, 0, 0, 255],
        })
    }

    #[test]
    fn least_recently_used_entry_is_evicted() {
        let mut cache = ThumbnailCache::new(2);
        cache.insert(1, thumbnail(1));
        cache.insert(2, thumbnail(2));
        assert!(cache.get(1).is_some());

        cache.insert(3, thumbnail(3));

        assert!(cache.get(1).is_some());
        assert!(cache.get(2).is_none());
        assert!(cache.get(3).is_some());
    }
}
