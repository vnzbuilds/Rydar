# Tech Stack

## Framework & Language

- **Flutter** (Dart) — cross-platform mobile app
- **Dart SDK**: ^3.8.1
- **Material 3** with a custom dark theme

## State Management

- **flutter_riverpod** (^2.6.1) — `StateNotifier` + `StateNotifierProvider` pattern
- Providers defined at the bottom of state files (e.g., `rideSessionProvider`)

## Key Dependencies

| Package | Purpose |
|---------|---------|
| flutter_riverpod | State management |
| google_fonts | Typography |
| intl | Date/number formatting |
| flutter_map + latlong2 | Map display (OpenStreetMap-based) |
| flutter_svg | SVG asset rendering |
| http | HTTP client |
| shared_preferences | Local key-value persistence |

## Dev Dependencies

- `flutter_test` — built-in test framework
- `flutter_lints` (^5.0.0) — lint rules via `analysis_options.yaml`

## Build & Commands

```bash
# Get dependencies
flutter pub get

# Run the app (debug)
flutter run

# Analyze code
flutter analyze

# Run tests
flutter test

# Build APK
flutter build apk

# Build iOS
flutter build ios
```

## Platform Targets

- Android (Kotlin host, Gradle Kotlin DSL)
- iOS (Swift host)
- Web support included (shared_preferences_web dependency)

## Assets

- Static images in `assets/images/`
- Figma design exports (PNG, SVG) in `assets/figma/`
- Both directories registered in pubspec.yaml under `flutter.assets`
