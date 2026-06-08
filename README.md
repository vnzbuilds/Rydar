# RYDAR

Ride-hailing **comparison app for the Philippines**. Pick a route on the map, compare **RYDAR-computed fare estimates** across providers (starting with **Angkas**, **JoyRide**, and **Move It**), then hand off to the real app to book — no partner fare APIs, no fake in-app booking screens.

**Current focus:** NCR (Metro Manila) · motorcycle-only MVP · map-first routes · provider-branded fare engine · handoff to external app.

## Status

- MVP UI largely built (home, route entry, comparison, profile, history)
- Fare engine, motorcycle provider dataset, and primary route map are **in progress** per the [roadmap](.kiro/steering/roadmap.md)
- Full handoff preview is removed from the MVP flow; quick popup/provider-booking legacy is retained for now and opens external apps

## Target flow

```
Map route → compute fares (Angkas, JoyRide, Move It) → comparison list → quick popup → open provider app
```

## Documentation

Steering docs in [`.kiro/steering/`](.kiro/steering/):

| Doc | Description |
|-----|-------------|
| [product.md](.kiro/steering/product.md) | Vision, provider calibrations, user flow, independence principles |
| [roadmap.md](.kiro/steering/roadmap.md) | Phased deliverables (motorcycle providers first) |
| [fare-engine.md](.kiro/steering/fare-engine.md) | Calibration anchors, time adjustments, fare formula, NCR sampling |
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
Map route → trip distance/duration → FareEngine (bundled provider calibrations)
  → comparison UI → external provider app (Angkas, JoyRide, Move It, …)
```

Fares are computed on-device from RYDAR-owned calibration data and displayed as whole Philippine peso amounts. Handoff simulates opening the real provider app — RYDAR does not clone partner booking UI.

## License

Private project — not published to pub.dev.
