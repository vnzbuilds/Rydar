# Product: RYDAR

RYDAR is a ride-hailing **comparison app for the Philippines**. It helps commuters compare **estimated fares** across ride-hailing providers before they book — using RYDAR's own datasets and formulas, not partner APIs.

## Vision

Users pick pickup and dropoff on a map, see the route, and RYDAR computes side-by-side fare estimates for providers like **Angkas**, **JoyRide**, and **Move It** (each with proprietary calibration data from manual sampling). The user picks a provider card and RYDAR attempts to open the **real provider app** directly.

All fare numbers come from RYDAR's bundled data and on-device computation — never from live partner API calls.

## Pivot (current direction)

We are moving away from:

- Live or mock **partner fare API calls**
- **Fake in-app booking screens** that clone provider UI (`ProviderBookingScreen`)
- Hardcoded fares from `MockProviderService`
- Generic anonymous rate labels (`car_economy_a`)

We are building toward:

- **Map-first** route planning with route polyline on map (routing strategy TBD — see [map.md](map.md))
- **Provider-branded profiles** (Angkas, JoyRide, Move It, …) each with proprietary calibration data/formulas
- **Motorcycle-only MVP** — Angkas, JoyRide, and Move It from the current NCR reference dataset; car mode is removed from MVP UI
- **Time-aware pricing** (off-peak, AM/PM rush, late night, weekend)
- **Handoff to external app** — not booking inside RYDAR
- **NCR-first** geographic scope with random route sampling

Partner apps are **future partnership targets** for real deep links. Their pricing *patterns* inform offline provider calibrations during manual sampling — never live fare APIs or in-app UI clones.

## Core Concepts

- **Ride Modes**: Motorcycle (MotoTaxi) only for MVP; car is future scope
- **Provider Profiles**: Named providers (e.g. Angkas, JoyRide, Move It) with proprietary bundled calibration data — not live integrations
- **Comparison Flow**: Map route → compute estimates per provider → side-by-side list → user taps provider card → open external app
- **Seat Selection**: Removed from MVP; returns only when car mode is reintroduced
- **Saved Places**: Home, work, and custom locations
- **History**: Past comparisons and routes tracked locally (optional; not the terminal step)

## User Flow (target)

```
Home/map-first entry → pickup/dropoff route → Computing estimates
  → Comparison list (per provider) → Open provider app (Angkas, JoyRide, Move It, etc.)
```

**MVP scope:** motorcycle comparison for Angkas, JoyRide, and Move It only. Car mode and seat selection are future scope after separate sampling.

**Removed from target flow:** in-app mock provider booking (`ProviderBookingScreen`) — fake provider screens inside RYDAR.

**Changed:** handoff preview is removed from the active MVP flow. Provider cards now open the selected external provider app directly.

## External App Launch (book)

When the user taps a provider card in comparison:

1. RYDAR records the selected estimate locally.
2. RYDAR attempts to open the real provider app using installed-app intents / URL schemes.
3. If the app cannot be opened, RYDAR falls back to the App Store / Play Store search page.

This is **not** building a mock Angkas/JoyRide/Move It app inside RYDAR.

## Metrics shown to users

| Show | Hide |
|------|------|
| Estimated fare (PHP, whole pesos only) | Driver-to-pickup **ETA** |
| Trip distance (km) | Anything implying dispatch/supply |
| Trip duration (min) for the route | |

"Fastest" comparison label means **shortest trip time along the route**, not driver arrival time.

## Target Market

Philippines commuters (starting with **NCR / Metro Manila**) who want the best price across ride-hailing apps without manually checking each one first.

## Independence Principles

RYDAR must **not depend on ride-hailing fare APIs**:

- No provider REST/GraphQL fare endpoints
- No pretend API calls to ride-hailing provider backends
- No in-app clone of partner booking UI

**Allowed:**

- OSM map tiles for display (see [map.md](map.md))
- Handoff that opens/simulates exit to external provider app
- Future deep links when partnerships exist
- Optional routing API for R&D (decision pending — not a ride-hailing dependency)

Fare logic and provider constants are **100% bundled** under RYDAR's control.

## Current State

- **MVP UI** largely complete (home, route entry, searching, comparison, profile, history)
- **Legacy to retire:** `MockProviderService`, `ProviderBookingScreen` (fake in-app partner UI), handoff preview/bottom sheet
- **Active booking action:** provider cards open the external provider app directly via `url_launcher`
- **Not yet built:** production fare engine assets, primary route map screen
- Place search uses Nominatim (optional fallback); target is bundled NCR place list

## Priority (now)

1. Documentation refinement (this pass)
2. Map route screen + routing R&D spike
3. NCR dataset — Angkas, JoyRide, and Move It motorcycle profiles first
4. Fare engine + comparison UI; remove mock in-app booking; refine handoff for external exit

See [roadmap.md](roadmap.md) for phased deliverables.
