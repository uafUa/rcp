# Flutter Client Setup Guide

## Prerequisites

1. **Flutter SDK** (3.0+)
   - Download from: https://flutter.dev/docs/get-started/install
   - Add Flutter to PATH

2. **Protocol Buffers Compiler**
   - Download `protoc` from: https://github.com/protocolbuffers/protobuf/releases
   - Add to PATH

3. **Dart Protobuf Plugin**
   ```bash
   dart pub global activate protoc_plugin
   ```
   - Add Dart pub cache to PATH: `%USERPROFILE%\AppData\Local\Pub\Cache\bin` (Windows)

## Installation Steps

### 1. Install Dependencies

```bash
cd flutter_client
flutter pub get
```

### 2. Generate Dart Code from Proto Files

**Windows:**
```bash
generate_proto.bat
```

**Linux/Mac:**
```bash
chmod +x generate_proto.sh
./generate_proto.sh
```

This will generate Dart gRPC client code from `../shared/proto/recipe.proto`

### 3. Start the Server

In a separate terminal:
```bash
cd ../server
cargo run --release
```

Server will start on `http://localhost:50051`

### 4. Run the Flutter App

**Android/iOS (requires emulator or device):**
```bash
flutter run
```

**Windows Desktop:**
```bash
flutter run -d windows
```

**Chrome (for testing):**
```bash
flutter run -d chrome
```

## Platform-Specific Setup

### Android
- Android Studio with Android SDK
- Android emulator or physical device
- Enable developer mode on device

### iOS (macOS only)
- Xcode 14+
- iOS Simulator or physical device
- CocoaPods: `sudo gem install cocoapods`

### Windows
- Visual Studio 2022 with "Desktop development with C++" workload
- Windows 10 SDK

## Development

### Hot Reload
Press `r` in the terminal while the app is running to hot reload.

### Project Structure

```
lib/
├── main.dart              # App entry point
├── theme/                 # Design system theme
├── utils/                 # Responsive helpers
├── models/                # Data models
├── services/              # gRPC client services
├── providers/             # State management
├── widgets/               # Reusable components
├── pages/                 # App screens
└── generated/             # Auto-generated proto code
```

### Connecting to Server

The app connects to `localhost:50051` by default. To change:

Edit `lib/services/grpc_service.dart`:
```dart
static const String serverUrl = 'localhost:50051';
```

For physical device testing, use your computer's IP address:
```dart
static const String serverUrl = '192.168.1.XXX:50051';  // Your IP
```

## Features Implemented

✅ **Recipe Management**
- List all recipes (grid/list view)
- View recipe details
- Search and filter recipes
- Category/difficulty filters

✅ **Recipe Scaling**
- Scale recipes for different baking forms
- View adjusted ingredients
- See baking time/temp adjustments

✅ **Shopping Lists**
- Generate from multiple recipes
- Consolidated ingredient lists
- Organized by category

✅ **Ingredient Library**
- Browse master ingredients
- Search and filter
- View substitutions

✅ **Forms Library**
- View all baking forms
- See dimensions and volumes

✅ **Responsive Design**
- Mobile phone layout
- Tablet layout
- Desktop layout
- Adaptive navigation (bottom nav on mobile, sidebar on desktop)

## Troubleshooting

### Proto Generation Fails
- Ensure `protoc` is installed and in PATH
- Ensure `protoc_plugin` is installed: `dart pub global activate protoc_plugin`
- Check that proto file exists at `../shared/proto/recipe.proto`

### gRPC Connection Error
- Verify server is running on `localhost:50051`
- Check firewall settings
- For physical devices, use computer's IP address instead of localhost

### Build Errors
- Run `flutter clean` then `flutter pub get`
- Delete `pubspec.lock` and run `flutter pub get`
- Ensure all platform-specific requirements are met

### Platform-Specific Issues

**Windows:**
- Ensure Visual Studio 2022 is installed with C++ workload
- Run as Administrator if needed

**Android:**
- Enable USB debugging on device
- Accept RSA key fingerprint
- Check Android SDK is properly configured

**iOS:**
- Run `pod install` in `ios/` directory
- Ensure Xcode is up to date
- Check provisioning profiles

## Testing

Run tests:
```bash
flutter test
```

## Building Release

**Android APK:**
```bash
flutter build apk --release
```

**Android App Bundle:**
```bash
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

**Windows:**
```bash
flutter build windows --release
```

## Notes

- The app uses Google Fonts (Merriweather for headings, Inter for body text)
- First launch will download fonts (requires internet)
- Photos are loaded from the server
- All data is fetched from gRPC server (no local caching in MVP)

## Support

For issues or questions, refer to:
- Flutter docs: https://flutter.dev/docs
- gRPC Dart: https://grpc.io/docs/languages/dart/
- Design system: See `../doc/DESIGN_SYSTEM.md`
