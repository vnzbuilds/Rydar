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
| http | HTTP client (place search fallback; optional routing R&D) |
| shared_preferences | Local key-value persistence |

**Planned (Phase 4 handoff):** `url_launcher` for opening external provider apps / store links.

## Map Stack

- **Display**: `flutter_map` with OSM tiles
- **Coordinates**: `latlong2` for markers, polylines, distance math
- **Routing**: Strategy **TBD** — see [map.md](map.md) options A/B/C. Phase 1 includes R&D spike.
- Routing used for **geometry only** — not ride-hailing partner endpoints.

## Fare Computation

- **Engine**: On-device `FareEngine` (planned under `lib/data/fare/`)
- **Data**: Bundled JSON in `assets/data/provider_profiles.json` — **v0: Angkas moto only**
- **Time context**: Device clock → time band multiplier (peak, rush, off-peak)
- **Per-provider formulas**: Each provider (Angkas, Grab, …) has proprietary constants; optional `formula` key for different computation shapes
- **No backend**, no provider fare APIs, no external fare endpoints
- See [fare-engine.md](fare-engine.md)

## Handoff

- **Purpose**: Exit RYDAR to book in real provider app — see [handoff.md](handoff.md)
- **v0**: Simulate "Open Angkas" via toast / Play Store link
- **Future**: `url_launcher` + deep links when partnerships exist
- **Not built**: In-app mock partner booking UI (`ProviderBookingScreen`)

## ETA Removal (future code task)

| Remove | Keep |
|--------|------|
| `ProviderQuote.etaMinutes` in UI | Trip distance (km) |
| "X min away" on cards / handoff | Trip duration (min) for the route |

Documented now; code changes in Phase 4.

## Place Search

| Approach | Status |
|----------|--------|
| Bundled NCR place list (`assets/data/places_ncr.json`) | Target primary |
| Nominatim API via `PlaceSearchService` | Current; optional fallback |
| Local mock places | Current; merge into bundled list |

## Explicitly Out of Scope

- Provider REST/GraphQL **fare** APIs
- In-app mock partner booking UI (`provider_booking`)
- Driver-to-pickup ETA / dispatch modeling
- External fare endpoints
- Backend server (current scope)
- Automated scraping of partner app prices

## Legacy (deprecation schedule)

| Component | Action |
|-----------|--------|
| `MockProviderService` | Replace with `FareEngine` (Phase 3) |
| `provider_booking/` | **Remove** (Phase 4) |
| `handoff/`, `handoff_bottom_sheet` | **Keep** — refine for external exit |
| Route `/provider-booking` | Remove (Phase 4) |
| Route `/handoff` | Keep |

## Dev Dependencies

- `flutter_test` — built-in test framework
- `flutter_lints` (^5.0.0) — lint rules via `analysis_options.yaml`

## Build & Commands

```bash
flutter pub get
flutter run
flutter analyze
flutter test
flutter build apk

# Stop Gradle daemon after Android builds (saves RAM)
cd android && ./gradlew --stop
```

## Platform Targets

- Android (Kotlin host) — primary dev target
- iOS (Swift host)
- Web support included (`shared_preferences_web`)

## Assets

- `assets/images/`, `assets/figma/` — design assets
- **Planned:** `assets/data/` — `provider_profiles.json` (Angkas v0), `time_bands.json`, `places_ncr.json`
- Register new asset paths in `pubspec.yaml` when datasets are added

## Data Format

- Hand-written Dart models with manual JSON parsing
- No build_runner, freezed, or json_serializable

## Related Docs

- [product.md](product.md) — product vision
- [handoff.md](handoff.md) — external app exit
- [roadmap.md](roadmap.md) — implementation phases
- [structure.md](structure.md) — directory layout
