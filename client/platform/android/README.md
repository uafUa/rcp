# Android host

This Gradle project supplies the thin `RecipeActivity` host needed for Android
document-provider results. Rust/Slint remains the application and UI runtime.

Build from PowerShell:

```powershell
client\platform\android\build.ps1 -Configuration Debug
```

The script builds the ARM64 Rust library with `cargo-apk`, copies the generated
`.so` into the ignored `jniLibs` staging directory, and assembles the host APK.
The debug APK is written under `app/build/outputs/apk/debug/`.

`RecipeActivity` extends `NativeActivity` only to launch Android's document
provider for ZIP imports. The selected document is copied into the app-private
cache with a 128 MiB compressed-size limit, then its local path is returned to
the Rust import controller for parsing and preview. Java does not parse recipes
or call the server.

Use this Gradle host for Android application builds. The APK emitted directly by
`cargo-apk` remains useful as a Rust-library staging artifact, but it cannot
return document-provider results to the import workflow.

The current project builds `arm64-v8a` only. Debug builds use the standard local
Android debug key. The build script removes DWARF sections from the staged Rust
library before Gradle packaging because AGP cannot reliably strip this cdylib.

Release builds require credentials through environment variables; no signing
secrets or keystore are stored in the repository:

```powershell
$env:RECIPE_ANDROID_KEYSTORE_PATH = "C:\secure\recipe-room-release.jks"
$env:RECIPE_ANDROID_KEYSTORE_PASSWORD = "..."
$env:RECIPE_ANDROID_KEY_ALIAS = "recipe-room"
$env:RECIPE_ANDROID_KEY_PASSWORD = "..."
client\platform\android\build.ps1 -Configuration Release
```

Both the PowerShell entry point and Gradle fail early when a release task is
requested without all four values.
