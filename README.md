# RYDAR

Ride-hailing **comparison app for the Philippines**. Pick a route on the map, compare **RYDAR-computed fare estimates** across providers (starting with **Angkas**), then hand off to the real app to book — no partner fare APIs, no fake in-app booking screens.

**Current focus:** NCR (Metro Manila) · map-first routes · provider-branded fare engine · handoff to external app.

## Status

- MVP UI largely built (home, route entry, comparison, handoff preview, profile, history)
- Fare engine, Angkas provider dataset, and primary route map are **in progress** per the [roadmap](.kiro/steering/roadmap.md)
- In-app mock booking (`ProviderBookingScreen`) scheduled for **removal**; **handoff to external app is kept**

## Target flow

```
Map route → compute fares (Angkas first) → comparison list → handoff → open provider app
```

## Documentation

Steering docs in [`.kiro/steering/`](.kiro/steering/):

| Doc | Description |
|-----|-------------|
| [product.md](.kiro/steering/product.md) | Vision, provider profiles, user flow, independence principles |
| [roadmap.md](.kiro/steering/roadmap.md) | Phased deliverables (Angkas v0 first) |
| [fare-engine.md](.kiro/steering/fare-engine.md) | Provider profiles, time bands, fare formula, NCR sampling |
| [map.md](.kiro/steering/map.md) | OSM map stack, routing R&D (decision pending) |
| [handoff.md](.kiro/steering/handoff.md) | External app exit vs mock in-app booking |
| [structure.md](.kiro/steering/structure.md) | Codebase layout and planned directories |
| [tech.md](.kiro/steering/tech.md) | Stack, dependencies, build commands |

Suggested reading order: **product → roadmap → map + fare-engine + handoff → structure + tech**

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
- For Android device testing: JDK 17, Android SDK (platform-tools / adb)

### Run

```bash
flutter pub get
flutter run
```

Web (debug):

```bash
flutter run -d chrome
# or
flutter run -d web-server --web-hostname=127.0.0.1 --web-port=8080
```

### Android RAM tip

After building for a physical device, stop the Gradle daemon to free memory:

```bash
cd android
./gradlew --stop   # Windows: .\gradlew --stop
```

Gradle JVM heap is capped at 2 GB in `android/gradle.properties`.

## Architecture (target)

```
Map route → trip distance/duration → FareEngine (bundled provider profiles)
  → comparison UI → handoff summary → external provider app (Angkas, …)
```

Fares are computed on-device from RYDAR-owned data. Handoff simulates opening the real provider app — RYDAR does not clone partner booking UI.

## License

Private project — not published to pub.dev.
