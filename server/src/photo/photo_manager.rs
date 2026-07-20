use crate::database::current_timestamp;
use image::{imageops::FilterType, GenericImageView, ImageFormat};
use rusqlite::{params, Connection, Result};
use shared::RecipePhoto;
use std::fs;
use std::path::{Path, PathBuf};
use uuid::Uuid;

const THUMBNAIL_SIZE: u32 = 300;
const MAX_FILE_SIZE: u64 = 10 * 1024 * 1024; // 10 MB

pub struct PhotoManager {
    storage_path: PathBuf,
    thumbnail_path: PathBuf,
}

#[derive(Debug, thiserror::Error)]
pub enum PhotoError {
    #[error("Invalid image format")]
    InvalidFormat,

    #[error("File too large (max {} MB)", MAX_FILE_SIZE / (1024 * 1024))]
    FileTooLarge,

    #[error("Storage error: {0}")]
    StorageError(String),

    #[error("Photo not found")]
    NotFound,

    #[error("Database error: {0}")]
    DatabaseError(#[from] rusqlite::Error),

    #[error("Image processing error: {0}")]
    ImageError(#[from] image::ImageError),

    #[error("IO error: {0}")]
    IoError(#[from] std::io::Error),
}

impl PhotoManager {
    pub fn new<P: AsRef<Path>>(storage_path: P) -> Result<Self, PhotoError> {
        let storage_path = storage_path.as_ref().to_path_buf();
        let thumbnail_path = storage_path.join("thumbnails");

        // Create directories if they don't exist
        fs::create_dir_all(&storage_path)?;
        fs::create_dir_all(&thumbnail_path)?;

        Ok(PhotoManager {
            storage_path,
            thumbnail_path,
        })
    }

    pub fn upload_photo(
        &self,
        conn: &Connection,
        recipe_id: i64,
        image_data: &[u8],
        original_filename: &str,
        description: Option<&str>,
    ) -> Result<RecipePhoto, PhotoError> {
        // Check file size
        if image_data.len() as u64 > MAX_FILE_SIZE {
            return Err(PhotoError::FileTooLarge);
        }

        // Load and validate image
        let img = image::load_from_memory(image_data)?;
        let width = img.width();
        let height = img.height();

        // Determine image format from data
        let format = image::guess_format(image_data)?;
        let mime_type = match format {
            ImageFormat::Jpeg => "image/jpeg",
            ImageFormat::Png => "image/png",
            ImageFormat::WebP => "image/webp",
            _ => return Err(PhotoError::InvalidFormat),
        };

        // Generate unique filename
        let extension = Path::new(original_filename)
            .extension()
            .and_then(|s| s.to_str())
            .unwrap_or("jpg");
        let filename = format!("{}.{}", Uuid::new_v4(), extension);

        // Save original
        let file_path = self.storage_path.join(&filename);
        fs::write(&file_path, image_data)?;

        // Generate and save thumbnail
        let thumbnail_filename = format!("thumb_{}", filename);
        let thumbnail_path = self.thumbnail_path.join(&thumbnail_filename);
        self.create_thumbnail(&img, &thumbnail_path)?;

        // Get file sizes
        let file_size_bytes = image_data.len() as i64;

        // Get next order index for this recipe
        let order_index: i32 = conn.query_row(
            "SELECT COALESCE(MAX(order_index), -1) + 1 FROM recipe_photos WHERE recipe_id = ?",
            params![recipe_id],
            |row| row.get(0),
        )?;

        // Check if this should be the primary photo (first photo for recipe)
        let is_primary = conn.query_row(
            "SELECT COUNT(*) FROM recipe_photos WHERE recipe_id = ?",
            params![recipe_id],
            |row| {
                let count: i32 = row.get(0)?;
                Ok(count == 0)
            },
        )?;

        // Insert into database
        conn.execute(
            "INSERT INTO recipe_photos
             (recipe_id, filename, original_filename, file_path, thumbnail_path,
              file_size_bytes, width, height, mime_type, description, order_index, is_primary, created_at)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
            params![
                recipe_id,
                filename,
                original_filename,
                file_path.to_str().unwrap(),
                thumbnail_path.to_str().unwrap(),
                file_size_bytes,
                width,
                height,
                mime_type,
                description,
                order_index,
                is_primary as i32,
                current_timestamp(),
            ],
        )?;

        let photo_id = conn.last_insert_rowid();

        // If this is the primary photo, update the recipe
        if is_primary {
            conn.execute(
                "UPDATE recipes SET primary_photo_id = ? WHERE id = ?",
                params![photo_id, recipe_id],
            )?;
        }

        Ok(RecipePhoto {
            id: photo_id,
            recipe_id,
            filename,
            original_filename: original_filename.to_string(),
            file_size_bytes,
            width: width as i32,
            height: height as i32,
            mime_type: mime_type.to_string(),
            description: description.map(String::from),
            order_index,
            is_primary,
            created_at: current_timestamp(),
        })
    }

    fn create_thumbnail(
        &self,
        img: &image::DynamicImage,
        output_path: &Path,
    ) -> Result<(), PhotoError> {
        // Calculate thumbnail dimensions maintaining aspect ratio
        let (width, height) = img.dimensions();
        let (thumb_width, thumb_height) = if width > height {
            let ratio = THUMBNAIL_SIZE as f32 / width as f32;
            (THUMBNAIL_SIZE, (height as f32 * ratio) as u32)
        } else {
            let ratio = THUMBNAIL_SIZE as f32 / height as f32;
            ((width as f32 * ratio) as u32, THUMBNAIL_SIZE)
        };

        // Resize and save
        let thumbnail = img.resize(thumb_width, thumb_height, FilterType::Lanczos3);
        thumbnail.save(output_path)?;

        Ok(())
    }

    pub fn get_photo(
        &self,
        conn: &Connection,
        photo_id: i64,
        thumbnail: bool,
    ) -> Result<Vec<u8>, PhotoError> {
        let filename: String = conn.query_row(
            "SELECT filename FROM recipe_photos WHERE id = ?",
            params![photo_id],
            |row| row.get(0),
        )?;
        let path = if thumbnail {
            self.thumbnail_path.join(format!("thumb_{filename}"))
        } else {
            self.storage_path.join(filename)
        };

        Ok(fs::read(path)?)
    }

    pub fn delete_photo(&self, conn: &mut Connection, photo_id: i64) -> Result<(), PhotoError> {
        // Derive paths from the configured storage root. Persisted paths may
        // contain separators from a different OS after moving a database.
        let (filename, recipe_id, is_primary): (String, i64, bool) = conn.query_row(
            "SELECT filename, recipe_id, is_primary FROM recipe_photos WHERE id = ?",
            params![photo_id],
            |row| Ok((row.get(0)?, row.get(1)?, row.get::<_, i32>(2)? == 1)),
        )?;
        let file_path = self.storage_path.join(&filename);
        let thumbnail_path = self.thumbnail_path.join(format!("thumb_{filename}"));

        // Delete files
        if let Err(e) = fs::remove_file(&file_path) {
            eprintln!(
                "Warning: Failed to delete photo file {}: {}",
                file_path.display(),
                e
            );
        }
        if let Err(e) = fs::remove_file(&thumbnail_path) {
            eprintln!(
                "Warning: Failed to delete thumbnail file {}: {}",
                thumbnail_path.display(),
                e
            );
        }

        // Delete from database
        conn.execute("DELETE FROM recipe_photos WHERE id = ?", params![photo_id])?;

        // If this was the primary photo, set another photo as primary
        if is_primary {
            let new_primary: Option<i64> = conn
                .query_row(
                    "SELECT id FROM recipe_photos WHERE recipe_id = ? ORDER BY order_index LIMIT 1",
                    params![recipe_id],
                    |row| row.get(0),
                )
                .ok();

            if let Some(new_primary_id) = new_primary {
                conn.execute(
                    "UPDATE recipe_photos SET is_primary = 1 WHERE id = ?",
                    params![new_primary_id],
                )?;
                conn.execute(
                    "UPDATE recipes SET primary_photo_id = ? WHERE id = ?",
                    params![new_primary_id, recipe_id],
                )?;
            } else {
                conn.execute(
                    "UPDATE recipes SET primary_photo_id = NULL WHERE id = ?",
                    params![recipe_id],
                )?;
            }
        }

        Ok(())
    }

    pub fn set_primary_photo(
        &self,
        conn: &Connection,
        recipe_id: i64,
        photo_id: i64,
    ) -> Result<(), PhotoError> {
        // Verify photo belongs to recipe
        let photo_recipe_id: i64 = conn.query_row(
            "SELECT recipe_id FROM recipe_photos WHERE id = ?",
            params![photo_id],
            |row| row.get(0),
        )?;

        if photo_recipe_id != recipe_id {
            return Err(PhotoError::NotFound);
        }

        // Update all photos for this recipe
        conn.execute(
            "UPDATE recipe_photos SET is_primary = 0 WHERE recipe_id = ?",
            params![recipe_id],
        )?;

        conn.execute(
            "UPDATE recipe_photos SET is_primary = 1 WHERE id = ?",
            params![photo_id],
        )?;

        // Update recipe
        conn.execute(
            "UPDATE recipes SET primary_photo_id = ? WHERE id = ?",
            params![photo_id, recipe_id],
        )?;

        Ok(())
    }

    pub fn get_recipe_photos(
        &self,
        conn: &Connection,
        recipe_id: i64,
    ) -> Result<Vec<RecipePhoto>, PhotoError> {
        let mut stmt = conn.prepare(
            "SELECT id, recipe_id, filename, original_filename, file_size_bytes,
                    width, height, mime_type, description, order_index, is_primary, created_at
             FROM recipe_photos WHERE recipe_id = ? ORDER BY order_index",
        )?;

        let photos = stmt.query_map(params![recipe_id], |row| {
            Ok(RecipePhoto {
                id: row.get(0)?,
                recipe_id: row.get(1)?,
                filename: row.get(2)?,
                original_filename: row.get(3)?,
                file_size_bytes: row.get(4)?,
                width: row.get(5)?,
                height: row.get(6)?,
                mime_type: row.get(7)?,
                description: row.get(8)?,
                order_index: row.get(9)?,
                is_primary: row.get::<_, i32>(10)? == 1,
                created_at: row.get(11)?,
            })
        })?;

        photos.collect::<Result<Vec<_>, _>>().map_err(Into::into)
    }
}

#[cfg(test)]
mod tests {
    use super::PhotoManager;
    use rusqlite::{params, Connection};
    use std::fs;
    use uuid::Uuid;

    #[test]
    fn photo_reads_ignore_paths_persisted_on_another_os() {
        let storage = std::env::temp_dir().join(format!("recipe-photo-test-{}", Uuid::new_v4()));
        let manager = PhotoManager::new(&storage).unwrap();
        let filename = "portable.jpeg";
        let original = [1_u8, 2, 3];
        let thumbnail = [4_u8, 5, 6];
        fs::write(storage.join(filename), original).unwrap();
        fs::write(
            storage.join("thumbnails").join("thumb_portable.jpeg"),
            thumbnail,
        )
        .unwrap();

        let connection = Connection::open_in_memory().unwrap();
        connection
            .execute(
                "CREATE TABLE recipe_photos (
                    id INTEGER PRIMARY KEY,
                    filename TEXT NOT NULL,
                    file_path TEXT NOT NULL,
                    thumbnail_path TEXT NOT NULL
                )",
                [],
            )
            .unwrap();
        connection
            .execute(
                "INSERT INTO recipe_photos (id, filename, file_path, thumbnail_path)
                 VALUES (?, ?, ?, ?)",
                params![
                    1,
                    filename,
                    r".\data\photos\portable.jpeg",
                    r".\data\photos\thumbnails\thumb_portable.jpeg"
                ],
            )
            .unwrap();

        assert_eq!(manager.get_photo(&connection, 1, false).unwrap(), original);
        assert_eq!(manager.get_photo(&connection, 1, true).unwrap(), thumbnail);

        fs::remove_dir_all(storage).unwrap();
    }
}
