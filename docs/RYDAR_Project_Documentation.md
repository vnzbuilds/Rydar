<!--
  RYDAR — Official Project Documentation
  Maintenance note: This file is intended to be the single, authoritative,
  reviewer-facing document for the RYDAR project. It is organized into
  self-contained, numbered sections so individual sections can be edited,
  reordered, or removed without affecting the rest. See Section 20 for
  customization and versioning conventions.
-->

# RYDAR — Official Project Documentation

| Field | Value |
|-------|-------|
| **Project** | RYDAR — Ride-Hailing Fare Comparison App |
| **Document type** | Official project documentation (for panel / research / QA review) |
| **Document version** | 1.1 |
| **Last updated** | 2026-06-13 |
| **Project status** | MVP — motorcycle-only, NCR (Metro Manila) |
| **Platform** | Flutter (Android primary; iOS and Web supported) |
| **Application version** | `1.0.0+1` (`pubspec.yaml`) |
| **Repository branch of record** | `origin/main` |

**One-line description:** RYDAR is a Philippine ride-hailing **fare comparison** app that computes side-by-side fare estimates for motorcycle-taxi providers (Angkas, JoyRide, Move It) on-device, then hands the user off to the real provider app to book.

> **Purpose of this document.** This is the official, self-contained reference intended for thesis panelists, research reviewers, document reviewers, and QA. It states what the system does, how it is built, what it deliberately does **not** do, its known limitations, and its forward roadmap. Deep algorithmic internals are summarized here and cross-referenced to [`reference/RYDAR_Fare_Estimation_Algorithm_Report.md`](../reference/RYDAR_Fare_Estimation_Algorithm_Report.md).

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Problem Statement and Motivation](#2-problem-statement-and-motivation)
3. [Project Scope](#3-project-scope)
4. [Objectives](#4-objectives)
5. [System Overview and User Flow](#5-system-overview-and-user-flow)
6. [Technology Stack](#6-technology-stack)
7. [Architecture](#7-architecture)
8. [Feature Catalog](#8-feature-catalog)
9. [Fare Estimation Engine](#9-fare-estimation-engine)
10. [Routing Subsystem](#10-routing-subsystem)
11. [Data and Calibration Assets](#11-data-and-calibration-assets)
12. [External App Handoff](#12-external-app-handoff)
13. [Account and Cloud Sync (Supabase)](#13-account-and-cloud-sync-supabase)
14. [Validation and Quality Assurance](#14-validation-and-quality-assurance)
15. [Assumptions and Limitations](#15-assumptions-and-limitations)
16. [Risks and Independence Principles](#16-risks-and-independence-principles)
17. [Roadmap and Future Recommendations](#17-roadmap-and-future-recommendations)
18. [Glossary](#18-glossary)
19. [References and Source File Map](#19-references-and-source-file-map)
20. [Change Log and Customization Notes](#20-change-log-and-customization-notes)

---

## 1. Executive Summary

RYDAR helps commuters in Metro Manila answer one question quickly: **"Which motorcycle-taxi app is cheapest for my trip right now?"** Instead of opening Angkas, JoyRide, and Move It one at a time and re-typing the same route, the user picks a pickup and dropoff once in RYDAR and immediately sees a side-by-side fare comparison.

The defining characteristic of RYDAR is **independence**: every fare number is computed **on the device** from RYDAR's own bundled calibration data and rule-based formulas. RYDAR does **not** call any ride-hailing provider's fare API, does not scrape provider apps, and does not clone partner booking screens. When the user decides which provider to use, RYDAR hands off by opening the real provider app (or falling back to the app store).

**Current MVP state:**

- The user interface is largely complete: splash, onboarding, home, route entry, searching, comparison, history, and profile.
- The fare engine is implemented for the three motorcycle providers using a calibrated, explainable algorithm (V3 dataset plus field samples).
- The routing subsystem is implemented as a layered fallback chain (precomputed corridor → self-hosted GraphHopper → public OSRM → haversine).
- Optional cloud account sync via Supabase is wired in but the app is fully functional offline.
- Car mode and in-app mock booking are intentionally out of MVP scope (see [Section 3](#3-project-scope)).

---

## 2. Problem Statement and Motivation

Ride-hailing in Metro Manila is fragmented across multiple motorcycle-taxi apps (Angkas, JoyRide, Move It), each with its own pricing. For a price-sensitive commuter, comparing fares means:

1. Opening each app individually.
2. Re-entering the same pickup and dropoff in every app.
3. Manually remembering and comparing the quoted prices.

This is slow and repetitive, and the price differences between providers on the same trip can be significant. For example, on the PITX → One Ayala corridor, field samples recorded **Angkas ₱138, Move It ₱143, and JoyRide ₱169** for the same trip — a spread that is worth knowing before booking.

**Motivation:** RYDAR removes the repetitive manual comparison by computing estimates for all supported providers from a single route entry, using transparent, defensible, locally-stored pricing logic rather than dependence on partner systems.

---

## 3. Project Scope

### 3.1 In Scope (MVP)

| Area | Scope |
|------|-------|
| Geography | NCR / Metro Manila first |
| Ride mode | Motorcycle taxi (MotoTaxi) only |
| Providers | Angkas, JoyRide, Move It |
| Fare source | On-device computation from RYDAR-owned bundled datasets |
| Route input | Map / place search, with road-following routing for distance and duration |
| Output | Whole-peso fare estimate, trip distance (km), trip duration (min), confidence level |
| Booking action | Handoff that opens the real provider app, with app-store fallback |
| Accounts | Optional Supabase login for syncing saved places and ride activity |
| Offline behavior | App runs without login and degrades gracefully without network |

### 3.2 Out of Scope (explicitly excluded)

| Excluded | Reason |
|----------|--------|
| Live provider fare APIs (REST/GraphQL) | Independence principle; no partner backend dependency |
| Scraping or automating provider apps | Independence and compliance |
| In-app mock partner booking UI | RYDAR is a comparison tool, not a booking clone |
| Driver-to-pickup ETA / dispatch modeling | RYDAR does not model supply; only trip duration is shown |
| Car mode and seat selection | Future scope after separate sampling; code stubs exist but are inactive in MVP |
| Backend server for fare logic | Fare logic is 100% bundled and on-device |
| Surge, promo, weather pricing | Not modeled until sampled (held at zero) |
| **Double-booking prevention across provider apps** | Booking happens inside the external provider apps after handoff. If a user opens two or more provider apps and books the same trip in each, that is a **user (human) error** outside RYDAR's control — RYDAR has no partner API and therefore no visibility into, or authority over, bookings made in provider apps. See [Section 12.3](#123-booking-outcome-and-double-booking). |

> **Note on "Fastest" labels.** Where the app refers to "fastest," it means the **shortest trip time along the route**, not how quickly a driver can arrive. RYDAR does not model driver arrival time.

---

## 4. Objectives

### 4.1 Functional Objectives

- Allow the user to set a pickup and dropoff via map and place search.
- Compute and display side-by-side motorcycle fare estimates for Angkas, JoyRide, and Move It.
- Display trip distance, trip duration, a per-provider confidence indicator, and a "cheapest" label.
- Open the selected provider's real app for booking, with a store fallback.
- Persist saved places (home/work/custom) and ride activity, optionally synced to the cloud.

### 4.2 Research / Engineering Objectives

- Produce **explainable, defensible** fare estimates from a controlled dataset rather than an opaque machine-learning surge model.
- Keep fare logic **fully independent** of ride-hailing provider APIs.
- Approximate provider-billed trip distance using a layered routing strategy, and quantify confidence when the approximation is weaker.
- Validate the fare model against the source dataset with a measurable in-sample error bound (see [Section 14](#14-validation-and-quality-assurance)).

---

## 5. System Overview and User Flow

RYDAR is a single Flutter application. The user moves through a linear ride-comparison flow, anchored by a tabbed home shell (Home / History / Profile).

```mermaid
flowchart TD
  Splash[Splash Screen] --> Onboard[Location Permission / Onboarding]
  Onboard --> Shell[Main Shell: Home / History / Profile]
  Shell --> Route[Route Entry: pickup, dropoff, payment]
  Route --> Search[Searching: routing + fare engine]
  Search --> Compare[Comparison: per-provider fare cards]
  Compare --> Handoff[Handoff bottom sheet]
  Handoff --> External[Open real provider app]
  Handoff --> Store[Play Store / App Store fallback]
  Compare -.optional.-> History[Ride Activity / History]
```

**Step-by-step:**

1. **Splash → Onboarding.** First launch shows a branded splash, then an in-app location-permission rationale before the OS dialog. Completion is persisted so returning users go straight to Home.
2. **Home.** "Where to?" entry with the MotoTaxi mode card and recent / most-used destinations.
3. **Route Entry.** User confirms pickup and dropoff (place search, saved-place chips, or map picker) and selects a payment method (cash or card).
4. **Searching.** RYDAR computes the route (distance, duration, polyline) and runs the fare engine, showing provider shimmer tiles while loading.
5. **Comparison.** A read-only route map plus per-provider fare cards (fare, distance, duration, confidence, "cheapest" badge).
6. **Handoff.** Tapping a provider card opens a lightweight sheet, then launches the real provider app (or store fallback).
7. **History.** Past comparisons / opened rides are recorded locally (and synced if logged in).

---

## 6. Technology Stack

### 6.1 Framework and Language

- **Flutter** (cross-platform) with **Dart SDK `^3.8.1`**.
- **Material 3** with a custom dark theme (`AppTheme.dark`).
- **State management:** `flutter_riverpod` using the `StateNotifier` + `StateNotifierProvider` pattern.

### 6.2 Dependencies (`pubspec.yaml`)

| Package | Version | Purpose |
|---------|---------|---------|
| `flutter_riverpod` | ^2.6.1 | State management |
| `google_fonts` | ^6.2.1 | Typography |
| `intl` | ^0.20.2 | Date / number formatting |
| `flutter_map` | ^8.2.1 | OpenStreetMap-based map display |
| `latlong2` | ^0.9.1 | Coordinates, polylines, distance math |
| `flutter_svg` | ^2.0.17 | SVG asset rendering |
| `http` | ^1.2.2 | HTTP client (place search, routing R&D) |
| `shared_preferences` | ^2.5.3 | Local key-value persistence |
| `shared_preferences_web` | ^2.4.3 | Web persistence support |
| `url_launcher` | ^6.3.2 | Launching external provider apps / store links |
| `geolocator` | ^14.0.2 | Device GPS and permissions |
| `supabase_flutter` | ^2.14.1 | Optional cloud auth and sync |
| `cupertino_icons` | ^1.0.8 | iOS-style icons |

**Dev dependencies:** `flutter_test`, `flutter_lints` (^5.0.0), `flutter_launcher_icons` (^0.14.4).

### 6.3 External Services (display / R&D only — not fare sources)

| Service | Role |
|---------|------|
| OpenStreetMap tiles (Carto Voyager) | Map display |
| Nominatim (OpenStreetMap) | Optional place-search fallback |
| Public OSRM (`router.project-osrm.org`) | Road-following distance/duration fallback + pin snapping |
| Self-hosted GraphHopper (optional, dev) | Preferred motorcycle routing when configured |
| Supabase | Optional account auth and cloud sync |

All routing/geocoding services are used for **geometry and search only**, never for fares.

### 6.4 Platform Targets

- **Android** — primary development and test target (Kotlin host).
- **iOS** — supported (Swift host).
- **Web** — supported (with `shared_preferences_web`).

---

## 7. Architecture

### 7.1 Layered Structure

RYDAR uses a feature-first layout under `lib/` with shared design tokens, a data layer, and Riverpod state.

```
lib/
├── main.dart              # Bootstrap: storage, fare engine, Supabase, ProviderScope
├── app/                   # RydarApp, AppRoutes (named routes), AppTheme
├── core/                  # Design tokens (colors, spacing, text styles), config, utils
├── data/
│   ├── fare/              # Fare engine, TWG matrix, time context, billed-distance resolver + models
│   ├── routing/           # Routing provider abstraction + provider chain + pin snapping
│   ├── services/          # Auth, Supabase bootstrap, place search, NCR index, app launcher, cloud sync
│   ├── models/            # Immutable domain models (quotes, locations, payloads)
│   ├── storage/           # Local persistence (saved places, onboarding)
│   └── mock/              # Legacy seed data and provider registry (see notes)
├── features/              # 14 feature folders (one screen each)
├── shared/widgets/        # Cross-feature widgets (cards, maps, motion, saved places)
└── state/                 # Riverpod StateNotifiers and providers
```

### 7.2 Runtime Bootstrap (`lib/main.dart`)

On startup, `main()`:

1. Initializes Flutter bindings.
2. Creates local storage (`SavedPlacesStorage`) and checks onboarding completion.
3. Loads the fare engine from bundled assets (`FareEngine.loadFromAssets()`).
4. Initializes Supabase if configured (`SupabaseBootstrap.initialize()`), otherwise continues offline.
5. Runs `ProviderScope` (with storage and fare-engine overrides), wrapped in `AccountCloudSync` → `RydarApp`.
6. Chooses the initial route: Home if onboarding is complete, else Splash. On fatal bootstrap error, shows a fallback `BootstrapErrorApp`.

### 7.3 Navigation (`lib/app/routes.dart`)

Named routes are defined on `AppRoutes` and generated via `onGenerateRoute` with a fade/slide page transition.

| Route constant | Path | Screen |
|----------------|------|--------|
| `splash` | `/` | `SplashScreen` |
| `locationPermission` | `/location-permission` | `LocationPermissionScreen` |
| `home` | `/home` | `MainShellScreen` |
| `profile` | `/profile` | `MainShellScreen` (Profile tab) |
| `history` | `/history` | `MainShellScreen` (History tab) |
| `routeEntry` | `/route-entry` | `RouteEntryScreen` |
| `searching` | `/searching` | `SearchingScreen` |
| `comparison` | `/comparison` | `ComparisonScreen` |
| `seatSelection` | `/seat-selection` | `SeatSelectionScreen` (car mode; inactive in MVP) |
| `providerBooking` | `/provider-booking` | `ProviderBookingScreen` (legacy; retained) |
| `confirmation` | `/confirmation` | `ConfirmationScreen` |

### 7.4 State Model (`lib/state/`)

| Provider / Notifier | Manages |
|---------------------|---------|
| `rideSessionProvider` (`RideSessionNotifier`) | The active ride: mode, payment, pickup, dropoff, quotes, selected quote, handoff, recent destinations, booking history, active routing result |
| `profileProvider` (`ProfileNotifier`) | Login state, user identity, home/work/custom saved places, hydration, cloud sync |
| `authUserProvider` / `authServiceProvider` / `isLoggedInProvider` | Supabase auth user stream and derived login state |
| `mainShellTabProvider` | Active bottom-nav tab (Home / History / Profile) |
| `locationServiceProvider` | GPS / permission access |
| `fareEngineProvider` | The loaded fare engine (overridden at startup) |
| `routingServiceProvider` / `routingServerConfigProvider` | Routing chain and configuration |

### 7.5 Architecture Diagram

```mermaid
flowchart TD
  UI[Feature Screens] --> State[Riverpod State: rideSession, profile, auth]
  State --> Routing[RoutingService chain]
  State --> Fare[FareEngine]
  Routing --> Billed[BilledDistanceResolver]
  Billed --> Fare
  Fare --> Quotes[ProviderQuote list]
  Quotes --> UI
  State --> Cloud[Supabase cloud sync optional]
  State --> Local[SharedPreferences local storage]
  UI --> Launcher[ProviderAppLauncher external apps]
```

---

## 8. Feature Catalog

The app contains 14 feature folders under `lib/features/`, one primary screen each.

| Feature | Screen | Description |
|---------|--------|-------------|
| splash | `SplashScreen` | Branded splash with logo animation; advances to onboarding. |
| onboarding | `LocationPermissionScreen` | In-app location rationale before the OS permission dialog; marks onboarding complete. |
| main_shell | `MainShellScreen` | Tabbed shell hosting Home, History, and Profile with a bottom nav. |
| home | `HomeScreen` | "Where to?" landing with the MotoTaxi mode card and recent / most-used destinations. |
| route_entry | `RouteEntryScreen` | Pickup/dropoff entry with place search, saved-place chips, payment method, and the compare CTA. Includes `MapPickerSheet` and `PickupPointPickerSheet`. |
| searching | `SearchingScreen` | Runs routing and the fare engine; shows provider shimmer tiles; navigates to comparison. |
| comparison | `ComparisonScreen` | Route preview map plus per-provider fare cards; tapping a card starts handoff. |
| handoff | `HandoffPreviewScreen` | Standalone handoff summary screen (present in code but **not wired into active routes** in MVP). |
| provider_booking | `ProviderBookingScreen` | Legacy simulated booking screen, retained but not part of the active comparison flow. |
| confirmation | `ConfirmationScreen` | Success screen summarizing the latest booking record. |
| history | `HistoryScreen` | "Ride Activity" tab listing past bookings with rebook actions. |
| profile | `ProfileScreen` | Account card, Supabase login/logout, and saved-place management. |
| seat_selection | `SeatSelectionScreen` | Car seat-count picker (4–6); inactive in the motorcycle-only MVP. |
| auth | `SupabaseLoginSheet` | Bottom sheet for Supabase email/password sign-in and sign-up. |

**Key shared widgets** (`lib/shared/widgets/`): `RideOptionCard` and `ProviderBadge`/`ProviderLogo` (comparison cards), `RoutePreviewMap` (read-only route map), `HandoffBottomSheet` (quick provider launch sheet), `LocationInput` and `PlaceSuggestionsList` (route entry), motion helpers under `motion/`, and saved-place dialogs under `saved_places/`.

---

## 9. Fare Estimation Engine

This is the core research contribution of RYDAR. The complete derivation lives in [`reference/RYDAR_Fare_Estimation_Algorithm_Report.md`](../reference/RYDAR_Fare_Estimation_Algorithm_Report.md); this section summarizes it for reviewers.

### 9.1 Design Philosophy

The model is intentionally **explainable and conservative** — calibrated distance bands and published regulatory matrices rather than a machine-learning surge model — because the dataset is still small. All constants live in bundled JSON, never hardcoded in Dart.

### 9.2 Dataset Evolution

| Version | Contribution |
|---------|--------------|
| **V1** | Calibrated distance-band model from an initial normalized dataset (80 observations, 4 route bands). |
| **V2** | Minimum-fare guard: never extrapolate backward below the first anchor (4.5 km) without a floor — fixes unrealistically low short-trip fares. |
| **V3** | Re-derived anchors and time residuals from `RYDAR_ PRICE DATASET(3).xlsx` — **98 observations** across Angkas, Move It, JoyRide. |
| **Partial V4** | Per-provider billed distance on calibrated corridors plus field-sample anchors (e.g. JoyRide 12.3 km / ₱169). |

### 9.3 Provider Models (MVP)

| Provider | Fare model | Payment handling |
|----------|------------|------------------|
| Angkas | V3 anchor interpolation + time residuals | Separate cash and card anchors |
| JoyRide | V3 anchor interpolation + time residuals + field anchor (12.3 km / ₱169) | Cash anchors; card falls back to cash (low confidence) |
| Move It | LTFRB/TWG NCR motorcycle matrix × billed km | Cash and card share the same matrix |

### 9.4 The MVP Fare Formula

```text
Fare(provider, payment, distance, time)
= max(
    round( DistanceFare(provider, payment, billedKm) + TimeAdjustment(provider, timeBlock) ),
    HardNcrMinimumFare,
    ProviderMinimumFare(provider, payment)
  )
```

Constants (from `fare_calibrations.json`):

```text
HardNcrMinimumFare    = ₱50
MinimumFareDistanceKm = 2.0 km
KnownAnchorToleranceKm = ±0.25 km
```

### 9.5 Distance Fare Logic (Angkas / JoyRide)

`DistanceFare` is computed by `FareEngine` (`lib/data/fare/services/fare_engine.dart`) using sorted anchors:

1. If `distanceKm ≤ 2.0` → provider minimum fare (floor).
2. If `2.0 < distanceKm < firstAnchor (4.5 km)` → interpolate between `(2.0 km, providerFloor)` and the first anchor.
3. If within ±0.25 km of an anchor → snap to that anchor (closest anchor wins; this disambiguates 12.3 km / ₱169 from the 12.25 km / ₱196.80 anchor).
4. If between two anchors → linear interpolation.
5. Beyond the last anchor (21.0 km) → extrapolate from the last segment and mark confidence **low**.

A time-block residual is then added (see 9.7), the result is rounded to whole pesos, and minimum floors are applied.

### 9.6 Move It — TWG/LTFRB Matrix

Move It uses the publicly displayed LTFRB/TWG Metro Manila motorcycle-taxi matrix (`pricingModel: twg_ncr_matrix`), implemented in `lib/data/fare/services/twg_ncr_moto_fare_matrix.dart`:

```text
≤ 2.0 km    → ₱50 base
2.0–7.0 km  → ₱50 + ₱10 × (km − 2)
> 7.0 km    → ₱50 + ₱50 + ₱15 × (km − 7)
```

Move It time residuals are **not** applied when the TWG matrix is used (the matrix is the quoted regulatory fare). Worked check: `9.87 km → ₱50 + ₱50 + 15 × (9.87 − 7) ≈ ₱143`.

### 9.7 Time Adjustment (V3)

Device clock maps to a time block (`TimeContext`), and a per-provider peso residual is added (`time_adjustments.json`):

| Provider | Morning (6–10) | Midday (10–14) | Afternoon (14–17) | Evening (17–21) | Night (21–6) |
|----------|---:|---:|---:|---:|---:|
| Angkas | 0 | 0 | 0 | 0 | 0 |
| JoyRide | 0 | +₱1.00 | 0 | −₱1.00 | 0 |
| Move It | +₱4.08 | −₱3.09 | −₱2.34 | +₱6.33 | −₱2.84 |

(Move It residuals are stored for reference but suppressed at runtime because Move It uses the TWG matrix.)

### 9.8 Calibration Anchors (V3 + field)

| Provider / payment | 4.5 km | 5.25 km | 12.3 km (field) | 12.25 km | 21.0 km |
|--------------------|---:|---:|---:|---:|---:|
| Angkas cash | ₱64 | ₱72 | — | ₱198 | ₱280 |
| Angkas card | ₱67 | ₱75 | — | ₱206 | ₱291 |
| JoyRide cash/card | ₱64.20 | ₱71 | **₱169** | ₱196.80 | ₱277 |
| Move It | TWG matrix (anchors stored for reference: ₱67.75 / ₱76.60 / ₱213.80 / ₱291.20) |||||

Provider minimum fares: Angkas ₱60 cash / ₱63 card; Move It ₱51; JoyRide ₱65.

### 9.9 Per-Provider Billed Distance (Partial V4)

The same pickup/dropoff can be **billed at different kilometers by different providers**. RYDAR separates the **map polyline distance** (for display) from the **billed distance** (for fares), resolved by `BilledDistanceResolver` (`lib/data/fare/services/billed_distance_resolver.dart`) in this priority order:

1. Provider-specific corridor km (`providerDistancesKm[providerCode]`) — high confidence.
2. Shared corridor km — high confidence.
3. Routing distance (GraphHopper/precomputed = high, OSRM = medium).
4. Haversine fallback — low confidence.

Example corridor (PITX → One Ayala): Move It **9.87 km**, JoyRide **12.3 km**.

### 9.10 Confidence Rules

| Confidence | Conditions |
|------------|------------|
| High | Known provider/payment, 4.5–21 km, corridor or GraphHopper distance, Angkas/JoyRide cash |
| Medium | OSRM road distance, Move It TWG, interpolation between anchors |
| Low | Outside 4.5–21 km, haversine-only distance, JoyRide card fallback, uncalibrated mid-band JoyRide |

The displayed quote confidence is the **lower** of the fare-model confidence and the billed-distance confidence.

### 9.11 Case Study — PITX → One Ayala

This mid-distance corridor was the primary tuning route and exposed three distinct issues, all resolved via bundled data (never Dart overrides):

| Provider | Billed km | Formula | Expected fare | App-observed |
|----------|---:|---------|---:|---:|
| Move It | 9.87 | TWG matrix | ₱143 | ₱143 |
| JoyRide | 12.3 | Field anchor 12.3 km / ₱169 | ₱169 | ₱169 |
| Angkas | (km not yet captured) | V3 interpolation | TBD | ₱138 |

Field-sample screenshots are stored under `reference/field-samples/`.

---

## 10. Routing Subsystem

Fare accuracy depends heavily on **routed distance**, so RYDAR approximates provider-billed distance with a layered routing chain behind a provider abstraction (`RoutingProvider`), orchestrated by `RoutingService` (`lib/data/routing/routing_service.dart`).

### 10.1 Provider Chain (first non-null result wins)

| Order | Provider | `providerName` | Confidence | When used |
|------:|----------|----------------|-----------|-----------|
| 1 | `PrecomputedCorridorRoutingProvider` | `precomputed_corridor` | High | Route matches a known calibrated corridor with a single shared distance |
| 2 | `GraphHopperRoutingProvider` | `graphhopper` | High | `RYDAR_ROUTING_BASE_URL` configured and reachable (self-hosted, motorcycle profile) |
| 3 | `OsrmRoutingProvider` | `osrm` | Medium | Public OSRM `driving` profile with alternatives |
| 4 | `HaversineFallbackRoutingProvider` | `haversine_fallback` | Low | Offline / all network routing failed (always succeeds) |

### 10.2 Pin Snapping

Before routing, pickup and dropoff are snapped to a routable road edge — via GraphHopper `/nearest` (`PinSnapService`) when self-hosted, otherwise OSRM `/nearest` (`OsrmNearestService`). This corrects geocodes that land on landmark centroids instead of drivable roads. On failure, the original coordinate is kept.

### 10.3 Route Candidate Selection

When OSRM/GraphHopper return multiple paths, `RouteCandidateSelector` filters to routes within ~118% of the minimum duration and then scores candidates to **prefer main-road-like corridors** — penalizing sharp turns and high sinuosity, rewarding long straight segments. This avoids residential "zigzag" polylines that under-estimate distance.

### 10.4 Haversine Fallback Formula

```text
straightLineKm = haversine(pickup, dropoff)
distanceKm     = clamp(straightLineKm × roadDistanceFactor, 1.0, 60.0)   # roadDistanceFactor = 1.45
durationMin    = round(distanceKm × 4.2 + 8)
usedFallback   = true
```

### 10.5 Self-Hosted GraphHopper (R&D, optional)

A developer can run GraphHopper locally for better motorcycle routing parity:

- Docker assets: `tools/routing/docker-compose.yml`, `tools/routing/graphhopper-data/config.yml`, `motorcycle.json`, `start-graphhopper.ps1`.
- API on port 8989; first import of the Metro Manila OSM extract takes ~10–30 min.
- Build-time wiring: `--dart-define=RYDAR_ROUTING_BASE_URL=http://<LAN-IP>:8989` (emulator default `http://10.0.2.2:8989`).
- The motorcycle custom model down-ranks `residential`/`service` roads and up-ranks `trunk`/`primary`.

GraphHopper/OSRM are routing **distance sources only**, never fare sources, and do not replicate proprietary provider maps (GrabMaps, Angkas routing), live traffic, or surge.

---

## 11. Data and Calibration Assets

All pricing and place data is bundled under `assets/data/` and registered in `pubspec.yaml`. Fares are never stored in `places_ncr.json`; prices come only from the fare engine.

### 11.1 `fare_calibrations.json`

V3 provider/payment/distance anchors plus Move It's pricing-model flag.

- Top-level: `region`, `mode`, `datasetVersion`, `source`, `hardMinimumFare` (50), `minimumFareDistanceKm` (2.0), `knownAnchorToleranceKm` (0.25), `providers[]`.
- Per provider: `providerCode`, `displayName`, `brandColor`, `minimumFares.{cash,card}`, `paymentMethods.{cash,card}[{distanceKm, fare}]`, optional `pricingModel` (`twg_ncr_matrix` for Move It), optional `cardConfidence` (`low_cash_fallback` for JoyRide).

### 11.2 `time_adjustments.json`

- `timeBlocks.{morning,midday,afternoon,evening,night}` with `startHour`/`endHour`.
- `adjustments.{angkas,joyride,moveit}.{timeBlock}` peso deltas (see [9.7](#97-time-adjustment-v3)).

### 11.3 `places_ncr.json`

Geocoding and routing hints only (no fares):

- `region`, `bounds` (NCR bounding box), `roadDistanceFactor` (1.45).
- `landmarks[]` — ~20 NCR points of interest for offline place search.
- `calibratedRoutes[]` — token-matched corridors with `distanceKm` and optional `providerDistancesKm` (e.g. the PITX → One Ayala per-provider split).
- `venuePickupPoints[]` — ~32 venues (malls, terminals) with curated pickup gates and search tokens (e.g. `one_ayala`, `glorietta`, `sm_moa`, `pitx`, `naia_t3`, `trinoma`).

### 11.4 Field Sample Evidence

`reference/field-samples/` holds provider app screenshots (price breakdowns) used to derive field anchors and per-provider billed km — the authoritative source for the PITX → One Ayala calibration.

---

## 12. External App Handoff

When the user taps a provider card, RYDAR exits to the real provider app rather than booking internally.

### 12.1 Behavior (`ProviderAppLauncher`)

1. Record/select the chosen quote in session state.
2. Attempt to open the installed provider app:
   - **Android:** check installed packages via a platform channel (`rydar/provider_launcher`), then launch; fall back to Play Store.
   - **iOS / other:** try URL schemes, then App Store / web search.
3. If the app cannot be opened, fall back to a provider search in the relevant store.
4. Show a lightweight toast (e.g. "Opening Angkas…").

| Provider | Code | Launch approach |
|----------|------|-----------------|
| Angkas | `angkas` | Android package candidates + `angkas://` + store fallback |
| JoyRide | `joyride` | Android package candidates + `joyride://` + store fallback |
| Move It | `moveit` | Android package candidates + `moveit://` + store fallback |

### 12.2 What Handoff Is Not

- Not a fake in-app provider booking screen.
- Not a partner fare API call.
- Not driver matching, dispatch, or in-app payment.

Deep links are **best-effort** until formal provider partnerships exist; future partnerships would replace this with official deep links that may pre-fill the route.

### 12.3 Booking Outcome and Double Booking

RYDAR's involvement ends at handoff. Once the provider app is opened:

- **RYDAR cannot see the booking outcome.** There is no partner API, so RYDAR does not know whether the user actually booked, whether a driver accepted, or whether the trip was completed or cancelled. The History tab records that a provider app was *opened* for a route ("ride activity"), not that a booking occurred.
- **RYDAR mitigates duplicate *records*, not duplicate *bookings*.** Within one comparison session, opening a second provider replaces the previously recorded pending activity (`RideSessionNotifier.recordProviderOpen` filters out the prior `pendingOpenedRideId`), so History reflects only the most recently opened provider rather than implying the user booked in several apps.
- **Double booking is explicitly out of MVP scope.** If a user opens Angkas and JoyRide back-to-back and confirms a booking in both, both bookings are real and binding **inside those provider apps**. This is a user error that RYDAR can neither detect nor cancel — preventing it would require official provider booking/cancellation APIs, which contradicts the MVP independence principle ([Section 16.1](#161-independence-principles-non-negotiable)).

> The in-app handoff sheet directs the user to a single provider at a time, which is the practical MVP safeguard: the user is always making one explicit choice per comparison.

---

## 13. Account and Cloud Sync (Supabase)

Accounts are **optional**. The app is fully usable logged-out and offline.

- **Auth** (`AuthService`): email/password via Supabase (PKCE flow) — sign up, sign in, sign out, resend confirmation. Exposed through `authUserProvider` / `isLoggedInProvider`.
- **Bootstrap** (`SupabaseBootstrap`): initializes only when `SUPABASE_URL` / `SUPABASE_ANON_KEY` are configured; otherwise logs and the app continues offline.
- **Cloud sync** (when logged in): saved places (`SavedPlacesCloudService`), recent destinations (`RecentDestinationsCloudService`), and ride activity / booking history (`RideActivityCloudService`).
- **Local persistence** (always): `shared_preferences` stores saved places (`rydar_saved_places_v1`) and onboarding completion (`rydar_onboarding_complete_v1`), with an in-memory fallback for web / hot reload.

Database schema is defined in `supabase/schema.sql`; setup steps are in `reference/SUPABASE_SETUP.md`.

---

## 14. Validation and Quality Assurance

### 14.1 Dataset Fit Test

`test/fare_engine_dataset_fit_test.dart` runs the production fare engine against the normalized V3 dataset (`reference/rydar_normalized_price_dataset_v3.csv`) and asserts in-sample error bounds.

| Provider | Rows | Mean abs. error | Max abs. error |
|----------|---:|---:|---:|
| Angkas | 40 | ₱0.00 | ₱0.00 |
| Move It | 38 | ~₱2.74 | ₱11.00 |
| JoyRide | 20 | ~₱0.65 | ₱4.00 |
| **Overall** | **98** | **~₱1.19** | **₱11.00** |

> This test proves the on-device V3 formula reproduces the controlled dataset. It does **not** claim live fare parity on arbitrary routes; external accuracy depends on routed-vs-billed km (see [Section 15](#15-assumptions-and-limitations)).

### 14.2 Test Suite

Representative tests under `test/`: `fare_engine_test.dart`, `fare_engine_dataset_fit_test.dart`, `ncr_calibrated_routes_test.dart`, `route_candidate_selector_test.dart`, `twg_ncr_moto_fare_matrix_test.dart`, plus routing tests.

### 14.3 Build and Verification Commands

```bash
flutter pub get        # fetch dependencies
flutter analyze        # static analysis / lints
flutter test           # run unit tests
flutter run            # run on a connected device/emulator
flutter build apk      # build Android release

# Stop the Gradle daemon after Android builds to free RAM:
cd android && ./gradlew --stop
```

Helper scripts: `run.ps1`, `tools/run-android.ps1` (supports `-RoutingUrl` for GraphHopper); `tools/routing/start-graphhopper.ps1` for local routing.

---

## 15. Assumptions and Limitations

| # | Limitation | Explanation |
|---|------------|-------------|
| 1 | Distance vs billed-km gap | RYDAR's routed km may differ from each provider's billed km; only known corridors are corrected via `providerDistancesKm`. |
| 2 | Small dataset | 98 V3 observations across 4 route bands; mid-distance (6–10 km) coverage is thin. |
| 3 | NCR-only | Calibration and place data cover Metro Manila; routes outside the NCR bounding box should be treated as out-of-coverage. |
| 4 | Motorcycle-only | Car mode and seat selection exist as stubs but are inactive; no car calibration data. |
| 5 | No surge / weather / promo | These factors are held at zero until sampled. |
| 6 | JoyRide card pricing | No card samples; card falls back to cash with low confidence. |
| 7 | Best-effort deep links | Provider package names / URL schemes are best-effort without official partnerships; may fall back to store search. |
| 8 | Public OSRM not for production | The public OSRM demo is rate-limited and uses a `driving` profile; production parity needs self-hosted GraphHopper. |
| 9 | Trip duration ≠ driver ETA | Displayed duration is trip time along the route, not driver arrival time. |
| 10 | Estimates, not quotes | All fares are estimates; the actual fare is determined by the provider app at booking time. |
| 11 | No booking-outcome visibility | After handoff, RYDAR cannot confirm whether a booking was placed, accepted, completed, or cancelled in the provider app. History records app *opens*, not confirmed bookings. |
| 12 | Double booking not prevented | A user who books the same trip in two or more provider apps creates real duplicate bookings that RYDAR cannot detect or cancel. This is treated as human error and is out of MVP scope (see [Section 12.3](#123-booking-outcome-and-double-booking)). |

---

## 16. Risks and Independence Principles

### 16.1 Independence Principles (non-negotiable)

RYDAR must remain independent of ride-hailing fare systems:

- **No** provider REST/GraphQL fare endpoints.
- **No** pretend/mock API calls to provider backends.
- **No** in-app clone of partner booking UI.
- **No** scraping or automation of provider apps.

**Permitted:** OSM map tiles for display, routing/geocoding for geometry only, handoff that opens the external provider app, and future official deep links if partnerships exist. Fare logic and constants are **100% bundled** under RYDAR's control.

### 16.2 Legal / Regulatory Framing

The Move It model uses the **publicly published LTFRB/TWG Metro Manila motorcycle-taxi fare matrix**, not proprietary data. Angkas and JoyRide models are derived from RYDAR's own manual sampling and stored as offline calibration anchors. RYDAR presents these as **estimates** and directs the actual transaction to the provider's own app.

### 16.3 Key Risks

| Risk | Mitigation |
|------|-----------|
| Provider pricing changes over time | Re-sample and update bundled JSON; dataset is versioned (`datasetVersion`). |
| Routing inaccuracy skews fares | Layered chain + pin snapping + per-provider corridor km + confidence labeling. |
| Deep links break with app updates | Multiple package/scheme candidates + store fallback. |
| Over-claiming accuracy | Documentation and in-app confidence levels frame outputs as estimates. |

---

## 17. Roadmap and Future Recommendations

### 17.1 Phased Plan

| Phase | Status | Focus |
|-------|--------|-------|
| 0 / 0b | Complete | Documentation and schema design; MVP scope definition |
| 1 | Implemented | Map route screen + routing R&D (GraphHopper/OSRM/haversine chain) |
| 2 | Implemented | NCR motorcycle dataset (Angkas, JoyRide, Move It) |
| 3 | Implemented | On-device fare engine replacing mock provider service |
| 4 | In progress | Comparison UI, external app launch, legacy cleanup |
| 5 | Future | Multi-provider + car modes; pattern recognition; per-km overlays |
| 6 | Future (conditional) | Official partner deep links with pre-filled routes |
| 7 | Future (conditional) | Simultaneous multi-provider booking with auto-cancel (requires partner booking APIs; see 17.3) |

### 17.2 Recommended Next Steps

- **Expand sampling**, especially mid-distance (6–10 km) corridors, rainy / rush-hour receipts, JoyRide card samples, and routes beyond 23 km.
- **Capture Angkas billed km** on the PITX → One Ayala corridor (and add a `providerDistancesKm.angkas` entry) to close the remaining case-study gap.
- **Introduce V4 global distance correction** once at least ~3 routes per provider are sampled (`billed_km = routed_km × ProviderDistanceCorrection(provider)`).
- **Run GraphHopper persistently** in the dev environment for polyline/distance parity.
- **Add rain / surge / promo layers** only when backed by real samples.
- **Retire legacy code** (`ProviderRegistry`, the inactive handoff preview, the legacy provider-booking route) once the comparison + handoff flow is finalized.
- **Cache map tiles** for an offline map view (optional).
- **Expand geography** beyond NCR with additional calibration and place datasets.

### 17.3 Future Recommendation — Simultaneous Booking with Auto-Cancel

The strongest answer to the double-booking limitation ([Section 12.3](#123-booking-outcome-and-double-booking)) is to make multi-provider booking a **feature instead of a user error**:

> **Concept.** The user requests a ride once in RYDAR; RYDAR submits the booking to *all* supported providers simultaneously. As soon as **at least one provider accepts** (driver assigned), RYDAR automatically **cancels the pending requests at every other provider**. The user gets the fastest acceptance without the risk of paying for duplicate trips.

**Why it is not in the MVP:**

| Prerequisite | Status today |
|--------------|--------------|
| Official partner booking APIs (create booking) | None — MVP is handoff-only by design |
| Booking status callbacks (accepted / driver assigned) | None — RYDAR has no visibility after handoff |
| Cancellation APIs honored within the acceptance window | None — cancellation policy is provider-controlled |
| Backend to orchestrate the race and guarantee cancels | MVP is deliberately serverless / on-device |
| Commercial agreements covering cancellation fees | Requires formal partnerships |

**Suggested implementation sketch (post-partnership):**

1. **Booking orchestrator service** (server-side) that fans out one booking request to each partner API and tracks per-provider state (`requested → accepted | cancelled | failed`).
2. **First-acceptance wins:** on the first `accepted` callback, immediately issue cancels to all other pending requests; surface the winning provider, driver, and final quoted fare in RYDAR.
3. **Safety rules:** a hard timeout that cancels everything if no provider accepts; idempotent cancel retries; and a reconciliation check so two near-simultaneous acceptances resolve to exactly one kept booking (keep first, cancel second, notify the user).
4. **Fallback:** if any cancel fails, alert the user immediately in-app so they can cancel manually in the provider app — never silently leave a duplicate booking alive.

Until those partner APIs exist, the MVP position stands: RYDAR directs the user to **one provider at a time**, and any double booking made manually across provider apps is human error outside RYDAR's scope.

---

## 18. Glossary

| Term | Meaning |
|------|---------|
| **Anchor** | A calibrated (distanceKm, fare) data point used to interpolate fares. |
| **Billed km** | The distance a provider charges for a trip; may differ per provider for the same route. |
| **Routed / map km** | The distance RYDAR computes via routing for display and as a billed-km fallback. |
| **Corridor** | A known pickup→dropoff route with calibrated distance data in `places_ncr.json`. |
| **Time block** | A part of day (morning/midday/afternoon/evening/night) that adjusts fares. |
| **TWG / LTFRB matrix** | The published Metro Manila regulatory motorcycle-taxi fare schedule used for Move It. |
| **Handoff** | RYDAR exiting to the real provider app to complete a booking. |
| **Confidence** | A high/medium/low indicator of how reliable a fare estimate is. |
| **Pin snapping** | Moving a pickup/dropoff coordinate onto the nearest routable road edge. |
| **Provider quote** | A single provider's computed estimate (`ProviderQuote`): fare, distance, duration, confidence, label. |

---

## 19. References and Source File Map

### 19.1 Internal Documentation

| Document | Location |
|----------|----------|
| Project README | `README.md` |
| Product vision / scope | `.kiro/steering/product.md` |
| Roadmap | `.kiro/steering/roadmap.md` |
| Fare engine spec | `.kiro/steering/fare-engine.md` |
| Map / routing spec | `.kiro/steering/map.md` |
| Handoff spec | `.kiro/steering/handoff.md` |
| Project structure | `.kiro/steering/structure.md` |
| Tech stack | `.kiro/steering/tech.md` |
| **Canonical algorithm report** | `reference/RYDAR_Fare_Estimation_Algorithm_Report.md` |
| Supabase setup | `reference/SUPABASE_SETUP.md` |
| Field samples | `reference/field-samples/` |

### 19.2 Key Source Files

| Area | Path |
|------|------|
| App bootstrap | `lib/main.dart` |
| Routes | `lib/app/routes.dart` |
| Fare engine | `lib/data/fare/services/fare_engine.dart` |
| TWG matrix | `lib/data/fare/services/twg_ncr_moto_fare_matrix.dart` |
| Billed-distance resolver | `lib/data/fare/services/billed_distance_resolver.dart` |
| Time context | `lib/data/fare/services/time_context.dart` |
| Routing orchestration | `lib/data/routing/routing_service.dart` |
| Routing providers | `lib/data/routing/providers/` |
| Route candidate selector | `lib/data/routing/services/route_candidate_selector.dart` |
| NCR places index | `lib/data/services/ncr_places_index.dart` |
| Place search | `lib/data/services/place_search_service.dart` |
| Provider app launcher | `lib/data/services/provider_app_launcher.dart` |
| Auth / Supabase | `lib/data/services/auth_service.dart`, `lib/data/services/supabase_bootstrap.dart` |
| Ride session state | `lib/state/ride_session.dart` |
| Calibration data | `assets/data/fare_calibrations.json`, `assets/data/time_adjustments.json`, `assets/data/places_ncr.json` |
| Routing dev tooling | `tools/routing/` |

### 19.3 Notes on Code vs Documentation (current accuracy)

- The legacy `mock_provider_service.dart` has been **removed**; the fare engine is the live source of quotes. `ProviderRegistry` (`lib/data/mock/provider_registry.dart`) is currently **orphaned legacy** (the live provider list comes from `fare_calibrations.json`).
- `HandoffPreviewScreen` exists in code but is **not wired into `AppRoutes`** in the MVP flow; the quick `HandoffBottomSheet` is the active handoff surface.
- The `/provider-booking` route and `SeatSelectionScreen` are retained but **inactive** in the motorcycle-only MVP.
- Routing is **implemented** (GraphHopper/OSRM/haversine), not pending — earlier docs that mark routing "TBD" predate this.

---

## 20. Change Log and Customization Notes

### 20.1 How to Customize This Document

- Sections are numbered and self-contained. To add or remove a topic, edit the section and update the [Table of Contents](#table-of-contents) anchor list.
- Keep the front-matter table (version, date, status) current whenever the document changes materially.
- When fare data changes, update [Section 9](#9-fare-estimation-engine) and [Section 11](#11-data-and-calibration-assets) together, and re-run the validation in [Section 14](#14-validation-and-quality-assurance).
- This document summarizes; the authoritative algorithm detail remains in `reference/RYDAR_Fare_Estimation_Algorithm_Report.md`. Avoid duplicating long derivations here — link instead.

### 20.2 Section-to-Source Map (for maintainers)

| Doc section | Primary source(s) |
|-------------|-------------------|
| 2–4 Scope/Objectives | `.kiro/steering/product.md`, `.kiro/steering/roadmap.md` |
| 6–8 Stack/Architecture/Features | `pubspec.yaml`, `.kiro/steering/tech.md`, `.kiro/steering/structure.md`, `lib/` |
| 9 Fare engine | `reference/RYDAR_Fare_Estimation_Algorithm_Report.md`, `.kiro/steering/fare-engine.md`, `assets/data/*.json` |
| 10 Routing | `.kiro/steering/map.md`, `lib/data/routing/` |
| 11 Data | `assets/data/*.json`, `reference/field-samples/` |
| 12 Handoff | `.kiro/steering/handoff.md`, `lib/data/services/provider_app_launcher.dart` |
| 13 Supabase | `reference/SUPABASE_SETUP.md`, `supabase/schema.sql` |
| 14 Validation | `test/`, `reference/rydar_normalized_price_dataset_v3.csv` |

### 20.3 Document Change Log

| Version | Date | Change |
|---------|------|--------|
| 1.0 | 2026-06-13 | Initial official documentation consolidating product, architecture, fare engine, routing, data, QA, limitations, and roadmap. |
| 1.1 | 2026-06-13 | MVP scope clarification: double booking across provider apps declared out of scope (human error); added Section 12.3 (booking outcome and double booking), limitations #11–12, and Section 17.3 (future simultaneous booking with auto-cancel on first acceptance). |
