package net.reciperoom.client;

import android.app.NativeActivity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/** Thin Android host for document-provider integration around the Rust NativeActivity. */
public final class RecipeActivity extends NativeActivity {
    static {
        // Associate the NativeActivity library with this class loader so JNI callbacks resolve.
        System.loadLibrary("recipe_client_lib");
    }

    private static final int IMPORT_REQUEST = 701;
    private static final long MAX_BUNDLE_BYTES = 128L * 1024L * 1024L;

    private final ExecutorService fileExecutor = Executors.newSingleThreadExecutor();

    private native void nativeImportSelected(String path);
    private native void nativeImportSelectionFailed(String message);

    public void chooseRecipeImport() {
        Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT);
        intent.addCategory(Intent.CATEGORY_OPENABLE);
        intent.setType("application/zip");
        intent.putExtra(Intent.EXTRA_MIME_TYPES, new String[] {
            "application/zip",
            "application/x-zip-compressed",
            "application/octet-stream"
        });
        intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
        startActivityForResult(intent, IMPORT_REQUEST);
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode != IMPORT_REQUEST || resultCode != RESULT_OK || data == null) {
            return;
        }

        Uri uri = data.getData();
        if (uri == null) {
            nativeImportSelectionFailed("The Android document provider returned no file.");
            return;
        }

        fileExecutor.execute(() -> copyImportToCache(uri));
    }

    private void copyImportToCache(Uri uri) {
        File directory = new File(getCacheDir(), "recipe-import");
        File temporary = new File(directory, "selected-import.part");
        File selected = new File(directory, "selected-import.zip");

        try {
            if (!directory.exists() && !directory.mkdirs()) {
                throw new IOException("Could not create the import cache directory.");
            }
            if (temporary.exists() && !temporary.delete()) {
                throw new IOException("Could not replace the temporary import file.");
            }

            try (InputStream input = getContentResolver().openInputStream(uri);
                 OutputStream output = new FileOutputStream(temporary)) {
                if (input == null) {
                    throw new IOException("The selected document could not be opened.");
                }
                byte[] buffer = new byte[64 * 1024];
                long total = 0;
                int count;
                while ((count = input.read(buffer)) != -1) {
                    total += count;
                    if (total > MAX_BUNDLE_BYTES) {
                        throw new IOException("The selected ZIP exceeds the 128 MiB limit.");
                    }
                    output.write(buffer, 0, count);
                }
            }

            if (selected.exists() && !selected.delete()) {
                throw new IOException("Could not replace the previous selected import.");
            }
            if (!temporary.renameTo(selected)) {
                throw new IOException("Could not finalize the selected import file.");
            }
            nativeImportSelected(selected.getAbsolutePath());
        } catch (Exception error) {
            temporary.delete();
            nativeImportSelectionFailed("Could not copy the selected ZIP: " + error.getMessage());
        }
    }

    @Override
    protected void onDestroy() {
        fileExecutor.shutdownNow();
        super.onDestroy();
    }
}
