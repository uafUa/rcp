# iOS host project

This folder contains the Xcodegen definition that packages the Rust
`recipe-client` binary as an iOS application.

On a macOS build host:

```bash
rustup target add aarch64-apple-ios aarch64-apple-ios-sim
brew install xcodegen
cd client/platform/ios
chmod +x build_for_ios_with_cargo.bash
xcodegen generate
open RecipeRoom.xcodeproj
```

Select a development team and bundle identifier in Xcode before a device or
archive build. The generated `.xcodeproj` is local build output; `project.yml`
is its source of truth.
