# Fare Engine

RYDAR computes ride fare **estimates on-device** from bundled provider profiles and rule-based logic. No partner fare APIs, no in-app mock booking screens. Handoff to external apps is separate — see [handoff.md](handoff.md).

## Purpose

Give users a side-by-side comparison of estimated prices across **named providers** (Angkas, Grab, …) for a given route, time of day, and ride mode — using proprietary constants RYDAR owns from manual NCR sampling.

## Rollout

| Version | Providers | Notes |
|---------|-----------|-------|
| **v0** | Angkas (motorcycle) only | Prove map + routing + formula pipeline |
| **v1+** | Add Grab, others | Each provider gets own profile JSON row as sampling data arrives |

## Inputs

| Input | Source |
|-------|--------|
| Pickup / dropoff coordinates | Map route selection |
| Route distance (km) | Route calculation (see [map.md](map.md)) |
| Trip duration (min) | Route calculation |
| Ride mode | User selection (motorcycle / car) |
| Seat count | User selection (car: 4–6) |
| Timestamp | Device clock (day of week + hour) |

## Provider Profiles

A **provider profile** is a static pricing template for a named ride-hailing brand — **not** a live API integration.

- Identified by `providerCode`: e.g. `angkas`, `grab`
- Display name: e.g. "Angkas", "Grab"
- Each provider may use a different `formula` key for proprietary computation
- Stored in bundled JSON: `assets/data/provider_profiles.json` (future)

### v0 schema example — Angkas moto

```json
{
  "providerCode": "angkas",
  "displayName": "Angkas",
  "mode": "motorcycle",
  "baseFare": 45,
  "ratePerKm": 12,
  "ratePerMin": 2,
  "minFare": 50,
  "formula": "standard_v1"
}
```

### Future provider example — Grab car

```json
{
  "providerCode": "grab",
  "displayName": "Grab",
  "mode": "car",
  "baseFare": 55,
  "ratePerKm": 15,
  "ratePerMin": 3.5,
  "minFare": 70,
  "formula": "grab_car_v1",
  "seatCount": 4
}
```

Providers are **not** generic labels. Each brand has its own constants (and optionally its own formula implementation) derived from manual sampling — not from partner API responses.

**Do not** build in-app UIs that simulate partner booking flows. Profiles are data only; booking happens via [handoff](handoff.md).

## Time Bands

Fare multipliers vary by time of day. Bands are defined in bundled JSON and populated from NCR sampling.

| Band | Description | Example NCR windows (placeholder) |
|------|-------------|-----------------------------------|
| `off_peak` | Normal demand | Weekdays 10:00–16:00 |
| `am_rush` | Morning rush | Weekdays 07:00–10:00 |
| `pm_rush` | Evening rush | Weekdays 17:00–20:00 |
| `late_night` | Low traffic / surcharge | Daily 00:00–05:00 |
| `weekend` | Saturday & Sunday | All day |

Each band has a multiplier (e.g. `am_rush: 1.25`, `off_peak: 1.0`). Values are placeholders until sampling refines them. Providers may apply band multipliers differently (future per-provider override).

## Computation Model (v1 — rule-based)

Default formula (`standard_v1`):

```
estimated_fare = max(
  min_fare,
  base_fare + (distance_km × rate_per_km) + (duration_min × rate_per_min)
) × time_band_multiplier
```

Optional per-provider variants via `formula` key (e.g. Grab weights time more heavily).

Optional seat surcharge for 6-seat car profiles:

```
if seat_count >= 6: estimated_fare × seat_multiplier
```

## Output

Each provider profile produces a `FareEstimate` (maps to existing `ProviderQuote` UI during migration):

| Field | Included |
|-------|----------|
| Provider name, code, mode, ride type label | Yes |
| Estimated fare (PHP) | Yes |
| Trip distance (km) | Yes |
| Trip duration (min) | Yes |
| Comparison label (cheapest / fastest / best value) | Yes — "fastest" = shortest **trip** time |
| Driver-to-pickup ETA | **No — removed** |

## NCR Sampling Plan

Geographic scope: **Metro Manila / NCR**.

1. Generate random origin–destination pairs within NCR bounding box
2. At sample time, record:
   - Coordinates, distance, duration
   - Day of week, hour, time band
   - Observed fares **per provider name** (manual field notes — not automated scraping)
   - Weather / event notes (optional)
3. Store as structured JSON or CSV for import into `assets/data/`
4. Use samples to calibrate provider profile constants and time-band multipliers
5. Repeat periodically to detect pricing drift

### Sample record (schema sketch)

```json
{
  "sampleId": "ncr-2026-001",
  "pickup": { "lat": 14.5547, "lng": 121.0244, "label": "Makati" },
  "dropoff": { "lat": 14.5350, "lng": 120.9822, "label": "MOA Pasay" },
  "distanceKm": 8.2,
  "durationMin": 28,
  "sampledAt": "2026-06-06T08:15:00+08:00",
  "timeBand": "am_rush",
  "observations": [
    { "provider": "angkas", "fare": 89 },
    { "provider": "grab", "fare": 220 }
  ]
}
```

## Future v2 — Pattern Recognition

Once enough NCR samples exist:

- Regression or clustering on route + time → predicted fare per provider
- Corridor-specific multipliers (e.g. EDSA vs BGC routes)
- Optional per-km price overlay on map (Phase 5+)
- Still fully on-device or bundled — no live external fare API

## Explicit Non-Goals

- Live provider REST/GraphQL fare APIs
- In-app mock partner booking UI (Grab/Angkas clone screens)
- Scraping or automated in-app price collection from partner apps
- Any ride-hailing external endpoint for fares
- Driver dispatch / supply / pickup ETA modeling
- Backend server (for now)

## Legacy Replacement

| Legacy | Replacement |
|--------|-------------|
| `MockProviderService` | `FareEngine` with provider profiles |
| Hardcoded provider names in mock service | `provider_profiles.json` |
| `etaMinutes` on quotes | Remove; use `tripDurationMin` only |
| "Scanning providers" UI copy | "Computing estimates" |

See [roadmap.md](roadmap.md) for implementation phases.
