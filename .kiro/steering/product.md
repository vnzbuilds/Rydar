# Product: RYDAR

RYDAR is a ride-hailing **comparison app for the Philippines**. It helps commuters compare **estimated fares** across ride-hailing providers before they book — using RYDAR's own datasets and formulas, not partner APIs.

## Vision

Users pick pickup and dropoff on a map, see the route, and RYDAR computes side-by-side fare estimates for providers like **Angkas** and **Grab** (each with proprietary pricing constants from manual sampling). The user picks the best option, confirms via a **handoff** screen, and exits RYDAR to book in the **real provider app**.

All fare numbers come from RYDAR's bundled data and on-device computation — never from live partner API calls.

## Pivot (current direction)

We are moving away from:

- Live or mock **partner fare API calls**
- **Fake in-app booking screens** that clone Grab/Angkas UI (`ProviderBookingScreen`)
- Hardcoded fares from `MockProviderService`
- Generic anonymous rate labels (`car_economy_a`)

We are building toward:

- **Map-first** route planning with route polyline on map (routing strategy TBD — see [map.md](map.md))
- **Provider-branded profiles** (Angkas, Grab, …) each with proprietary formula/constants
- **Angkas-first v0** — single motorcycle profile before adding more providers
- **Time-aware pricing** (off-peak, AM/PM rush, late night, weekend)
- **Handoff to external app** — not booking inside RYDAR
- **NCR-first** geographic scope with random route sampling

Partner apps are **future partnership targets** for real deep links. Their pricing *patterns* inform offline provider profiles during manual sampling — never live fare APIs or in-app UI clones.

## Core Concepts

- **Ride Modes**: Motorcycle (MotoTaxi) and Car
- **Provider Profiles**: Named providers (e.g. Angkas, Grab) with proprietary bundled pricing constants — not live integrations
- **Comparison Flow**: Mode → map route → compute estimates per provider → side-by-side list → user picks → handoff → open external app
- **Seat Selection**: Car mode supports 4–6 seat configurations
- **Saved Places**: Home, work, and custom locations
- **History**: Past comparisons and routes tracked locally (optional; not the terminal step)

## User Flow (target)

```
Home → Mode + seats → Map (pickup/dropoff + route) → Computing estimates
  → Comparison list (per provider) → Handoff summary → Open provider app (Angkas, etc.)
```

**v0 scope:** Angkas motorcycle only in the comparison list. Additional providers added as NCR sampling data arrives.

**Removed from target flow:** in-app mock provider booking (`ProviderBookingScreen`) — the fake Grab/Angkas screen inside RYDAR.

**Kept:** handoff preview and handoff bottom sheet — bridge out of RYDAR, not a partner app clone. See [handoff.md](handoff.md).

## Handoff (book)

When the user taps **Book** on a comparison option:

1. RYDAR shows a **handoff summary** (pickup, dropoff, estimated fare, provider name)
2. User taps **Continue to Angkas** (or Grab, etc.)
3. RYDAR **exits** to the real provider app — simulated in v0 (toast / Play Store link), real deep link when partnerships exist

This is **not** building a mock Angkas/Grab app inside RYDAR. It simulates the *transition* to the external app only.

## Metrics shown to users

| Show | Hide |
|------|------|
| Estimated fare (PHP) | Driver-to-pickup **ETA** |
| Trip distance (km) | Anything implying dispatch/supply |
| Trip duration (min) for the route | |

"Fastest" comparison label means **shortest trip time along the route**, not driver arrival time.

## Target Market

Philippines commuters (starting with **NCR / Metro Manila**) who want the best price across ride-hailing apps without manually checking each one first.

## Independence Principles

RYDAR must **not depend on ride-hailing fare APIs**:

- No provider REST/GraphQL fare endpoints
- No pretend API calls to Grab/Angkas backends
- No in-app clone of partner booking UI

**Allowed:**

- OSM map tiles for display (see [map.md](map.md))
- Handoff that opens/simulates exit to external provider app
- Future deep links when partnerships exist
- Optional routing API for R&D (decision pending — not a ride-hailing dependency)

Fare logic and provider constants are **100% bundled** under RYDAR's control.

## Current State

- **MVP UI** largely complete (home, route entry, searching, comparison, handoff preview, profile, history)
- **Legacy to retire:** `MockProviderService`, `ProviderBookingScreen` (fake in-app partner UI)
- **Legacy to keep & refine:** handoff preview, handoff bottom sheet
- **Not yet built:** fare engine, NCR provider dataset, primary route map screen
- Place search uses Nominatim (optional fallback); target is bundled NCR place list

## Priority (now)

1. Documentation refinement (this pass)
2. Map route screen + routing R&D spike
3. NCR dataset — Angkas profile first
4. Fare engine + comparison UI; remove mock in-app booking; refine handoff for external exit

See [roadmap.md](roadmap.md) for phased deliverables.
